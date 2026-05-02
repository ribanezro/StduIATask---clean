# ViewModels

Conté els ViewModels de l'arquitectura MVVM. Cada ViewModel encapsula l'estat i la lògica de presentació d'una o més vistes, delegant l'accés a dades als repositoris de `Data/Repositories/`.

## Fitxers

| Fitxer | ViewModel | Vista principal associada |
|--------|-----------|--------------------------|
| `SubjectViewModel.swift` | `SubjectViewModel` | `SubjectsHubView`, `SubjectDetailView` |
| `TaskViewModel.swift` | `TaskViewModel` | `TasksView`, `TaskDetailView` |
| `ExamViewModel.swift` | `ExamViewModel` | Vistes d'exàmens dins de `WeeklyScheduleView` |
| `StudySessionViewModel.swift` | `StudySessionViewModel` | `CalendarView`, `WeeklyScheduleView` |
| `ScheduleGeneratorViewModel.swift` | `ScheduleGeneratorViewModel` | Generació d'horaris (ScheduleGeneratorTool, HomeView) |
| `PomodoroViewModel.swift` | `PomodoroViewModel` | `PomodoroView` |
| `StatsViewModel.swift` | `StatsViewModel` | `StatsView` |
| `SessionViewModel.swift` | `SessionViewModel` | Estat global de sessió (usuari autenticat, primer llançament) |
| `UserViewModel.swift` | `UserViewModel` | `UserProfileView`, `EditProfileView` |
| `BlockedTimeViewModel.swift` | `BlockedTimeViewModel` | `AddStudyBlockView`, matriu de disponibilitat |
| `HolidayViewModel.swift` | `HolidayViewModel` | `AddVacationView` |

## Convenció

- Tots els ViewModels s'anotan amb `@Observable` (Swift Observation) o `ObservableObject` (SwiftUI legacy) i exposen propietats publicades per als estats de càrrega (`isLoading`), d'error (`error`) i de dades.
- Les operacions asíncrones s'executen dins de `Task { }` al fil principal.
- Els ViewModels no contenen lògica de presentació visual (colors, fonts, strings localitzats); aquesta responsabilitat és de la vista.
