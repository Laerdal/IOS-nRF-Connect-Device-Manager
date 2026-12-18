import Foundation
import ZIPFoundation

enum Fixtures {

    /// A minimal MCUboot image: a 32-byte header, `bodySize` bytes of body and an unprotected TLV area with a single SHA256 entry made of `hashByte`.
    static func image(bodySize: Int = 16, hashByte: UInt8 = 0xAB) -> Data {
        var data = Data()
        data.appendLittleEndian(UInt32(0x96f3b83d)) // magic
        data.appendLittleEndian(UInt32(0)) //          load address
        data.appendLittleEndian(UInt16(32)) //         header size
        data.appendLittleEndian(UInt16(0)) //          padding
        data.appendLittleEndian(UInt32(bodySize)) //   image size
        data.appendLittleEndian(UInt32(0)) //          flags
        data.append(contentsOf: [1, 2]) //             version major and minor
        data.appendLittleEndian(UInt16(3)) //          version revision
        data.appendLittleEndian(UInt32(4)) //          version build
        data.appendLittleEndian(UInt32(0)) //          padding up to 32 bytes
        data.append(Data(repeating: 0x5A, count: bodySize))
        data.appendLittleEndian(UInt16(0x6907)) //     unprotected tlv info magic
        data.appendLittleEndian(UInt16(4 + 4 + 32)) // tlv area size
        data.append(contentsOf: [0x10, 0x00]) //       sha256 entry and padding
        data.appendLittleEndian(UInt16(32))
        data.append(Data(repeating: hashByte, count: 32))
        return data
    }

    static func hash(_ hashByte: UInt8) -> Data {
        Data(repeating: hashByte, count: 32)
    }

    static func manifest(_ entries: [String]) -> String {
        #"{"format-version": 1, "time": 0, "files": [\#(entries.joined(separator: ", "))]}"#
    }

    /// One manifest entry   `extra` holds raw json members such as `"image_index": "1"` that get appended verbatim.
    static func manifestEntry(file: String, size: Int, extra: String = "") -> String {
        let members = [
            #""type": "application""#,
            #""board": "nrf5340dk""#,
            #""soc": "nrf5340""#,
            #""load_address": 0"#,
            #""modtime": 0"#,
            #""version_MCUBOOT": "1.0.0""#,
            #""size": \#(size)"#,
            #""file": "\#(file)""#,
        ] + (extra.isEmpty ? [] : [extra])

        return "{\(members.joined(separator: ", "))}"
    }

    static func writeManifest(_ json: String) throws -> URL {
        let url = try temporaryFolder().appendingPathComponent("manifest.json")
        try Data(json.utf8).write(to: url)
        return url
    }

    /// Zips `files` (plus the given manifest) flat into a `.zip` and returns its url   the library tells the file type apart by its extension.
    static func zipPackage(manifest: String, files: [String: Data]) throws -> URL {
        let contentFolder = try temporaryFolder()
        try Data(manifest.utf8).write(to: contentFolder.appendingPathComponent("manifest.json"))
        for (name, data) in files {
            try data.write(to: contentFolder.appendingPathComponent(name))
        }

        let zipURL = try temporaryFolder().appendingPathComponent("package.zip")
        try FileManager().zipItem(at: contentFolder, to: zipURL, shouldKeepParent: false)
        return zipURL
    }

    /// The folders the library creates under Caches when it unzips a package are named after a UUID.
    static func extractionFoldersInCaches() -> Set<String> {
        guard let caches = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true).first else {
            return []
        }

        let names = (try? FileManager.default.contentsOfDirectory(atPath: caches)) ?? []
        return Set(names.filter { UUID(uuidString: $0) != nil })
    }

    private static func temporaryFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }
}

private extension Data {
    mutating func appendLittleEndian<T: FixedWidthInteger>(_ value: T) {
        Swift.withUnsafeBytes(of: value.littleEndian) { append(contentsOf: $0) }
    }
}
