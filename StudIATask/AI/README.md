# AI

Aquesta carpeta agrupa tots els components d'intel·ligència artificial de StudIATask: algorismes de generació d'horaris, models de dades per a la IA, serveis de xat i integracions externes, eines del protocol `Tool` i la vista del xat.

## Subcarpetes

| Carpeta | Contingut |
|---------|-----------|
| `Algorithms/` | Implementacions dels algorismes de planificació d'horaris d'estudi |
| `Models/` | Estructures de dades pròpies de la capa d'IA (missatges, perfils, atributs) |
| `Services/` | Serveis de negoci: xat, calendari, notificacions, memòria de preferències i dades compartides |
| `Tools/` | Eines que implementen el protocol `Tool` de FoundationModels i exposen accions a l'assistent |
| `Views/` | Vista del xat de l'assistent StudIA |

## Tecnologies principals

- **Apple FoundationModels** — LLM on-device per a iOS 26, amb suport per a `LanguageModelSession`, streaming i eines.
- **NaturalLanguage** — Detecció d'idioma per adaptar les respostes de l'assistent.
- **EventKit** — Integració amb Apple Calendar per llegir i crear esdeveniments.
- **UserNotifications** — Programació de recordatoris de sessions d'estudi.
- **WidgetKit** — Actualització de les dades del widget de pantalla d'inici.
