import XCTest
@testable import iOSMcuManagerLibrary

final class FixturesTests: XCTestCase {

    func testFixtureImageParsesWithItsHash() throws {
        let image = try McuMgrImage(data: Fixtures.image(hashByte: 0x11))

        XCTAssertEqual(image.hash, Fixtures.hash(0x11))
    }

    func testFixtureZipPackageParses() throws {
        let image = Fixtures.image(hashByte: 0x22)
        let zipURL = try Fixtures.zipPackage(
            manifest: Fixtures.manifest([Fixtures.manifestEntry(file: "app.bin", size: image.count)]),
            files: ["app.bin": image]
        )

        let package = try McuMgrPackage(from: zipURL)

        XCTAssertEqual(package.images.map(\.hash), [Fixtures.hash(0x22)])
    }
}
