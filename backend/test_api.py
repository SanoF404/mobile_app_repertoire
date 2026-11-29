import sqlite3
import os
import asyncio
import json
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

os.environ['APP_ENV'] = 'test'

import pytest
from fastapi.testclient import TestClient

import main


@pytest.fixture()
def client(tmp_path, monkeypatch):
    monkeypatch.setattr(main, 'DB_PATH', tmp_path / 'test.db')
    with TestClient(main.app) as test_client:
        yield test_client


def register(client, email='a@test.com', password='motdepasse1'):
    response = client.post('/signup', json={'email': email, 'password': password})
    assert response.status_code == 201
    return {'Authorization': f"Bearer {response.json()['access_token']}"}


PERSON = {'nom': 'Trabelsi', 'prenom': 'Sami', 'telephone': '98123456'}


def _signed_token(payload, *, algorithm='HS256'):
    header = main._b64(json.dumps({'alg': algorithm, 'typ': 'JWT'}).encode())
    body = f"{header}.{main._b64(json.dumps(payload).encode())}"
    signature = main._b64(
        main.hmac.new(main.SECRET.encode(), body.encode(), main.hashlib.sha256).digest()
    )
    return f'{body}.{signature}'


def _legacy_password_hash(password, salt=b'legacy-test-salt'):
    digest = main.hashlib.pbkdf2_hmac(
        'sha256', password.encode('utf-8'), salt, main.LEGACY_PASSWORD_HASH_ITERATIONS
    )
    return f'{salt.hex()}${digest.hex()}'


def test_health(client):
    assert client.get('/health').json() == {'status': 'ok'}


def test_login_returns_jwt(client):
    register(client)
    response = client.post('/login', data={'username': 'a@test.com', 'password': 'motdepasse1'})
    assert response.status_code == 200
    assert response.json()['token_type'] == 'bearer'


def test_new_password_hash_is_versioned_and_verified():
    stored = main.password_hash('correct-horse-42')
    parts = stored.split('$')
    assert len(parts) == 4
    assert parts[0] == main.PASSWORD_HASH_ALGORITHM
    assert parts[1] == '600000'
    assert len(bytes.fromhex(parts[2])) == main.PASSWORD_SALT_BYTES
    assert len(bytes.fromhex(parts[3])) == main.PASSWORD_DIGEST_BYTES
    assert main.verify_password('correct-horse-42', stored)
    assert not main.verify_password('incorrect-password', stored)
    another = main.password_hash('correct-horse-42')
    assert another.split('$')[2] != parts[2]


def test_historical_password_hash_remains_verifiable():
    stored = _legacy_password_hash('historical-password')
    assert main.verify_password('historical-password', stored)
    assert not main.verify_password('wrong-password', stored)
    assert main.password_hash_needs_upgrade(stored)


@pytest.mark.parametrize(
    'stored',
    [
        '',
        'salt$hash',
        'pbkdf2_sha512$600000$' + 'a' * 32 + '$' + 'b' * 64,
        'pbkdf2_sha256$1000001$' + 'a' * 32 + '$' + 'b' * 64,
        'pbkdf2_sha256$309999$' + 'a' * 32 + '$' + 'b' * 64,
        'pbkdf2_sha256$600000$' + 'a' * 30 + '$' + 'b' * 64,
        'pbkdf2_sha256$600000$' + 'a' * 32 + '$' + 'b' * 62,
    ],
)
def test_malformed_or_unsupported_password_hash_is_rejected(stored):
    assert not main.verify_password('candidate-password', stored)


def test_successful_login_migrates_legacy_hash_and_preserves_account_data(client):
    headers = register(client, 'legacy@test.com')
    person = client.post('/personnes', json=PERSON, headers=headers)
    assert person.status_code == 201
    legacy = _legacy_password_hash('motdepasse1')
    with main.db() as conn:
        conn.execute(
            'UPDATE users SET password_hash=? WHERE email=?',
            (legacy, 'legacy@test.com'),
        )

    response = client.post(
        '/login', data={'username': 'legacy@test.com', 'password': 'motdepasse1'}
    )
    assert response.status_code == 200
    user = main.find_user('legacy@test.com')
    assert user['password_hash'] != legacy
    assert user['password_hash'].startswith('pbkdf2_sha256$600000$')
    assert client.get(
        '/personnes', headers={'Authorization': f"Bearer {response.json()['access_token']}"}
    ).json() == [person.json()]


def test_existing_password_over_new_signup_maximum_still_authenticates(client):
    old_password = 'P' * 129
    register(client, 'long-existing@test.com')
    with main.db() as conn:
        conn.execute(
            'UPDATE users SET password_hash=? WHERE email=?',
            (_legacy_password_hash(old_password), 'long-existing@test.com'),
        )
    response = client.post(
        '/login',
        data={'username': 'long-existing@test.com', 'password': old_password},
    )
    assert response.status_code == 200
    stored = main.find_user('long-existing@test.com')['password_hash']
    assert stored.startswith('pbkdf2_sha256$600000$')
    assert main.verify_password(old_password, stored)


def test_failed_login_does_not_migrate_legacy_hash(client):
    register(client, 'legacy-fail@test.com')
    legacy = _legacy_password_hash('motdepasse1')
    with main.db() as conn:
        conn.execute(
            'UPDATE users SET password_hash=? WHERE email=?',
            (legacy, 'legacy-fail@test.com'),
        )
    response = client.post(
        '/login', data={'username': 'legacy-fail@test.com', 'password': 'wrong-password'}
    )
    assert response.status_code == 401
    assert main.find_user('legacy-fail@test.com')['password_hash'] == legacy


def test_hash_upgrade_failure_does_not_fail_successful_login(client, monkeypatch, caplog):
    register(client, 'legacy-update-fail@test.com')
    legacy = _legacy_password_hash('motdepasse1')
    with main.db() as conn:
        conn.execute(
            'UPDATE users SET password_hash=? WHERE email=?',
            (legacy, 'legacy-update-fail@test.com'),
        )

    def fail_update(*_args):
        raise sqlite3.OperationalError('temporary write failure')

    monkeypatch.setattr(main, '_upgrade_password_hash', fail_update)
    response = client.post(
        '/login',
        data={'username': 'legacy-update-fail@test.com', 'password': 'motdepasse1'},
    )
    assert response.status_code == 200
    assert main.find_user('legacy-update-fail@test.com')['password_hash'] == legacy
    assert 'password_hash_upgrade_failed' in caplog.text
    assert 'motdepasse1' not in caplog.text
    assert 'temporary write failure' not in caplog.text


def test_concurrent_successful_logins_migrate_legacy_hash_once(client):
    register(client, 'legacy-race@test.com')
    legacy = _legacy_password_hash('motdepasse1')
    with main.db() as conn:
        conn.execute(
            'UPDATE users SET password_hash=? WHERE email=?',
            (legacy, 'legacy-race@test.com'),
        )

    def login():
        return client.post(
            '/login',
            data={'username': 'legacy-race@test.com', 'password': 'motdepasse1'},
        )

    with ThreadPoolExecutor(max_workers=2) as pool:
        responses = list(pool.map(lambda _index: login(), range(2)))
    assert [response.status_code for response in responses] == [200, 200]
    final_hash = main.find_user('legacy-race@test.com')['password_hash']
    assert final_hash.startswith('pbkdf2_sha256$600000$')
    assert main.verify_password('motdepasse1', final_hash)


def test_signup_password_length_uses_unicode_code_points_and_has_maximum(client):
    accepted = client.post(
        '/signup', json={'email': 'unicode@test.com', 'password': 'abcdefg😀'}
    )
    assert accepted.status_code == 201
    too_short = client.post(
        '/signup', json={'email': 'short@test.com', 'password': 'abcdef😀'}
    )
    too_long = client.post(
        '/signup', json={'email': 'long@test.com', 'password': 'a' * 129}
    )
    invalid_scalar = client.post(
        '/signup', json={'email': 'surrogate@test.com', 'password': 'abcdefgh\ud800'}
    )
    assert too_short.status_code == 422
    assert too_long.status_code == 422
    assert invalid_scalar.status_code == 422


def test_login_wrong_password_is_401(client):
    register(client)
    response = client.post('/login', data={'username': 'a@test.com', 'password': 'mauvais-mdp'})
    assert response.status_code == 401
    assert response.headers['x-error-code'] == 'invalid_credentials'


def test_signup_duplicate_email_is_409(client):
    register(client)
    response = client.post('/signup', json={'email': 'a@test.com', 'password': 'motdepasse1'})
    assert response.status_code == 409
    assert response.headers['x-error-code'] == 'email_already_used'


def test_signup_saves_optional_profile_names(client):
    response = client.post(
        '/signup',
        json={
            'email': 'named@test.com',
            'password': 'motdepasse1',
            'prenom': ' Sami ',
            'nom': 'Trabelsi',
        },
    )
    assert response.status_code == 201
    user = main.find_user('named@test.com')
    assert user['prenom'] == 'Sami'
    assert user['nom'] == 'Trabelsi'


@pytest.mark.parametrize('field', ['prenom', 'nom'])
def test_signup_rejects_non_text_profile_names(client, field):
    response = client.post(
        '/signup', json={'email': 'typed@test.com', 'password': 'motdepasse1', field: 123}
    )
    assert response.status_code == 422


def test_signup_accepts_null_optional_profile_names(client):
    response = client.post(
        '/signup',
        json={'email': 'nullnames@test.com', 'password': 'motdepasse1', 'prenom': None, 'nom': None},
    )
    assert response.status_code == 201


def test_protected_route_without_token_is_401(client):
    assert client.get('/personnes').status_code == 401


def test_protected_route_with_invalid_token_is_401(client):
    response = client.get('/personnes', headers={'Authorization': 'Bearer faux.jeton.ici'})
    assert response.status_code == 401


def test_signup_records_jti_session_and_access_token_is_valid(client):
    response = client.post(
        '/signup', json={'email': 'session@test.com', 'password': 'motdepasse1'}
    )
    assert response.status_code == 201
    token = response.json()['access_token']
    payload = json.loads(
        main.base64.urlsafe_b64decode(token.split('.')[1] + '==')
    )
    assert len(payload['jti']) == 43
    assert payload['iat'] < payload['exp']
    assert payload['exp'] - payload['iat'] == main.TOKEN_TTL_HOURS * 3600
    with main.db() as conn:
        session = conn.execute(
            'SELECT * FROM sessions WHERE jti_hash=?',
            (main._session_jti_hash(payload['jti']),),
        ).fetchone()
    assert session is not None
    assert session['user_id'] == main.find_user('session@test.com')['id']
    assert session['revoked_at'] is None
    assert token not in session['jti_hash']
    assert client.get('/personnes', headers={'Authorization': f'Bearer {token}'}).status_code == 200


def test_expired_and_modified_signature_tokens_are_rejected(client):
    headers = register(client)
    token = headers['Authorization'].split()[1]
    payload = json.loads(
        main.base64.urlsafe_b64decode(token.split('.')[1] + '==')
    )
    payload['exp'] = 1
    expired = _signed_token(payload)
    assert client.get('/personnes', headers={'Authorization': f'Bearer {expired}'}).status_code == 401

    modified = token[:-1] + ('A' if token[-1] != 'A' else 'B')
    assert client.get('/personnes', headers={'Authorization': f'Bearer {modified}'}).status_code == 401


def test_legacy_token_without_jti_and_non_hs256_algorithm_are_rejected(client):
    register(client)
    user_id = main.find_user('a@test.com')['id']
    now = int(main.time.time())
    legacy = _signed_token({'sub': str(user_id), 'exp': now + 600})
    unsupported = _signed_token(
        {'sub': str(user_id), 'iat': now, 'exp': now + 600, 'jti': 'A' * 43},
        algorithm='HS384',
    )
    for token in (legacy, unsupported):
        response = client.get('/personnes', headers={'Authorization': f'Bearer {token}'})
        assert response.status_code == 401


def test_logout_revokes_only_current_session_and_is_idempotent(client):
    headers = register(client, 'multi@test.com')
    second = client.post(
        '/login', data={'username': 'multi@test.com', 'password': 'motdepasse1'}
    )
    assert second.status_code == 200
    second_headers = {'Authorization': f"Bearer {second.json()['access_token']}"}

    first_logout = client.post('/logout', headers=headers)
    assert first_logout.status_code == 204
    assert client.post('/logout', headers=headers).status_code == 204
    assert client.get('/personnes', headers=headers).status_code == 401
    assert client.get('/personnes', headers=second_headers).status_code == 200
    with main.db() as conn:
        sessions = conn.execute(
            'SELECT revoked_at FROM sessions ORDER BY id'
        ).fetchall()
    assert len(sessions) == 2
    assert sum(row['revoked_at'] is not None for row in sessions) == 1


def test_session_cannot_be_used_by_another_user(client):
    alice = register(client, 'alice@test.com')
    register(client, 'bob@test.com')
    alice_id = main.find_user('alice@test.com')['id']
    bob_id = main.find_user('bob@test.com')['id']
    token = alice['Authorization'].split()[1]
    payload = json.loads(main.base64.urlsafe_b64decode(token.split('.')[1] + '=='))
    with main.db() as conn:
        conn.execute(
            'UPDATE sessions SET user_id=? WHERE jti_hash=?',
            (bob_id, main._session_jti_hash(payload['jti'])),
        )
    assert alice_id != bob_id
    assert client.get('/personnes', headers=alice).status_code == 401


def test_session_cleanup_deletes_expired_rows_in_bounded_batches(client):
    headers = register(client)
    user_id = main.find_user('a@test.com')['id']
    now = int(main.time.time())
    with main.db() as conn:
        conn.executemany(
            'INSERT INTO sessions(user_id,jti_hash,created_at,expires_at) VALUES(?,?,?,?)',
            [
                (user_id, 'a' * 64, now - 100, now - 1),
                (user_id, 'b' * 64, now, now + 3600),
                (user_id, 'c' * 64, now - 100, now - 1),
            ],
        )
        deleted = main._cleanup_expired_sessions(conn, now, batch_size=1)
        remaining = conn.execute(
            'SELECT jti_hash FROM sessions ORDER BY jti_hash'
        ).fetchall()
    assert deleted == 1
    assert len(remaining) == 3  # the original live JWT plus two rows
    with main.db() as conn:
        main._cleanup_expired_sessions(conn, now, batch_size=10)
        hashes = {
            row['jti_hash'] for row in conn.execute('SELECT jti_hash FROM sessions')
        }
    assert 'b' * 64 in hashes
    assert 'a' * 64 not in hashes and 'c' * 64 not in hashes


def test_session_store_failure_fails_closed(client, monkeypatch):
    headers = register(client)

    def unavailable():
        raise sqlite3.OperationalError('temporary storage failure')

    monkeypatch.setattr(main, 'db', unavailable)
    response = client.get('/personnes', headers=headers)
    assert response.status_code == 503
    assert response.headers['x-error-code'] == 'session_store_unavailable'
    assert 'temporary storage failure' not in response.text


def test_crud_flow(client):
    headers = register(client)
    created = client.post('/personnes', json=PERSON, headers=headers)
    assert created.status_code == 201
    person_id = created.json()['id']

    assert client.get('/personnes', headers=headers).json() == [{**PERSON, 'id': person_id}]
    assert client.get(f'/personnes/{person_id}', headers=headers).json()['prenom'] == 'Sami'

    updated = client.put(f'/personnes/{person_id}', json={**PERSON, 'prenom': 'Samir'}, headers=headers)
    assert updated.status_code == 200
    assert updated.json()['prenom'] == 'Samir'

    assert client.delete(f'/personnes/{person_id}', headers=headers).status_code == 204
    assert client.get('/personnes', headers=headers).json() == []


def test_duplicate_phone_is_400(client):
    headers = register(client)
    assert client.post('/personnes', json=PERSON, headers=headers).status_code == 201
    response = client.post('/personnes', json={**PERSON, 'nom': 'Autre'}, headers=headers)
    assert response.status_code == 400
    assert response.json()['detail'] == 'Ce numéro existe déjà'
    assert response.headers['x-error-code'] == 'duplicate_phone'


def test_equivalent_phone_formats_are_duplicates(client):
    headers = register(client)
    first = {**PERSON, 'telephone': '98 123 456'}
    equivalent = {**PERSON, 'telephone': '+98-123-456'}
    assert client.post('/personnes', json=first, headers=headers).status_code == 201
    response = client.post('/personnes', json=equivalent, headers=headers)
    assert response.status_code == 400
    assert response.headers['x-error-code'] == 'duplicate_phone'


def test_phone_is_unique_across_users(client):
    alice = register(client, 'alice@test.com')
    bob = register(client, 'bob@test.com')
    assert client.post('/personnes', json=PERSON, headers=alice).status_code == 201
    response = client.post(
        '/personnes', json={**PERSON, 'telephone': '98-123-456'}, headers=bob
    )
    assert response.status_code == 400


def test_unknown_id_is_404(client):
    headers = register(client)
    assert client.get('/personnes/999', headers=headers).status_code == 404
    update = client.put('/personnes/999', json=PERSON, headers=headers)
    assert update.status_code == 404
    assert update.headers['x-error-code'] == 'contact_not_found'
    assert client.delete('/personnes/999', headers=headers).status_code == 404


@pytest.mark.parametrize('field', ['nom', 'prenom'])
def test_name_with_only_spaces_is_rejected(client, field):
    headers = register(client)
    response = client.post('/personnes', json={**PERSON, field: '    '}, headers=headers)
    assert response.status_code == 422


def test_invalid_phone_format_is_rejected(client):
    headers = register(client)
    response = client.post('/personnes', json={**PERSON, 'telephone': '98abc456'}, headers=headers)
    assert response.status_code == 422


def test_update_with_phone_owned_by_another_contact_is_rejected(client):
    headers = register(client)
    first_id = client.post('/personnes', json=PERSON, headers=headers).json()['id']
    other = {**PERSON, 'nom': 'Autre', 'telephone': '55987654'}
    client.post('/personnes', json=other, headers=headers)
    response = client.put(
        f'/personnes/{first_id}',
        json={**PERSON, 'telephone': '55-987-654'},
        headers=headers,
    )
    assert response.status_code == 400
    assert response.headers['x-error-code'] == 'duplicate_phone'


def test_invalid_email_is_rejected(client):
    response = client.post('/signup', json={'email': 'pas-un-email', 'password': 'motdepasse1'})
    assert response.status_code == 422


@pytest.mark.parametrize(
    ('payload', 'sensitive_value'),
    [
        ({'email': 'safe@example.com', 'password': 'pw-123'}, 'pw-123'),
        ({'email': 'safe@example.com', 'password': 'long-password', 'prenom': 987654}, '987654'),
        ({'email': 'safe@example.com', 'password': 'long-password', 'nom': 876543}, '876543'),
        ({'email': 'invalid-email-SECRET', 'password': 'long-password'}, 'invalid-email-SECRET'),
    ],
)
def test_validation_errors_do_not_echo_submitted_values(client, payload, sensitive_value):
    response = client.post('/signup', json=payload)
    assert response.status_code == 422
    assert sensitive_value not in response.text
    assert 'input' not in response.json()['detail'][0]


def test_invalid_json_does_not_echo_body(client):
    raw_body = '{"password":"private-raw-body",'
    response = client.post('/signup', content=raw_body, headers={'Content-Type': 'application/json'})
    assert response.status_code == 422
    assert 'private-raw-body' not in response.text
    assert 'JSON invalide' in response.text


def test_production_requires_strong_jwt_secret():
    with pytest.raises(RuntimeError, match='JWT_SECRET'):
        main.jwt_secret_for_environment('production', None)
    with pytest.raises(RuntimeError, match='JWT_SECRET'):
        main.jwt_secret_for_environment('production', 'too-short')
    with pytest.raises(RuntimeError, match='JWT_SECRET'):
        main.jwt_secret_for_environment('production', 'a' * 32)
    with pytest.raises(RuntimeError, match='APP_ENV'):
        main.jwt_secret_for_environment('prod', 'AbCdEf0123456789GhIjKlMnOpQrStUv')
    secret = 'V6yN8fK2mQ4xR7pL9tB3cW5zA1dH0jGs'
    assert main.jwt_secret_for_environment('production', secret) == secret
    assert main.jwt_secret_for_environment('development', None) == main.DEVELOPMENT_ONLY_JWT_SECRET
    assert main.jwt_secret_for_environment('test', None) == main.DEVELOPMENT_ONLY_JWT_SECRET


@pytest.mark.parametrize(
    ('app_env', 'secret', 'should_start'),
    [
        ('production', None, False),
        ('production', 'weak', False),
        ('production', 'V6yN8fK2mQ4xR7pL9tB3cW5zA1dH0jGs', True),
        ('unknown', None, False),
    ],
)
def test_import_enforces_jwt_configuration_at_startup(app_env, secret, should_start):
    environment = os.environ.copy()
    environment['APP_ENV'] = app_env
    environment.pop('JWT_SECRET', None)
    if secret is not None:
        environment['JWT_SECRET'] = secret
    result = subprocess.run(
        [sys.executable, '-c', 'import main'],
        cwd=main.Path(__file__).parent,
        env=environment,
        capture_output=True,
        text=True,
        check=False,
    )
    assert (result.returncode == 0) is should_start


def test_import_requires_explicit_environment():
    environment = os.environ.copy()
    environment.pop('APP_ENV', None)
    result = subprocess.run(
        [sys.executable, '-c', 'import main'],
        cwd=main.Path(__file__).parent,
        env=environment,
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode != 0
    assert 'APP_ENV' in result.stderr


def test_phone_with_no_digits_is_rejected(client):
    headers = register(client)
    for value in ('------', '+ ---'):
        response = client.post('/personnes', json={**PERSON, 'telephone': value}, headers=headers)
        assert response.status_code == 422


def test_phone_migration_stops_before_changing_legacy_duplicate_data(tmp_path, monkeypatch):
    legacy_path = tmp_path / 'legacy.db'
    monkeypatch.setattr(main, 'DB_PATH', legacy_path)
    with sqlite3.connect(legacy_path) as conn:
        conn.executescript(
            'CREATE TABLE users(id INTEGER PRIMARY KEY, email TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL);'
            'CREATE TABLE persons(id INTEGER PRIMARY KEY, nom TEXT NOT NULL, prenom TEXT NOT NULL, '
            'telephone TEXT UNIQUE NOT NULL, owner_id INTEGER NOT NULL REFERENCES users(id));'
            "INSERT INTO users VALUES(1, 'a@test.com', 'hash');"
            "INSERT INTO persons VALUES(1, 'A', 'A', '98 123 456', 1);"
            "INSERT INTO persons VALUES(2, 'B', 'B', '+98-123-456', 1);"
        )

    with pytest.raises(RuntimeError, match='equivalent numbers'):
        main.init_db()

    with sqlite3.connect(legacy_path) as conn:
        assert conn.execute('SELECT COUNT(*) FROM persons').fetchone()[0] == 2
        columns = {row[1] for row in conn.execute('PRAGMA table_info(persons)')}
        assert 'telephone_normalized' not in columns
        user_columns = {row[1] for row in conn.execute('PRAGMA table_info(users)')}
        assert 'prenom' not in user_columns
        assert 'nom' not in user_columns


def test_migrations_add_profile_and_phone_columns_without_losing_users(tmp_path, monkeypatch):
    legacy_path = tmp_path / 'legacy-users.db'
    monkeypatch.setattr(main, 'DB_PATH', legacy_path)
    with sqlite3.connect(legacy_path) as conn:
        conn.executescript(
            'CREATE TABLE users(id INTEGER PRIMARY KEY, email TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL);'
            'CREATE TABLE persons(id INTEGER PRIMARY KEY, nom TEXT NOT NULL, prenom TEXT NOT NULL, '
            'telephone TEXT UNIQUE NOT NULL, owner_id INTEGER NOT NULL REFERENCES users(id));'
            "INSERT INTO users VALUES(1, 'a@test.com', 'hash');"
            "INSERT INTO persons VALUES(1, 'A', 'A', '98123456', 1);"
        )

    main.init_db()

    with sqlite3.connect(legacy_path) as conn:
        user_columns = {row[1] for row in conn.execute('PRAGMA table_info(users)')}
        person_columns = {row[1] for row in conn.execute('PRAGMA table_info(persons)')}
        session_columns = {row[1] for row in conn.execute('PRAGMA table_info(sessions)')}
        assert {'prenom', 'nom'} <= user_columns
        assert 'telephone_normalized' in person_columns
        assert {
            'id', 'user_id', 'jti_hash', 'created_at', 'expires_at', 'revoked_at'
        } <= session_columns
        assert conn.execute('SELECT email FROM users WHERE id=1').fetchone()[0] == 'a@test.com'
        assert conn.execute('SELECT password_hash FROM users WHERE id=1').fetchone()[0] == 'hash'
        assert conn.execute('SELECT COUNT(*) FROM sessions').fetchone()[0] == 0
        assert conn.execute(
            'SELECT telephone_normalized FROM persons WHERE id=1'
        ).fetchone()[0] == '98123456'


def test_invalid_payload_is_422(client):
    headers = register(client)
    response = client.post('/personnes', json={**PERSON, 'telephone': '1'}, headers=headers)
    assert response.status_code == 422


def test_contacts_belong_to_their_owner(client):
    alice = register(client, 'alice@test.com')
    bob = register(client, 'bob@test.com')
    person_id = client.post('/personnes', json=PERSON, headers=alice).json()['id']
    assert client.get('/personnes', headers=bob).json() == []
    assert client.get(f'/personnes/{person_id}', headers=bob).status_code == 404
    assert client.delete(f'/personnes/{person_id}', headers=bob).status_code == 404


def _insert_people(owner_id, count, start=0, *, same_name=False):
    with main.db() as conn:
        conn.executemany(
            'INSERT INTO persons(nom,prenom,telephone,telephone_normalized,owner_id) '
            'VALUES(?,?,?,?,?)',
            [
                (
                    'Same' if same_name else f'Contact {index:04d}',
                    'Person' if same_name else 'Test',
                    f'7{index:07d}',
                    f'7{index:07d}',
                    owner_id,
                )
                for index in range(start, start + count)
            ],
        )


def test_pagination_empty_and_stable_total(client):
    headers = register(client)
    response = client.get('/personnes', headers=headers)
    assert response.status_code == 200
    assert response.json() == []
    assert response.headers['x-total-count'] == '0'


def test_pagination_orders_ties_by_id_and_returns_empty_page(client):
    headers = register(client)
    user_id = main.find_user('a@test.com')['id']
    _insert_people(user_id, 3, same_name=True)

    first = client.get('/personnes?limit=2', headers=headers)
    assert first.status_code == 200
    assert [item['id'] for item in first.json()] == sorted(
        item['id'] for item in first.json()
    )
    assert first.headers['x-total-count'] == '3'
    assert client.get('/personnes?limit=2&offset=3', headers=headers).json() == []


def test_pagination_multiple_pages_searches_across_all_owner_contacts(client):
    headers = register(client)
    user_id = main.find_user('a@test.com')['id']
    _insert_people(user_id, 105)

    first = client.get('/personnes', headers=headers)
    second = client.get('/personnes?limit=50&offset=50', headers=headers)
    last = client.get('/personnes?limit=50&offset=100', headers=headers)
    empty = client.get('/personnes?limit=50&offset=105', headers=headers)
    assert [len(first.json()), len(second.json()), len(last.json())] == [50, 50, 5]
    assert first.headers['x-total-count'] == '105'
    assert empty.status_code == 200 and empty.json() == []

    found = client.get('/personnes?limit=1&q=contact%200104', headers=headers)
    assert found.status_code == 200
    assert len(found.json()) == 1
    assert found.json()[0]['nom'] == 'Contact 0104'
    assert found.headers['x-total-count'] == '1'


def test_pagination_never_crosses_owner_boundary(client):
    alice = register(client, 'alice@test.com')
    bob = register(client, 'bob@test.com')
    alice_id = main.find_user('alice@test.com')['id']
    bob_id = main.find_user('bob@test.com')['id']
    _insert_people(alice_id, 51)
    _insert_people(bob_id, 2, start=100)

    alice_page = client.get('/personnes?limit=100', headers=alice)
    bob_page = client.get('/personnes?limit=100', headers=bob)
    assert len(alice_page.json()) == 51
    assert alice_page.headers['x-total-count'] == '51'
    assert len(bob_page.json()) == 2
    assert bob_page.headers['x-total-count'] == '2'
    assert not ({row['id'] for row in alice_page.json()} & {row['id'] for row in bob_page.json()})


@pytest.mark.parametrize('query', ['limit=0', 'limit=101', 'offset=-1'])
def test_pagination_rejects_invalid_bounds(client, query):
    headers = register(client)
    assert client.get(f'/personnes?{query}', headers=headers).status_code == 422


def test_signup_rate_limit_has_retry_after_and_resets_after_window(client, monkeypatch):
    now = [100_000]
    monkeypatch.setattr(main, 'rate_now', lambda: now[0])
    monkeypatch.setattr(main, 'SIGNUP_IP_LIMIT', 2)
    monkeypatch.setattr(main, 'SIGNUP_DAY_LIMIT', 3)
    for index in range(2):
        response = client.post(
            '/signup', json={'email': f'user{index}@test.com', 'password': 'motdepasse1'}
        )
        assert response.status_code == 201
    blocked = client.post(
        '/signup', json={'email': 'user2@test.com', 'password': 'motdepasse1'}
    )
    assert blocked.status_code == 429
    assert blocked.headers['x-error-code'] == 'rate_limited'
    assert int(blocked.headers['retry-after']) > 0

    now[0] += main.SIGNUP_WINDOW_SECONDS + 1
    allowed = client.post(
        '/signup', json={'email': 'user3@test.com', 'password': 'motdepasse1'}
    )
    assert allowed.status_code == 201


def test_login_limits_by_ip_and_ignores_spoofed_forwarding_headers(client, monkeypatch):
    monkeypatch.setattr(main, 'LOGIN_IP_LIMIT', 1)
    first = client.post(
        '/login',
        data={'username': 'missing@test.com', 'password': 'incorrect'},
        headers={'X-Forwarded-For': '198.51.100.10'},
    )
    second = client.post(
        '/login',
        data={'username': 'other@test.com', 'password': 'incorrect'},
        headers={'X-Forwarded-For': '203.0.113.250'},
    )
    assert first.status_code == 401
    assert second.status_code == 429
    assert int(second.headers['retry-after']) > 0


def test_login_failure_limit_expires_and_success_clears_combination(client, monkeypatch):
    now = [200_000]
    monkeypatch.setattr(main, 'rate_now', lambda: now[0])
    monkeypatch.setattr(main, 'LOGIN_COMBO_FAILURE_LIMIT', 1)
    register(client, 'limit@test.com', 'motdepasse1')

    failure = client.post(
        '/login', data={'username': 'limit@test.com', 'password': 'wrong-password'}
    )
    assert failure.status_code == 401
    success = client.post(
        '/login', data={'username': 'limit@test.com', 'password': 'motdepasse1'}
    )
    assert success.status_code == 200
    after_success = client.post(
        '/login', data={'username': 'limit@test.com', 'password': 'wrong-password'}
    )
    assert after_success.status_code == 401

    now[0] += main.LOGIN_COMBO_WINDOW_SECONDS + 1
    after_expiry = client.post(
        '/login', data={'username': 'limit@test.com', 'password': 'wrong-password'}
    )
    assert after_expiry.status_code == 401


def test_login_combo_limit_returns_429_only_for_incorrect_credentials(client, monkeypatch):
    monkeypatch.setattr(main, 'LOGIN_COMBO_FAILURE_LIMIT', 1)
    register(client, 'notlocked@test.com', 'motdepasse1')
    client.post(
        '/login', data={'username': 'notlocked@test.com', 'password': 'wrong-password'}
    )
    blocked = client.post(
        '/login', data={'username': 'notlocked@test.com', 'password': 'wrong-password'}
    )
    assert blocked.status_code == 429
    assert int(blocked.headers['retry-after']) > 0


def test_contact_creation_rate_is_per_user(client, monkeypatch):
    monkeypatch.setattr(main, 'CONTACT_CREATE_LIMIT', 1)
    alice = register(client, 'alice@test.com')
    bob = register(client, 'bob@test.com')
    assert client.post('/personnes', json=PERSON, headers=alice).status_code == 201
    limited = client.post(
        '/personnes', json={**PERSON, 'telephone': '55987654'}, headers=alice
    )
    assert limited.status_code == 429
    assert int(limited.headers['retry-after']) > 0
    assert client.post(
        '/personnes', json={**PERSON, 'telephone': '55987654'}, headers=bob
    ).status_code == 201


def test_contact_quota_and_concurrent_creation_are_atomic(client, monkeypatch):
    monkeypatch.setattr(main, 'MAX_CONTACTS_PER_USER', 1)
    headers = register(client)

    def create(telephone):
        return client.post(
            '/personnes', json={**PERSON, 'telephone': telephone}, headers=headers
        )

    with ThreadPoolExecutor(max_workers=2) as pool:
        responses = list(pool.map(create, ['98123456', '55987654']))
    assert sorted(response.status_code for response in responses) == [201, 409]
    rejected = next(response for response in responses if response.status_code == 409)
    assert rejected.headers['x-error-code'] == 'contact_quota_reached'


def test_concurrent_contact_rate_limit_is_atomic(client, monkeypatch):
    monkeypatch.setattr(main, 'CONTACT_CREATE_LIMIT', 1)
    headers = register(client)

    def create(telephone):
        return client.post(
            '/personnes', json={**PERSON, 'telephone': telephone}, headers=headers
        )

    with ThreadPoolExecutor(max_workers=2) as pool:
        responses = list(pool.map(create, ['98123456', '55987654']))
    assert sorted(response.status_code for response in responses) == [201, 429]


def test_http_body_limit_rejects_large_content_length_and_accepts_normal_json(client):
    payload = {
        'email': 'large@test.com',
        'password': 'motdepasse1',
        'padding': 'x' * (main.MAX_REQUEST_BODY_BYTES - 200),
    }
    assert len(json.dumps(payload).encode()) < main.MAX_REQUEST_BODY_BYTES
    accepted = client.post('/signup', json=payload)
    assert accepted.status_code == 201

    marker = 'BODY-MUST-NOT-LEAK'
    rejected = client.post(
        '/signup',
        content=b'{"padding":"' + marker.encode() + b'"' + b' ' * main.MAX_REQUEST_BODY_BYTES,
        headers={'Content-Type': 'application/json'},
    )
    assert rejected.status_code == 413
    assert rejected.headers['x-error-code'] == 'request_too_large'
    assert marker not in rejected.text


def test_http_body_limit_counts_stream_without_content_length(client):
    marker = b'CHUNKED-BODY-MUST-NOT-LEAK'
    body = b'{"padding":"' + marker + b'"' + b' ' * main.MAX_REQUEST_BODY_BYTES
    chunks = [body[:10_000], body[10_000:20_000], body[20_000:]]

    async def invoke():
        messages = []
        next_chunk = 0

        async def receive():
            nonlocal next_chunk
            if next_chunk >= len(chunks):
                return {'type': 'http.request', 'body': b'', 'more_body': False}
            chunk = chunks[next_chunk]
            next_chunk += 1
            return {
                'type': 'http.request',
                'body': chunk,
                'more_body': next_chunk < len(chunks),
            }

        async def send(message):
            messages.append(message)

        scope = {
            'type': 'http',
            'asgi': {'version': '3.0', 'spec_version': '2.3'},
            'http_version': '1.1',
            'method': 'POST',
            'scheme': 'http',
            'path': '/signup',
            'raw_path': b'/signup',
            'query_string': b'',
            'root_path': '',
            'headers': [(b'content-type', b'application/json')],
            'client': ('127.0.0.1', 12345),
            'server': ('testserver', 80),
            'state': {},
        }
        await main.app(scope, receive, send)
        return messages

    messages = asyncio.run(invoke())
    response_start = next(message for message in messages if message['type'] == 'http.response.start')
    response_body = b''.join(
        message.get('body', b'')
        for message in messages
        if message['type'] == 'http.response.body'
    )
    assert response_start['status'] == 413
    assert marker not in response_body


def test_malformed_small_json_remains_a_sanitized_422(client):
    secret_body = '{"password":"secret-json-body",'
    response = client.post(
        '/signup', content=secret_body, headers={'Content-Type': 'application/json'}
    )
    assert response.status_code == 422
    assert 'secret-json-body' not in response.text


def test_rate_limit_keys_store_only_hmac_values(client):
    client.post(
        '/login', data={'username': 'private-user@example.com', 'password': 'wrong-password'}
    )
    with main.db() as conn:
        stored = [row['key_hash'] for row in conn.execute('SELECT key_hash FROM api_rate_events')]
    assert stored
    assert all('private-user@example.com' not in value for value in stored)
