# Views/Exams

Conté les vistes de gestió d'exàmens.

## Fitxers

| Fitxer | Vista | Descripció |
|--------|-------|-----------|
| `AddExamView.swift` | `AddExamView` | Formulari per crear un examen: títol, assignatura associada, data, durada estimada i tipus (parcial, final, pràctica). Desa via `ExamRepository`. |
| `ExamDetailWeek.swift` | `ExamDetailWeek` | Targeta de resum d'examen que s'incrusta a la vista setmanal `WeeklyScheduleView`, mostrant el nom, la data i els dies que falten. |

## Integració

Els exàmens creats des d'`AddExamView` apareixen automàticament a la vista setmanal i s'incorporen com a restriccions temporals en la propera generació d'horaris.
