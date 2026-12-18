import XCTest
@testable import iOSMcuManagerLibrary

/// Laerdal/Laerdal.McuMgr#274 item 1: a truncated or malformed image must make McuMgrImage throw instead of trapping on an out-of-bounds read.
final class ImageBoundsTests: XCTestCase {

    func testEmptyDataThrows() {
        assertInsufficientData(Data())
    }

    func testDataShorterThanTheHeaderThrows() {
        assertInsufficientData(Fixtures.image().prefix(20))
    }

    func testImageCutRightAfterItsHeaderThrows() {
        assertInsufficientData(Fixtures.image().prefix(McuMgrImageHeader.MIN_SIZE))
    }

    func testImageSizeThatPointsPastTheEndThrows() {
        var data = Fixtures.image(bodySize: 16)
        data.replaceSubrange(McuMgrImageHeader.IMAGE_SIZE_OFFSET..<McuMgrImageHeader.IMAGE_SIZE_OFFSET + 4, with: [0xFF, 0xFF, 0x00, 0x00])

        assertInsufficientData(data)
    }

    func testTlvEntryLongerThanWhatIsLeftThrows() {
        var data = Fixtures.image(bodySize: 16)
        let entryLengthOffset = McuMgrImageHeader.MIN_SIZE + 16 + 4 + 2
        data.replaceSubrange(entryLengthOffset..<entryLengthOffset + 2, with: [0xFF, 0x00])

        assertInsufficientData(data)
    }

    func testTruncatedTlvEntryThrows() {
        assertInsufficientData(Fixtures.image().dropLast(8))
    }

    private func assertInsufficientData(_ data: Data, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertThrowsError(try McuMgrImage(data: Data(data)), file: file, line: line) { error in
            guard case McuMgrImageParseError.insufficientData = error else {
                return XCTFail("unexpected error \(error)", file: file, line: line)
            }
        }
    }
}
