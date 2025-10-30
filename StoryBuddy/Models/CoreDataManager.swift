//
//  CoreDataManager.swift
//  StoryBuddy
//
//  CoreData persistence layer for local story storage
//

import Foundation
import CoreData

class CoreDataManager {
    static let shared = CoreDataManager()

    private init() {}

    // MARK: - Core Data Stack
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "StoryBuddy")
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Unable to load persistent stores: \(error)")
            }
        }
        return container
    }()

    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }

    // MARK: - Save Context
    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }

    // MARK: - Story Persistence
    func saveStory(_ story: Story) {
        // Encode story to JSON
        let encoder = JSONEncoder()
        guard let storyData = try? encoder.encode(story) else {
            print("Failed to encode story")
            return
        }

        // Check if story already exists
        let fetchRequest: NSFetchRequest<StoryEntity> = StoryEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", story.id.uuidString)

        do {
            let results = try context.fetch(fetchRequest)
            let entity: StoryEntity

            if let existingEntity = results.first {
                entity = existingEntity
            } else {
                entity = StoryEntity(context: context)
                entity.id = story.id.uuidString
                entity.createdAt = story.createdAt
            }

            entity.title = story.title
            entity.authorName = story.authorName
            entity.lastModifiedAt = story.lastModifiedAt
            entity.isComplete = story.isComplete
            entity.completedAt = story.completedAt
            entity.storyData = storyData

            saveContext()
        } catch {
            print("Failed to save story: \(error)")
        }
    }

    func loadStory() -> Story? {
        let fetchRequest: NSFetchRequest<StoryEntity> = StoryEntity.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "lastModifiedAt", ascending: false)]
        fetchRequest.fetchLimit = 1

        do {
            let results = try context.fetch(fetchRequest)
            guard let entity = results.first,
                  let storyData = entity.storyData else {
                return nil
            }

            let decoder = JSONDecoder()
            return try decoder.decode(Story.self, from: storyData)
        } catch {
            print("Failed to load story: \(error)")
            return nil
        }
    }

    func deleteStory(_ story: Story) {
        let fetchRequest: NSFetchRequest<StoryEntity> = StoryEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", story.id.uuidString)

        do {
            let results = try context.fetch(fetchRequest)
            for entity in results {
                context.delete(entity)
            }
            saveContext()
        } catch {
            print("Failed to delete story: \(error)")
        }
    }

    func hasExistingStory() -> Bool {
        let fetchRequest: NSFetchRequest<StoryEntity> = StoryEntity.fetchRequest()
        fetchRequest.fetchLimit = 1

        do {
            let count = try context.count(for: fetchRequest)
            return count > 0
        } catch {
            return false
        }
    }

    // MARK: - Image Persistence
    func saveImage(_ image: UIImage, withId id: UUID) -> String? {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }

        let filename = "\(id.uuidString).jpg"
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let imagePath = documentsPath.appendingPathComponent(filename)

        do {
            try imageData.write(to: imagePath)
            return imagePath.path
        } catch {
            print("Failed to save image: \(error)")
            return nil
        }
    }

    func loadImage(fromPath path: String) -> UIImage? {
        guard let imageData = try? Data(contentsOf: URL(fileURLWithPath: path)) else {
            return nil
        }
        return UIImage(data: imageData)
    }

    func deleteImage(atPath path: String) {
        let fileURL = URL(fileURLWithPath: path)
        try? FileManager.default.removeItem(at: fileURL)
    }
}

// MARK: - Core Data Entity (to be defined in .xcdatamodeld)
/*
 Create StoryEntity in Core Data model with attributes:
 - id: String
 - title: String?
 - authorName: String?
 - createdAt: Date
 - lastModifiedAt: Date
 - isComplete: Bool
 - completedAt: Date?
 - storyData: Binary Data (stores encoded Story struct)
 */

// Placeholder entity class (will be auto-generated by Xcode)
@objc(StoryEntity)
public class StoryEntity: NSManagedObject {
    @NSManaged public var id: String?
    @NSManaged public var title: String?
    @NSManaged public var authorName: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var lastModifiedAt: Date?
    @NSManaged public var isComplete: Bool
    @NSManaged public var completedAt: Date?
    @NSManaged public var storyData: Data?
}

extension StoryEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<StoryEntity> {
        return NSFetchRequest<StoryEntity>(entityName: "StoryEntity")
    }
}
