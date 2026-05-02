# Views/Start

Conté la pantalla de presentació que l'usuari veu en el primer llançament de l'aplicació.

## Fitxers

| Fitxer | Vista | Descripció |
|--------|-------|-----------|
| `SplashView.swift` | `SplashView` | Pantalla de benvinguda amb el logotip i el nom de l'aplicació. Redirigeix a un onboarding breu on l'usuari introdueix el seu nom i les seves preferències inicials d'estudi. |

## Flux de navegació

`RootView` comprova si hi ha un `UserEntity` creat. Si no n'hi ha, mostra `SplashView` en comptes de `ContentView`. En completar el registre inicial, `SplashView` crea l'entitat de l'usuari i tanca la presentació, deixant pas a la pantalla principal.
