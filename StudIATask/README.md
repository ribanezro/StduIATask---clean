# StudIATask (target principal)

Arrel del target principal de l'aplicació. Conté el punt d'entrada, la gestió d'idioma, els recursos localitzats, el model CoreData i totes les capes de l'arquitectura MVVM.

## Fitxers a l'arrel

| Fitxer / Recurs | Descripció |
|-----------------|-----------|
| `StudIATaskApp.swift` | Punt d'entrada (`@main`). Inicialitza i injecta a l'entorn els `@StateObject` globals: `SessionViewModel`, `StudySessionViewModel`, `StudIATaskTheme`, `LanguageStore`, `AppState` i `ScheduleChangeDetector` |
| `AppLanguage.swift` | Enum `AppLanguage` amb els tres idiomes suportats (`.ca`, `.es`, `.en`). Inclou extensions per convertir entre `AppLanguage` i `UserEntity.Language` |
| `LanguageStore.swift` | `ObservableObject` que persisteix l'idioma escollit a `UserDefaults` i exposa l'objecte `Strings` corresponent |
| `Strings.swift` | Totes les cadenes de text de l'aplicació agrupades per secció (`MARK`). Cada propietat retorna la cadena adequada per a l'idioma actiu sense necessitat de fitxers `.strings` en temps d'execució |
| `StudIATask.entitlements` | Drets de l'app: grup d'aplicació (`group.studiatask.shared`) compartit amb el widget, i accés a iCloud si escau |
| `StudIATaskModel.xcdatamodeld` | Model de dades CoreData amb totes les entitats de l'aplicació |
| `Info.plist` | Metadades del bundle, permisos i configuració de localització |
| `ICONO.icon` | Arxiu d'icona de l'aplicació |

## Recursos localitzats

| Carpeta | Idioma |
|---------|--------|
| `ca.lproj/` | Català (idioma per defecte) |
| `es.lproj/` | Castellà |
| `en.lproj/` | Anglès |

Cada carpeta conté `Localizable.strings` per a les cadenes que requereixen localització estàtica (p. ex. permisos del sistema). La majoria de cadenes de la UI es gestionen directament des de `Strings.swift` via `LanguageStore`.

## Assets

| Recurs | Contingut |
|--------|-----------|
| `Assets.xcassets/` | Colors (`AccentColor`) i imatges de l'aplicació (logotip de Google per al botó d'inici de sessió) |

## Subcarpetes (capes MVVM)

| Carpeta | Capa | Contingut |
|---------|------|-----------|
| `Models/` | Model | Entitats CoreData generades i extensions amb lògica de negoci |
| `Data/` | Persistència | Stack CoreData (`PersistenceController`) i repositoris CRUD |
| `ViewModels/` | ViewModel | ViewModels `@Observable` / `ObservableObject` per a cada funcionalitat |
| `Views/` | Vista | Totes les vistes SwiftUI, organitzades per funcionalitat |
| `Services/` | Serveis | Serveis transversals (detector de canvis d'horari, dades compartides amb el widget) |
| `AI/` | Intel·ligència Artificial | Algorismes, models, serveis i eines de l'assistent StudIA |

## Gestió d'idioma

L'idioma actiu es guarda a `UserDefaults` per `LanguageStore` i es propaga a tota la jerarquia de vistes com a `@EnvironmentObject`. Quan l'usuari canvia d'idioma des de `PreferencesView`, `LanguageStore.current` s'actualitza i SwiftUI reconstrueix les vistes automàticament amb les cadenes del nou idioma.

## Arquitectura global

```
StudIATaskApp
├── RootView          ← primer llançament o usuari ja registrat
│   └── ContentView   ← TabView de cinc pestanyes
├── EnvironmentObjects injectats a tota l'app:
│   ├── SessionViewModel        (autenticació i sessió d'usuari)
│   ├── StudySessionViewModel   (sessions d'estudi globals)
│   ├── StudIATaskTheme         (tema visual)
│   ├── LanguageStore           (idioma i cadenes)
│   ├── ScheduleChangeDetector  (notificacions de canvi d'horari)
│   └── AppState                (estat global de navegació)
```
