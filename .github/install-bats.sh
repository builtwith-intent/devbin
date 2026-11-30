#!/usr/bin/env bash
# install-bats.sh -- put ONE pinned bats-core on PATH, on a Linux runner: the
# Ubuntu job and the WSL job (issue I7c06538). macOS takes bats-core from brew.
#
# The version lives HERE and nowhere else, as install-shellcheck.sh's does. The
# two jobs each wrote the tarball, its directory and the install, and a bump in
# one would have run two versions of the suite's runner. Bump it here, in a
# commit whose diff is the bump.
set -euo pipefail

BATS_VERSION="v1.12.0"

[ "$(uname -s)" = Linux ] || { echo "install-bats: Linux only, not $(uname -s); macOS takes bats-core from brew" >&2; exit 1; }

url="https://github.com/bats-core/bats-core/archive/${BATS_VERSION}.tar.gz"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "install-bats: fetching bats-core ${BATS_VERSION}"
# Fetched whole, then unpacked, as install-shellcheck.sh does (0031).
curl -fsSL -o "$tmp/bats.tar.gz" "$url"
tar -xzf "$tmp/bats.tar.gz" -C "$tmp"
sudo "$tmp/bats-core-${BATS_VERSION#v}/install.sh" /usr/local

# ASSERT WHAT LANDED: an install that did nothing leaves another bats on PATH,
# and the suite then runs under it.
got="$(bats --version | awk '{ print $2 }')"
want="${BATS_VERSION#v}"
if [ "$got" != "$want" ]; then
  echo "install-bats: PATH bats is $got, wanted $want" >&2
  echo "  which bats: $(command -v bats)" >&2
  exit 1
fi
echo "install-bats: bats-core $got on PATH"
