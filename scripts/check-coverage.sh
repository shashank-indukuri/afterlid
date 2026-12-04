#!/usr/bin/env bash
# Every line of AfterlidCore is covered; the system adapters are thin wrappers over macOS calls.
set -euo pipefail
cd "$(dirname "$0")/.."

min=${MIN_CORE_COVERAGE:-100}
codecov_dir=$(dirname "$(swift test --disable-sandbox --show-codecov-path)")
bin_dir=$(swift build --disable-sandbox --show-bin-path)
binary=$(find "$bin_dir" -path '*.xctest/Contents/MacOS/*' -type f | head -1)
llvm_cov="${TOOLCHAIN_DIR:+$TOOLCHAIN_DIR/usr/bin/}llvm-cov"

summary=$("$llvm_cov" report "$binary" -instr-profile "$codecov_dir/default.profdata" Sources/AfterlidCore)
echo "$summary"
percent=$(echo "$summary" | awk '/^TOTAL/ { gsub("%", "", $10); print $10 }')
if awk -v p="$percent" -v m="$min" 'BEGIN { exit !(p < m) }'; then
  echo "AfterlidCore line coverage ${percent}% is below ${min}%." >&2
  exit 1
fi
