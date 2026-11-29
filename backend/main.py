"""API FastAPI pour Peopleo Contacts."""

import base64
import hashlib
import hmac
import json
import logging
import math
import os
import re
import secrets
import sqlite3
import time
from contextlib import contextmanager
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from pathlib import Path

from fastapi import Depends, FastAPI, HTTPException, Query, Request, Response, status
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from pydantic import BaseModel, EmailStr, Field, field_validator


DB_PATH = Path(os.getenv("CONTACTS_DB", Path(__file__).with_name("contacts.db")))
TOKEN_TTL_HOURS = 12
MAX_REQUEST_BODY_BYTES = 32 * 1024
MAX_CONTACTS_PER_USER = 5000
RATE_DB_TIMEOUT_SECONDS = 0.5
LOGIN_IP_WINDOW_SECONDS = 5 * 60
LOGIN_IP_LIMIT = 30
LOGIN_COMBO_WINDOW_SECONDS = 15 * 60
LOGIN_COMBO_FAILURE_LIMIT = 5
SIGNUP_WINDOW_SECONDS = 15 * 60
SIGNUP_IP_LIMIT = 5
SIGNUP_DAY_SECONDS = 24 * 60 * 60
SIGNUP_DAY_LIMIT = 20
CONTACT_CREATE_WINDOW_SECONDS = 60
CONTACT_CREATE_LIMIT = 30
RATE_EVENT_RETENTION_SECONDS = 24 * 60 * 60
SESSION_CLEANUP_BATCH = 100
PASSWORD_HASH_ALGORITHM = "pbkdf2_sha256"
PASSWORD_HASH_ITERATIONS = 600_000
LEGACY_PASSWORD_HASH_ITERATIONS = 310_000
MAX_PASSWORD_HASH_ITERATIONS = 1_000_000
PASSWORD_SALT_BYTES = 16
PASSWORD_DIGEST_BYTES = 32
PASSWORD_MIN_CODEPOINTS = 8
PASSWORD_MAX_CODEPOINTS = 128
DEVELOPMENT_ONLY_JWT_SECRET = "development-only-change-this-secret"
logger = logging.getLogger(__name__)


def jwt_secret_for_environment(app_env: str, configured_secret: str | None) -> str:
    """Return a key only for a supported application environment."""
    environment = app_env.strip().lower()
    if environment not in {"development", "test", "production"}:
        raise RuntimeError("APP_ENV must be development, test, or production.")
    if environment == "production":
        secret = configured_secret or ""
        counts = {character: secret.count(character) for character in set(secret)}
        entropy_estimate = len(secret) * sum(
            (count / len(secret)) * math.log2(len(secret) / count)
            for count in counts.values()
        ) if secret else 0
        if (
            len(secret.encode("utf-8")) < 32
            or entropy_estimate < 128
            or secret == DEVELOPMENT_ONLY_JWT_SECRET
        ):
            raise RuntimeError(
                "Production requires a strong JWT_SECRET (at least 32 bytes "
                "and an estimated 128 bits of entropy)."
            )
        return secret
    return configured_secret or DEVELOPMENT_ONLY_JWT_SECRET


SECRET = jwt_secret_for_environment(os.getenv("APP_ENV", ""), os.getenv("JWT_SECRET"))

app = FastAPI(title="Peopleo Contacts API", version="1.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
    expose_headers=["X-Error-Code", "X-Total-Count"],
)


def _body_too_large_response() -> JSONResponse:
    return JSONResponse(
        status_code=413,
        content={"detail": "RequÃªte trop volumineuse", "code": "request_too_large"},
        headers={"X-Error-Code": "request_too_large"},
    )


class RequestBodyLimitMiddleware:
    def __init__(self, app, max_body_bytes: int):
        self.app = app
        self.max_body_bytes = max_body_bytes

    async def __call__(self, scope, receive, send):
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        content_length = next(
            (
                value
                for name, value in scope.get("headers", [])
                if name.lower() == b"content-length"
            ),
            None,
        )
        if content_length is not None:
            try:
                if int(content_length) > self.max_body_bytes:
                    await _body_too_large_response()(scope, receive, send)
                    return
            except ValueError:
                pass

        # Read the request as a stream and stop at the cap. Small request bodies
        # are replayed to the application; an oversized body is never passed on.
        buffered_messages = []
        received = 0
        while True:
            message = await receive()
            if message["type"] == "http.request":
                received += len(message.get("body", b""))
                if received > self.max_body_bytes:
                    await _body_too_large_response()(scope, receive, send)
                    return
                buffered_messages.append(message)
                if not message.get("more_body", False):
                    break
            elif message["type"] == "http.disconnect":
                buffered_messages.append(message)
                break

        next_message = 0

        async def replay_receive():
            nonlocal next_message
            if next_message < len(buffered_messages):
                message = buffered_messages[next_message]
                next_message += 1
                return message
            return await receive()

        await self.app(scope, replay_receive, send)


app.add_middleware(RequestBodyLimitMiddleware, max_body_bytes=MAX_REQUEST_BODY_BYTES)


@app.exception_handler(RequestValidationError)
async def validation_error_handler(
    _request: Request, exc: RequestValidationError
) -> JSONResponse:
    """Return field diagnostics without echoing submitted values or bodies."""
    safe_errors = []
    for error in exc.errors():
        error_type = error.get("type", "invalid")
        safe_errors.append(
            {
                "loc": list(error.get("loc", ())),
                "msg": (
                    "JSON invalide"
                    if error_type == "json_invalid"
                    else str(error.get("msg", "Valeur invalide"))
                ),
                "type": error_type,
            }
        )
    return JSONResponse(status_code=422, content={"detail": safe_errors})


oauth2 = OAuth2PasswordBearer(tokenUrl="/login")

PHONE_PATTERN = re.compile(r"^\+?[0-9 ()-]{6,20}$")


def normalize_phone(value: str) -> str:
    """Canonical comparison key, preserving the user's display formatting."""
    return re.sub(r"[^0-9]", "", value)


def db() -> sqlite3.Connection:
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    return conn


def _migration_duplicates(rows: list[sqlite3.Row]) -> list[str]:
    numbers: dict[str, list[tuple[int, str]]] = {}
    for row in rows:
        normalized = normalize_phone(row["telephone"])
        numbers.setdefault(normalized, []).append((row["id"], row["telephone"]))
    return [
        ", ".join(f"id={row_id} ({phone!r})" for row_id, phone in group)
        for group in numbers.values()
        if len(group) > 1
    ]


def init_db() -> None:
    with db() as conn:
        conn.execute(
            """CREATE TABLE IF NOT EXISTS users(
                id INTEGER PRIMARY KEY,
                email TEXT UNIQUE NOT NULL,
                password_hash TEXT NOT NULL,
                prenom TEXT,
                nom TEXT
            )"""
        )
        conn.execute(
            """CREATE TABLE IF NOT EXISTS persons(
                id INTEGER PRIMARY KEY,
                nom TEXT NOT NULL,
                prenom TEXT NOT NULL,
                telephone TEXT UNIQUE NOT NULL,
                telephone_normalized TEXT NOT NULL UNIQUE,
                owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE
            )"""
        )

        person_columns = {
            row["name"] for row in conn.execute("PRAGMA table_info(persons)")
        }
        if "telephone_normalized" not in person_columns:
            rows = conn.execute("SELECT id, telephone FROM persons").fetchall()
            duplicates = _migration_duplicates(rows)
            if duplicates:
                details = "; ".join(duplicates)
                raise RuntimeError(
                    "Phone normalization migration stopped: equivalent numbers "
                    f"already exist. Resolve these rows manually without deleting data: {details}"
                )
            conn.execute("ALTER TABLE persons ADD COLUMN telephone_normalized TEXT")
            conn.executemany(
                "UPDATE persons SET telephone_normalized=? WHERE id=?",
                [(normalize_phone(row["telephone"]), row["id"]) for row in rows],
            )
        conn.execute(
            "CREATE UNIQUE INDEX IF NOT EXISTS "
            "idx_persons_telephone_normalized ON persons(telephone_normalized)"
        )
        conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_persons_owner_name_id "
            "ON persons(owner_id, nom COLLATE NOCASE, prenom COLLATE NOCASE, id)"
        )
        conn.execute(
            """CREATE TABLE IF NOT EXISTS api_rate_events(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                scope TEXT NOT NULL,
                key_hash TEXT NOT NULL,
                event_at INTEGER NOT NULL,
                state TEXT NOT NULL
            )"""
        )
        conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_api_rate_scope_key_time "
            "ON api_rate_events(scope, key_hash, event_at)"
        )
        conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_api_rate_time "
            "ON api_rate_events(event_at)"
        )
        conn.execute(
            """CREATE TABLE IF NOT EXISTS sessions(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                jti_hash TEXT NOT NULL UNIQUE,
                created_at INTEGER NOT NULL,
                expires_at INTEGER NOT NULL,
                revoked_at INTEGER
            )"""
        )
        conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_sessions_user_id ON sessions(user_id)"
        )
        conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_sessions_expires_at ON sessions(expires_at)"
        )

        user_columns = {row["name"] for row in conn.execute("PRAGMA table_info(users)")}
        if "prenom" not in user_columns:
            conn.execute("ALTER TABLE users ADD COLUMN prenom TEXT")
        if "nom" not in user_columns:
            conn.execute("ALTER TABLE users ADD COLUMN nom TEXT")


class RateLimitStorageBusy(Exception):
    """The shared SQLite limiter store could not be written promptly."""


def rate_now() -> int:
    return int(time.time())


def _rate_key_hash(scope: str, value: str) -> str:
    message = f"{scope}\0{value}".encode("utf-8")
    return hmac.new(SECRET.encode("utf-8"), message, hashlib.sha256).hexdigest()


def _client_ip(request: Request) -> str:
    # Forwarding headers are deliberately ignored. Uvicorn's trusted-proxy
    # configuration must be explicit at deployment time if it is used.
    return request.client.host if request.client else "unknown"


@contextmanager
def _rate_transaction():
    conn = sqlite3.connect(DB_PATH, timeout=RATE_DB_TIMEOUT_SECONDS)
    conn.row_factory = sqlite3.Row
    try:
        conn.execute("PRAGMA foreign_keys = ON")
        conn.execute("BEGIN IMMEDIATE")
        now = rate_now()
        conn.execute(
            "DELETE FROM api_rate_events WHERE event_at < ?",
            (now - RATE_EVENT_RETENTION_SECONDS,),
        )
        yield conn, now
        conn.commit()
    except sqlite3.OperationalError as error:
        conn.rollback()
        if "locked" in str(error).lower() or "busy" in str(error).lower():
            raise RateLimitStorageBusy() from error
        raise
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def _count_events(
    conn: sqlite3.Connection,
    scope: str,
    key_hash: str,
    since: int,
    states: tuple[str, ...] | None = None,
) -> tuple[int, int | None]:
    state_clause = ""
    parameters: list[object] = [scope, key_hash, since]
    if states:
        placeholders = ",".join("?" for _ in states)
        state_clause = f" AND state IN ({placeholders})"
        parameters.extend(states)
    row = conn.execute(
        "SELECT COUNT(*) AS count, MIN(event_at) AS oldest FROM api_rate_events "
        "WHERE scope=? AND key_hash=? AND event_at>=?" + state_clause,
        parameters,
    ).fetchone()
    return int(row["count"]), row["oldest"]


def _retry_after(oldest: int | None, window: int, now: int) -> int:
    return max(1, int(oldest or now) + window - now)


def _raise_rate_limited(retry_after: int) -> None:
    raise HTTPException(
        status_code=429,
        detail="Trop de requÃªtes. RÃ©essayez plus tard.",
        headers={
            "X-Error-Code": "rate_limited",
            "Retry-After": str(max(1, retry_after)),
        },
    )


def _raise_rate_store_busy() -> None:
    raise HTTPException(
        status_code=503,
        detail="Service temporairement indisponible",
        headers={"Retry-After": "1", "X-Error-Code": "rate_limit_store_busy"},
    )


@dataclass
class LoginRateAttempt:
    combo_hash: str
    reservation_id: int | None
    combo_blocked: bool
    combo_retry_after: int


def _reserve_login_attempt(client_ip: str, username: str) -> LoginRateAttempt:
    ip_hash = _rate_key_hash("login-ip", client_ip)
    normalized_username = username.strip().lower()
    combo_hash = _rate_key_hash(
        "login-combo", f"{normalized_username}\0{client_ip}"
    )
    try:
        with _rate_transaction() as (conn, now):
            count, oldest = _count_events(
                conn, "login-ip", ip_hash, now - LOGIN_IP_WINDOW_SECONDS
            )
            if count >= LOGIN_IP_LIMIT:
                _raise_rate_limited(
                    _retry_after(oldest, LOGIN_IP_WINDOW_SECONDS, now)
                )
            conn.execute(
                "INSERT INTO api_rate_events(scope,key_hash,event_at,state) "
                "VALUES('login-ip',?,?, 'complete')",
                (ip_hash, now),
            )

            count, oldest = _count_events(
                conn,
                "login-combo",
                combo_hash,
                now - LOGIN_COMBO_WINDOW_SECONDS,
                ("failed", "pending"),
            )
            if count >= LOGIN_COMBO_FAILURE_LIMIT:
                return LoginRateAttempt(
                    combo_hash,
                    None,
                    True,
                    _retry_after(oldest, LOGIN_COMBO_WINDOW_SECONDS, now),
                )
            cursor = conn.execute(
                "INSERT INTO api_rate_events(scope,key_hash,event_at,state) "
                "VALUES('login-combo',?,?, 'pending')",
                (combo_hash, now),
            )
            return LoginRateAttempt(combo_hash, cursor.lastrowid, False, 1)
    except RateLimitStorageBusy:
        _raise_rate_store_busy()


def _finish_login_attempt(attempt: LoginRateAttempt, succeeded: bool) -> None:
    try:
        with _rate_transaction() as (conn, _now):
            if succeeded:
                # A successful authentication clears the temporary combination
                # window so it cannot lock a legitimate user out.
                conn.execute(
                    "DELETE FROM api_rate_events WHERE scope='login-combo' AND key_hash=?",
                    (attempt.combo_hash,),
                )
            elif attempt.reservation_id is not None:
                conn.execute(
                    "UPDATE api_rate_events SET state='failed' WHERE id=? "
                    "AND scope='login-combo' AND state='pending'",
                    (attempt.reservation_id,),
                )
    except RateLimitStorageBusy:
        _raise_rate_store_busy()


def _check_signup_rate(client_ip: str) -> None:
    key_hash = _rate_key_hash("signup-ip", client_ip)
    try:
        with _rate_transaction() as (conn, now):
            count_short, oldest_short = _count_events(
                conn, "signup-ip", key_hash, now - SIGNUP_WINDOW_SECONDS
            )
            count_day, oldest_day = _count_events(
                conn, "signup-ip", key_hash, now - SIGNUP_DAY_SECONDS
            )
            retry_values = []
            if count_short >= SIGNUP_IP_LIMIT:
                retry_values.append(
                    _retry_after(oldest_short, SIGNUP_WINDOW_SECONDS, now)
                )
            if count_day >= SIGNUP_DAY_LIMIT:
                retry_values.append(
                    _retry_after(oldest_day, SIGNUP_DAY_SECONDS, now)
                )
            if retry_values:
                _raise_rate_limited(max(retry_values))
            conn.execute(
                "INSERT INTO api_rate_events(scope,key_hash,event_at,state) "
                "VALUES('signup-ip',?,?, 'complete')",
                (key_hash, now),
            )
    except RateLimitStorageBusy:
        _raise_rate_store_busy()


@app.on_event("startup")
def startup() -> None:
    init_db()


def _b64(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def _session_jti_hash(jti: str) -> str:
    return hmac.new(
        SECRET.encode("utf-8"), jti.encode("ascii"), hashlib.sha256
    ).hexdigest()


def _cleanup_expired_sessions(
    conn: sqlite3.Connection, now: int, batch_size: int = SESSION_CLEANUP_BATCH
) -> int:
    cursor = conn.execute(
        "DELETE FROM sessions WHERE id IN ("
        "SELECT id FROM sessions WHERE expires_at<=? "
        "ORDER BY expires_at LIMIT ?)",
        (now, batch_size),
    )
    return cursor.rowcount


def make_token(user_id: int) -> str:
    issued_at = int(datetime.now(timezone.utc).timestamp())
    expires_at = issued_at + TOKEN_TTL_HOURS * 60 * 60
    jti = secrets.token_urlsafe(32)
    head = _b64(b'{"alg":"HS256","typ":"JWT"}')
    payload = _b64(
        json.dumps(
            {
                "sub": str(user_id),
                "iat": issued_at,
                "exp": expires_at,
                "jti": jti,
            },
            separators=(",", ":"),
        ).encode()
    )
    body = f"{head}.{payload}"
    signature = _b64(hmac.new(SECRET.encode(), body.encode(), hashlib.sha256).digest())
    token = f"{body}.{signature}"
    try:
        with db() as conn:
            _cleanup_expired_sessions(conn, issued_at)
            conn.execute(
                "INSERT INTO sessions(user_id,jti_hash,created_at,expires_at) "
                "VALUES(?,?,?,?)",
                (user_id, _session_jti_hash(jti), issued_at, expires_at),
            )
    except sqlite3.Error as exc:
        raise HTTPException(
            status_code=503,
            detail="Session storage unavailable",
            headers={"X-Error-Code": "session_store_unavailable"},
        ) from exc
    return token


@dataclass(frozen=True)
class AuthenticatedSession:
    user_id: int
    jti_hash: str


def _invalid_session() -> HTTPException:
    return HTTPException(
        status_code=401,
        detail="Invalid or expired session",
        headers={"WWW-Authenticate": "Bearer", "X-Error-Code": "session_expired"},
    )


def _session_from_token(token: str, *, allow_revoked: bool = False) -> AuthenticatedSession:
    try:
        head, payload, signature = token.split(".")
        header = json.loads(base64.urlsafe_b64decode(head + "=" * (-len(head) % 4)))
        data = json.loads(base64.urlsafe_b64decode(payload + "=" * (-len(payload) % 4)))
        now = int(datetime.now(timezone.utc).timestamp())
        body = f"{head}.{payload}"
        expected = _b64(hmac.new(SECRET.encode(), body.encode(), hashlib.sha256).digest())
        if not isinstance(header, dict) or header.get("alg") != "HS256":
            raise ValueError("invalid algorithm")
        if not hmac.compare_digest(signature, expected) or not isinstance(data, dict):
            raise ValueError("invalid signature or payload")
        expires_at = data.get("exp")
        issued_at = data.get("iat")
        if (
            isinstance(expires_at, bool)
            or not isinstance(expires_at, int)
            or expires_at <= now
            or isinstance(issued_at, bool)
            or not isinstance(issued_at, int)
            or issued_at > now
        ):
            raise ValueError("invalid lifetime")
        subject = data.get("sub")
        jti = data.get("jti")
        if not isinstance(subject, str) or not subject.isdecimal():
            raise ValueError("invalid subject")
        user_id = int(subject)
        if user_id <= 0 or str(user_id) != subject:
            raise ValueError("invalid subject")
        if not isinstance(jti, str) or not re.fullmatch(r"[A-Za-z0-9_-]{43}", jti):
            raise ValueError("invalid token identifier")
        jti_hash = _session_jti_hash(jti)
    except (ValueError, TypeError, KeyError, json.JSONDecodeError, UnicodeDecodeError):
        raise _invalid_session()

    try:
        with db() as conn:
            row = conn.execute(
                "SELECT user_id, expires_at, revoked_at FROM sessions WHERE jti_hash=?",
                (jti_hash,),
            ).fetchone()
    except Exception as exc:
        raise HTTPException(
            status_code=503,
            detail="Session verification unavailable",
            headers={"X-Error-Code": "session_store_unavailable"},
        ) from exc
    if (
        row is None
        or row["user_id"] != user_id
        or row["expires_at"] != expires_at
        or row["expires_at"] <= now
        or (row["revoked_at"] is not None and not allow_revoked)
    ):
        raise _invalid_session()
    return AuthenticatedSession(user_id=user_id, jti_hash=jti_hash)


def current_session(token: str = Depends(oauth2)) -> AuthenticatedSession:
    return _session_from_token(token)


def current_user(session: AuthenticatedSession = Depends(current_session)) -> int:
    return session.user_id

def password_hash(password: str) -> str:
    salt = secrets.token_bytes(PASSWORD_SALT_BYTES)
    digest = hashlib.pbkdf2_hmac(
        "sha256", password.encode("utf-8"), salt, PASSWORD_HASH_ITERATIONS
    )
    return (
        f"{PASSWORD_HASH_ALGORITHM}${PASSWORD_HASH_ITERATIONS}$"
        f"{salt.hex()}${digest.hex()}"
    )


def _password_hash_parameters(stored: str) -> tuple[int, bytes, bytes, bool]:
    """Parse supported hash formats without accepting unbounded work factors."""
    if not isinstance(stored, str):
        raise ValueError("Malformed password hash")
    parts = stored.split("$")
    needs_upgrade = False
    if len(parts) == 2:
        salt_hex, digest_hex = parts
        if not re.fullmatch(r"[0-9a-f]{32}", salt_hex) or not re.fullmatch(
            r"[0-9a-f]{64}", digest_hex
        ):
            raise ValueError("Malformed legacy password hash")
        iterations = LEGACY_PASSWORD_HASH_ITERATIONS
        needs_upgrade = True
    elif len(parts) == 4:
        algorithm, iteration_text, salt_hex, digest_hex = parts
        if algorithm != PASSWORD_HASH_ALGORITHM:
            raise ValueError("Unsupported password hash algorithm")
        if not re.fullmatch(r"[1-9][0-9]*", iteration_text):
            raise ValueError("Malformed password hash work factor")
        iterations = int(iteration_text)
        if not LEGACY_PASSWORD_HASH_ITERATIONS <= iterations <= MAX_PASSWORD_HASH_ITERATIONS:
            raise ValueError("Unsupported password hash work factor")
        if not re.fullmatch(r"[0-9a-f]{32}", salt_hex) or not re.fullmatch(
            r"[0-9a-f]{64}", digest_hex
        ):
            raise ValueError("Malformed password hash digest")
        needs_upgrade = iterations < PASSWORD_HASH_ITERATIONS
    else:
        raise ValueError("Malformed password hash")

    salt = bytes.fromhex(salt_hex)
    expected = bytes.fromhex(digest_hex)
    if len(salt) != PASSWORD_SALT_BYTES or len(expected) != PASSWORD_DIGEST_BYTES:
        raise ValueError("Malformed password hash lengths")
    return iterations, salt, expected, needs_upgrade


def password_hash_needs_upgrade(stored: str) -> bool:
    return _password_hash_parameters(stored)[3]


def verify_password(password: str, stored: str) -> bool:
    try:
        iterations, salt, expected, _needs_upgrade = _password_hash_parameters(stored)
        digest = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt, iterations)
        return hmac.compare_digest(digest, expected)
    except (ValueError, TypeError, UnicodeEncodeError):
        return False


def _upgrade_password_hash(user_id: int, old_hash: str, new_hash: str) -> bool:
    with db() as conn:
        cursor = conn.execute(
            "UPDATE users SET password_hash=? WHERE id=? AND password_hash=?",
            (new_hash, user_id, old_hash),
        )
    return cursor.rowcount == 1


def find_user(email: str) -> sqlite3.Row | None:
    with db() as conn:
        return conn.execute("SELECT * FROM users WHERE email=?", (email.lower().strip(),)).fetchone()


class Signup(BaseModel):
    email: EmailStr
    password: str = Field(
        min_length=PASSWORD_MIN_CODEPOINTS,
        max_length=PASSWORD_MAX_CODEPOINTS,
    )
    prenom: str | None = Field(default=None, min_length=1, max_length=80)
    nom: str | None = Field(default=None, min_length=1, max_length=80)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: EmailStr) -> str:
        return str(value).strip().lower()

    @field_validator("password")
    @classmethod
    def reject_non_scalar_password_text(cls, value: str) -> str:
        if any(0xD800 <= ord(character) <= 0xDFFF for character in value):
            raise ValueError("Password must contain valid Unicode scalar values")
        return value

    @field_validator("prenom", "nom", mode="before")
    @classmethod
    def trim_optional_names(cls, value: str | None) -> str | None:
        if value is None:
            return None
        if not isinstance(value, str):
            raise ValueError("Name must be text")
        trimmed = value.strip()
        if not trimmed:
            raise ValueError("Name cannot be blank")
        return trimmed


class PersonIn(BaseModel):
    nom: str = Field(min_length=1, max_length=80)
    prenom: str = Field(min_length=1, max_length=80)
    telephone: str = Field(min_length=6, max_length=30)

    @field_validator("nom", "prenom", mode="before")
    @classmethod
    def trim_required_names(cls, value: str) -> str:
        if not isinstance(value, str):
            return value
        trimmed = value.strip()
        if not trimmed:
            raise ValueError("Name cannot be blank")
        return trimmed

    @field_validator("telephone")
    @classmethod
    def validate_phone(cls, value: str) -> str:
        trimmed = value.strip()
        if not PHONE_PATTERN.fullmatch(trimmed) or not normalize_phone(trimmed):
            raise ValueError("Invalid telephone number")
        return trimmed


class Person(PersonIn):
    id: int


class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"


def _raise_api_error(code: str, detail: str, http_status: int) -> None:
    raise HTTPException(
        status_code=http_status,
        detail=detail,
        headers={"X-Error-Code": code},
    )


def _escape_like(value: str) -> str:
    return value.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/signup", status_code=201)
def signup(data: Signup, request: Request) -> dict[str, str]:
    _check_signup_rate(_client_ip(request))
    try:
        with db() as conn:
            cursor = conn.execute(
                "INSERT INTO users(email,password_hash,prenom,nom) VALUES(?,?,?,?)",
                (str(data.email), password_hash(data.password), data.prenom, data.nom),
            )
            user_id = cursor.lastrowid
    except sqlite3.IntegrityError:
        _raise_api_error("email_already_used", "Cette adresse e-mail est déjà utilisée", 409)
    return {"access_token": make_token(user_id), "token_type": "bearer"}


@app.post("/login", response_model=Token)
def login(
    request: Request, form: OAuth2PasswordRequestForm = Depends()
) -> Token:
    attempt = _reserve_login_attempt(_client_ip(request), form.username)
    user = find_user(form.username)
    credentials_valid = bool(
        user and verify_password(form.password, user["password_hash"])
    )
    _finish_login_attempt(attempt, credentials_valid)
    if credentials_valid:
        stored_hash = user["password_hash"]
        if password_hash_needs_upgrade(stored_hash):
            try:
                upgraded_hash = password_hash(form.password)
                _upgrade_password_hash(user["id"], stored_hash, upgraded_hash)
            except Exception:
                # Authentication remains successful; the old hash can be upgraded later.
                logger.warning("password_hash_upgrade_failed")
        return Token(access_token=make_token(user["id"]))
    if attempt.combo_blocked:
        _raise_rate_limited(attempt.combo_retry_after)
    else:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Identifiants invalides",
            headers={"WWW-Authenticate": "Bearer", "X-Error-Code": "invalid_credentials"},
        )


@app.post("/logout", status_code=204)
def logout(token: str = Depends(oauth2)) -> Response:
    # Permit an already revoked, still-valid token here so retries are idempotent.
    session = _session_from_token(token, allow_revoked=True)
    revoked_at = int(datetime.now(timezone.utc).timestamp())
    try:
        with db() as conn:
            conn.execute(
                "UPDATE sessions SET revoked_at=? "
                "WHERE jti_hash=? AND user_id=? AND revoked_at IS NULL",
                (revoked_at, session.jti_hash, session.user_id),
            )
    except Exception as exc:
        raise HTTPException(
            status_code=503,
            detail="Session revocation unavailable",
            headers={"X-Error-Code": "session_store_unavailable"},
        ) from exc
    return Response(status_code=204)


@app.get("/personnes", response_model=list[Person])
def list_people(
    response: Response,
    limit: int = Query(default=50, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    q: str = Query(default="", max_length=200),
    user: int = Depends(current_user),
) -> list[dict]:
    search = q.strip().lower()
    pattern = f"%{_escape_like(search)}%"
    phone_search = normalize_phone(search)
    where = (
        "owner_id=? AND (LOWER(nom) LIKE ? ESCAPE '\\' "
        "OR LOWER(prenom) LIKE ? ESCAPE '\\' "
        "OR telephone LIKE ? ESCAPE '\\'"
    )
    parameters: list[object] = [user, pattern, pattern, pattern]
    if phone_search:
        where += " OR telephone_normalized LIKE ? ESCAPE '\\'"
        parameters.append(f"%{_escape_like(phone_search)}%")
    where += ")"
    with db() as conn:
        total = conn.execute(
            f"SELECT COUNT(*) FROM persons WHERE {where}", parameters
        ).fetchone()[0]
        rows = conn.execute(
            "SELECT id,nom,prenom,telephone FROM persons WHERE "
            f"{where} ORDER BY nom COLLATE NOCASE, prenom COLLATE NOCASE, id "
            "LIMIT ? OFFSET ?",
            [*parameters, limit, offset],
        ).fetchall()
    response.headers["X-Total-Count"] = str(total)
    return [dict(row) for row in rows]


@app.post("/personnes", response_model=Person, status_code=201)
def create_person(data: PersonIn, user: int = Depends(current_user)) -> dict:
    try:
        with _rate_transaction() as (conn, now):
            count = conn.execute(
                "SELECT COUNT(*) FROM persons WHERE owner_id=?", (user,)
            ).fetchone()[0]
            if count >= MAX_CONTACTS_PER_USER:
                _raise_api_error(
                    "contact_quota_reached",
                    "La limite de contacts de ce compte est atteinte",
                    409,
                )
            key_hash = _rate_key_hash("contact-create-user", str(user))
            event_count, oldest = _count_events(
                conn,
                "contact-create-user",
                key_hash,
                now - CONTACT_CREATE_WINDOW_SECONDS,
            )
            if event_count >= CONTACT_CREATE_LIMIT:
                _raise_rate_limited(
                    _retry_after(oldest, CONTACT_CREATE_WINDOW_SECONDS, now)
                )
            conn.execute(
                "INSERT INTO api_rate_events(scope,key_hash,event_at,state) "
                "VALUES('contact-create-user',?,?, 'complete')",
                (key_hash, now),
            )
            cursor = conn.execute(
                "INSERT INTO persons(nom,prenom,telephone,telephone_normalized,owner_id) "
                "VALUES(?,?,?,?,?)",
                (
                    data.nom,
                    data.prenom,
                    data.telephone,
                    normalize_phone(data.telephone),
                    user,
                ),
            )
            row = conn.execute(
                "SELECT id,nom,prenom,telephone FROM persons WHERE id=?",
                (cursor.lastrowid,),
            ).fetchone()
    except RateLimitStorageBusy:
        _raise_rate_store_busy()
    except sqlite3.IntegrityError:
        _raise_api_error("duplicate_phone", "Ce numéro existe déjà", 400)
    return dict(row)


@app.get("/personnes/{person_id}", response_model=Person)
def get_person(person_id: int, user: int = Depends(current_user)) -> dict:
    with db() as conn:
        row = conn.execute(
            "SELECT id,nom,prenom,telephone FROM persons WHERE id=? AND owner_id=?",
            (person_id, user),
        ).fetchone()
    if not row:
        _raise_api_error("contact_not_found", "Contact introuvable", 404)
    return dict(row)


@app.put("/personnes/{person_id}", response_model=Person)
def update_person(
    person_id: int, data: PersonIn, user: int = Depends(current_user)
) -> dict:
    try:
        with db() as conn:
            cursor = conn.execute(
                "UPDATE persons SET nom=?,prenom=?,telephone=?,telephone_normalized=? "
                "WHERE id=? AND owner_id=?",
                (
                    data.nom,
                    data.prenom,
                    data.telephone,
                    normalize_phone(data.telephone),
                    person_id,
                    user,
                ),
            )
            if not cursor.rowcount:
                _raise_api_error("contact_not_found", "Contact introuvable", 404)
            row = conn.execute(
                "SELECT id,nom,prenom,telephone FROM persons WHERE id=?", (person_id,)
            ).fetchone()
    except sqlite3.IntegrityError:
        _raise_api_error("duplicate_phone", "Ce numéro existe déjà", 400)
    return dict(row)


@app.delete("/personnes/{person_id}", status_code=204)
def delete_person(person_id: int, user: int = Depends(current_user)) -> None:
    with db() as conn:
        cursor = conn.execute(
            "DELETE FROM persons WHERE id=? AND owner_id=?", (person_id, user)
        )
    if not cursor.rowcount:
        _raise_api_error("contact_not_found", "Contact introuvable", 404)
