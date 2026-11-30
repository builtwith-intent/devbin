#!/usr/bin/env bash
# install-apt-packages.sh [wsl] -- install the suite's apt packages on an
# Ubuntu-family runner: the Ubuntu job, and with `wsl` the WSL job, which adds
# what the Ubuntu image ships and its distribution does not. ONE LIST, here
# (issue Ie130e96): the WSL job's list was the Ubuntu job's written again, so a
# tool added to one leg went missing on the other.
#
# zsh and xmllint (libxml2-utils): NOT optional, and the suite says so. The
# Ubuntu image ships neither, macOS ships both, so the DMARC `parse` arms that
# need xmllint and the `dvb` arms that need zsh had never run on Linux. They
# surfaced as a red run that was FIRST EXPOSURE rather than regression.
#
# Installing them rather than skipping them is the rule. A skip on a runner the
# project provisions converts a coverage hole into a passing run, and
# `require_command` FAILS instead of skipping when CI is set, so a package left
# out here turns CI red naming the tool rather than quietly shrinking the
# population.
#
# parallel is GNU parallel, which `test all` runs its parallel lane under
# (issue 0190). The Ubuntu image ships it today, but it decides how the whole
# suite runs, so it is provisioned here rather than left to the image: without
# it the suite would run one test at a time, and the lane arms in
# testhandler.bats fail under CI.
#
# jq is in the Ubuntu image, proven by the `report:` arms that pass there
# through `require_tool jq`, so only WSL installs it. With jq, WSL adds curl,
# which install-bats.sh, install-shellcheck.sh and the Intent download fetch
# with, and xz-utils, which unpacks ShellCheck's release.
set -euo pipefail

SUITE_PACKAGES="zsh libxml2-utils zip unzip parallel"
WSL_PACKAGES="jq curl xz-utils"

packages="$SUITE_PACKAGES"
case "${1:-}" in
  "") ;;
  wsl) packages="$packages $WSL_PACKAGES" ;;
  *) echo "install-apt-packages: usage: install-apt-packages.sh [wsl] (got: $*)" >&2; exit 2 ;;
esac

sudo apt-get update
# shellcheck disable=SC2086 # one package a word
sudo apt-get install -y $packages
echo "install-apt-packages: installed $packages"
