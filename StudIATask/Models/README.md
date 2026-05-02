# Models

Conté les entitats CoreData generades per Xcode i els fitxers d'extensions que hi afegeixen lògica de negoci. El model de dades visual es troba a `StudIATaskModel.xcdatamodeld`.

## Entitats CoreData

| Entitat | Atributs principals | Relacions |
|---------|--------------------|-----------| 
| `SubjectEntity` | `id`, `name`, `teacher`, `semester`, `colorHex`, `hoursStudied` | → `[TaskEntity]`, → `[ExamEntity]`, → `[StudySessionEntity]` |
| `TaskEntity` | `id`, `title`, `deadline`, `difficulty`, `estimatedHours`, `completedHours`, `status` | → `SubjectEntity` |
| `ExamEntity` | `id`, `title`, `date`, `duration`, `examType` | → `SubjectEntity` |
| `StudySessionEntity` | `id`, `startTime`, `endTime`, `status` (`pending`/`completed`/`cancelled`) | → `SubjectEntity` |
| `BlockedTimeEntity` | `id`, `title`, `weekday`, `startHour`, `endHour`, `isRecurring` | — |
| `HolidayEntity` | `id`, `title`, `startDate`, `endDate` | — |
| `DailyStatEntity` | `id`, `date`, `hoursStudied`, `sessionsCompleted` | — |
| `UserEntity` | `id`, `name`, `email`, `dailyStudyHours`, `availabilityMatrix` | — |

## Subcarpetes

| Carpeta | Contingut |
|---------|-----------|
| `Extensions/` | Extensions Swift de les entitats que afegeixen computed properties, helpers de format i lògica de validació |
