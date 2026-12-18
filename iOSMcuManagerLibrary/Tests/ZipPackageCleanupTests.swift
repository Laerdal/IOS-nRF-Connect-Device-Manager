import XCTest
@testable import iOSMcuManagerLibrary

/// Laerdal/Laerdal.McuMgr#273: the folder a zip package gets extracted into must not outlive the parsing, whether it succeeds or not.
final class ZipPackageCleanupTests: XCTestCase {

    func testNoExtractionFolderIsLeftBehindAfterAPackageIsParsed() throws {
        let image = Fixtures.image()
        let zipURL = try Fixtures.zipPackage(
            manifest: Fixtures.manifest([Fixtures.manifestEntry(file: "app.bin", size: image.count)]),
            files: ["app.bin": image]
        )
        let foldersBefore = Fixtures.extractionFoldersInCaches()

        _ = try McuMgrPackage(from: zipURL)

        XCTAssertEqual(Fixtures.extractionFoldersInCaches().subtracting(foldersBefore), [])
    }

    func testNoExtractionFolderIsLeftBehindWhenParsingAPackageFails() throws {
        let zipURL = try Fixtures.zipPackage(
            manifest: Fixtures.manifest([Fixtures.manifestEntry(file: "missing.bin", size: 1)]),
            files: ["other.bin": Fixtures.image()]
        )
        let foldersBefore = Fixtures.extractionFoldersInCaches()

        XCTAssertThrowsError(try McuMgrPackage(from: zipURL))

        XCTAssertEqual(Fixtures.extractionFoldersInCaches().subtracting(foldersBefore), [])
    }
}
