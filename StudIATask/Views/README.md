# Views

Conté totes les vistes SwiftUI de l'aplicació, organitzades per funcionalitat en subcarpetes. La navegació principal es gestiona des de `ContentView` amb un `TabView` de cinc pestanyes.

## Fitxers a l'arrel

| Fitxer | Vista | Descripció |
|--------|-------|-----------|
| `RootView.swift` | `RootView` | Punt d'entrada: mostra `SplashView` si és el primer llançament, o `ContentView` si l'usuari ja té compte |
| `ContentView.swift` | `ContentView` | `TabView` principal amb les cinc pestanyes: Inici, Assignatures, Tasques, Calendari i Perfil |
| `HomeView.swift` | `HomeView` | Pantalla d'inici: sessions del dia, pròxim examen, accés ràpid a l'assistent i resum de ratxa |
| `CalendarView.swift` | `CalendarView` | Calendari mensual interactiu amb les sessions d'estudi per dia |
| `WeeklyScheduleView.swift` | `WeeklyScheduleView` | Vista setmanal de l'horari generat amb detall per franja horària |
| `StatsView.swift` | `StatsView` | Estadístiques d'estudi: ratxa, hores per assignatura, gràfics de progrés |
| `PomodoroView.swift` | `PomodoroView` | Temporitzador Pomodoro amb Live Activity |
| `AIChatView.swift` | `AIChatView` | Contenidor de `ChatView` per a la navegació des del `TabView` |
| `AddHubView.swift` | `AddHubView` | Menú d'accés ràpid per afegir assignatures, tasques, exàmens o blocs de temps |

## Subcarpetes

| Carpeta | Contingut |
|---------|-----------|
| `AddViews/` | Formularis per afegir blocs de temps i vacances |
| `Exams/` | Vistes de gestió d'exàmens |
| `Start/` | Pantalla de presentació (splash / onboarding) |
| `Subjects/` | Vistes d'assignatures |
| `Tasks/` | Vistes de tasques |
| `Users/` | Vistes de perfil i preferències |
| `Utils/` | Components reutilitzables i sistema de disseny |

## Arquitectura de navegació

- **Pestanya Assignatures**: `SubjectsHubView` → `SubjectDetailView` (fullScreenCover)
- **Pestanya Tasques**: `TasksView` → `TaskDetailView` (NavigationStack push)
- **Pestanya Calendari**: `CalendarView` ↔ `WeeklyScheduleView` (sheet)
- **Pestanya Perfil**: `UserProfileView` → `EditProfileView`, `PreferencesView`, `StudySchedulePreferencesView`

## Nota sobre reactivitat

Les vistes que mostren dades que poden ser modificades per l'assistent de xat escolten la notificació `.studiaDataDidChange` via `.onReceive` i recarreguen les dades del ViewModel corresponent quan es rep.
