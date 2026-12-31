#!/bin/bash
# Compare the cask, bundle metadata and signed update without launching the app.
set -euo pipefail
info=${1:?expected Info.plist path}
feed=${2:?expected appcast.xml path}
image=${3:?expected downloaded DMG path}

fail() {
  echo "$1" >&2
  exit 1
}

origin=https://downloads.humanload.eu/macos/arm64
cask=Casks/humanload.rb
version=$(awk -F '"' '/^  version / {print $2}' "$cask")
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Invalid cask version"
grep -Fxq "  url \"$origin/#{version}/Humanload-#{version}-arm64.dmg\"" "$cask" || fail "Unexpected Humanload cask URL"
digest=$(shasum -a 256 "$image" | cut -d ' ' -f1)
[[ "$digest" == "$(awk -F '"' '/^  sha256 / {print $2}' "$cask")" ]] || fail "DMG checksum mismatch"

expect_property() {
  local actual
  actual=$(plutil -extract "$1" raw "$info")
  [[ "$actual" == "$2" ]] || fail "Unexpected $1 in Humanload.app"
}

expect_property CFBundleIdentifier eu.humanload.app
expect_property CFBundleShortVersionString "$version"
expect_property CFBundleVersion "$version"
expect_property SUFeedURL "$origin/appcast.xml"
expect_property SURequireSignedFeed true

# Match the release driver's single full update. Extra fields can change
# Sparkle's selection, including a version attribute overriding the item.
ns="namespace-uri()='http://www.andymatuschak.org/xml-namespaces/sparkle'"
offer="/rss[count(channel)=1]/channel[count(item)=1 and count(*)=3 and title]"
offer+="[*[$ns and local-name()='bundleIdentifier']='eu.humanload.app']"
offer+="/item[count(*)=5 and title and *[$ns and local-name()='version']='$version']"
offer+="[*[$ns and local-name()='shortVersionString']='$version']"
offer+="[*[$ns and local-name()='minimumSystemVersion']='26.0']"
offer+="/enclosure[count(@*)=4 and @type='application/octet-stream']"
offer+="[@url='$origin/$version/Humanload-$version-arm64.dmg' and @length='$(stat -Lf %z "$image")']"
signature=$(xmllint --nonet --xpath "string($offer/@*[$ns and local-name()='edSignature'])" "$feed")
[[ -n "$signature" ]] || fail "Sparkle does not offer the Humanload $version arm64 DMG"
key=$(plutil -extract SUPublicEDKey raw "$info")
swift "$(dirname "$0")/verify-humanload.swift" "$key" "$feed" "$image" "$signature"
