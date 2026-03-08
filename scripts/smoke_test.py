#!/usr/bin/env python3
import argparse
import json
import sys
import urllib.error
import urllib.request


def fetch(url: str):
    req = urllib.request.Request(url, method="GET")
    with urllib.request.urlopen(req, timeout=15) as response:
        body = response.read().decode("utf-8")
        return response.getcode(), body


def main():
    parser = argparse.ArgumentParser(description="Smoke test for frontend and backend endpoints")
    parser.add_argument("--base-url", required=True, help="Base URL, e.g. http://alb-dns-name")
    args = parser.parse_args()

    checks = [
        ("frontend", f"{args.base_url}/"),
        ("backend-health", f"{args.base_url}/api/v1/health"),
        ("backend-products", f"{args.base_url}/api/v1/products"),
    ]

    failed = False
    for name, url in checks:
        try:
            code, body = fetch(url)
            if code != 200:
                print(f"[FAIL] {name}: HTTP {code}")
                failed = True
                continue

            if name == "backend-health":
                payload = json.loads(body)
                if payload.get("status") != "UP":
                    print(f"[FAIL] {name}: status is not UP")
                    failed = True
                    continue

            print(f"[PASS] {name}: HTTP 200")
        except (urllib.error.URLError, TimeoutError, json.JSONDecodeError) as exc:
            print(f"[FAIL] {name}: {exc}")
            failed = True

    if failed:
        sys.exit(1)

    print("Smoke tests passed.")


if __name__ == "__main__":
    main()
