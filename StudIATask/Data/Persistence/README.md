# Data/Persistence

Conté la configuració del stack CoreData de l'aplicació.

## Fitxers

| Fitxer | Classe | Descripció |
|--------|--------|-----------|
| `PersistenceController.swift` | `PersistenceController` | Singleton que inicialitza l'`NSPersistentContainer` amb el model `StudIATaskModel`. Exposa `shared` per a l'ús en producció i `preview` (amb dades d'exemple en memòria) per a les previews de SwiftUI. |

## Ús

```swift
// Injecció del context a l'entorn SwiftUI
.environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
```

El `viewContext` és el context principal i s'usa per a totes les operacions de lectura i escriptura des del fil principal. No s'usen contexts en background per simplicitat.
