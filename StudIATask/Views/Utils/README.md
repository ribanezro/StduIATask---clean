# Views/Utils

Conté components reutilitzables, helpers visuals i el sistema de disseny global de StudIATask. Tots els components d'aquesta carpeta estan dissenyats per ser usats des de qualsevol vista de l'aplicació.

## Fitxers

| Fitxer | Component / Funció | Descripció |
|--------|-------------------|-----------|
| `NotificationNames.swift` | Extensions de `Notification.Name` | Defineix els noms tipificats de les notificacions: `.subjectsDidChange`, `.studiaDataDidChange`, etc. |
| `FormField.swift` | `FormField` | Camp de formulari estilitzat amb etiqueta, camp de text i validació visual, consistent amb el sistema de disseny |
| `DarkCalendar.swift` | `DarkCalendar` | Component de calendari mensual adaptat al tema fosc/clar de l'aplicació |
| `DatePicker.swift` | `StudIADatePicker` | Selector de data personalitzat amb l'estètica de StudIATask |
| `ColorCircle.swift` / `CustomColorCircle.swift` / `ColorGrid.swift` | Components de selecció de color | Cercles i graelles de colors per als formularis d'assignatura |
| `Color+Hex.swift` | Extensió de `Color` | Inicialitzador `Color(hex:)` per convertir cadenes hexadecimals a colors SwiftUI |
| `AddMenu.swift` | `AddMenu` | Menú flotant d'acció ràpida per accedir als formularis d'alta |
| `AlgorithmPickerMenu.swift` | `AlgorithmPickerMenu` | Menú per seleccionar l'algorisme de generació d'horaris actiu |
| `RegenerateSchedulePrompt.swift` | `RegenerateSchedulePrompt` | Diàleg de confirmació per regenerar l'horari d'estudi |
| `ScheduleComparisonOverlay.swift` | `ScheduleComparisonOverlay` | Overlay que mostra la comparació entre l'horari actual i el nou generat |
| `DesignSystem.swift` | Enums i constants auxiliars | Valors globals de disseny que complementen `DesignSys/` |

## Subcarpetes

| Carpeta | Contingut |
|---------|-----------|
| `DesignSys/` | Paleta de colors, constants de mides i tema global de l'aplicació |
