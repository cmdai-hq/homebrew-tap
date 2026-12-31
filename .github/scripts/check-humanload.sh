#!/bin/bash
# Check the installed or mounted app against the release offered to existing Macs.
set -euo pipefail
app=${1:?expected Humanload.app path}
feed=${2:?expected appcast.xml path}
image=${3:?expected downloaded DMG path}
info="$app/Contents/Info.plist"
origin=https://downloads.humanload.eu/macos/arm64
cask=Casks/humanload.rb
version=$(awk -F '"' '/^  version / {print $2}' "$cask")
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
grep -Fxq "  url \"$origin/#{version}/Humanload.dmg\"" "$cask"
test "$(shasum -a 256 "$image" | cut -d ' ' -f1)" = "$(awk -F '"' '/^  sha256 / {print $2}' "$cask")"

codesign --verify --deep --strict --all-architectures "$app"
spctl --assess --type execute "$app"
test "$(plutil -extract CFBundleIdentifier raw "$info")" = eu.humanload.app
test "$(plutil -extract CFBundleShortVersionString raw "$info")" = "$version"
test "$(plutil -extract CFBundleVersion raw "$info")" = "$version"
test "$(plutil -extract SUFeedURL raw "$info")" = "$origin/appcast.xml"
for executable in MacOS/Humanload Helpers/humanload Helpers/Collector.app/Contents/MacOS/humanload; do
  test "$(lipo -archs "$app/Contents/$executable")" = arm64
done

# The release driver emits one unchannelled offer for the exact cask image.
ns="namespace-uri()='http://www.andymatuschak.org/xml-namespaces/sparkle'"
offer="/rss/channel[*[$ns and local-name()='bundleIdentifier']='eu.humanload.app']/item"
offer+="[not(*[local-name()='channel']) and *[$ns and local-name()='version']='$version']"
offer+="[*[$ns and local-name()='shortVersionString']='$version']"
offer+="[*[$ns and local-name()='minimumSystemVersion']='26.0']"
offer+="/enclosure[@url='$origin/$version/Humanload.dmg' and @length='$(stat -Lf %z "$image")']"
signature=$(xmllint --nonet --xpath "string($offer/@*[$ns and local-name()='edSignature'])" "$feed")
if [[ -z "$signature" || "$(xmllint --nonet --xpath 'count(/rss/channel/item/enclosure)' "$feed")" != 1 ]]; then
  echo "Sparkle does not offer the Humanload $version arm64 DMG" >&2
  exit 1
fi
key=$(plutil -extract SUPublicEDKey raw "$info")
swift .github/scripts/verify-humanload.swift "$key" "$feed" "$image" "$signature"
