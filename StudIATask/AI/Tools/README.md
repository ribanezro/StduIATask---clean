# AI/Tools

Conté les eines que l'assistent StudIA pot invocar durant una conversa. Cada eina implementa el protocol `Tool` del framework Apple FoundationModels i exposa una o més accions sobre les dades de l'aplicació.

## Eines disponibles

| Fitxer | Nom de l'eina | Accions principals |
|--------|--------------|-------------------|
| `SubjectTool.swift` | `subjectTool` | Crear, llistar i eliminar assignatures |
| `TaskTool.swift` | `taskTool` | Crear, llistar, actualitzar i eliminar tasques |
| `ExamTool.swift` | `examTool` | Crear, llistar i eliminar exàmens |
| `StudySessionTool.swift` | `studySessionTool` | Llistar sessions, marcar com a completada/cancel·lada |
| `ScheduleGeneratorTool.swift` | `scheduleGeneratorTool` | Generar un nou horari d'estudi amb l'algorisme actiu |
| `BlockedTimeTool.swift` | `blockedTimeTool` | Afegir i eliminar blocs de temps no disponibles |
| `HolidayTool.swift` | `holidayTool` | Afegir i eliminar dies festius o de vacances |
| `CalendarTool.swift` | `calendarTool` | Llegir esdeveniments del calendari del dispositiu i crear-ne de nous |
| `NotificationTool.swift` | `notificationTool` | Programar i cancel·lar recordatoris de sessions d'estudi |

## Notificació de canvis de dades

Quan una eina modifica dades (crea, actualitza o elimina entitats), publica una notificació `NotificationCenter`:

```swift
NotificationCenter.default.post(
    name: .studiaDataDidChange,
    object: nil,
    userInfo: ["entity": "subjectTool"]
)
```

Les vistes de SwiftUI escolten aquesta notificació amb `.onReceive` i recarreguen les dades automàticament sense necessitat de polling.

## Estructura d'una eina

```swift
struct SubjectTool: Tool {
    let name = "subjectTool"
    let description = "..."

    @Generable
    struct Arguments { ... }

    func call(arguments: Arguments) async throws -> ToolOutput {
        // Accés als repositoris CoreData via MainActor
        // Publicació de notificació de canvi
        return ToolOutput("Resultat en text pla")
    }
}
```
