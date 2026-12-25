#!/usr/bin/env bash
# Offline tests for src/lib/common.sh.
set -euo pipefail

PROJECT_DIR=$(dirname "$(dirname "$(readlink -f "$0")")")
source "$PROJECT_DIR/src/lib/common.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

got=$(printf 'Version: 9.1\nFilename: a\nSHA256: 1\n\nVersion: 10.0\nFilename: b\nSHA256: 2\n' | latest_entry)
[[ $got == "10.0 b 2" ]] || die "latest_entry returned '$got'"

# A release signed by another key must be rejected.
export GNUPGHOME=$tmp/signer
mkdir -m 700 "$GNUPGHOME"
gpg -q --batch --passphrase '' --quick-gen-key test@example.invalid default default never 2>/dev/null
gpg --armor --export > "$tmp/key.asc"
echo test > "$tmp/Release"
: > "$tmp/Packages"
gpg -q --detach-sign -o "$tmp/Release.gpg" "$tmp/Release"
gpgconf --kill all
if (verify_repo "$tmp") 2>/dev/null; then die "untrusted signature was accepted"; fi

echo "All tests passed."
