//
//  ExamDetailView.swift
//  StudIATask
//
//  Created by Rafael Ibáñez Rodríguez on 10/11/25.
//

import SwiftUI
import CoreData

struct ExamDetailView: View {
    let exam: ExamEntity
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    @State private var showEditSheet = false
    @State private var showDeleteAlert = false
    @State private var currentExam: ExamEntity?

    private let design = DesignConstants.self

    // MARK: - Derived helpers

    private var activeExam: ExamEntity { currentExam ?? exam }

    private var subjectColor: Color {
        Color(hex: activeExam.examSubject?.colorHex ?? "#6645D6") ?? theme.palette.primaryOrange
    }

    private var linkedSessions: [StudySessionEntity] {
        let set = activeExam.studySessions as? Set<StudySessionEntity> ?? []
        return set.sorted { ($0.startTime ?? .distantPast) < ($1.startTime ?? .distantPast) }
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerSection
                examStatusSection
                infoSection
                studySessionsSection
                notesSection
                gradeSection

                if let subject = activeExam.examSubject {
                    subjectInfoSection(subject: subject)
                }

                deleteButton
            }
            .padding(.horizontal, design.paddingHorizontal)
            .padding(.vertical, design.paddingVertical)
        }
        .background(theme.palette.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(languageStore.strings.edit) { showEditSheet = true }
                    .foregroundColor(theme.palette.primaryOrange)
            }
        }
        .onAppear { currentExam = exam }
        .onReceive(NotificationCenter.default.publisher(for: .examsDidChange)) { _ in reloadExam() }
        .sheet(isPresented: $showEditSheet, onDismiss: reloadExam) {
            AddExamView(examToEdit: currentExam)
                .environmentObject(theme)
        }
        .alert(languageStore.strings.delete_exam_confirm, isPresented: $showDeleteAlert) {
            Button(languageStore.strings.delete, role: .destructive) {
                ExamRepository.shared.delete(exam)
                NotificationCenter.default.post(name: .examsDidChange, object: nil)
                NotificationCenter.default.post(name: .subjectsDidChange, object: nil)
                dismiss()
            }
            Button(languageStore.strings.cancel, role: .cancel) {}
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(subjectColor.opacity(0.18))
                    .frame(width: 80, height: 80)
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 32))
                    .foregroundColor(subjectColor)
            }

            Text(activeExam.name ?? languageStore.strings.unnamed)
                .font(.title.weight(.bold))
                .foregroundColor(theme.palette.darkBrown)
                .multilineTextAlignment(.center)

            // Subject pill — below name
            if let subject = activeExam.examSubject {
                HStack(spacing: 6) {
                    Circle()
                        .fill(subjectColor)
                        .frame(width: 7, height: 7)
                    Text(subject.name ?? languageStore.strings.subject_section)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(subjectColor)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(subjectColor.opacity(0.12))
                .clipShape(Capsule())
            }

            // Date badge — below subject
            HStack(spacing: 8) {
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                Text(formattedExamDate(activeExam.examDate))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(subjectColor)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 20)
    }

    // MARK: - Exam Status

    private var examStatusSection: some View {
        let (icon, title, subtitle, color) = examStatusContent()

        return HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.14))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(color)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(theme.palette.textSecondary)
            }
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                .fill(color.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                        .stroke(color.opacity(0.25), lineWidth: 1.5)
                )
        )
    }

    private func examStatusContent() -> (icon: String, title: String, subtitle: String, color: Color) {
        if activeExam.isToday {
            return ("alarm.fill", languageStore.strings.exam_today_title, languageStore.strings.exam_today_subtitle, theme.palette.primaryOrange)
        } else if activeExam.isUpcoming {
            let days = activeExam.daysUntilExam ?? 0
            let urgent = days <= 3
            let title = days == 1 ? languageStore.strings.tomorrow : languageStore.strings.exam_in_days(days)
            return (
                urgent ? "exclamationmark.triangle.fill" : "calendar.badge.clock",
                title,
                urgent ? languageStore.strings.exam_urgent_hint : languageStore.strings.exam_prepare_hint,
                urgent ? .red : theme.palette.primaryOrange
            )
        } else {
            let graded = activeExam.hasGrade
            let statusColor: Color = graded
                ? (activeExam.gradeStatus == .failed ? .red : .green)
                : theme.palette.textSecondary
            let subtitle = graded
                ? languageStore.strings.exam_grade_note(activeExam.gradeFormatted)
                : languageStore.strings.exam_pending_grade
            return ("checkmark.seal.fill", languageStore.strings.exam_past_title, subtitle, statusColor)
        }
    }

    // MARK: - Info

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(languageStore.strings.exam_detail_title)
                .font(.headline.weight(.bold))
                .foregroundColor(theme.palette.darkBrown)

            VStack(spacing: 12) {
                infoRow(icon: "calendar", label: languageStore.strings.date_label,     value: formattedExamDate(activeExam.examDate))
                Divider().padding(.vertical, 2)
                infoRow(icon: "clock",    label: languageStore.strings.time_label,     value: formattedExamTime(activeExam))
                Divider().padding(.vertical, 2)
                infoRow(icon: "list.bullet", label: languageStore.strings.type_label, value: activeExam.type ?? "—")
                Divider().padding(.vertical, 2)
                infoRow(icon: "mappin.circle.fill", label: languageStore.strings.location_label, value: activeExam.location ?? "—")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Study Sessions

    private var studySessionsSection: some View {
        let sessions = linkedSessions
        let completedCount = sessions.filter { $0.isCompleted }.count
        let progress = sessions.isEmpty ? 0.0 : Double(completedCount) / Double(sessions.count)

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(languageStore.strings.study_sessions_label)
                    .font(.headline.weight(.bold))
                    .foregroundColor(theme.palette.darkBrown)
                Spacer()
                if !sessions.isEmpty {
                    Text("\(completedCount)/\(sessions.count)")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(theme.palette.primaryOrange)
                }
            }

            if sessions.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.system(size: 18))
                        .foregroundStyle(theme.palette.textSecondary)
                    Text(languageStore.strings.no_linked_sessions)
                        .font(.subheadline)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                                .stroke(theme.palette.fieldBorder, lineWidth: 1)
                        )
                )
            } else {
                VStack(spacing: 14) {
                    // Progress bar
                    VStack(spacing: 6) {
                        HStack {
                            Text(languageStore.strings.sessions_completed_of(completedCount, sessions.count))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.palette.textSecondary)
                            Spacer()
                            Text("\(Int(progress * 100))%")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(theme.palette.primaryOrange)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(theme.palette.fieldBorder)
                                    .frame(height: 6)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(theme.palette.primaryOrange)
                                    .frame(width: geo.size.width * progress, height: 6)
                                    .animation(.spring(response: 0.4), value: progress)
                            }
                        }
                        .frame(height: 6)
                    }

                    Divider()

                    // Session rows
                    VStack(spacing: 10) {
                        ForEach(sessions, id: \.objectID) { session in
                            StudySessionRow(session: session)
                                .environmentObject(theme)
                        }
                    }
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                                .stroke(theme.palette.fieldBorder, lineWidth: 1)
                        )
                )
            }
        }
    }

    // MARK: - Notes

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(languageStore.strings.additional_notes)
                    .font(.headline.weight(.bold))
                    .foregroundColor(theme.palette.darkBrown)
                Spacer()
                Image(systemName: "note.text")
                    .font(.system(size: 15))
                    .foregroundStyle(theme.palette.primaryOrange.opacity(0.8))
            }

            if let notes = activeExam.notes, !notes.isEmpty {
                HStack(alignment: .top, spacing: 0) {
                    Rectangle()
                        .fill(theme.palette.primaryOrange)
                        .frame(width: 3)
                        .cornerRadius(2)
                    Text(notes)
                        .font(.body)
                        .foregroundColor(theme.palette.textPrimary.opacity(0.85))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(
                    RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                                .stroke(theme.palette.fieldBorder, lineWidth: 1)
                        )
                )
                .clipShape(RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous))
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "note.text")
                        .foregroundStyle(theme.palette.textSecondary)
                    Text(languageStore.strings.no_additional_notes)
                        .font(.subheadline)
                        .foregroundColor(theme.palette.textSecondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                                .stroke(theme.palette.fieldBorder, lineWidth: 1)
                        )
                )
            }
        }
    }

    // MARK: - Grade

    private var gradeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageStore.strings.grade_section)
                .font(.headline.weight(.bold))
                .foregroundColor(theme.palette.darkBrown)

            if activeExam.hasGrade {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(theme.palette.primaryOrange.opacity(0.2))
                            .frame(width: 60, height: 60)
                        VStack(spacing: 2) {
                            Text(String(format: "%.1f", activeExam.grade))
                                .font(.title2.weight(.bold))
                                .foregroundColor(theme.palette.primaryOrange)
                            Text("/ 10")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(theme.palette.darkBrown.opacity(0.6))
                        }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            ForEach(0..<5, id: \.self) { i in
                                Image(systemName: i < Int(activeExam.grade / 2) ? "star.fill" : "star")
                                    .font(.system(size: 12))
                                    .foregroundColor(.yellow)
                            }
                        }
                        Text(gradeDescription(activeExam.grade))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(theme.palette.darkBrown)
                    }
                    Spacer()
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                                .stroke(theme.palette.fieldBorder, lineWidth: 1)
                        )
                )
            } else {
                Text(languageStore.strings.no_grade_yet)
                    .font(.subheadline)
                    .foregroundColor(theme.palette.darkBrown.opacity(0.5))
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                            .fill(theme.palette.cardBackground)
                            .overlay(
                                RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                                    .stroke(theme.palette.fieldBorder, lineWidth: 1)
                            )
                    )
            }
        }
    }

    // MARK: - Subject

    private func subjectInfoSection(subject: SubjectEntity) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageStore.strings.subject_section)
                .font(.headline.weight(.bold))
                .foregroundColor(theme.palette.darkBrown)

            HStack(spacing: 12) {
                Circle()
                    .fill(subjectColor)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(theme.palette.fieldBorder, lineWidth: 1))

                VStack(alignment: .leading, spacing: 4) {
                    Text(subject.name ?? languageStore.strings.unnamed)
                        .font(.headline)
                        .foregroundColor(theme.palette.darkBrown)
                    if let teacher = subject.teacher {
                        Text(teacher)
                            .font(.subheadline)
                            .foregroundColor(theme.palette.darkBrown.opacity(0.7))
                    }
                }
                Spacer()
                NavigationLink(destination: SubjectDetailView(objectID: subject.objectID).environmentObject(theme)) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(theme.palette.primaryOrange)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Delete

    private var deleteButton: some View {
        Button(role: .destructive) {
            showDeleteAlert = true
        } label: {
            Text(languageStore.strings.delete_exam)
                .font(.headline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(Color.red.opacity(0.1))
                .foregroundColor(.red)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.horizontal)
        }
        .padding(.top, 20)
    }

    // MARK: - Helpers

    private func reloadExam() {
        if let id = exam.id, let updated = ExamRepository.shared.fetchById(id) {
            currentExam = updated
        } else {
            dismiss()
        }
    }

    private func formattedExamDate(_ date: Date?) -> String {
        guard let date else { return "—" }
        let df = DateFormatter()
        df.dateFormat = "d LLL yyyy"
        df.locale = Locale(identifier: languageStore.current == .en ? "en_US" : languageStore.current == .es ? "es_ES" : "ca_ES")
        return df.string(from: date)
    }

    private func formattedExamTime(_ exam: ExamEntity) -> String {
        guard let start = exam.startHour, let end = exam.endHour else { return "—" }
        let df = DateFormatter()
        df.dateFormat = "HH:mm"
        return "\(df.string(from: start)) - \(df.string(from: end))"
    }

    private func gradeDescription(_ grade: Double) -> String {
        switch grade {
        case 9.0...: return languageStore.strings.grade_excellent
        case 7.0..<9.0: return languageStore.strings.grade_very_good
        case 5.0..<7.0: return languageStore.strings.grade_good
        case 3.0..<5.0: return languageStore.strings.grade_acceptable
        default: return languageStore.strings.grade_insufficient
        }
    }

    private func infoRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.palette.primaryOrange)
                .frame(width: 24)
            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundColor(theme.palette.darkBrown.opacity(0.8))
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(theme.palette.darkBrown)
        }
    }
}

// MARK: - Study Session Row

struct StudySessionRow: View {
    let session: StudySessionEntity
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: statusIcon)
                .font(.system(size: 20))
                .foregroundStyle(statusColor)
                .frame(width: 26)

            VStack(alignment: .leading, spacing: 2) {
                Text(dateFormatted)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.palette.textPrimary)
                Text(session.timeRangeFormatted)
                    .font(.caption)
                    .foregroundStyle(theme.palette.textSecondary)
            }

            Spacer()

            Text(session.sessionStatus.displayName)
                .font(.caption.weight(.semibold))
                .foregroundStyle(statusColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(statusColor.opacity(0.12))
                .clipShape(Capsule())
        }
        .padding(.vertical, 2)
    }

    private var statusIcon: String {
        switch session.sessionStatus {
        case .completed: return "checkmark.circle.fill"
        case .scheduled: return "circle"
        case .skipped:   return "xmark.circle"
        }
    }

    private var statusColor: Color {
        switch session.sessionStatus {
        case .completed: return .green
        case .scheduled: return theme.palette.primaryOrange
        case .skipped:   return theme.palette.textSecondary
        }
    }

    private var dateFormatted: String {
        guard let date = session.startTime else { return "—" }
        let df = DateFormatter()
        df.locale = Locale(identifier: languageStore.current == .en ? "en_US" : languageStore.current == .es ? "es_ES" : "ca_ES")
        df.dateFormat = "EE, d MMM"
        return df.string(from: date).capitalized
    }
}
