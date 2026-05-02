//
//  Strings.swift
//  StudIATaskTask
//
//  Created by Rafael Ibáñez Rodríguez on 15/10/25.
//

import Foundation

struct Strings {
    let lang: AppLanguage

    static func forLanguage(_ lang: AppLanguage) -> Strings {
        Strings(lang: lang)
    }

    // MARK: - Splash
    var app_title: String {
        switch lang {
        case .ca: return "StudIATask"
        case .es: return "StudIATask"
        case .en: return "StudIATask"
        }
    }

    var splash_subtitle: String {
        switch lang {
        case .ca: return "La teva companya d’estudi intel·ligent"
        case .es: return "Tu compañera de estudio inteligente"
        case .en: return "Your intelligent study companion"
        }
    }

    var start_now: String {
        switch lang {
        case .ca: return "Comença ara"
        case .es: return "Empieza ahora"
        case .en: return "Start now"
        }
    }

    var sign_in: String {
        switch lang {
        case .ca: return "Inicia sessió"
        case .es: return "Inicia sesión"
        case .en: return "Sign in"
        }
    }

    // MARK: - LogIn
    var login_subtitle: String {
        switch lang {
        case .ca: return "Benvingut/da de nou"
        case .es: return "Bienvenido/a de nuevo"
        case .en: return "Welcome back"
        }
    }

    var email_placeholder: String {
        switch lang {
        case .ca: return "Correu electrònic"
        case .es: return "Correo electrónico"
        case .en: return "Email"
        }
    }

    var password_placeholder: String {
        switch lang {
        case .ca: return "Contrasenya"
        case .es: return "Contraseña"
        case .en: return "Password"
        }
    }

    var forgot_password: String {
        switch lang {
        case .ca: return "Has oblidat la contrasenya?"
        case .es: return "¿Has olvidado la contraseña?"
        case .en: return "Forgot password?"
        }
    }

    var continue_with: String {
        switch lang {
        case .ca: return "Continua amb"
        case .es: return "Continúa con"
        case .en: return "Continue with"
        }
    }

    var social_google: String {
        switch lang {
        case .ca: return "Inicia sessió amb Google"
        case .es: return "Inicia sessión amb Google"
        case .en: return "Sign in with Google"
        }
    }

    var social_apple: String {
        switch lang {
        case .ca: return "Inicia sessió amb Apple"
        case .es: return "Inicia sesión con Apple"
        case .en: return "Sign in with Apple"
        }
    }

    // MARK: - Forgot Password
    var reset_instructions: String {
        switch lang {
        case .ca: return "Introdueix el teu correu per rebre un enllaç de restabliment."
        case .es: return "Introduce tu correo para recibir un enlace de restablecimiento."
        case .en: return "Enter your email to receive a reset link."
        }
    }

    var send_reset: String {
        switch lang {
        case .ca: return "Enviar enllaç"
        case .es: return "Enviar enlace"
        case .en: return "Send reset link"
        }
    }

    var reset_email_sent: String {
        switch lang {
        case .ca: return "T’hem enviat un enllaç per restablir la contrasenya."
        case .es: return "Te hemos enviado un enlace para restablecer la contraseña."
        case .en: return "We sent you a reset link."
        }
    }

    var reset_email_failed: String {
        switch lang {
        case .ca: return "Si us plau, introdueix un correu vàlid."
        case .es: return "Por favor, introduce un correo válido."
        case .en: return "Please enter a valid email."
        }
    }

    // MARK: - Global Navigation
    var tab_home: String {
        switch lang {
        case .ca: return "Inici"
        case .es: return "Inicio"
        case .en: return "Home"
        }
    }

    var tab_schedule: String {
        switch lang {
        case .ca: return "Horari"
        case .es: return "Horario"
        case .en: return "Schedule"
        }
    }

    var tab_calendar: String {
        switch lang {
        case .ca: return "Calendari"
        case .es: return "Calendario"
        case .en: return "Calendar"
        }
    }

    var tab_subjects: String {
        switch lang {
        case .ca: return "Assignatures"
        case .es: return "Asignaturas"
        case .en: return "Subjects"
        }
    }

    var tab_assistant: String {
        switch lang {
        case .ca: return "Assistent"
        case .es: return "Asistente"
        case .en: return "Assistant"
        }
    }

    // MARK: - Settings and Profile
    var preferences_title: String {
        switch lang {
        case .ca: return "Preferències"
        case .es: return "Preferencias"
        case .en: return "Preferences"
        }
    }

    var preferences_subtitle: String {
        switch lang {
        case .ca: return "Personalitza la teva experiència segons les teves preferències."
        case .es: return "Personaliza tu experiencia según tus preferencias."
        case .en: return "Customize your experience based on your preferences."
        }
    }

    var app_language: String {
        switch lang {
        case .ca: return "Idioma de l'app"
        case .es: return "Idioma de la app"
        case .en: return "App language"
        }
    }

    var appearance: String {
        switch lang {
        case .ca: return "Aparença"
        case .es: return "Apariencia"
        case .en: return "Appearance"
        }
    }

    var save_changes: String {
        switch lang {
        case .ca: return "Desar canvis"
        case .es: return "Guardar cambios"
        case .en: return "Save changes"
        }
    }

    var no_changes: String {
        switch lang {
        case .ca: return "Sense canvis"
        case .es: return "Sin cambios"
        case .en: return "No changes"
        }
    }

    var back: String {
        switch lang {
        case .ca: return "Enrere"
        case .es: return "Atrás"
        case .en: return "Back"
        }
    }

    var finish: String {
        switch lang {
        case .ca: return "Finalitzar"
        case .es: return "Finalizar"
        case .en: return "Finish"
        }
    }

    var notifications: String {
        switch lang {
        case .ca: return "Notificacions"
        case .es: return "Notificaciones"
        case .en: return "Notifications"
        }
    }

    var study_tips: String {
        switch lang {
        case .ca: return "Consells d'estudi"
        case .es: return "Consejos de estudio"
        case .en: return "Study tips"
        }
    }

    var profile: String {
        switch lang {
        case .ca: return "Perfil"
        case .es: return "Perfil"
        case .en: return "Profile"
        }
    }

    var edit_profile: String {
        switch lang {
        case .ca: return "Editar perfil"
        case .es: return "Editar perfil"
        case .en: return "Edit profile"
        }
    }

    // MARK: - Add Menu
    var add_title: String {
        switch lang {
        case .ca: return "Afegir"
        case .es: return "Añadir"
        case .en: return "Add"
        }
    }

    var add_subject: String {
        switch lang {
        case .ca: return "Assignatura"
        case .es: return "Asignatura"
        case .en: return "Subject"
        }
    }

    var add_task: String {
        switch lang {
        case .ca: return "Tasca"
        case .es: return "Tarea"
        case .en: return "Task"
        }
    }

    var add_exam: String {
        switch lang {
        case .ca: return "Examen"
        case .es: return "Examen"
        case .en: return "Exam"
        }
    }

    var add_vacation: String {
        switch lang {
        case .ca: return "Vacances"
        case .es: return "Vacaciones"
        case .en: return "Vacation"
        }
    }

    var add_blocked_time: String {
        switch lang {
        case .ca: return "Bloqueja hores"
        case .es: return "Bloquear horas"
        case .en: return "Block time"
        }
    }

    // MARK: - Generic UI
    var ok: String {
        switch lang {
        case .ca: return "D'acord"
        case .es: return "Aceptar"
        case .en: return "OK"
        }
    }

    var done: String {
        switch lang {
        case .ca: return "Fet"
        case .es: return "Hecho"
        case .en: return "Done"
        }
    }

    var confirm: String {
        switch lang {
        case .ca: return "Confirmar"
        case .es: return "Confirmar"
        case .en: return "Confirm"
        }
    }

    var error_title: String {
        switch lang {
        case .ca: return "Error"
        case .es: return "Error"
        case .en: return "Error"
        }
    }

    var success_title: String {
        switch lang {
        case .ca: return "Èxit!"
        case .es: return "¡Éxito!"
        case .en: return "Success!"
        }
    }

    // MARK: - Subjects
    var subjects_title: String {
        switch lang {
        case .ca: return "Les teves assignatures"
        case .es: return "Tus asignaturas"
        case .en: return "Your subjects"
        }
    }

    func subjects_stats(_ count: Int, _ hoursText: String) -> String {
        switch lang {
        case .ca: return "\(count) assignatures • \(hoursText)h estudiades"
        case .es: return "\(count) asignaturas • \(hoursText)h estudiadas"
        case .en: return "\(count) subjects • \(hoursText)h studied"
        }
    }

    var search_subjects_placeholder: String {
        switch lang {
        case .ca: return "Cercar assignatures..."
        case .es: return "Buscar asignaturas..."
        case .en: return "Search subjects..."
        }
    }

    var loading_subjects: String {
        switch lang {
        case .ca: return "Carregant assignatures..."
        case .es: return "Cargando asignaturas..."
        case .en: return "Loading subjects..."
        }
    }

    var empty_subjects_title: String {
        switch lang {
        case .ca: return "No tens assignatures"
        case .es: return "No tienes asignaturas"
        case .en: return "You have no subjects"
        }
    }

    var empty_subjects_subtitle: String {
        switch lang {
        case .ca: return "Comença afegint la teva primera assignatura"
        case .es: return "Empieza añadiendo tu primera asignatura"
        case .en: return "Start by adding your first subject"
        }
    }

    var no_results: String {
        switch lang {
        case .ca: return "Cap resultat"
        case .es: return "Sin resultados"
        case .en: return "No results"
        }
    }

    var try_another_search: String {
        switch lang {
        case .ca: return "Prova amb un altre terme de cerca"
        case .es: return "Prueba con otro término de búsqueda"
        case .en: return "Try another search term"
        }
    }

    var add_first_subject: String {
        switch lang {
        case .ca: return "Afegir Primera Assignatura"
        case .es: return "Añadir Primera Asignatura"
        case .en: return "Add First Subject"
        }
    }

    var new_subject: String {
        switch lang {
        case .ca: return "Nova Assignatura"
        case .es: return "Nueva Asignatura"
        case .en: return "New Subject"
        }
    }

    var edit_subject: String {
        switch lang {
        case .ca: return "Editar Assignatura"
        case .es: return "Editar Asignatura"
        case .en: return "Edit Subject"
        }
    }

    func subject_created(_ name: String) -> String {
        switch lang {
        case .ca: return "L'assignatura '\(name)' s'ha creat correctament"
        case .es: return "La asignatura '\(name)' se ha creado correctamente"
        case .en: return "Subject '\(name)' was created successfully"
        }
    }

    func subject_updated(_ name: String) -> String {
        switch lang {
        case .ca: return "L'assignatura '\(name)' s'ha actualitzat correctament"
        case .es: return "La asignatura '\(name)' se ha actualizado correctamente"
        case .en: return "Subject '\(name)' was updated successfully"
        }
    }

    var subject_create_error: String {
        switch lang {
        case .ca: return "No s'ha pogut crear l'assignatura. Torna-ho a provar."
        case .es: return "No se ha podido crear la asignatura. Vuelve a intentarlo."
        case .en: return "Could not create the subject. Please try again."
        }
    }

    var subject_update_error: String {
        switch lang {
        case .ca: return "No s'ha pogut actualitzar l'assignatura. Torna-ho a provar."
        case .es: return "No se ha podido actualizar la asignatura. Vuelve a intentarlo."
        case .en: return "Could not update the subject. Please try again."
        }
    }

    var basic_info: String {
        switch lang {
        case .ca: return "Informació Bàsica"
        case .es: return "Información Básica"
        case .en: return "Basic Information"
        }
    }

    var academic_details: String {
        switch lang {
        case .ca: return "Detalls Acadèmics"
        case .es: return "Detalles Académicos"
        case .en: return "Academic Details"
        }
    }

    var color_identifier: String {
        switch lang {
        case .ca: return "Color Identificador"
        case .es: return "Color Identificador"
        case .en: return "Identifier Color"
        }
    }

    var subject_name: String {
        switch lang {
        case .ca: return "Nom de l'assignatura"
        case .es: return "Nombre de la asignatura"
        case .en: return "Subject name"
        }
    }

    var subject_name_example: String {
        switch lang {
        case .ca: return "Ex: Càlcul I"
        case .es: return "Ej: Cálculo I"
        case .en: return "Ex: Calculus I"
        }
    }

    var teacher: String {
        switch lang {
        case .ca: return "Professor/a"
        case .es: return "Profesor/a"
        case .en: return "Teacher"
        }
    }

    var teacher_example: String {
        switch lang {
        case .ca: return "Ex: Dr. Maria García"
        case .es: return "Ej: Dra. María García"
        case .en: return "Ex: Dr. Maria Garcia"
        }
    }

    var course: String {
        switch lang {
        case .ca: return "Curs"
        case .es: return "Curso"
        case .en: return "Year"
        }
    }

    var semester: String {
        switch lang {
        case .ca: return "Semestre"
        case .es: return "Semestre"
        case .en: return "Semester"
        }
    }

    var semester_example: String {
        switch lang {
        case .ca: return "1r Semestre"
        case .es: return "1er Semestre"
        case .en: return "1st Semester"
        }
    }

    var choose_color: String {
        switch lang {
        case .ca: return "Tria el teu color favorit"
        case .es: return "Elige tu color favorito"
        case .en: return "Choose your favorite color"
        }
    }

    var choose_color_subtitle: String {
        switch lang {
        case .ca: return "Selecciona qualsevol color per personalitzar l'assignatura"
        case .es: return "Selecciona cualquier color para personalizar la asignatura"
        case .en: return "Pick any color to customize the subject"
        }
    }

    var preview: String {
        switch lang {
        case .ca: return "Vista prèvia"
        case .es: return "Vista previa"
        case .en: return "Preview"
        }
    }

    var custom_color: String {
        switch lang {
        case .ca: return "Color Personalitzat"
        case .es: return "Color Personalizado"
        case .en: return "Custom Color"
        }
    }

    // MARK: - Availability
    var availability_title: String {
        switch lang {
        case .ca: return "La teva Disponibilitat"
        case .es: return "Tu Disponibilidad"
        case .en: return "Your Availability"
        }
    }

    var availability_subtitle: String {
        switch lang {
        case .ca: return "Marca les hores que estàs disponible per estudiar cada dia."
        case .es: return "Marca las horas que estás disponible para estudiar cada día."
        case .en: return "Mark the hours you are available to study each day."
        }
    }

    var loading_availability: String {
        switch lang {
        case .ca: return "Carregant disponibilitat..."
        case .es: return "Cargando disponibilidad..."
        case .en: return "Loading availability..."
        }
    }

    var availability_info: String {
        switch lang {
        case .ca: return "Clica en les caselles per marcar la teva disponibilitat. Pots canviar-ho més tard als paràmetres."
        case .es: return "Pulsa en las casillas para marcar tu disponibilidad. Puedes cambiarlo más tarde en ajustes."
        case .en: return "Tap slots to mark your availability. You can change this later in settings."
        }
    }

    var hour: String {
        switch lang {
        case .ca: return "Hora"
        case .es: return "Hora"
        case .en: return "Hour"
        }
    }

    var quick_actions: String {
        switch lang {
        case .ca: return "Accions ràpides"
        case .es: return "Acciones rápidas"
        case .en: return "Quick actions"
        }
    }

    var select_all: String {
        switch lang {
        case .ca: return "Seleccionar tots"
        case .es: return "Seleccionar todo"
        case .en: return "Select all"
        }
    }

    var weekdays: String {
        switch lang {
        case .ca: return "Dies laborables"
        case .es: return "Laborables"
        case .en: return "Weekdays"
        }
    }

    var clear_all: String {
        switch lang {
        case .ca: return "Esborrar tot"
        case .es: return "Borrar todo"
        case .en: return "Clear all"
        }
    }

    func hours_selected(_ count: Int) -> String {
        switch lang {
        case .ca: return "\(count) hores seleccionades"
        case .es: return "\(count) horas seleccionadas"
        case .en: return "\(count) hours selected"
        }
    }

    var continue_text: String {
        switch lang {
        case .ca: return "Continuar"
        case .es: return "Continuar"
        case .en: return "Continue"
        }
    }

    // MARK: - Home
    var greeting_morning: String { lang == .en ? "Good morning" : (lang == .es ? "Buenos días" : "Bon dia") }
    var greeting_afternoon: String { lang == .en ? "Good afternoon" : (lang == .es ? "Buenas tardes" : "Bona tarda") }
    var greeting_evening: String { lang == .en ? "Good evening" : (lang == .es ? "Buenas noches" : "Bona nit") }
    var student: String { lang == .en ? "Student" : (lang == .es ? "Estudiante" : "Estudiant") }
    var generating_schedule: String { lang == .en ? "Generating schedule..." : (lang == .es ? "Generando horario..." : "Generant horari…") }
    var study: String { lang == .en ? "Study" : (lang == .es ? "Estudiar" : "Estudiar") }
    var today: String { lang == .en ? "Today" : (lang == .es ? "Hoy" : "Avui") }
    var right_now: String { lang == .en ? "Right now!" : (lang == .es ? "¡Ahora mismo!" : "Ara mateix!") }
    func in_hours(_ value: Int) -> String { lang == .en ? "In \(value)h" : (lang == .es ? "En \(value)h" : "D'aquí \(value)h") }
    func in_days(_ value: Int) -> String { lang == .en ? "In \(value) days" : (lang == .es ? "En \(value) días" : "D'aquí \(value) dies") }
    var next_priority: String { lang == .en ? "Next priority" : (lang == .es ? "Siguiente prioridad" : "Següent prioritat") }
    var unnamed_task: String { lang == .en ? "Unnamed task" : (lang == .es ? "Tarea sin nombre" : "Tasca sense nom") }
    var all_caught_up: String { lang == .en ? "All caught up!" : (lang == .es ? "¡Todo al día!" : "Tot al dia!") }
    var no_pending_tasks: String { lang == .en ? "You have no pending tasks right now" : (lang == .es ? "No tienes tareas pendientes ahora mismo" : "No tens tasques pendents ara mateix") }
    var today_sessions_all_done: String { lang == .en ? "All done for today!" : (lang == .es ? "¡Enhorabuena!" : "Molt bé!") }
    var today_sessions_all_done_subtitle: String { lang == .en ? "You've completed all your sessions for today." : (lang == .es ? "Ya has hecho todas tus sesiones de hoy." : "Ja has fet totes les sessions d'avui.") }
    func completed_count(_ done: Int, _ total: Int) -> String {
        switch lang {
        case .ca: return "\(done)/\(total) completades"
        case .es: return "\(done)/\(total) completadas"
        case .en: return "\(done)/\(total) completed"
        }
    }
    var generate_schedule_ai: String { lang == .en ? "Generate schedule with AI" : (lang == .es ? "Generar horario con IA" : "Generar horari amb IA") }
    var generate_schedule_ai_subtitle: String { lang == .en ? "Create a personalized study plan for today" : (lang == .es ? "Crea un plan de estudio personalizado para hoy" : "Crea un pla d'estudi personalitzat per avui") }

    // MARK: - Task/Exam Forms
    var close: String { lang == .en ? "Close" : (lang == .es ? "Cerrar" : "Tancar") }
    var required: String { lang == .en ? "Required" : (lang == .es ? "Requerida" : "Requerida") }
    var unnamed: String { lang == .en ? "Unnamed" : (lang == .es ? "Sin nombre" : "Sense nom") }
    var select_subject: String { lang == .en ? "Select subject" : (lang == .es ? "Seleccionar asignatura" : "Seleccionar assignatura") }
    var description_optional: String { lang == .en ? "Description (optional)" : (lang == .es ? "Descripción (opcional)" : "Descripció (opcional)") }
    var task_name: String { lang == .en ? "Task name" : (lang == .es ? "Nombre de la tarea" : "Nom de la tasca") }
    var task_name_example: String { lang == .en ? "Ex: Lab practice" : (lang == .es ? "Ej: Práctica de laboratorio" : "Ex: Pràctica de laboratori") }
    var add_task_details: String { lang == .en ? "Add task details..." : (lang == .es ? "Añade detalles de la tarea..." : "Afegeix detalls sobre la tasca...") }
    var edit_task: String { lang == .en ? "Edit Task" : (lang == .es ? "Editar Tarea" : "Editar Tasca") }
    var new_task: String { lang == .en ? "New Task" : (lang == .es ? "Nueva Tarea" : "Nova Tasca") }
    func task_created(_ name: String) -> String { lang == .en ? "Task '\(name)' was created successfully" : (lang == .es ? "La tarea '\(name)' se ha creado correctamente" : "La tasca '\(name)' s'ha creat correctament") }
    func task_updated(_ name: String) -> String { lang == .en ? "Task '\(name)' was updated successfully" : (lang == .es ? "La tarea '\(name)' se ha actualizado correctamente" : "La tasca '\(name)' s'ha actualitzat correctament") }
    var delete_task_question: String { lang == .en ? "Delete task?" : (lang == .es ? "¿Eliminar tarea?" : "Eliminar tasca?") }
    var delete: String { lang == .en ? "Delete" : (lang == .es ? "Eliminar" : "Eliminar") }
    var cancel: String { lang == .en ? "Cancel" : (lang == .es ? "Cancelar" : "Cancel·lar") }

    var edit_exam: String { lang == .en ? "Edit Exam" : (lang == .es ? "Editar Examen" : "Editar Examen") }
    var new_exam: String { lang == .en ? "New Exam" : (lang == .es ? "Nuevo Examen" : "Nou Examen") }
    func exam_created(_ name: String) -> String { lang == .en ? "Exam '\(name)' was created successfully" : (lang == .es ? "El examen '\(name)' se ha creado correctamente" : "L'examen '\(name)' s'ha creat correctament") }
    func exam_updated(_ name: String) -> String { lang == .en ? "Exam '\(name)' was updated successfully" : (lang == .es ? "El examen '\(name)' se ha actualizado correctamente" : "L'examen '\(name)' s'ha actualitzat correctament") }
    var exam_name: String { lang == .en ? "Exam name" : (lang == .es ? "Nombre del examen" : "Nom de l'Examen") }
    var exam_name_example: String { lang == .en ? "Ex: Physics midterm" : (lang == .es ? "Ej: Parcial de Física" : "Ex: Parcial de Física") }
    var date_and_time: String { lang == .en ? "Date and Time" : (lang == .es ? "Fecha y Hora" : "Data i Hora") }
    var exam_date: String { lang == .en ? "Exam date" : (lang == .es ? "Fecha del examen" : "Data de l'examen") }
    var start: String { lang == .en ? "Start" : (lang == .es ? "Inicio" : "Inici") }
    var end: String { lang == .en ? "End" : (lang == .es ? "Fin" : "Fi") }
    var additional_details: String { lang == .en ? "Additional Details" : (lang == .es ? "Detalles Adicionales" : "Detalls Addicionals") }
    var type: String { lang == .en ? "Type" : (lang == .es ? "Tipo" : "Tipus") }
    var location: String { lang == .en ? "Location" : (lang == .es ? "Ubicación" : "Ubicació") }
    var location_example: String { lang == .en ? "Ex: Room 2.10" : (lang == .es ? "Ej: Aula 2.10" : "Ex: Aula 2.10") }
    var grade_optional: String { lang == .en ? "Grade (optional)" : (lang == .es ? "Nota (opcional)" : "Nota (opcional)") }
    var additional_notes: String { lang == .en ? "Additional notes" : (lang == .es ? "Notas adicionales" : "Notes addicionals") }
    var update_exam: String { lang == .en ? "Update Exam" : (lang == .es ? "Actualizar Examen" : "Actualitzar Examen") }

    // MARK: - Schedule / Settings / Profile extras
    var generate: String { lang == .en ? "Generate" : (lang == .es ? "Generar" : "Generar") }
    var generate_schedule_warning: String {
        switch lang {
        case .ca: return "Es reemplaçaran les sessions automàtiques no completades. Les manuals es conservaran."
        case .es: return "Se reemplazarán las sesiones automáticas no completadas. Las manuales se conservarán."
        case .en: return "Incomplete automatic sessions will be replaced. Manual sessions will be kept."
        }
    }
    var study_week: String { lang == .en ? "Study week" : (lang == .es ? "Semana de estudio" : "Setmana d'estudi") }
    var notifications_subtitle: String {
        switch lang {
        case .ca: return "Rebeix recordatoris sobre les teves tasques i exàmens"
        case .es: return "Recibe recordatorios sobre tus tareas y exámenes"
        case .en: return "Receive reminders about your tasks and exams"
        }
    }
    var study_tips_subtitle: String {
        switch lang {
        case .ca: return "Rep suggerències personalitzades per millorar el teu estudi"
        case .es: return "Recibe sugerencias personalizadas para mejorar tu estudio"
        case .en: return "Get personalized suggestions to improve your studying"
        }
    }
    var data_privacy: String { lang == .en ? "Data & Privacy" : (lang == .es ? "Datos y Privacidad" : "Dades i Privacitat") }
    var cloudkit_privacy_text: String {
        switch lang {
        case .ca: return "Les teves dades es sincronitzen de forma segura a través de CloudKit"
        case .es: return "Tus datos se sincronizan de forma segura a través de CloudKit"
        case .en: return "Your data syncs securely through CloudKit"
        }
    }
    var loading_profile: String { lang == .en ? "Loading profile data..." : (lang == .es ? "Cargando datos del perfil..." : "Carregant dades del perfil...") }
    var edit_profile_title: String { lang == .en ? "Edit Profile" : (lang == .es ? "Editar Perfil" : "Editar Perfil") }
    var edit_profile_subtitle: String { lang == .en ? "Update your personal information" : (lang == .es ? "Actualiza tu información personal" : "Actualitza la teva informació personal") }
    var change_profile_photo: String { lang == .en ? "Change profile photo" : (lang == .es ? "Cambiar foto de perfil" : "Canviar foto de perfil") }
    var full_name: String { lang == .en ? "Full name" : (lang == .es ? "Nombre completo" : "Nom complet") }
    var university: String { lang == .en ? "University" : (lang == .es ? "Universidad" : "Universitat") }
    var degree_type: String { lang == .en ? "Degree type" : (lang == .es ? "Tipo de grado" : "Tipus de grau") }
    var changes_saved: String { lang == .en ? "Changes saved" : (lang == .es ? "Cambios guardados" : "Canvis desats") }
    var profile_updated_success: String { lang == .en ? "Your profile was updated successfully" : (lang == .es ? "Tu perfil se ha actualizado correctamente" : "El teu perfil s'ha actualitzat correctament") }

    // MARK: - Settings (UserProfileView)
    var app_settings: String { lang == .en ? "App settings" : (lang == .es ? "Configuración de la app" : "Configuració de l'app") }
    var language_short: String { lang == .en ? "Language" : (lang == .es ? "Idioma" : "Idioma") }
    var availability_short: String { lang == .en ? "Availability" : (lang == .es ? "Disponibilidad" : "Disponibilitat") }
    var study_preferences_short: String { lang == .en ? "Study preferences" : (lang == .es ? "Preferencias de estudio" : "Preferències d'estudi") }
    var study_section: String { lang == .en ? "Study" : (lang == .es ? "Estudio" : "Estudi") }
    var account: String { lang == .en ? "Account" : (lang == .es ? "Cuenta" : "Compte") }
    var personal_data: String { lang == .en ? "Personal data" : (lang == .es ? "Datos personales" : "Dades personals") }
    var privacy_settings: String { lang == .en ? "Privacy" : (lang == .es ? "Privacidad" : "Privacitat") }
    var danger_zone: String { lang == .en ? "Danger zone" : (lang == .es ? "Zona de peligro" : "Zona de perill") }
    var delete_all_schedule: String { lang == .en ? "Delete all schedule and sessions" : (lang == .es ? "Borrar todo el horario y sesiones" : "Esborrar tot l'horari i sessions") }
    var delete_all_title: String { lang == .en ? "Delete all schedule?" : (lang == .es ? "¿Borrar todo el horario?" : "Esborrar tot l'horari?") }
    var delete_all: String { lang == .en ? "Delete all" : (lang == .es ? "Borrar todo" : "Esborrar tot") }
    var delete_all_message: String {
        switch lang {
        case .ca: return "S'eliminaran totes les sessions i l'horari generat. Les sessions completades també s'eliminaran. Aquesta acció no es pot desfer."
        case .es: return "Se eliminarán todas las sesiones y el horario generado. Las sesiones completadas también se eliminarán. Esta acción no se puede deshacer."
        case .en: return "All sessions and the generated schedule will be deleted. Completed sessions will also be removed. This action cannot be undone."
        }
    }

    func themeDisplayName(_ theme: UserEntity.Theme) -> String {
        switch theme {
        case .light: return lang == .en ? "Light" : (lang == .es ? "Claro" : "Clar")
        case .dark:  return lang == .en ? "Dark"  : (lang == .es ? "Oscuro" : "Fosc")
        case .auto:  return lang == .en ? "Automatic" : (lang == .es ? "Automático" : "Automàtic")
        }
    }

    // MARK: - Global Navigation (extra tab)
    var tab_tasks: String { lang == .en ? "Tasks" : (lang == .es ? "Tareas" : "Tasques") }

    // MARK: - Home extras
    var add_item: String { lang == .en ? "Add" : (lang == .es ? "Añadir" : "Afegeix") }
    var upcoming: String { lang == .en ? "Upcoming" : (lang == .es ? "Próximamente" : "Properament") }
    var tomorrow: String { lang == .en ? "Tomorrow" : (lang == .es ? "Mañana" : "Demà") }
    var next_session: String { lang == .en ? "Next session" : (lang == .es ? "Próxima sesión" : "Propera sessió") }
    var start_session: String { lang == .en ? "Start" : (lang == .es ? "Iniciar" : "Inicia") }
    var study_session: String { lang == .en ? "Study session" : (lang == .es ? "Sesión de estudio" : "Sessió d'estudi") }
    var in_progress: String { lang == .en ? "In progress" : (lang == .es ? "En curso" : "En curs") }
    var exam_label: String { lang == .en ? "Exam" : (lang == .es ? "Examen" : "Examen") }
    var task_label: String { lang == .en ? "Task" : (lang == .es ? "Tarea" : "Tasca") }
    func tasks_active_count(_ n: Int) -> String {
        lang == .en ? "\(n) active task\(n == 1 ? "" : "s")"
        : (lang == .es ? "\(n) tarea\(n == 1 ? "" : "s") activa\(n == 1 ? "" : "s")"
        : "\(n) tasca\(n == 1 ? "" : "ques") activa\(n == 1 ? "" : "es")")
    }
    func tasks_overdue_count(_ n: Int) -> String {
        lang == .en ? "\(n) overdue task\(n == 1 ? "" : "s")"
        : (lang == .es ? "\(n) tarea\(n == 1 ? "" : "s") vencida\(n == 1 ? "" : "s")"
        : "\(n) tasca\(n == 1 ? "" : "ques") vençuda\(n == 1 ? "" : "es")")
    }

    // MARK: - Pomodoro
    var pomodoro_task_done_question: String { lang == .en ? "Did you finish the task?" : (lang == .es ? "¿Has terminado la tarea?" : "Has acabat la tasca?") }
    var pomodoro_yes_done: String { lang == .en ? "Yes, completed" : (lang == .es ? "Sí, completada" : "Sí, completada") }
    var pomodoro_needs_more: String { lang == .en ? "No, needs more time" : (lang == .es ? "No, falta tiempo" : "No, falta temps") }
    var pomodoro_complete_session_button: String { lang == .en ? "Complete session" : (lang == .es ? "Completar sesión" : "Completar sessió") }
    var pomodoro_session_done: String { lang == .en ? "Session completed!" : (lang == .es ? "¡Sesión completada!" : "Sessió completada!") }
    var pomodoro_well_done: String { lang == .en ? "Good work, keep it up." : (lang == .es ? "Buen trabajo, sigue así." : "Bon treball, segueix així.") }
    var pomodoro_add_time_title: String { lang == .en ? "Add time to task" : (lang == .es ? "Añadir tiempo a la tarea" : "Afegir temps a la tasca") }
    func pomodoro_add_hours(_ h: String) -> String { lang == .en ? "Add \(h)h and regenerate" : (lang == .es ? "Añadir \(h)h y regenerar" : "Afegir \(h) h i reagenerar") }
    var pomodoro_phase_working: String { lang == .en ? "Working" : (lang == .es ? "Trabajando" : "Treballant") }
    var pomodoro_phase_short_break: String { lang == .en ? "Short break" : (lang == .es ? "Descanso corto" : "Descans curt") }
    var pomodoro_phase_long_break: String { lang == .en ? "Long break" : (lang == .es ? "Descanso largo" : "Descans llarg") }
    var pomodoro_phase_complete: String { lang == .en ? "Session complete" : (lang == .es ? "Sesión completada" : "Sessió completada") }

    func pomodoroPhaseLabel(for phase: PomodoroViewModel.Phase) -> String {
        switch phase {
        case .idle:       return ""
        case .working:    return pomodoro_phase_working
        case .shortBreak: return pomodoro_phase_short_break
        case .longBreak:  return pomodoro_phase_long_break
        case .complete:   return pomodoro_phase_complete
        }
    }

    // MARK: - Stats
    var tab_stats: String { lang == .en ? "Stats" : (lang == .es ? "Estadísticas" : "Estadístiques") }
    var stats_total_hours: String { lang == .en ? "Study hours" : (lang == .es ? "Horas de estudio" : "Hores d'estudi") }
    var stats_streak: String { lang == .en ? "Streak" : (lang == .es ? "Racha" : "Ratxa") }
    var stats_streak_unit: String { lang == .en ? "days" : (lang == .es ? "días" : "dies") }
    var stats_tasks_done: String { lang == .en ? "Tasks done" : (lang == .es ? "Tareas hechas" : "Tasques fetes") }
    var stats_avg_grade: String { lang == .en ? "Avg. grade" : (lang == .es ? "Nota media" : "Nota mitjana") }
    var stats_hours_by_subject: String { lang == .en ? "Hours by subject" : (lang == .es ? "Horas por asignatura" : "Hores per assignatura") }
    var stats_weekly_activity: String { lang == .en ? "Weekly activity" : (lang == .es ? "Actividad semanal" : "Activitat setmanal") }
    var stats_activity_calendar: String { lang == .en ? "Activity calendar" : (lang == .es ? "Calendario de actividad" : "Calendari d'activitat") }
    var stats_no_data: String { lang == .en ? "No data yet" : (lang == .es ? "Sin datos aún" : "Sense dades encara") }
    var stats_hours_unit: String { "h" }
    var hours_studied_label: String { lang == .en ? "Hours studied" : (lang == .es ? "Horas estudiadas" : "Hores estudiades") }
    var days_in_a_row: String { lang == .en ? "Days in a row" : (lang == .es ? "Días seguidos" : "Dies seguits") }

    // MARK: - Generic actions
    var edit: String { lang == .en ? "Edit" : (lang == .es ? "Editar" : "Editar") }
    var optional_label: String { lang == .en ? "(optional)" : (lang == .es ? "(opcional)" : "(opcional)") }
    var action_irreversible: String {
        switch lang {
        case .ca: return "Aquesta acció no es pot desfer"
        case .es: return "Esta acción no se puede deshacer"
        case .en: return "This action cannot be undone"
        }
    }
    var status: String { lang == .en ? "Status" : (lang == .es ? "Estado" : "Estat") }
    var duration: String { lang == .en ? "Duration" : (lang == .es ? "Duración" : "Durada") }
    var source: String { lang == .en ? "Source" : (lang == .es ? "Fuente" : "Font") }
    var description_label: String { lang == .en ? "Description" : (lang == .es ? "Descripción" : "Descripció") }
    var no_description: String {
        switch lang {
        case .ca: return "No hi ha cap descripció."
        case .es: return "No hay ninguna descripción."
        case .en: return "There is no description."
        }
    }
    var subject_section: String { lang == .en ? "Subject" : (lang == .es ? "Asignatura" : "Assignatura") }

    // MARK: - Weekly Schedule / Sessions
    var no_session_today: String {
        switch lang {
        case .ca: return "Cap sessió per avui"
        case .es: return "Sin sesiones para hoy"
        case .en: return "No sessions for today"
        }
    }
    var empty_schedule_hint: String {
        switch lang {
        case .ca: return "Prem ✨ per generar un horari intel·ligent\no + per afegir una sessió manual."
        case .es: return "Pulsa ✨ para generar un horario inteligente\no + para añadir una sesión manual."
        case .en: return "Tap ✨ to generate a smart schedule\nor + to add a manual session."
        }
    }
    var planning_warnings: String { lang == .en ? "Planning warnings" : (lang == .es ? "Avisos de planificación" : "Avisos de planificació") }
    var agenda_mode: String { lang == .en ? "Agenda" : (lang == .es ? "Agenda" : "Agenda") }
    var timetable_mode: String { lang == .en ? "Timetable" : (lang == .es ? "Horario" : "Horari") }
    var new_session: String { lang == .en ? "New session" : (lang == .es ? "Nueva sesión" : "Nova sessió") }
    var session_subject_required: String { lang == .en ? "Subject *" : (lang == .es ? "Asignatura *" : "Assignatura *") }
    var session_task_optional: String { lang == .en ? "Task (optional)" : (lang == .es ? "Tarea (opcional)" : "Tasca (opcional)") }
    var add_note_placeholder: String { lang == .en ? "Add a note..." : (lang == .es ? "Añade una nota..." : "Afegeix una nota...") }
    var session_detail_title: String { lang == .en ? "Session detail" : (lang == .es ? "Detalle de sesión" : "Detall de sessió") }
    var mark_completed: String { lang == .en ? "Mark as completed" : (lang == .es ? "Marcar como completada" : "Marcar com a completada") }
    var skip_session: String { lang == .en ? "Skip" : (lang == .es ? "Omitir" : "Ometre") }
    var generated_by_ai: String { lang == .en ? "AI generated" : (lang == .es ? "Generada por IA" : "Generada per IA") }
    func planned_hours(_ hours: Double) -> String {
        switch lang {
        case .ca: return String(format: "%.1fh planificades", hours)
        case .es: return String(format: "%.1fh planificadas", hours)
        case .en: return String(format: "%.1fh planned", hours)
        }
    }
    func sessions_done_chip(_ done: Int, _ total: Int) -> String {
        switch lang {
        case .ca: return "\(done)/\(total) fetes"
        case .es: return "\(done)/\(total) hechas"
        case .en: return "\(done)/\(total) done"
        }
    }

    // MARK: - Tasks (AddTask / TaskDetail)
    var date_and_priority: String { lang == .en ? "Date and Priority" : (lang == .es ? "Fecha y Prioridad" : "Data i Prioritat") }
    var due_date: String { lang == .en ? "Due date" : (lang == .es ? "Fecha de entrega" : "Data de lliurament") }
    var time_slot: String { lang == .en ? "Time slot" : (lang == .es ? "Franja horaria" : "Franja horària") }
    var end_time: String { lang == .en ? "End" : (lang == .es ? "Final" : "Final") }
    var priority: String { lang == .en ? "Priority" : (lang == .es ? "Prioridad" : "Prioritat") }
    var priority_low: String { lang == .en ? "Low" : (lang == .es ? "Baja" : "Baixa") }
    var priority_normal: String { lang == .en ? "Normal" : (lang == .es ? "Normal" : "Normal") }
    var priority_high: String { lang == .en ? "High" : (lang == .es ? "Alta" : "Alta") }
    var estimated_hours: String { lang == .en ? "Estimated hours" : (lang == .es ? "Horas estimadas" : "Hores estimades") }
    var status_pending: String { lang == .en ? "Pending" : (lang == .es ? "Pendiente" : "Pendent") }
    var status_in_progress: String { lang == .en ? "In progress" : (lang == .es ? "En progreso" : "En progrés") }
    var status_completed: String { lang == .en ? "Completed" : (lang == .es ? "Completada" : "Completada") }
    var status_unknown: String { lang == .en ? "Unknown" : (lang == .es ? "Desconocido" : "Desconegut") }
    var update_task: String { lang == .en ? "Update Task" : (lang == .es ? "Actualizar Tarea" : "Actualitzar Tasca") }
    var add_task_button: String { lang == .en ? "Add Task" : (lang == .es ? "Añadir Tarea" : "Afegir Tasca") }
    var delete_task: String { lang == .en ? "Delete task" : (lang == .es ? "Eliminar tarea" : "Eliminar tasca") }
    var task_detail_title: String { lang == .en ? "Task details" : (lang == .es ? "Detalles de la tarea" : "Detalls de la tasca") }
    var study_sessions_label: String { lang == .en ? "Study sessions" : (lang == .es ? "Sesiones de estudio" : "Sessions d'estudi") }
    var no_linked_sessions: String {
        switch lang {
        case .ca: return "Cap sessió d'estudi vinculada"
        case .es: return "Ninguna sesión de estudio vinculada"
        case .en: return "No linked study session"
        }
    }
    func sessions_completed_of(_ done: Int, _ total: Int) -> String {
        switch lang {
        case .ca: return "\(done) de \(total) completades"
        case .es: return "\(done) de \(total) completadas"
        case .en: return "\(done) of \(total) completed"
        }
    }
    var error_name_and_subject: String {
        switch lang {
        case .ca: return "Cal un nom i una assignatura."
        case .es: return "Se necesita un nombre y una asignatura."
        case .en: return "A name and subject are required."
        }
    }
    var error_loading_subjects: String {
        switch lang {
        case .ca: return "No s'han pogut carregar les assignatures."
        case .es: return "No se han podido cargar las asignaturas."
        case .en: return "Could not load subjects."
        }
    }
    var subject_name_required: String {
        switch lang {
        case .ca: return "El nom de l'assignatura és obligatori"
        case .es: return "El nombre de la asignatura es obligatorio"
        case .en: return "Subject name is required"
        }
    }

    // MARK: - Blocked Time
    var edit_block: String { lang == .en ? "Edit Block" : (lang == .es ? "Editar Bloqueo" : "Editar Bloqueig") }
    var new_block_short: String { lang == .en ? "New Block" : (lang == .es ? "Nuevo Bloqueo" : "Nou Bloqueig") }
    var new_block_full: String { lang == .en ? "New Time Block" : (lang == .es ? "Nuevo Bloqueo de Horas" : "Nou Bloqueig d'Hores") }
    var block_reason: String { lang == .en ? "Reason for block" : (lang == .es ? "Motivo del bloqueo" : "Motiu del bloqueig") }
    var block_reason_placeholder: String { lang == .en ? "Ex: Doctor, Meeting…" : (lang == .es ? "Ej: Médico, Reunión…" : "Ex: Metge, Reunió…") }
    var block_date: String { lang == .en ? "Block date" : (lang == .es ? "Fecha del bloqueo" : "Data del bloqueig") }
    func block_duration(_ hours: Double) -> String {
        switch lang {
        case .ca: return String(format: "Duració: %.1f hores", hours)
        case .es: return String(format: "Duración: %.1f horas", hours)
        case .en: return String(format: "Duration: %.1f hours", hours)
        }
    }
    var time_order_error: String {
        switch lang {
        case .ca: return "L'hora d'inici ha de ser anterior a la de fi"
        case .es: return "La hora de inicio debe ser anterior a la de fin"
        case .en: return "Start time must be before end time"
        }
    }
    var block_notes_placeholder: String {
        switch lang {
        case .ca: return "Afegeix detalls sobre aquest bloqueig…"
        case .es: return "Añade detalles sobre este bloqueo…"
        case .en: return "Add details about this block…"
        }
    }
    var update_block: String { lang == .en ? "Update Block" : (lang == .es ? "Actualizar Bloqueo" : "Actualitzar Bloqueig") }
    var add_block: String { lang == .en ? "Add Block" : (lang == .es ? "Añadir Bloqueo" : "Afegir Bloqueig") }
    var delete_block: String { lang == .en ? "Delete block" : (lang == .es ? "Eliminar bloqueo" : "Eliminar bloqueig") }
    var delete_block_confirm: String { lang == .en ? "Delete block?" : (lang == .es ? "¿Eliminar bloqueo?" : "Eliminar bloqueig?") }
    func block_created(_ name: String) -> String {
        switch lang {
        case .ca: return "El bloqueig '\(name)' s'ha creat correctament"
        case .es: return "El bloqueo '\(name)' se ha creado correctamente"
        case .en: return "Block '\(name)' was created successfully"
        }
    }
    func block_updated(_ name: String) -> String {
        switch lang {
        case .ca: return "El bloqueig '\(name)' s'ha actualitzat correctament"
        case .es: return "El bloqueo '\(name)' se ha actualizado correctamente"
        case .en: return "Block '\(name)' was updated successfully"
        }
    }
    var complete_all_fields: String {
        switch lang {
        case .ca: return "Completa tots els camps correctament"
        case .es: return "Completa todos los campos correctamente"
        case .en: return "Please complete all fields correctly"
        }
    }

    // MARK: - Vacation
    var edit_vacation: String { lang == .en ? "Edit Vacation" : (lang == .es ? "Editar Vacaciones" : "Editar Vacances") }
    var new_vacation: String { lang == .en ? "New Vacation" : (lang == .es ? "Nuevas Vacaciones" : "Noves Vacances") }
    var period_name: String { lang == .en ? "Period name" : (lang == .es ? "Nombre del período" : "Nom del període") }
    var vacation_name_placeholder: String {
        switch lang {
        case .ca: return "Ex: Vacances d'estiu"
        case .es: return "Ej: Vacaciones de verano"
        case .en: return "Ex: Summer vacation"
        }
    }
    var vacation_period: String { lang == .en ? "Vacation period" : (lang == .es ? "Período de vacaciones" : "Període de vacances") }
    var start_date: String { lang == .en ? "Start date" : (lang == .es ? "Fecha de inicio" : "Data d'inici") }
    var end_date: String { lang == .en ? "End date" : (lang == .es ? "Fecha de fin" : "Data de fi") }
    func vacation_duration(_ days: Int) -> String {
        switch lang {
        case .ca: return "Duració: \(days) dies"
        case .es: return "Duración: \(days) días"
        case .en: return "Duration: \(days) days"
        }
    }
    var vacation_notes_placeholder: String {
        switch lang {
        case .ca: return "Afegeix comentaris sobre aquest període..."
        case .es: return "Añade comentarios sobre este período..."
        case .en: return "Add comments about this period..."
        }
    }
    var update_vacation: String { lang == .en ? "Update Vacation" : (lang == .es ? "Actualizar Vacaciones" : "Actualitzar Vacances") }
    var add_vacation_button: String { lang == .en ? "Add Vacation" : (lang == .es ? "Añadir Vacaciones" : "Afegir Vacances") }
    var delete_vacation: String { lang == .en ? "Delete vacation" : (lang == .es ? "Eliminar vacaciones" : "Eliminar vacances") }
    var delete_vacation_confirm: String { lang == .en ? "Delete vacation?" : (lang == .es ? "¿Eliminar vacaciones?" : "Eliminar vacances?") }
    func vacation_created(_ name: String) -> String {
        switch lang {
        case .ca: return "Les vacances '\(name)' s'han creat correctament"
        case .es: return "Las vacaciones '\(name)' se han creado correctamente"
        case .en: return "Vacation '\(name)' was created successfully"
        }
    }
    func vacation_updated(_ name: String) -> String {
        switch lang {
        case .ca: return "Les vacances '\(name)' s'han actualitzat correctament"
        case .es: return "Las vacaciones '\(name)' se han actualizado correctamente"
        case .en: return "Vacation '\(name)' was updated successfully"
        }
    }
    var complete_required_fields: String {
        switch lang {
        case .ca: return "Completa tots els camps requerits"
        case .es: return "Completa todos los campos requeridos"
        case .en: return "Please complete all required fields"
        }
    }

    // MARK: - Exam Detail
    var exam_detail_title: String { lang == .en ? "Exam details" : (lang == .es ? "Detalles del examen" : "Detalls de l'examen") }
    var no_additional_notes: String { lang == .en ? "No additional notes" : (lang == .es ? "Sin notas adicionales" : "Sense notes addicionals") }
    var grade_section: String { lang == .en ? "Grade" : (lang == .es ? "Calificación" : "Qualificació") }
    var no_grade_yet: String { lang == .en ? "No grade yet." : (lang == .es ? "Todavía no hay calificación." : "Encara no hi ha qualificació.") }
    var delete_exam: String { lang == .en ? "Delete exam" : (lang == .es ? "Eliminar examen" : "Eliminar examen") }
    var delete_exam_confirm: String { lang == .en ? "Delete exam?" : (lang == .es ? "¿Eliminar examen?" : "Eliminar examen?") }
    var exam_today_title: String { lang == .en ? "Today!" : (lang == .es ? "¡Hoy!" : "Avui!") }
    var exam_today_subtitle: String { lang == .en ? "The exam is today" : (lang == .es ? "El examen es hoy" : "L'examen és avui") }
    var exam_urgent_hint: String { lang == .en ? "Get ready, it's soon!" : (lang == .es ? "¡Prepárate, queda poco!" : "Prepara't, queda poc!") }
    var exam_prepare_hint: String { lang == .en ? "You have time to prepare" : (lang == .es ? "Tienes tiempo de prepararte" : "Tens temps de preparar-te") }
    var exam_past_title: String { lang == .en ? "Exam taken" : (lang == .es ? "Examen realizado" : "Examen realitzat") }
    var exam_pending_grade: String { lang == .en ? "Pending grade" : (lang == .es ? "Pendiente de calificación" : "Pendent de qualificació") }
    func exam_grade_note(_ formatted: String) -> String {
        switch lang {
        case .ca: return "Nota: \(formatted)"
        case .es: return "Nota: \(formatted)"
        case .en: return "Grade: \(formatted)"
        }
    }
    var grade_excellent: String { lang == .en ? "Excellent" : (lang == .es ? "Excelente" : "Excel·lent") }
    var grade_very_good: String { lang == .en ? "Very good" : (lang == .es ? "Muy bien" : "Molt bé") }
    var grade_good: String { lang == .en ? "Good" : (lang == .es ? "Bien" : "Bé") }
    var grade_acceptable: String { lang == .en ? "Acceptable" : (lang == .es ? "Aceptable" : "Acceptable") }
    var grade_insufficient: String { lang == .en ? "Insufficient" : (lang == .es ? "Insuficiente" : "Insuficient") }

    // MARK: - Subject Detail
    var delete_subject: String { lang == .en ? "Delete subject" : (lang == .es ? "Eliminar asignatura" : "Eliminar assignatura") }
    var delete_subject_confirm: String {
        switch lang {
        case .ca: return "Estàs segur que vols eliminar aquesta assignatura?"
        case .es: return "¿Estás seguro de que quieres eliminar esta asignatura?"
        case .en: return "Are you sure you want to delete this subject?"
        }
    }
    var exams_section: String { lang == .en ? "Exams" : (lang == .es ? "Exámenes" : "Exàmens") }
    var no_exams_for_subject: String {
        switch lang {
        case .ca: return "No hi ha exàmens per a aquesta assignatura."
        case .es: return "No hay exámenes para esta asignatura."
        case .en: return "There are no exams for this subject."
        }
    }
    var tasks_section: String { lang == .en ? "Tasks" : (lang == .es ? "Tareas" : "Tasques") }
    var no_tasks_for_subject: String {
        switch lang {
        case .ca: return "No hi ha tasques per a aquesta assignatura."
        case .es: return "No hay tareas para esta asignatura."
        case .en: return "There are no tasks for this subject."
        }
    }
    var add_to_subject: String {
        switch lang {
        case .ca: return "Afegir a l'assignatura"
        case .es: return "Añadir a la asignatura"
        case .en: return "Add to subject"
        }
    }
    var subject_finished_title: String { lang == .en ? "Subject completed! 🎓" : (lang == .es ? "¡Asignatura completada! 🎓" : "Assignatura completada! 🎓") }
    func subject_finish_message(_ name: String) -> String {
        switch lang {
        case .ca: return "Vols marcar **\(name)** com a finalitzada? Ja no apareixerà a la planificació activa."
        case .es: return "¿Quieres marcar **\(name)** como finalizada? Ya no aparecerá en la planificación activa."
        case .en: return "Do you want to mark **\(name)** as finished? It will no longer appear in the active schedule."
        }
    }
    var mark_as_finished: String {
        switch lang {
        case .ca: return "Sí, marcar com a finalitzada"
        case .es: return "Sí, marcar como finalizada"
        case .en: return "Yes, mark as completed"
        }
    }
    var not_now: String { lang == .en ? "Not now" : (lang == .es ? "Ahora no" : "Ara no") }
    var reactivate_subject: String { lang == .en ? "Reactivate subject" : (lang == .es ? "Reactivar asignatura" : "Reactivar assignatura") }
    var mark_as_finished_button: String { lang == .en ? "Mark as completed" : (lang == .es ? "Marcar como finalizada" : "Marcar com a finalitzada") }
    var add_exam_action: String { lang == .en ? "Add exam" : (lang == .es ? "Añadir examen" : "Afegir examen") }
    var add_task_action: String { lang == .en ? "Add task" : (lang == .es ? "Añadir tarea" : "Afegir tasca") }
    var study_hours_stat: String { lang == .en ? "Study hours" : (lang == .es ? "Horas de estudio" : "Hores d'estudi") }
    var finished_badge: String { lang == .en ? "Finished" : (lang == .es ? "Finalizada" : "Finalitzada") }

    // MARK: - Study Preferences
    var max_daily_hours_pref: String { lang == .en ? "Maximum daily hours" : (lang == .es ? "Máximo de horas diarias" : "Màxim d'hores diàries") }
    var algo_max_hours_hint: String {
        switch lang {
        case .ca: return "L'algoritme no generarà més d'aquest nombre d'hores per dia."
        case .es: return "El algoritmo no generará más de este número de horas por día."
        case .en: return "The algorithm will not generate more than this many hours per day."
        }
    }
    var study_window_pref: String { lang == .en ? "Study window" : (lang == .es ? "Ventana de estudio" : "Finestra d'estudi") }
    var study_window_hint: String {
        switch lang {
        case .ca: return "Rangs en els quals l'algoritme pot crear sessions."
        case .es: return "Rangos en los que el algoritmo puede crear sesiones."
        case .en: return "Ranges in which the algorithm can create sessions."
        }
    }
    var target_session_duration_pref: String { lang == .en ? "Target session duration" : (lang == .es ? "Duración objetivo de sesión" : "Durada objectiu de sessió") }
    var target_session_hint: String {
        switch lang {
        case .ca: return "Durada preferida de cada sessió d'estudi."
        case .es: return "Duración preferida de cada sesión de estudio."
        case .en: return "Preferred duration of each study session."
        }
    }
    var min_session_pref: String { lang == .en ? "Minimum session" : (lang == .es ? "Sesión mínima" : "Sessió mínima") }
    var min_session_hint: String {
        switch lang {
        case .ca: return "Sessions més curtes que aquest temps no es crearan."
        case .es: return "Las sesiones más cortas que este tiempo no se crearán."
        case .en: return "Sessions shorter than this time will not be created."
        }
    }
    var weekly_hours_subject_pref: String { lang == .en ? "Weekly hours per subject" : (lang == .es ? "Horas semanales por asignatura" : "Hores setmanals per assignatura") }
    var weekly_hours_hint: String {
        switch lang {
        case .ca: return "Sessions generals per assignatura quan no hi ha tasques concretes. S'ajusta automàticament al teu ritme."
        case .es: return "Sesiones generales por asignatura cuando no hay tareas concretas. Se ajusta automáticamente a tu ritmo."
        case .en: return "General sessions per subject when there are no specific tasks. Adjusts automatically to your pace."
        }
    }
    var work_label: String { lang == .en ? "Work" : (lang == .es ? "Trabajo" : "Treball") }
    var sessions_until_long_break: String {
        switch lang {
        case .ca: return "Sessions fins descans llarg"
        case .es: return "Sesiones hasta descanso largo"
        case .en: return "Sessions until long break"
        }
    }
    var pomodoro_hint: String {
        switch lang {
        case .ca: return "Configuració del temporitzador Pomodoro per a les sessions d'estudi."
        case .es: return "Configuración del temporizador Pomodoro para las sesiones de estudio."
        case .en: return "Pomodoro timer configuration for study sessions."
        }
    }
    var ai_profile_pref: String { lang == .en ? "AI learning profile" : (lang == .es ? "Perfil de aprendizaje IA" : "Perfil d'aprenentatge IA") }
    var ai_profile_hint: String {
        switch lang {
        case .ca: return "L'IA recorda les teves hores productives i la ràtio de completació per assignatura. Restablir esborra aquest historial i torna a explorar des de zero."
        case .es: return "La IA recuerda tus horas productivas y la tasa de completación por asignatura. Restablecer borra este historial y vuelve a explorar desde cero."
        case .en: return "The AI remembers your productive hours and completion rate per subject. Resetting erases this history and starts fresh."
        }
    }
    var reset_ai_profile: String { lang == .en ? "Reset AI profile" : (lang == .es ? "Restablecer perfil IA" : "Restablir perfil d'IA") }
    var reset_ai_confirm_title: String {
        switch lang {
        case .ca: return "Restablir perfil d'aprenentatge?"
        case .es: return "¿Restablecer perfil de aprendizaje?"
        case .en: return "Reset learning profile?"
        }
    }
    var reset_button: String { lang == .en ? "Reset" : (lang == .es ? "Restablecer" : "Restablir") }
    var reset_ai_message: String {
        switch lang {
        case .ca: return "L'algoritme Intelligent i el Bandit obliden les teves preferències apreses. Aquesta acció no es pot desfer."
        case .es: return "El algoritmo Intelligent y el Bandit olvidan tus preferencias aprendidas. Esta acción no se puede deshacer."
        case .en: return "The Intelligent and Bandit algorithms forget your learned preferences. This action cannot be undone."
        }
    }

    // Study Prefs
    var study_prefs_title: String { lang == .en ? "Study preferences" : (lang == .es ? "Preferencias de estudio" : "Preferències d'estudi") }
    var min_label: String { lang == .en ? "Minimum" : (lang == .es ? "Mínimo" : "Mínim") }

    // Exam detail info row labels
    var date_label: String { lang == .en ? "Date" : (lang == .es ? "Fecha" : "Data") }
    var time_label: String { lang == .en ? "Time" : (lang == .es ? "Hora" : "Hora") }
    var type_label: String { lang == .en ? "Type" : (lang == .es ? "Tipo" : "Tipus") }
    var location_label: String { lang == .en ? "Location" : (lang == .es ? "Ubicación" : "Ubicació") }

    func exam_in_days(_ days: Int) -> String {
        switch lang {
        case .ca: return "D'aquí \(days) dies"
        case .es: return "En \(days) días"
        case .en: return "In \(days) days"
        }
    }

    // MARK: - Onboarding
    var complete_profile_title: String {
        switch lang {
        case .ca: return "Completar Perfil"
        case .es: return "Completar Perfil"
        case .en: return "Complete Profile"
        }
    }
    var complete_profile_subtitle: String {
        switch lang {
        case .ca: return "Diguem-li com et dius, on estudies i d'altres detalls importants."
        case .es: return "Cuéntanos cómo te llamas, dónde estudias y otros detalles importantes."
        case .en: return "Tell us your name, where you study, and other important details."
        }
    }
    var add_photo: String { lang == .en ? "Add photo" : (lang == .es ? "Añadir foto" : "Afegir foto") }
    var change_photo: String { lang == .en ? "Change photo" : (lang == .es ? "Cambiar foto" : "Canviar foto") }

    // MARK: - API Key (UserProfileView)
    var api_key_configured: String { lang == .en ? "API Key configured" : "API Key configurada" }
    var api_key_not_configured: String { lang == .en ? "API Key not configured" : "API Key no configurada" }
    var change_api_key: String { lang == .en ? "Change API key" : (lang == .es ? "Cambiar clave API" : "Canvia la clau API") }
    var configure_api_key: String { lang == .en ? "Configure API key" : (lang == .es ? "Configurar clave API" : "Configura la clau API") }

    // MARK: - Tasks filters & states
    var filter_active_label: String { lang == .en ? "Active" : (lang == .es ? "Activas" : "Actives") }
    var filter_done_label: String { lang == .en ? "Done" : (lang == .es ? "Hechas" : "Fetes") }
    var overdue_label: String { lang == .en ? "Overdue" : (lang == .es ? "Vencidas" : "Vençudes") }
    var empty_tasks_active: String { lang == .en ? "No active tasks" : (lang == .es ? "Sin tareas activas" : "Cap tasca activa") }
    var empty_tasks_completed: String {
        switch lang {
        case .ca: return "Cap tasca completada encara"
        case .es: return "Sin tareas completadas aún"
        case .en: return "No completed tasks yet"
        }
    }

    // MARK: - Availability days
    var availability_days: [String] {
        switch lang {
        case .ca: return ["Dilluns", "Dimarts", "Dimecres", "Dijous", "Divendres", "Dissabte", "Diumenge"]
        case .es: return ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"]
        case .en: return ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
        }
    }

    // MARK: - Schedule regeneration prompt
    var data_changed_reason: String {
        switch lang {
        case .ca: return "Les teves dades han canviat."
        case .es: return "Tus datos han cambiado."
        case .en: return "Your data has changed."
        }
    }
    var schedule_outdated: String {
        switch lang {
        case .ca: return "Horari desactualitzat"
        case .es: return "Horario desactualizado"
        case .en: return "Schedule outdated"
        }
    }
    var schedule_may_not_reflect: String {
        switch lang {
        case .ca: return "L'horari actual pot no reflectir les teves tasques més recents."
        case .es: return "El horario actual puede no reflejar tus tareas más recientes."
        case .en: return "Your current schedule may no longer reflect your latest tasks."
        }
    }
    var keep_current: String { lang == .en ? "Keep current" : (lang == .es ? "Mantener actual" : "Mantenir actual") }
    var regenerate_button: String { lang == .en ? "Regenerate" : "Regenerar" }

    // MARK: - Algorithm picker
    var generate_schedule_button: String {
        switch lang {
        case .ca: return "Generar Horari"
        case .es: return "Generar Horario"
        case .en: return "Generate Schedule"
        }
    }
    var soon_label: String { lang == .en ? "Soon" : (lang == .es ? "Próximamente" : "Aviat") }

    // MARK: - Schedule comparison overlay
    var schedule_generated_title: String {
        switch lang {
        case .ca: return "Horari generat"
        case .es: return "Horario generado"
        case .en: return "Schedule generated"
        }
    }
    var sessions_count_label: String { lang == .en ? "Sessions" : (lang == .es ? "Sesiones" : "Sessions") }
    var hours_count_label: String { lang == .en ? "Hours" : (lang == .es ? "Horas" : "Hores") }
    func previous_value(_ old: String) -> String {
        switch lang {
        case .ca: return "Anterior: \(old)"
        case .es: return "Anterior: \(old)"
        case .en: return "Previous: \(old)"
        }
    }

    // MARK: - Exam extras
    func suggested_prep_hours(_ hours: Double) -> String {
        switch lang {
        case .ca: return String(format: "Suggerit: %.1f hores de preparació", hours)
        case .es: return String(format: "Sugerido: %.1f horas de preparación", hours)
        case .en: return String(format: "Suggested: %.1f preparation hours", hours)
        }
    }
    var exam_hours_example: String { "Ex: 7.5" }
    var exam_notes_placeholder: String {
        switch lang {
        case .ca: return "Detalls o material necessari..."
        case .es: return "Detalles o material necesario..."
        case .en: return "Details or required material..."
        }
    }

    // MARK: - Session source
    var manual_label: String { "Manual" }
}
