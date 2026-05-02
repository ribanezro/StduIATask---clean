# StudIATask

StudIATask és una aplicació iOS per a la planificació intel·ligent de l'estudi, construïda amb SwiftUI i el framework Apple Foundation Models. L'app genera horaris d'estudi personalitzats a partir de les tasques, exàmens i disponibilitat de l'usuari, gestiona assignatures, tasques i exàmens, i incorpora un assistent de xat intel·ligent anomenat StudIA que permet interactuar en llenguatge natural per crear elements, consultar l'horari i rebre consells d'estudi.

# Requisits del sistema

- Xcode 16 o superior
- iOS 18 o superior (al dispositiu físic)
- macOS Sonoma o superior (a l'ordinador de desenvolupament)
- Compte de desenvolupador d'Apple per executar al dispositiu real
- Framework Apple Foundation Models disponible únicament en dispositius amb Apple Intelligence activat

# Com executar el projecte

1. Clona el repositori amb `git clone <url-del-repositori>`
2. Obre `StudIATask.xcodeproj` amb Xcode
3. Selecciona l'esquema `StudIATask` al selector d'esquemes
4. Ves a **Signing & Capabilities** i assigna el teu compte de desenvolupador Apple al camp **Team**
5. Connecta un iPhone real amb iOS 18 o superior i Apple Intelligence activat, ja que Foundation Models no funciona al simulador
6. Selecciona el dispositiu connectat com a destinació d'execució
7. Prem **Command+R** per compilar i executar

**Nota:** Les funcionalitats d'IA, incloent l'assistent de xat StudIA i la generació automàtica d'horaris, requereixen un dispositiu real amb Apple Intelligence i no funcionaran al simulador d'iOS.

# Configuració manual a Xcode

Abans de compilar cal fer els passos següents manualment a Xcode:

- Afegir la capacitat **App Groups** amb l'identificador `group.studiatask.shared` tant al target principal `StudIATask` com al target `StudIATaskWidgets`
- Afegir la clau `NSCalendarsFullAccessUsageDescription` a `Info.plist` amb el valor: *"StudIATask necessita accés al calendari per mostrar els teus esdeveniments i crear sessions d'estudi sincronitzades."*
- Afegir la clau `NSUserNotificationsUsageDescription` a `Info.plist` amb el valor: *"StudIATask necessita enviar notificacions per recordar-te les sessions d'estudi programades."*
- Confirmar que l'extensió WidgetKit `StudIATaskWidgets` és afegida i enllaçada correctament als **Targets** del projecte

# Arquitectura del projecte

- **Vistes SwiftUI** a la carpeta `Views/`, organitzades per funcionalitat
- **Lògica de negoci i eines de IA** a `AI/Services/` i `AI/Tools/`
- **Repositoris CoreData** a `Data/Repositories/`, que abstracten l'accés a la base de dades
- **Servei de xat** a `AI/Services/ChatService.swift`, que utilitza `LanguageModelSession` d'Apple Foundation Models
- **Extensió de widget** a `StudIATaskWidgets/`, que llegeix dades compartides via `UserDefaults` amb el grup d'aplicació

# Funcionalitats principals

- Gestió d'assignatures, tasques i exàmens
- Generació automàtica d'horaris d'estudi amb IA
- Assistent de xat intel·ligent StudIA en català, castellà i anglès
- Integració amb Apple Calendar via EventKit
- Notificacions intel·ligents per a sessions d'estudi
- Widget per a la pantalla d'inici amb resum del dia
- Memòria de preferències de l'usuari persistent entre sessions
- Anàlisi de patrons d'estudi (dies amb més cancel·lacions, assignatures poc estudiades, intervals entre sessions)

# Estructura del projecte

```
StudIATask/
├── StudIATask/                  ← Codi font principal de l'app
│   ├── AI/                      ← Components d'intel·ligència artificial
│   │   ├── Algorithms/          ← Algorismes de generació d'horaris
│   │   ├── Models/              ← Models de dades per a la IA
│   │   ├── Services/            ← Serveis de IA (xat, calendari, notificacions, preferències)
│   │   ├── Tools/               ← Eines del protocol Tool per a Foundation Models
│   │   └── Views/               ← Vista del xat (ChatView)
│   ├── Data/                    ← Capa de persistència
│   │   ├── Persistence/         ← Configuració del stack CoreData
│   │   └── Repositories/        ← Repositoris d'accés a les entitats
│   ├── Models/                  ← Entitats CoreData i models Swift
│   │   └── Extensions/          ← Extensions i helpers de les entitats
│   ├── Services/                ← Serveis generals (detecció de canvis, widget)
│   ├── ViewModels/              ← ViewModels de l'arquitectura MVVM
│   └── Views/                   ← Vistes SwiftUI organitzades per funcionalitat
│       ├── AddViews/            ← Formularis d'afegir blocs de temps i vacances
│       ├── Exams/               ← Vistes de gestió d'exàmens
│       ├── Start/               ← Pantalla de presentació (splash)
│       ├── Subjects/            ← Vistes d'assignatures
│       ├── Tasks/               ← Vistes de tasques
│       ├── Users/               ← Vistes de perfil i preferències
│       └── Utils/               ← Components reutilitzables i sistema de disseny
│           └── DesignSys/       ← Paleta de colors, constants visuals i tema global
├── StudIATaskTests/             ← Tests unitaris dels algorismes i repositoris
├── StudIATaskUITests/           ← Tests d'interfície d'usuari
└── StudIATaskWidgets/           ← Extensió de widget per a la pantalla d'inici
```

# Tests

Per executar els tests unitaris prem **Command+U** a Xcode. Els tests cobreixen els repositoris CoreData (operacions CRUD), la validació d'entrades de les eines de IA, la lògica de l'algorisme de generació d'horaris i el càlcul de la ratxa d'estudi.

# Llicència

Aquest projecte és un Treball de Final de Grau (TFG) acadèmic de la **Universitat Politècnica de Catalunya — Facultat d'Informàtica de Barcelona (FIB)**, desenvolupat per **Rafael Ibáñez Rodríguez**.
