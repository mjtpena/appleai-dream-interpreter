import XCTest
import CoreData
@testable import DreamLensAI

final class DreamEntryViewModelTests: XCTestCase {
    var context: NSManagedObjectContext!

    override func setUpWithError() throws {
        context = PersistenceController(inMemory: true).container.viewContext
    }

    func testCanInterpretShortText() async {
        let vm = await MainActor.run { DreamEntryViewModel(context: context) }
        await MainActor.run { vm.content = "short" }
        let canInterpret = await MainActor.run { vm.canInterpret }
        XCTAssertFalse(canInterpret)
    }

    func testCanInterpretLongText() async {
        let vm = await MainActor.run { DreamEntryViewModel(context: context) }
        await MainActor.run { vm.content = String(repeating: "a", count: 25) }
        let canInterpret = await MainActor.run { vm.canInterpret }
        XCTAssertTrue(canInterpret)
    }
}
