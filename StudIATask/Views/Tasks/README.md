# Views/Tasks

Conté les vistes de gestió de tasques: llistat, detall i formulari d'alta.

## Fitxers

| Fitxer | Vista | Descripció |
|--------|-------|-----------|
| `TasksView.swift` | `TasksView` | Llista de tasques agrupades per estat (`pendent`, `en curs`, `completada`) amb opcions de filtratge per assignatura |
| `TaskDetailView.swift` | `TaskDetailView` | Detall d'una tasca: descripció, data límit, hores estimades vs. completades, historial de sessions associades i accions de canvi d'estat |
| `AddTaskView.swift` | `AddTaskView` | Formulari per crear una tasca: títol, assignatura, data límit, hores estimades i nivell de dificultat |

## Navegació

`TasksView` usa un `NavigationStack` amb `NavigationLink` per obrir `TaskDetailView`. El botó `+` obre `AddTaskView` com a `sheet`.

## Reactivitat

`TasksView` escolta `.studiaDataDidChange` per recarregar les tasques quan l'assistent en crea o actualitza alguna.
