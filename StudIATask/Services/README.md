# Services

Conté serveis generals de l'aplicació que no pertanyen a la capa d'IA però que donen suport a funcionalitats transversals.

## Fitxers

| Fitxer | Classe | Responsabilitat |
|--------|--------|----------------|
| `ScheduleChangeDetector.swift` | `ScheduleChangeDetector` | Detecta canvis significatius a l'horari generat (sessions noves, modificades o eliminades) i publica notificacions `NotificationCenter` perquè les vistes es recarreguin |
| `SharedDataService.swift` | `SharedDataService` | Llegeix les dades actuals (sessions del dia, ratxa, pròxim examen, nombre d'assignatures) i les escriu a `UserDefaults(suiteName: "group.studiatask.shared")` perquè el widget de pantalla d'inici les pugui llegir sense accés directe a CoreData |

## SharedDataService i el widget

`SharedDataService` és un singleton `@MainActor` que s'invoca des de `ChatService` i des de `StudIATaskApp` en cada llançament de l'app. Escriu les claus:

| Clau UserDefaults | Contingut |
|-------------------|-----------|
| `widget_today_sessions` | Nombre de sessions d'estudi del dia |
| `widget_today_done` | Nombre de sessions completades avui |
| `widget_streak` | Ratxa d'estudi actual en dies |
| `widget_next_exam_name` | Nom del pròxim examen |
| `widget_next_exam_days` | Dies fins al pròxim examen |
| `widget_subject_count` | Nombre total d'assignatures |

Després d'escriure, crida `WidgetCenter.shared.reloadAllTimelines()` perquè el widget es refresqui immediatament.
