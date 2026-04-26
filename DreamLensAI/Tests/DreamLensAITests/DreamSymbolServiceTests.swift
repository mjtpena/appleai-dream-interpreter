import XCTest
@testable import DreamLensAI

final class DreamSymbolServiceTests: XCTestCase {
    func testSymbolsLoad() {
        let service = DreamSymbolService.shared
        XCTAssertGreaterThan(service.symbols.count, 0, "Should have symbols loaded")
    }

    func testSearchFindsResults() {
        let service = DreamSymbolService.shared
        let results = service.search("water")
        XCTAssertFalse(results.isEmpty)
    }

    func testSearchEmpty() {
        let service = DreamSymbolService.shared
        let results = service.search("")
        XCTAssertEqual(results.count, service.symbols.count)
    }

    func testCategoryFilter() {
        let service = DreamSymbolService.shared
        let animals = service.symbols(for: .animals)
        XCTAssertTrue(animals.allSatisfy { $0.category == .animals })
    }
}
