#!/usr/bin/env bash
# Command Line Tools can ship an SDK newer than any released compiler; use the newest one this compiler accepts.
set -euo pipefail

sdks=/Library/Developer/CommandLineTools/SDKs
for sdk in $(ls -d "$sdks"/MacOSX[0-9]*.*.sdk 2>/dev/null | sort -t X -k2 -Vr); do
  probe=$(mktemp)
  if echo 'import Foundation' | SDKROOT="$sdk" swiftc - -o "$probe" >/dev/null 2>&1; then
    rm -f "$probe"
    echo "$sdk"
    exit 0
  fi
  rm -f "$probe"
done
xcrun --show-sdk-path
