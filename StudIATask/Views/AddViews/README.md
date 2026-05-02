# Views/AddViews

Conté els formularis per afegir elements de configuració de disponibilitat: blocs de temps recurrents i períodes de vacances.

## Fitxers

| Fitxer | Vista | Descripció |
|--------|-------|-----------|
| `AddStudyBlockView.swift` | `AddStudyBlockView` | Formulari per afegir un bloc de temps no disponible (classe, feina, activitat extracurricular). Permet escollir dia de la setmana, hora d'inici i hora de fi. Desa via `BlockedTimeRepository`. |
| `AddVacationView.swift` | `AddVacationView` | Formulari per marcar un rang de dates com a festiu o de vacances. Utilitza un `DatePicker` de rang. Desa via `HolidayRepository`. |

## Ús

Ambdues vistes s'obren com a sheets des de `AddHubView` o des del menú d'afegir ràpid. En descartar-se notifiquen el ViewModel pare perquè recarregui les dades.
