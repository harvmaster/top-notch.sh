// Checks an update the way installed copies will: the feed must list the disk
// image, signed with the key whose public half is built into the app.
//
//   swift check-update.swift <appcast.xml> <update.dmg> <built .app>
import CryptoKit
import Foundation

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("\(message)\n".utf8))
    exit(1)
}

let paths = CommandLine.arguments.dropFirst().map { URL(fileURLWithPath: $0) }
guard paths.count == 3 else { fail("usage: check-update.swift <appcast.xml> <update.dmg> <built .app>") }

let feed = try XMLDocument(contentsOf: paths[0])
let update = try Data(contentsOf: paths[1])
guard let app = Bundle(url: paths[2]),
      let version = app.object(forInfoDictionaryKey: "CFBundleVersion") as? String,
      let publicKey = (app.object(forInfoDictionaryKey: "SUPublicEDKey") as? String).flatMap({ Data(base64Encoded: $0) })
else { fail("The app has no version or update key") }

let item = try feed.nodes(forXPath: "//item[*[name()='sparkle:version']='\(version)']/enclosure").first as? XMLElement
guard let item else { fail("The feed doesn't list version \(version)") }
guard item.attribute(forName: "url")?.stringValue?.hasSuffix("/\(paths[1].lastPathComponent)") == true
else { fail("The feed links to another file for version \(version)") }
guard let signature = item.attribute(forName: "sparkle:edSignature")?.stringValue.flatMap({ Data(base64Encoded: $0) }),
      try Curve25519.Signing.PublicKey(rawRepresentation: publicKey).isValidSignature(signature, for: update)
else { fail("Version \(version) isn't signed with the app's update key") }
print("Update \(version) is signed with the app's update key")
