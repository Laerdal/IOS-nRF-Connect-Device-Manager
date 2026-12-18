import XCTest
@testable import iOSMcuManagerLibrary

/// Laerdal/Laerdal.McuMgr#272: `image_index` and `slot` must be honoured whether the manifest lists them as numbers or as strings,
/// and a value that is neither must fail the parsing rather than silently target image 0 / slot 1.
final class ManifestNumberDecodingTests: XCTestCase {

    func testNumericImageIndexAndSlotAreHonoured() throws {
        let file = try parse(extra: #""image_index": 1, "slot": 0"#)

        XCTAssertEqual(file.image, 1)
        XCTAssertEqual(file.slot, 0)
        XCTAssertEqual(file.declaredSlot, 0)
    }

    func testStringImageIndexAndSlotAreHonoured() throws {
        let file = try parse(extra: #""image_index": "1", "slot": "0""#)

        XCTAssertEqual(file.image, 1)
        XCTAssertEqual(file.slot, 0)
        XCTAssertEqual(file.declaredSlot, 0)
    }

    func testAbsentImageIndexAndSlotFallBackToImage0Slot1WithoutADeclaredSlot() throws {
        let file = try parse(extra: "")

        XCTAssertEqual(file.image, 0)
        XCTAssertEqual(file.slot, 1)
        XCTAssertNil(file.declaredSlot)
    }

    func testNullSlotCountsAsAbsent() throws {
        let file = try parse(extra: #""slot": null"#)

        XCTAssertEqual(file.slot, 1)
        XCTAssertNil(file.declaredSlot)
    }

    func testUnreadableImageIndexFailsTheParsing() {
        XCTAssertThrowsError(try parse(extra: #""image_index": "one""#))
        XCTAssertThrowsError(try parse(extra: #""image_index": true"#))
    }

    func testUnreadableSlotFailsTheParsing() {
        XCTAssertThrowsError(try parse(extra: #""slot": "primary""#))
        XCTAssertThrowsError(try parse(extra: #""slot": 1.5"#))
    }

    private func parse(extra: String) throws -> McuMgrManifest.File {
        let url = try Fixtures.writeManifest(Fixtures.manifest([Fixtures.manifestEntry(file: "app.bin", size: 1, extra: extra)]))
        let manifest = try McuMgrManifest(from: url)
        return try XCTUnwrap(manifest.files.first)
    }
}
