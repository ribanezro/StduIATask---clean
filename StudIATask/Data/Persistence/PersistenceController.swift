import CoreData

// MARK: - PersistenceController

class PersistenceController {

    static let shared = PersistenceController()

    let container: NSPersistentCloudKitContainer

    private var storesLoaded = false
    private var storeLoadError: Error?

    // MARK: - Inicialització

    init(inMemory: Bool = false) {
        container = NSPersistentCloudKitContainer(name: "StudIATaskModel")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        } else {
            configureCloudKit()
        }

        container.loadPersistentStores { [weak self] _, error in
            if let error = error as NSError? {
                self?.storeLoadError = error
                self?.storesLoaded = false
                #if DEBUG
                fatalError("CoreData load failed: \(error)")
                #endif
            } else {
                self?.storesLoaded = true
                self?.storeLoadError = nil
            }
        }

        let context = container.viewContext
        context.automaticallyMergesChangesFromParent = true
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        context.transactionAuthor = "com.studiatask.app"
        if !inMemory { context.name = "viewContext" }
    }

    private func configureCloudKit() {
        guard let description = container.persistentStoreDescriptions.first else { return }

        #if !DEBUG
        description.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(
            containerIdentifier: "iCloud.com.studiatask"
        )
        #else
        description.cloudKitContainerOptions = nil
        #endif

        description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        description.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
    }

    // MARK: - Operacions

    func awaitStoreLoaded() async {
        if storesLoaded { return }
        var attempts = 0
        while !storesLoaded && attempts < 50 {
            try? await Task.sleep(nanoseconds: 100_000_000)
            attempts += 1
        }
    }

    func save() {
        let context = container.viewContext
        guard storesLoaded, context.hasChanges else { return }
        try? context.save()
    }

    func delete(_ object: NSManagedObject) {
        guard storesLoaded else { return }
        container.viewContext.delete(object)
        save()
    }

    func newBackgroundContext() -> NSManagedObjectContext {
        let context = container.newBackgroundContext()
        context.automaticallyMergesChangesFromParent = true
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }

    // MARK: - Propietats derivades

    var viewContext: NSManagedObjectContext { container.viewContext }
    var isReady: Bool { storesLoaded && storeLoadError == nil }
    var loadError: Error? { storeLoadError }

    #if DEBUG
    func resetAllData() {
        let entities = ["UserEntity", "SubjectEntity", "ExamEntity", "TaskEntity",
                        "StudySessionEntity", "DailyStatEntity"]
        for entityName in entities {
            let fetchRequest  = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            try! container.viewContext.execute(deleteRequest)
        }
        save()
    }
    #endif
}

// MARK: - Preview

extension PersistenceController {
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let context    = controller.container.viewContext

        let user = UserEntity(context: context)
        user.id = UUID()
        user.name = "Joan Garcia"
        user.email = "joan@example.com"
        user.university = "UPC"
        user.degree = "bachelor"
        user.language = "ca"
        user.darkMode = false
        user.notificationsEnabled = true
        user.hoursStudiedTotal = 150.0
        user.avgGrade = 7.5
        user.createdAt = Date()
        user.updatedAt = Date()

        let subject = SubjectEntity(context: context)
        subject.id = UUID()
        subject.name = "Matemàtiques"
        subject.colorHex = "#FF6B35"
        subject.teacher = "Dr. Garcia"
        subject.semester = "1r Semestre"
        subject.courseYear = 1
        subject.createdAt = Date()
        subject.hoursStudied = 12.5

        try! context.save()
        return controller
    }()
}
