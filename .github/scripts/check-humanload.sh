#!/bin/bash
# Check the installed or mounted app against the release offered to existing Macs.
set -euo pipefail
app=${1:?expected Humanload.app path}
feed=${2:?expected appcast.xml path}
info="$app/Contents/Info.plist"
origin=https://downloads.humanload.eu/macos/arm64
version=$(awk '/^  version / {gsub(/"/, "", $2); print $2}' Casks/humanload.rb)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]

codesign --verify --deep --strict --all-architectures "$app"
spctl --assess --type execute "$app"
test "$(plutil -extract CFBundleIdentifier raw "$info")" = eu.humanload.app
test "$(plutil -extract CFBundleShortVersionString raw "$info")" = "$version"
test "$(plutil -extract SUFeedURL raw "$info")" = "$origin/appcast.xml"
for executable in MacOS/Humanload Helpers/humanload Helpers/Collector.app/Contents/MacOS/humanload; do
  test "$(lipo -archs "$app/Contents/$executable")" = arm64
done

offer="/rss/channel[*[local-name()='bundleIdentifier']='eu.humanload.app']/item"
offer+="[*[local-name()='version']='$version']/enclosure[@url='$origin/$version/Humanload.dmg']"
if [[ "$(xmllint --nonet --xpath "boolean($offer)" "$feed")" != true ]]; then
  echo "Sparkle does not offer the Humanload $version arm64 DMG" >&2
  exit 1
fi
