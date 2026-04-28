import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentCloudKitContainer

    init(inMemory: Bool = false) {
        container = NSPersistentCloudKitContainer(name: "DreamLensAI")
        let isTesting = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
            || CommandLine.arguments.contains("--uitesting")
        if inMemory || isTesting {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        } else {
            #if !targetEnvironment(simulator)
            if let storeDescription = container.persistentStoreDescriptions.first {
                storeDescription.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(
                    containerIdentifier: "iCloud.com.appleai.dreamlens"
                )
                storeDescription.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
            }
            #endif
        }
        container.loadPersistentStores { _, error in
            if let error { print("Core Data store error (non-fatal): \(error)") }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let ctx = controller.container.viewContext
        let entry = DreamEntry(context: ctx)
        entry.id = UUID()
        entry.date = Date()
        entry.content = "I was flying over a city made of clouds..."
        entry.emotionTag = "joy"
        entry.isLucid = true
        entry.title = "Flying Over the Cloud City"
        try? ctx.save()
        return controller
    }()
}
