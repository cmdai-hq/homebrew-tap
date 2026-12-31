#!/bin/bash
# Check the installed or mounted app against the release offered to existing Macs.
set -euo pipefail
app=${1:?expected Humanload.app path}
feed=${2:?expected appcast.xml path}
image=${3:?expected downloaded DMG path}
codesign --verify --deep --strict --all-architectures "$app"
spctl --assess --type execute "$app"
for executable in MacOS/Humanload Helpers/humanload Helpers/Collector.app/Contents/MacOS/humanload; do
  test "$(lipo -archs "$app/Contents/$executable")" = arm64
done

bash "$(dirname "$0")/check-humanload-offer.sh" "$app/Contents/Info.plist" "$feed" "$image"
