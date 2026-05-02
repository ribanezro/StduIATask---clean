# AI/Services

Conté tota la lògica de negoci de la capa d'IA: el servei de xat principal, les integracions amb serveis externs (calendari, notificacions) i els sistemes de memòria i dades compartides.

## Fitxers

| Fitxer | Classe | Responsabilitat |
|--------|--------|----------------|
| `ChatService.swift` | `ChatService` | Gestiona la sessió de FoundationModels, l'historial persistent de missatges, la detecció d'idioma per missatge, el resum automàtic de conversa i la coordinació de totes les eines de l'assistent |
| `CalendarService.swift` | `CalendarService` | Accedeix a Apple Calendar via EventKit per llegir esdeveniments del dia i crear-ne de nous associats a sessions d'estudi |
| `NotificationService.swift` | `NotificationService` | Programa i cancel·la recordatoris locals via `UNUserNotificationCenter` per a cada sessió d'estudi futura (30 min abans i a l'inici) |
| `UserPreferencesMemory.swift` | `UserPreferencesMemory` | Detecta i desa preferències de l'usuari (horaris preferits, dificultat, estil d'estudi) extretes de la conversa natural, persistides a `UserDefaults` |
| `NotificationManager.swift` | `NotificationManager` | Capa auxiliar de gestió d'autoritzacions i configuració de categories de notificació |

## Protocol Tool i registre d'eines

Les eines de l'assistent (a `AI/Tools/`) implementen el protocol `Tool` de FoundationModels. Es registren a `ChatService.setupSession()` passant-les a l'array `tools:` del constructor de `LanguageModelSession`:

```swift
let session = LanguageModelSession(tools: [
    SubjectTool(), TaskTool(), ExamTool(),
    StudySessionTool(), ScheduleGeneratorTool(),
    BlockedTimeTool(), HolidayTool(),
    CalendarTool(), NotificationTool()
])
```

Quan el model decideix cridar una eina, FoundationModels deserialitza automàticament els arguments i invoca `call(arguments:)`.

## Permisos en temps d'execució

- **CalendarService** requereix el permís `NSCalendarsFullAccessUsageDescription`. La sol·licitud es fa a `setupSession()` via `await CalendarService.shared.requestAccess()`.
- **NotificationService** requereix `NSUserNotificationsUsageDescription`. La sol·licitud es fa a `init()` de `ChatService` via `await NotificationService.shared.requestPermission()`.

Ambdós permisos s'han d'afegir a `Info.plist` amb les descripcions corresponents en català, castellà i anglès.
