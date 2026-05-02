import SwiftUI
import CoreData

// MARK: - SubjectsHubView

struct SubjectsHubView: View {

    // MARK: - Propietats

    @StateObject private var viewModel = SubjectViewModel()
    @State private var showingAddSubject = false
    @State private var searchText = ""
    @State private var selectedItem: SelectedSubjectItem?
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var session: SessionViewModel
    @EnvironmentObject private var languageStore: LanguageStore

    struct Design {
        static let padding: CGFloat = DesignConstants.paddingHorizontal
        static let cardSpacing: CGFloat = 12
        static let cornerRadius: CGFloat = DesignConstants.cornerRadius
        static let headerHeight: CGFloat = 120
    }
    
    // MARK: - Body

    var body: some View {
        ZStack(alignment: .top) {
            theme.palette.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                headerSection
                
                if viewModel.isLoading {
                    loadingView
                } else if filteredSubjects.isEmpty {
                    emptyStateView
                } else {
                    subjectsGrid
                }
            }
        }
        .onAppear {
            viewModel.loadSubjects()
        }
        .onReceive(NotificationCenter.default.publisher(for: .subjectsDidChange)) { _ in
            if selectedItem == nil {
                viewModel.loadSubjects()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .studiaDataDidChange)) { _ in
            viewModel.loadSubjects()
        }
        .sheet(isPresented: $showingAddSubject, onDismiss: {
            viewModel.loadSubjects()
        }) {
            NavigationStack {
                AddSubjectView()
                    .environmentObject(theme)
            }
        }
        .fullScreenCover(item: $selectedItem, onDismiss: {
            viewModel.loadSubjects()
        }) { item in
            NavigationStack {
                SubjectDetailView(objectID: item.objectID)
                    .environmentObject(theme)
            }
        }
        .alert(languageStore.strings.error_title, isPresented: .constant(viewModel.error != nil)) {
            Button(languageStore.strings.ok) { viewModel.error = nil }
        } message: {
            if let error = viewModel.error {
                Text(error)
            }
        }
    }
    
    // MARK: - Capçalera

    private var headerSection: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(languageStore.strings.subjects_title)
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(theme.palette.darkBrown)
                    
                    if !viewModel.subjects.isEmpty {
                        let hoursText = String(format: "%.0f", totalHoursStudied)
                        Text(languageStore.strings.subjects_stats(viewModel.subjects.count, hoursText))
                            .font(.subheadline)
                            .foregroundColor(theme.palette.darkBrown.opacity(0.6))
                    }
                }
                
                Spacer()
                
                Button(action: { showingAddSubject = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(theme.palette.primaryOrange)
                        .shadow(color: theme.palette.primaryOrange.opacity(0.3), radius: 4, y: 2)
                }
            }
            .padding(.horizontal, Design.padding)
            .padding(.top, 12)
            
            searchBar
        }
        .padding(.bottom, 12)
        .background(
            theme.palette.background
                .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        )
    }
    
    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16))
                .foregroundColor(theme.palette.primaryOrange)
            
            TextField(languageStore.strings.search_subjects_placeholder, text: $searchText)
                .textInputAutocapitalization(.never)
            
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(theme.palette.darkBrown.opacity(0.4))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1.5)
                )
        )
        .padding(.horizontal, Design.padding)
    }
    
    // MARK: - Graella

    private var subjectsGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: Design.cardSpacing),
                    GridItem(.flexible(), spacing: Design.cardSpacing)
                ],
                spacing: Design.cardSpacing
            ) {
                ForEach(filteredSubjects, id: \.objectID) { subject in
                    SubjectCard(subject: subject) {
                        selectedItem = SelectedSubjectItem(objectID: subject.objectID)
                    }
                    .environmentObject(theme)
                }
            }
            .padding(Design.padding)
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Estat de càrrega

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(theme.palette.primaryOrange)
            Text(languageStore.strings.loading_subjects)
                .font(.subheadline)
                .foregroundColor(theme.palette.darkBrown.opacity(0.6))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle()
                    .fill(theme.palette.primaryOrange.opacity(0.15))
                    .frame(width: 120, height: 120)
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 50))
                    .foregroundColor(theme.palette.primaryOrange)
            }
            VStack(spacing: 8) {
                Text(searchText.isEmpty ? languageStore.strings.empty_subjects_title : languageStore.strings.no_results)
                    .font(.title2.weight(.bold))
                    .foregroundColor(theme.palette.darkBrown)
                Text(searchText.isEmpty
                     ? languageStore.strings.empty_subjects_subtitle
                     : languageStore.strings.try_another_search)
                    .font(.subheadline)
                    .foregroundColor(theme.palette.darkBrown.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            if searchText.isEmpty {
                Button(action: { showingAddSubject = true }) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 18, weight: .semibold))
                        Text(languageStore.strings.add_first_subject)
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(theme.palette.primaryOrange)
                            .shadow(color: theme.palette.primaryOrange.opacity(0.3), radius: 8, y: 4)
                    )
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Propietats derivades

    private var filteredSubjects: [SubjectEntity] {
        let base = viewModel.subjects
        guard !searchText.isEmpty else { return base }
        let query = searchText.lowercased()
        return base.filter { subject in
            let name = (subject.name ?? "").lowercased()
            let teacher = (subject.teacher ?? "").lowercased()
            let semester = (subject.semester ?? "").lowercased()
            return name.contains(query) || teacher.contains(query) || semester.contains(query)
        }
    }
    
    private var totalHoursStudied: Double {
        viewModel.subjects.reduce(0) { $0 + $1.hoursStudied }
    }
}

private struct SelectedSubjectItem: Identifiable, Equatable {
    let objectID: NSManagedObjectID
    var id: String { objectID.uriRepresentation().absoluteString }
}

// MARK: - SubjectCard

struct SubjectCard: View {
    let subject: SubjectEntity
    let onTap: () -> Void

    private let design = SubjectsHubView.Design.self
    @EnvironmentObject private var theme: StudIATaskTheme

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(Color(hex: subject.colorHex ?? "#6645D6").opacity(0.2))
                            .frame(width: 48, height: 48)
                        
                        Text(initials)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: subject.colorHex ?? "#6645D6"))
                    }
                    
                    Spacer()

                    if subject.hoursStudied > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "clock.fill")
                                .font(.system(size: 10))
                            Text(shortFormattedHours)
                                .font(.caption2.weight(.semibold))
                        }
                        .foregroundColor(theme.palette.primaryOrange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(theme.palette.primaryOrange.opacity(0.15))
                        )
                    }
                }
                
                Text(subject.name ?? "—")
                    .font(.headline.weight(.bold))
                    .foregroundColor(theme.palette.darkBrown)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer()

                VStack(alignment: .leading, spacing: 6) {
                    if let teacher = subject.teacher, !teacher.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "person.fill")
                                .font(.system(size: 10))
                            Text(teacher)
                                .font(.caption)
                                .lineLimit(1)
                        }
                        .foregroundColor(theme.palette.darkBrown.opacity(0.7))
                    }

                    if let semester = subject.semester, !semester.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.system(size: 10))
                            Text(semester)
                                .font(.caption)
                                .lineLimit(1)
                        }
                        .foregroundColor(theme.palette.darkBrown.opacity(0.7))
                    }
                }
            }
            .padding(16)
            .frame(height: 200)
            .background(
                RoundedRectangle(cornerRadius: design.cornerRadius)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: design.cornerRadius)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1.5)
                    )
                    .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
            )
        }
        .buttonStyle(.plain)
    }
    
    private var initials: String {
        let name = subject.name ?? "AS"
        let words = name.split(separator: " ")
        if words.count >= 2 {
            let first = String(words[0].prefix(1))
            let second = String(words[1].prefix(1))
            return "\(first)\(second)".uppercased()
        } else {
            return String(name.prefix(2)).uppercased()
        }
    }
    
    private var shortFormattedHours: String {
        let hours = subject.hoursStudied
        if hours >= 100 {
            return String(format: "%.0fh", hours)
        } else {
            return String(format: "%.1fh", hours)
        }
    }
}

