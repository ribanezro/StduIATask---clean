# AI/Algorithms

Conté les implementacions dels algorismes de generació automàtica d'horaris d'estudi. Cada algorisme pren les assignatures, tasques, exàmens i blocs de disponibilitat de l'usuari i retorna una proposta de sessions d'estudi.

## Fitxers

| Fitxer | Descripció |
|--------|-----------|
| `StudyScheduleAlgorithm.swift` | Protocol base que defineix la interfície comuna de tots els algorismes (`generate(for:) async throws`) |
| `BasicScheduler.swift` | Planificador determinista simple: distribueix les hores restants de cada tasca de forma proporcional a la disponibilitat diària |
| `IntelligentScheduler.swift` | Planificador avançat basat en regles: aplica prioritat per data límit, dificultat i hores pendents |
| `BanditScheduler.swift` | Planificador probabilístic inspirat en l'algorisme multi-armed bandit: aprèn dels patrons passats de l'usuari per escollir les millors franges horàries |
| `LLMScheduler.swift` | Planificador basat en el model de llenguatge d'Apple FoundationModels: genera el pla usant `@Generable` i un prompt comprimit per evitar desbordaments de finestra de context |

## Selecció d'algorisme

L'algorisme actiu es configura des de `ScheduleGeneratorViewModel` i es pot canviar des de la vista de preferències o mitjançant l'assistent de xat a través de `ScheduleGeneratorTool`.
