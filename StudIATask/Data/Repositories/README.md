# Data/Repositories

Conté un repositori per a cada entitat CoreData. Els repositoris encapsulen totes les operacions CRUD i les consultes específiques, oferint una API neta als ViewModels i les eines de IA.

## Repositoris

| Fitxer | Repositori | Entitat gestionada |
|--------|-----------|-------------------|
| `SubjectRepository.swift` | `SubjectRepository` | `SubjectEntity` — assignatures amb nom, professor, semestre, color i hores estudides |
| `TaskRepository.swift` | `TaskRepository` | `TaskEntity` — tasques amb títol, data límit, dificultat, estat i assignatura associada |
| `ExamRepository.swift` | `ExamRepository` | `ExamEntity` — exàmens amb data, durada, tipus i assignatura associada |
| `StudySessionRepository.swift` | `StudySessionRepository` | `StudySessionEntity` — sessions d'estudi amb franja horària, estat i sessió associada |
| `BlockedTImeRepository.swift` | `BlockedTimeRepository` | `BlockedTimeEntity` — franges horàries bloquejades (classes, feina, etc.) |
| `HolidayRepository.swift` | `HolidayRepository` | `HolidayEntity` — dies festius o de vacances |
| `DailyStatRepository.swift` | `DailyStatRepository` | `DailyStatEntity` — estadístiques diàries d'estudi per al càlcul de la ratxa |
| `UserRepository.swift` | `UserRepository` | `UserEntity` — perfil únic de l'usuari amb preferències i disponibilitat setmanal |

## Patró d'implementació

Cada repositori és una classe (o struct) que rep el `NSManagedObjectContext` via injecció o accedeix a `PersistenceController.shared.container.viewContext`. Les operacions de mutació criden `context.save()` i propagen l'error al cridador.

```swift
func create(name: String, colorHex: String) throws -> SubjectEntity {
    let entity = SubjectEntity(context: context)
    entity.id = UUID()
    entity.name = name
    entity.colorHex = colorHex
    try context.save()
    return entity
}
```
