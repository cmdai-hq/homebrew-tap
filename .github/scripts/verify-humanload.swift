// Verify both Sparkle signatures with the installed app's public key.
import CryptoKit
import Foundation

func fail(_ reason: String) -> Never {
    FileHandle.standardError.write(Data((reason + "\n").utf8))
    exit(1)
}

let args = CommandLine.arguments
guard args.count == 5, let rawKey = Data(base64Encoded: args[1]),
      let key = try? Curve25519.Signing.PublicKey(rawRepresentation: rawKey) else {
    fail("Invalid Sparkle public key")
}

// Sparkle signs the original XML bytes up to its signature comment.
let feed = try Data(contentsOf: URL(fileURLWithPath: args[2]))
guard let marker = feed.range(of: Data("<!-- sparkle-signatures:\n".utf8)) else {
    fail("Unsigned Sparkle feed")
}
let trailer = String(decoding: feed[marker.upperBound...], as: UTF8.self).split(separator: "\n")
let prefix = "edSignature: "
guard trailer.count == 3, trailer[0].hasPrefix(prefix),
      trailer[1] == "length: \(marker.lowerBound)", trailer[2] == "-->",
      let signature = Data(base64Encoded: String(trailer[0].dropFirst(prefix.count))),
      key.isValidSignature(signature, for: feed[..<marker.lowerBound]) else {
    fail("Invalid Sparkle feed signature or length")
}
let image = try Data(contentsOf: URL(fileURLWithPath: args[3]))
guard let imageSignature = Data(base64Encoded: args[4]),
      key.isValidSignature(imageSignature, for: image) else {
    fail("Invalid Sparkle DMG signature")
}
