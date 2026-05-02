# Views/Utils/DesignSys

Conté el sistema de disseny de StudIATask: la paleta de colors, les constants visuals i el tema global que s'injecta com a `EnvironmentObject` a tota l'aplicació.

## Fitxers

| Fitxer | Tipus | Descripció |
|--------|-------|-----------|
| `ColorPalette.swift` | `struct ColorPalette` | Defineix tots els colors semàntics de l'app: `primaryOrange`, `darkBrown`, `background`, `cardBackground`, `fieldBorder`, etc. Existeix en versió clara i fosca. |
| `DesignConstants.swift` | `struct DesignConstants` | Constants numèriques reutilitzables: `paddingHorizontal`, `cornerRadius`, `shadowRadius`, mides de font, etc. |
| `StudIATaskTheme.swift` | `class StudIATaskTheme` | `ObservableObject` que agrupa la `ColorPalette` activa. S'injecta a l'entorn amb `.environmentObject(theme)` des de `StudIATaskApp` i s'accedeix a totes les vistes amb `@EnvironmentObject private var theme: StudIATaskTheme`. |

## Ús a les vistes

```swift
@EnvironmentObject private var theme: StudIATaskTheme

var body: some View {
    Text("Hola")
        .foregroundColor(theme.palette.darkBrown)
        .background(theme.palette.cardBackground)
        .cornerRadius(DesignConstants.cornerRadius)
}
```

## Suport de tema fosc/clar

`StudIATaskTheme` detecta l'esquema de colors del sistema (`colorScheme`) i selecciona la paleta adequada automàticament, sense necessitat de lògica condicional a cada vista.
