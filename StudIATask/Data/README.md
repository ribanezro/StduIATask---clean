# Data

Capa de persistència de StudIATask. Conté la configuració del stack CoreData i els repositoris que abstrauen totes les operacions d'accés a la base de dades.

## Subcarpetes

| Carpeta | Contingut |
|---------|-----------|
| `Persistence/` | Configuració de l'`NSPersistentContainer` i singleton `PersistenceController` |
| `Repositories/` | Un repositori per entitat CoreData, amb operacions CRUD i consultes específiques |

## Principis de disseny

- Els repositoris són la **única** via d'accés a CoreData des de la resta de l'aplicació; cap ViewModel ni eina accedeix directament al `NSManagedObjectContext`.
- Totes les operacions que modifiquen dades es fan al `viewContext` al fil principal (`@MainActor`).
- Les consultes retornen entitats `NSManagedObject` directament; la transformació a models de vista és responsabilitat del ViewModel.
- El model de dades es defineix al fitxer `StudIATaskModel.xcdatamodeld` a l'arrel de `StudIATask/`.
