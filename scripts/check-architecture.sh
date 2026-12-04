#!/usr/bin/env bash
# AfterlidCore must stay pure so every rule in it is unit-testable.
set -euo pipefail
cd "$(dirname "$0")/.."

status=0
if grep -rnE '^import (AppKit|SwiftUI|IOKit|Darwin|OSLog|Dispatch)' Sources/AfterlidCore; then
  echo "AfterlidCore may import Foundation only." >&2
  status=1
fi
if grep -rnE '^import (AppKit|SwiftUI)' Sources/AfterlidSystem; then
  echo "AfterlidSystem must not depend on UI frameworks." >&2
  status=1
fi
if grep -rnE '(Date\(\)|Date\.now|[(:,=]\s*\.now\b|ProcessInfo|CFAbsoluteTimeGetCurrent)' Sources/AfterlidCore; then
  echo "AfterlidCore takes time as a parameter; it must not read the clock." >&2
  status=1
fi
exit $status
