"""Local PBKDF2 benchmark using only a synthetic in-memory password."""

import argparse
import os
import platform
import statistics
import sys
import time

os.environ.setdefault("APP_ENV", "development")

import main


BENCHMARK_PASSWORD = "Synthetic-Benchmark-Only-Password-42"


def measure(operation, rounds: int) -> list[float]:
    durations = []
    for _ in range(rounds):
        started = time.perf_counter()
        operation()
        durations.append((time.perf_counter() - started) * 1000)
    return durations


def report(label: str, samples: list[float]) -> None:
    print(
        f"{label}: mean={statistics.mean(samples):.2f} ms, "
        f"min={min(samples):.2f} ms, max={max(samples):.2f} ms, "
        f"rounds={len(samples)}"
    )


def main_cli() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rounds", type=int, default=5)
    args = parser.parse_args()
    if args.rounds < 1 or args.rounds > 100:
        parser.error("--rounds must be between 1 and 100")

    hashes = []
    generation_samples = measure(
        lambda: hashes.append(main.password_hash(BENCHMARK_PASSWORD)), args.rounds
    )
    verification_samples = measure(
        lambda: main.verify_password(BENCHMARK_PASSWORD, hashes[-1]), args.rounds
    )
    if not all(main.verify_password(BENCHMARK_PASSWORD, value) for value in hashes):
        raise RuntimeError("Synthetic benchmark verification failed")

    print(f"OS: {platform.platform()}")
    print(f"CPU: {platform.processor() or platform.machine()}")
    print(f"Python: {sys.version.split()[0]}")
    print(f"PBKDF2-HMAC-SHA256 iterations: {main.PASSWORD_HASH_ITERATIONS}")
    print(f"Salt bytes: {main.PASSWORD_SALT_BYTES}; digest bytes: {main.PASSWORD_DIGEST_BYTES}")
    report("Hash generation", generation_samples)
    report("Password verification", verification_samples)
    report("Sequential generation + verification", [
        generated + verified
        for generated, verified in zip(generation_samples, verification_samples)
    ])
    print("Input: synthetic constant only; no account, password, or database was used.")


if __name__ == "__main__":
    main_cli()
