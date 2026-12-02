#!/usr/bin/env bash
# Every `uses:` of a third-party action names a 40-hex commit sha. A tag can be moved by
# whoever owns it, and these workflows decide whether a change merges in every repository.
# Local (`./`) and `lacrx/` references are exempt: they are this house's own code.
set -euo pipefail
cd "$(dirname "$0")/.."
bad=$(grep -nE '^\s*-?\s*uses:' .github/workflows/*.yml \
      | grep -vE 'uses:\s*(\./|lacrx/)' \
      | grep -vE '@[0-9a-f]{40}(\s|$)' || true)
if [ -n "$bad" ]; then
    echo "unpinned third-party actions:"
    echo "$bad"
    exit 1
fi
echo "all third-party actions pinned"
