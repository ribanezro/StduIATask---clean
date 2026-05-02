# Views/Subjects

Conté les vistes de gestió d'assignatures: llistat, detall i formulari d'alta.

## Fitxers

| Fitxer | Vista | Descripció |
|--------|-------|-----------|
| `SubjectsHubView.swift` | `SubjectsHubView` | Vista principal amb quadrícula de dues columnes de targetes d'assignatura (`SubjectCard`), barra de cerca i resum d'hores totals estudides |
| `SubjectDetailView.swift` | `SubjectDetailView` | Detall d'una assignatura: llista de tasques associades, exàmens propers, hores estudides i estadístiques de progrés |
| `AddSubjectView.swift` | `AddSubjectView` | Formulari per crear una assignatura: nom, professor, semestre i color identificatiu |
| `Hex.swift` / `Hex 2.swift` | Components auxiliars | Selectors de color en format hexadecimal per al formulari d'assignatura |

## Navegació

Des de `SubjectsHubView`, tocar una targeta obre `SubjectDetailView` com a `fullScreenCover`. El botó `+` de la capçalera obre `AddSubjectView` com a `sheet`.

## Reactivitat

`SubjectsHubView` escolta les notificacions `.subjectsDidChange` i `.studiaDataDidChange` per recarregar la llista quan l'assistent crea o modifica assignatures.
