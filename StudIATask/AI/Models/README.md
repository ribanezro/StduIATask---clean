# AI/Models

Conté les estructures de dades pròpies de la capa d'intel·ligència artificial: missatges del xat, atributs de Live Activity, l'enumeració d'algorismes i el perfil d'aprenentatge de l'usuari.

## Fitxers

| Fitxer | Tipus | Descripció |
|--------|-------|-----------|
| `ChatMessage.swift` | `struct ChatMessage` | Representa un missatge del xat. Implementa `Identifiable` i `Codable` per permetre la persistència de l'historial en JSON. Té `id: UUID`, `role: Role` (`.user` / `.assistant`), `content: String` i `timestamp: Date`. |
| `ScheduleAlgorithm.swift` | `enum ScheduleAlgorithm` | Llista els algorismes disponibles (`basic`, `intelligent`, `bandit`, `llm`) amb les seves descripcions localitzades. |
| `UserLearningProfile.swift` | `struct UserLearningProfile` | Perfil d'aprenentatge derivat de l'historial de sessions: hores per assignatura, franges preferides, ràtio de cancel·lació i ratxa actual. |
| `PomodoroActivityAttributes.swift` | `struct PomodoroActivityAttributes` | Atributs i estat dinàmic per a la Live Activity del temporitzador Pomodoro, conformant `ActivityAttributes` de ActivityKit. |

## Persistència de missatges

`ChatMessage` es desa i carrega des d'un fitxer JSON a `applicationSupportDirectory` usant `JSONEncoder` / `JSONDecoder` amb estratègia de data `.iso8601`.
