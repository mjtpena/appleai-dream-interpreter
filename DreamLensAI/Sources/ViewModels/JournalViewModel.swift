import Foundation
import CoreData

@MainActor
class JournalViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var selectedEmotion: DreamEmotion? = nil

    func fetchEntries(context: NSManagedObjectContext) -> [DreamEntry] {
        let request = DreamEntry.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DreamEntry.date, ascending: false)]

        var predicates: [NSPredicate] = []
        if !searchText.isEmpty {
            predicates.append(NSPredicate(format: "content CONTAINS[cd] %@ OR title CONTAINS[cd] %@", searchText, searchText))
        }
        if let emotion = selectedEmotion {
            predicates.append(NSPredicate(format: "emotionTag == %@", emotion.rawValue))
        }
        if !predicates.isEmpty {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }
        return (try? context.fetch(request)) ?? []
    }
}
