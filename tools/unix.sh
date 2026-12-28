#!/bin/sh
# Checks, tests and builds the kit on macOS or Linux. Blood 0.0.25 is taken from the PATH, or fetched into out/blood.
#   tools/unix.sh [words of `blood`]      without words: everything
set -e
cd "$(dirname "$0")/.."
if ! command -v blood >/dev/null 2>&1; then
    case "$(uname -s)-$(uname -m)" in
        Darwin-arm64) name=blood-0.0.25-macos-arm64.tar.gz ;;
        Linux-x86_64) name=blood-0.0.25-linux-x86_64.tar.gz ;;
        Linux-aarch64) name=blood-0.0.25-linux-arm64.tar.gz ;;
        *) echo "no Blood 0.0.25 for this machine"; exit 1 ;;
    esac
    if [ ! -d out/blood ]; then
        mkdir -p out/fetch
        site=https://github.com/anomalyco/blood/releases/download/v0.0.25
        curl -fsSL -o "out/fetch/$name" "$site/$name"
        curl -fsSL -o out/fetch/SHA256SUMS.txt "$site/SHA256SUMS.txt"
        (cd out/fetch && grep " \*\{0,1\}$name\$" SHA256SUMS.txt > one.txt && test -s one.txt && if command -v sha256sum >/dev/null; then sha256sum -c one.txt; else shasum -a 256 -c one.txt; fi)
        mkdir -p out/blood
        tar -xzf "out/fetch/$name" -C out/blood
    fi
    PATH="$(dirname "$(find "$PWD/out/blood" -type f -name blood | head -n 1)"):$PATH"
    export PATH
fi
export BLOOD_TOOLCHAIN=local
if [ $# -gt 0 ]; then exec blood "$@"; fi
blood pkg fetch
blood check gallery
blood check template
blood test gallery --timeout 240
# 2: some tests are for Windows only and were refused.
blood test kit --timeout 240 || test $? = 2
# The tray of Linux lives on the bus of a session.
if [ "$(uname -s)" = Linux ]; then dbus-run-session -- blood test desktop; else blood test desktop; fi
blood build gallery.main -o out/gallery
blood build app.main -o out/app