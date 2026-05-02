# StudIATaskWidgets

Extensió de WidgetKit que proporciona widgets per a la pantalla d'inici i la pantalla de bloqueig d'iOS, i la Live Activity del temporitzador Pomodoro.

## Fitxers

| Fitxer | Component | Descripció |
|--------|-----------|-----------|
| `StudIATaskWidgetsBundle.swift` | `StudIATaskWidgetsBundle` | Punt d'entrada de l'extensió (`@main`). Agrupa tots els widgets: `StudIAWidget` i `PomodoroLiveActivityWidget`. |
| `StudIAWidget.swift` | `StudIAWidget` | Widget de mida mitjana per a la pantalla d'inici. Mostra les sessions del dia, la ratxa d'estudi, el pròxim examen i el nombre d'assignatures. Es refresca cada 30 minuts. |
| `StudIATaskWidgets.swift` | Widget per defecte | Widget generat per Xcode, adaptat per a la configuració bàsica del target. |
| `PomodoroLiveActivityWidget.swift` | `PomodoroLiveActivityWidget` | Live Activity per al temporitzador Pomodoro: mostra el temps restant i la sessió activa a la Dynamic Island i a la pantalla de bloqueig. |
| `StudIATaskWidgetsLiveActivity.swift` | `StudIATaskWidgetsLiveActivity` | Implementació de la vista de la Live Activity amb `ActivityKit`. |
| `StudIATaskWidgetsControl.swift` | Widget de control | Control de Centre de Control per a accions ràpides. |
| `AppIntent.swift` | `AppIntents` | Intents d'aplicació per a les accions interactives del widget. |

## Comunicació amb l'app principal via App Groups

El widget no pot accedir directament a CoreData. Les dades es comparteixen a través de `UserDefaults` amb el grup d'aplicació `group.studiatask.shared`:

| Clau | Contingut |
|------|-----------|
| `widget_today_sessions` | Nombre de sessions d'estudi del dia |
| `widget_today_done` | Nombre de sessions completades avui |
| `widget_streak` | Ratxa d'estudi actual en dies |
| `widget_next_exam_name` | Nom del pròxim examen |
| `widget_next_exam_days` | Dies fins al pròxim examen |
| `widget_subject_count` | Nombre total d'assignatures |

L'app principal actualitza aquestes claus via `SharedDataService` (a `StudIATask/Services/`) cada vegada que l'assistent modifica dades o en cada llançament de l'app.

## Actualització del timeline

`StudIAWidgetProvider` retorna una `Timeline` amb una entrada cada 30 minuts. A més, quan l'app modifica dades, crida `WidgetCenter.shared.reloadAllTimelines()` per forçar un refresc immediat.

## Requisit de configuració

Cal afegir la capacitat **App Groups** amb l'identificador `group.studiatask.shared` tant al target `StudIATask` com al target `StudIATaskWidgets` des de **Signing & Capabilities** a Xcode.
