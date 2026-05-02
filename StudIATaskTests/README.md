# StudIATaskTests

Conté els tests unitaris de StudIATask. S'executen amb **Command+U** a Xcode o amb `xcodebuild test`.

## Fitxers

| Fitxer | Suite de tests | Cobertura |
|--------|---------------|-----------|
| `StudIATaskTests.swift` | `StudIATaskTests` | Tests generals de repositoris CoreData: operacions CRUD de `SubjectRepository`, `TaskRepository`, `ExamRepository` i `StudySessionRepository` |
| `BasicSchedulerTests.swift` | `BasicSchedulerTests` | Verifica que `BasicScheduler` genera sessions dins dels blocs de disponibilitat, respecta els blocs bloquejats i no crea sessions en dies festius |
| `IntelligentSchedulerTests.swift` | `IntelligentSchedulerTests` | Comprova que `IntelligentScheduler` prioritza correctament per data límit i dificultat, i que les sessions no se superposen |
| `BanditSchedulerTests.swift` | `BanditSchedulerTests` | Valida la lògica de puntuació i actualització de l'algorisme bandit amb historial simulat de sessions completades i cancel·lades |
| `StudySchedulerAlgorithmTests.swift` | `StudySchedulerAlgorithmTests` | Tests del protocol base `StudyScheduleAlgorithm` i del càlcul de la ratxa d'estudi a partir de `DailyStatEntity` |

## Configuració

Els tests de repositori usen un `NSPersistentContainer` en memòria (`NSInMemoryStoreType`) per aïllar les proves de la base de dades de producció:

```swift
let container = NSPersistentContainer(name: "StudIATaskModel")
let description = NSPersistentStoreDescription()
description.type = NSInMemoryStoreType
container.persistentStoreDescriptions = [description]
container.loadPersistentStores { _, _ in }
```

## Cobertura

Els tests cobreixen:
- Operacions CRUD dels repositoris CoreData
- Validació d'entrades de les eines de IA
- Lògica de generació d'horaris dels tres algorismes deterministes
- Càlcul de la ratxa d'estudi
