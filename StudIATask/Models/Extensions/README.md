# Models/Extensions

Conté les extensions Swift de les entitats CoreData. Afegeixen computed properties, helpers de format i lògica de negoci que no pertany als repositoris ni als ViewModels.

## Fitxers

| Fitxer | Extensió | Funcionalitat principal |
|--------|----------|------------------------|
| `SubjectEntity+Extensions.swift` | `SubjectEntity` | Inicials per a l'avatar, format de color hex, progrés d'hores estudides vs. estimades |
| `TaskEntity+Extensions.swift` | `TaskEntity` | Enumeració `TaskStatus`, dies restants fins a la data límit, nivell de prioritat calculat |
| `ExamEntity+Extensions.swift` | `ExamEntity` | Dies fins a l'examen, etiqueta de tipus (`parcial`, `final`, `pràctica`) |
| `StudySessionEntity+Extensions.swift` | `StudySessionEntity` | Durada en minuts, estat com a `SessionStatus` enum, format d'hora d'inici/fi |
| `UserEntity+Extensions.swift` | `UserEntity` | Descodificació de la matriu de disponibilitat setmanal, helpers de franges lliures |
| `UserPreferences.swift` | — | Estructura `UserPreferences` que codifica/descodifica les preferències d'estudi de l'usuari emmagatzemades com a JSON a `UserEntity` |

## Convenció

Cada fitxer d'extensió conté únicament computed properties i mètodes d'instància sense efectes secundaris. Les operacions que modifiquen CoreData resten als repositoris.
