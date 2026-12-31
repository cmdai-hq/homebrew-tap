// Exercise the real offer checker in drafts, before the release has a public URL.
// No installation, Apple identity or production signing key is needed.
import CryptoKit
import Foundation

let checker = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .appendingPathComponent("check-humanload-offer.sh")
let files = FileManager.default
let dir = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try files.createDirectory(at: dir.appendingPathComponent("Casks"), withIntermediateDirectories: true)
defer { try? files.removeItem(at: dir) }

let key = Curve25519.Signing.PrivateKey()
let origin = "https://downloads.humanload.eu/macos/arm64"
let image = Data("Synthetic image".utf8)
let digest = SHA256.hash(data: image).map { String(format: "%02x", $0) }.joined()
let signature = try key.signature(for: image).base64EncodedString()
try image.write(to: dir.appendingPathComponent("Humanload-1.2.3-arm64.dmg"))
let cask = """
  version "1.2.3"
  sha256 "\(digest)"
  url "\(origin)/#{version}/Humanload-#{version}-arm64.dmg"
"""
let xml = """
<rss xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle" version="2.0">
<channel><title>Humanload</title><sparkle:bundleIdentifier>eu.humanload.app</sparkle:bundleIdentifier>
<item><title>Humanload 1.2.3</title><sparkle:version>1.2.3</sparkle:version>
<sparkle:shortVersionString>1.2.3</sparkle:shortVersionString>
<sparkle:minimumSystemVersion>26.0</sparkle:minimumSystemVersion>
<enclosure url="\(origin)/1.2.3/Humanload-1.2.3-arm64.dmg" length="\(image.count)"
 type="application/octet-stream" sparkle:edSignature="\(signature)"/></item></channel></rss>
"""

func signed(_ content: String) throws -> String {
    let bytes = Data(content.utf8)
    let proof = try key.signature(for: bytes).base64EncodedString()
    return content + "<!-- sparkle-signatures:\nedSignature: \(proof)\nlength: \(bytes.count)\n-->\n"
}

var checks = 0
var failures = 0
func check(_ name: String, _ feed: String, build: String = "1.2.3", recipe: String = cask,
           rejection: String? = nil) throws {
    let plist: [String: Any] = [
        "CFBundleIdentifier": "eu.humanload.app",
        "CFBundleVersion": build,
        "CFBundleShortVersionString": "1.2.3",
        "SUFeedURL": origin + "/appcast.xml",
        "SURequireSignedFeed": true,
        "SUPublicEDKey": key.publicKey.rawRepresentation.base64EncodedString()
    ]
    try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        .write(to: dir.appendingPathComponent("Info.plist"))
    try Data(recipe.utf8).write(to: dir.appendingPathComponent("Casks/humanload.rb"))
    try Data(feed.utf8).write(to: dir.appendingPathComponent("appcast.xml"))
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/bin/bash")
    process.arguments = [checker.path, "Info.plist", "appcast.xml", "Humanload-1.2.3-arm64.dmg"]
    process.currentDirectoryURL = dir
    let errors = Pipe()
    process.standardError = errors
    try process.run()
    let message = String(decoding: errors.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    process.waitUntilExit()
    let ok = rejection.map { process.terminationStatus == 1 && message.contains($0) }
        ?? (process.terminationStatus == 0)
    checks += 1
    if !ok {
        print("FAIL \(name) (exit \(process.terminationStatus)): \(message)")
        failures += 1
    }
}

let valid = try signed(xml)
try check("valid offer", valid)
// Re-sign each variant so a signature failure cannot hide an offer-selection bug.
for (name, from, to) in [
    ("channel", "<item>", "<item><sparkle:channel>beta</sparkle:channel>"),
    ("version override", "<enclosure ", "<enclosure sparkle:version=\"1.2.4\" "),
    ("wrong OS", "<enclosure ", "<enclosure sparkle:os=\"windows\" "),
    ("informational", "<item>", "<item><sparkle:informationalUpdate/>"),
    ("second item", "</channel>", "<item><title>Other</title></item></channel>"),
    ("upper OS limit", "<item>", "<item><sparkle:maximumSystemVersion>26</sparkle:maximumSystemVersion>"),
    ("duplicate version", "<item>", "<item><sparkle:version>1.0</sparkle:version>"),
    ("wrong size", "length=\"\(image.count)\"", "length=\"1\""),
    ("old name", "Humanload-1.2.3-arm64.dmg", "Humanload.dmg"),
    ("wrong image version", "Humanload-1.2.3-arm64.dmg", "Humanload-1.2.4-arm64.dmg"),
    ("wrong image architecture", "Humanload-1.2.3-arm64.dmg", "Humanload-1.2.3-x86_64.dmg"),
    ("wrong URL", "/1.2.3/", "/1.2.4/"),
    ("missing signature", "sparkle:edSignature=\"\(signature)\"", "")
] {
    let changed = xml.replacingOccurrences(of: from, with: to)
    precondition(changed != xml)
    try check(name, signed(changed), rejection: "Sparkle does not offer")
}
try check("empty feed", signed("<rss><channel/></rss>"), rejection: "Sparkle does not offer")
try check("unsigned", xml, rejection: "Unsigned Sparkle feed")
try check("modified feed", valid.replacingOccurrences(of: "Humanload 1.2.3", with: "Humanload 1.2.4"),
          rejection: "Invalid Sparkle feed")
let otherSignature = try key.signature(for: Data("another image".utf8)).base64EncodedString()
try check("incorrect DMG signature", signed(xml.replacingOccurrences(of: signature, with: otherSignature)),
          rejection: "Invalid Sparkle DMG")
try check("wrong cask digest", valid, recipe: cask.replacingOccurrences(of: digest, with: String(repeating: "0", count: 64)),
          rejection: "DMG checksum mismatch")
try check("wrong build", valid, build: "42", rejection: "CFBundleVersion")
try check("wrong cask URL", valid, recipe: cask.replacingOccurrences(of: origin, with: "https://example.org"),
          rejection: "cask URL")
if failures > 0 {
    try files.removeItem(at: dir)
    exit(1)
}
print("Passed \(checks) signed offer and rejection checks")
