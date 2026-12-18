import XCTest
@testable import iOSMcuManagerLibrary

/// Laerdal/Laerdal.McuMgr#271: each manifest entry must get the bytes of the file named exactly like it, not of any file whose name contains it.
final class ZipPackageFileMatchingTests: XCTestCase {

    func testEachImageGetsTheBytesOfItsOwnFileWhenOneNameContainsTheOther() throws {
        let app = Fixtures.image(bodySize: 16, hashByte: 0xA1)
        let netApp = Fixtures.image(bodySize: 24, hashByte: 0xB2)
        let zipURL = try Fixtures.zipPackage(
            manifest: Fixtures.manifest([
                Fixtures.manifestEntry(file: "app.bin", size: app.count, extra: #""image_index": "0""#),
                Fixtures.manifestEntry(file: "net_app.bin", size: netApp.count, extra: #""image_index": "1""#),
            ]),
            files: ["net_app.bin": netApp, "app.bin": app]
        )

        let package = try McuMgrPackage(from: zipURL)

        XCTAssertEqual(package.images.map(\.hash), [Fixtures.hash(0xA1), Fixtures.hash(0xB2)])
        XCTAssertEqual(package.images.map(\.data), [app, netApp])
    }

    func testAFileListedInTheManifestButMissingFromTheZipIsNotReplacedByAFileWhoseNameContainsIt() throws {
        let netApp = Fixtures.image(hashByte: 0xB2)
        let zipURL = try Fixtures.zipPackage(
            manifest: Fixtures.manifest([Fixtures.manifestEntry(file: "app.bin", size: netApp.count)]),
            files: ["net_app.bin": netApp]
        )

        XCTAssertThrowsError(try McuMgrPackage(from: zipURL)) { error in
            guard case McuMgrPackage.Error.manifestImageNotFound = error else {
                return XCTFail("unexpected error \(error)")
            }
        }
    }
}
