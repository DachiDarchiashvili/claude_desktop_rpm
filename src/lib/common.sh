# shellcheck shell=bash
# Shared settings and helpers. Source this file; do not run it.

# shellcheck disable=SC2034  # variables are used by the sourcing scripts
{
PKG=claude-desktop
ARCH=x86_64
DEB_ARCH=amd64
REPO_URL=https://downloads.claude.ai/claude-desktop
SUITE_URL=$REPO_URL/apt/stable/dists/stable
INDEX_PATH=main/binary-$DEB_ARCH/Packages
# Anthropic release signing key, as published in the official docs.
KEY_FINGERPRINT=31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE
DIST_DIR=$PROJECT_DIR/dist
}

die() { echo "error: $*" >&2; exit 1; }

# Path of the RPM for a given version.
rpm_path() { echo "$DIST_DIR/$PKG-$1-1.$ARCH.rpm"; }

# Read a Packages index on stdin; print "<version> <filename> <sha256>" for the newest entry.
latest_entry() {
  awk '/^Version:/{v=$2} /^Filename:/{f=$2} /^SHA256:/{s=$2}
       /^$/{if(v)print v,f,s; v=""} END{if(v)print v,f,s}' | sort -V | tail -n1
}

# Check the chain key -> Release.gpg -> Release -> Packages for the files in directory $1.
verify_repo() (
  cd "$1"
  GNUPGHOME=$(mktemp -d "$PWD/gnupg.XXXX")
  export GNUPGHOME
  gpg -q --import key.asc
  gpg --status-fd 1 --verify Release.gpg Release 2>/dev/null |
    grep "^\[GNUPG:\] VALIDSIG $KEY_FINGERPRINT " >/dev/null ||
    die "signature check FAILED"
  sum=$(sha256sum Packages | cut -d' ' -f1)
  sed -n '/^SHA256:/,/^SHA512:/p' Release |
    grep " $sum .* $INDEX_PATH\$" >/dev/null ||
    die "Packages checksum mismatch"
)
