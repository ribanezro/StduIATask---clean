# Views/Users

Conté les vistes de perfil d'usuari, preferències d'estudi i configuració de disponibilitat setmanal.

## Fitxers

| Fitxer | Vista | Descripció |
|--------|-------|-----------|
| `UserProfileView.swift` | `UserProfileView` | Pantalla principal del perfil: nom, avatar, accés a edició i a les preferències |
| `UsersDetailView.swift` | `UsersDetailView` | Resum detallat del perfil amb estadístiques generals de l'usuari |
| `EditProfileView.swift` | `EditProfileView` | Formulari per editar el nom i les dades bàsiques de l'usuari |
| `PreferencesView.swift` | `PreferencesView` | Configuració de preferències generals: idioma de l'app, tema visual, preferències d'estudi apreses per l'assistent |
| `StudySchedulePreferencesView.swift` | `StudySchedulePreferencesView` | Configuració de paràmetres per a la generació d'horaris: hores màximes per dia, durada mínima/màxima de sessió, algoritme preferit |
| `AvailabilityMatrixView.swift` | `AvailabilityMatrixView` | Matriu interactiva de 7 dies × 24 franges horàries per marcar la disponibilitat setmanal de l'usuari |

## Navegació

Des de `UserProfileView` es navega cap a `EditProfileView`, `PreferencesView` i `StudySchedulePreferencesView` usant `NavigationStack` push. `AvailabilityMatrixView` s'obre com a subvista dins de `StudySchedulePreferencesView`.
