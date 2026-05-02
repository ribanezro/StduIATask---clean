import Foundation

// MARK: - ToolDefinitions

struct ToolDefinitions {
    static let allTools: [[String: Any]] = [
        [
            "name": "taskTool",
            "description": "Manages study tasks. Creates tasks linked to a subject, lists tasks with optional filters, marks tasks as complete, or deletes them. Always supply subjectName when creating.",
            "input_schema": [
                "type": "object",
                "properties": [
                    "action": [
                        "type": "string",
                        "enum": ["create", "list", "complete", "delete"],
                        "description": "Operation to perform on tasks"
                    ] as [String: Any],
                    "subjectName": [
                        "type": "string",
                        "description": "Name of the subject the task belongs to; required when action is create"
                    ] as [String: Any],
                    "title": [
                        "type": "string",
                        "description": "Title of the task; required when action is create, complete, or delete"
                    ] as [String: Any],
                    "dueDate": [
                        "type": "string",
                        "description": "Due date in yyyy-MM-dd ISO 8601 format"
                    ] as [String: Any],
                    "priority": [
                        "type": "string",
                        "enum": ["low", "medium", "high"],
                        "description": "Priority level of the task"
                    ] as [String: Any],
                    "taskId": [
                        "type": "string",
                        "description": "Unique identifier of the task"
                    ] as [String: Any]
                ] as [String: Any],
                "required": ["action"]
            ] as [String: Any]
        ],
        [
            "name": "subjectTool",
            "description": "Manages subjects and courses. Creates a new subject or lists all existing subjects. Check whether a subject exists before creating tasks or exams that reference it.",
            "input_schema": [
                "type": "object",
                "properties": [
                    "action": [
                        "type": "string",
                        "enum": ["create", "list"],
                        "description": "Operation to perform on subjects"
                    ] as [String: Any],
                    "name": [
                        "type": "string",
                        "description": "Name of the subject; required when action is create"
                    ] as [String: Any],
                    "colorHex": [
                        "type": "string",
                        "description": "Color in hex format (e.g. #FF5733) used to visually identify the subject in the UI"
                    ] as [String: Any],
                    "weeklyHours": [
                        "type": "number",
                        "description": "Target weekly study hours allocated to this subject"
                    ] as [String: Any]
                ] as [String: Any],
                "required": ["action"]
            ] as [String: Any]
        ],
        [
            "name": "examTool",
            "description": "Manages exams. Creates a new exam linked to an existing subject or lists current exams. An exam always requires a subject; create the subject first if it does not exist.",
            "input_schema": [
                "type": "object",
                "properties": [
                    "action": [
                        "type": "string",
                        "enum": ["create", "list"],
                        "description": "Operation to perform on exams"
                    ] as [String: Any],
                    "subjectName": [
                        "type": "string",
                        "description": "Name of the subject this exam belongs to; required when action is create"
                    ] as [String: Any],
                    "title": [
                        "type": "string",
                        "description": "Title or name of the exam; required when action is create"
                    ] as [String: Any],
                    "examDate": [
                        "type": "string",
                        "description": "Exam date in yyyy-MM-dd ISO 8601 format; required when action is create"
                    ] as [String: Any],
                    "weight": [
                        "type": "number",
                        "description": "Weight of this exam as a percentage of the final grade (0–100)"
                    ] as [String: Any]
                ] as [String: Any],
                "required": ["action"]
            ] as [String: Any]
        ],
        [
            "name": "holidayTool",
            "description": "Manages holiday and vacation periods. No study sessions are scheduled inside a holiday. Creates a new holiday period or lists all existing ones.",
            "input_schema": [
                "type": "object",
                "properties": [
                    "action": [
                        "type": "string",
                        "enum": ["create", "list"],
                        "description": "Operation to perform on holiday periods"
                    ] as [String: Any],
                    "name": [
                        "type": "string",
                        "description": "Name of the holiday period (e.g. Christmas break); required when action is create"
                    ] as [String: Any],
                    "startDate": [
                        "type": "string",
                        "description": "First day of the holiday in yyyy-MM-dd ISO 8601 format; required when action is create"
                    ] as [String: Any],
                    "endDate": [
                        "type": "string",
                        "description": "Last day of the holiday in yyyy-MM-dd ISO 8601 format; required when action is create"
                    ] as [String: Any]
                ] as [String: Any],
                "required": ["action"]
            ] as [String: Any]
        ],
        [
            "name": "blockedTimeTool",
            "description": "Manages recurring weekly blocked time slots. Blocked times represent periods when the user is unavailable to study (classes, work, gym). The scheduler never places study sessions inside these slots.",
            "input_schema": [
                "type": "object",
                "properties": [
                    "action": [
                        "type": "string",
                        "enum": ["create", "list", "delete"],
                        "description": "Operation to perform on blocked time slots"
                    ] as [String: Any],
                    "dayOfWeek": [
                        "type": "integer",
                        "minimum": 0,
                        "maximum": 6,
                        "description": "Day of the week (0 = Sunday, 1 = Monday, 2 = Tuesday, 3 = Wednesday, 4 = Thursday, 5 = Friday, 6 = Saturday)"
                    ] as [String: Any],
                    "startHour": [
                        "type": "integer",
                        "minimum": 0,
                        "maximum": 23,
                        "description": "Hour at which the blocked period starts, in 24-hour format (0–23)"
                    ] as [String: Any],
                    "endHour": [
                        "type": "integer",
                        "minimum": 0,
                        "maximum": 23,
                        "description": "Hour at which the blocked period ends, in 24-hour format (0–23)"
                    ] as [String: Any],
                    "reason": [
                        "type": "string",
                        "description": "Label describing why this slot is blocked (e.g. Algorithms lecture, Gym)"
                    ] as [String: Any]
                ] as [String: Any],
                "required": ["action"]
            ] as [String: Any]
        ],
        [
            "name": "studySessionTool",
            "description": "Queries study sessions and personal study statistics. Use this to answer any question about the user's current schedule or study progress before responding.",
            "input_schema": [
                "type": "object",
                "properties": [
                    "action": [
                        "type": "string",
                        "enum": ["today", "weekly", "upcoming", "stats", "complete"],
                        "description": "Query type: today returns today's sessions, weekly returns this week's summary, upcoming returns the next scheduled sessions, stats returns overall study statistics, complete marks a specific session as done"
                    ] as [String: Any],
                    "sessionId": [
                        "type": "string",
                        "description": "Unique identifier of the session; required when action is complete"
                    ] as [String: Any],
                    "date": [
                        "type": "string",
                        "description": "Target date in yyyy-MM-dd ISO 8601 format used to scope the query to a specific day"
                    ] as [String: Any]
                ] as [String: Any],
                "required": ["action"]
            ] as [String: Any]
        ],
        [
            "name": "scheduleGeneratorTool",
            "description": "Generates or clears the AI-powered study schedule. The generator takes into account all tasks, exams, blocked times, holidays, and the user's weekly availability to produce an optimised session plan.",
            "input_schema": [
                "type": "object",
                "properties": [
                    "action": [
                        "type": "string",
                        "enum": ["generate", "clear"],
                        "description": "Operation to perform: generate builds a new study schedule, clear removes all previously generated sessions"
                    ] as [String: Any],
                    "daysAhead": [
                        "type": "integer",
                        "description": "Number of days into the future to plan sessions for; defaults to the horizon of the furthest upcoming deadline when omitted"
                    ] as [String: Any],
                    "forceRegenerate": [
                        "type": "boolean",
                        "description": "When true, deletes all previously generated sessions before creating the new plan"
                    ] as [String: Any]
                ] as [String: Any],
                "required": ["action"]
            ] as [String: Any]
        ]
    ]
}
