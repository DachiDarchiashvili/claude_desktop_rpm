#!/usr/bin/env bash
# Download the official .deb, verify it, and repackage it as an RPM in dist/.
set -euo pipefail

PROJECT_DIR=$(dirname "$(dirname "$(readlink -f "$0")")")
source "$PROJECT_DIR/src/lib/common.sh"

FEDORA=${FEDORA:-$(rpm -E %fedora)}
IMAGE=registry.fedoraproject.org/fedora:$FEDORA

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/repo" "$work/build"

echo "==> Fetching repository metadata"
curl -fsSL -o "$work/repo/key.asc" "$REPO_URL/key.asc"
curl -fsSL -o "$work/repo/Release" "$SUITE_URL/Release"
curl -fsSL -o "$work/repo/Release.gpg" "$SUITE_URL/Release.gpg"
curl -fsSL -o "$work/repo/Packages" "$SUITE_URL/$INDEX_PATH"
verify_repo "$work/repo"

read -r version file sum < <(latest_entry < "$work/repo/Packages")
[[ -n $sum ]] || die "no package found in the index"

echo "==> Downloading $PKG $version"
curl -fL --no-progress-meter -o "$work/build/$PKG.deb" "$REPO_URL/apt/stable/$file"
echo "$sum  $work/build/$PKG.deb" | sha256sum -c - >/dev/null || die ".deb checksum mismatch"
ar x --output="$work/build" "$work/build/$PKG.deb"
cp "$PROJECT_DIR/src/rpm/$PKG.spec" "$work/build/"

echo "==> Building RPM in $IMAGE"
podman run --rm -v "$work/build:/b:Z" "$IMAGE" bash -c "
  { dnf install -y -q rpm-build xz >/tmp/dnf.log 2>&1 || { cat /tmp/dnf.log; exit 1; }; } &&
  rpmbuild -bb --quiet --define '_topdir /tmp/rb' --define 'ver $version' \
    --define 'data /b/data.tar.xz' /b/$PKG.spec &&
  cp /tmp/rb/RPMS/$ARCH/*.rpm /b/"

mkdir -p "$DIST_DIR"
cp "$work/build/$PKG-$version-1.$ARCH.rpm" "$DIST_DIR/"
echo "==> Built $(rpm_path "$version")"
