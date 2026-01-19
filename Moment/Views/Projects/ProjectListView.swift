import SwiftUI
import SwiftData

struct ProjectListView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Project.name)
    private var allProjects: [Project]

    @State private var showingAddProject = false
    @State private var selectedProject: Project?
    @State private var showArchived = false

    var activeProjects: [Project] {
        allProjects.filter { !$0.isArchived }
    }

    var archivedProjects: [Project] {
        allProjects.filter { $0.isArchived }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Projects")
                    .font(.headline)

                Spacer()

                Button(action: { showingAddProject = true }) {
                    Label("New Project", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
            .padding()

            Divider()

            if activeProjects.isEmpty && archivedProjects.isEmpty {
                EmptyProjectsView(onCreateProject: { showingAddProject = true })
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        // Active projects
                        if !activeProjects.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Active Projects")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal)

                                ForEach(activeProjects) { project in
                                    ProjectRow(project: project) {
                                        selectedProject = project
                                    }
                                }
                            }
                        }

                        // Archived projects
                        if !archivedProjects.isEmpty {
                            DisclosureGroup(
                                isExpanded: $showArchived,
                                content: {
                                    ForEach(archivedProjects) { project in
                                        ProjectRow(project: project) {
                                            selectedProject = project
                                        }
                                        .opacity(0.6)
                                    }
                                },
                                label: {
                                    Text("Archived (\(archivedProjects.count))")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            )
                            .padding(.horizontal)
                        }
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $showingAddProject) {
            ProjectEditorView(mode: .create)
        }
        .sheet(item: $selectedProject) { project in
            ProjectEditorView(mode: .edit(project))
        }
    }
}

// MARK: - Project Row

struct ProjectRow: View {
    let project: Project
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Color indicator
                Circle()
                    .fill(project.color)
                    .frame(width: 12, height: 12)

                // Project info
                VStack(alignment: .leading, spacing: 2) {
                    Text(project.name)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("\(project.totalSessions) sessions • \(project.formattedTotalTime)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                // Edit button
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.05))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Empty Projects View

struct EmptyProjectsView: View {
    let onCreateProject: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "folder")
                .font(.system(size: 48))
                .foregroundColor(.secondary)

            Text("No projects yet")
                .font(.headline)
                .foregroundColor(.secondary)

            Text("Create a project to organize your focus sessions")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button("Create Project", action: onCreateProject)
                .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
    }
}

// MARK: - Project Editor View

struct ProjectEditorView: View {
    enum Mode {
        case create
        case edit(Project)
    }

    let mode: Mode

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var selectedColor: String = Project.presetColors[0]
    @State private var showingDeleteConfirmation = false

    private var project: Project? {
        if case .edit(let project) = mode {
            return project
        }
        return nil
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button("Cancel") {
                    dismiss()
                }

                Spacer()

                Text(mode.isCreate ? "New Project" : "Edit Project")
                    .font(.headline)

                Spacer()

                Button("Save") {
                    save()
                }
                .disabled(name.isEmpty)
                .buttonStyle(.borderedProminent)
            }
            .padding()

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Name field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Name")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        TextField("Project name", text: $name)
                            .textFieldStyle(.roundedBorder)
                    }

                    // Color picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Color")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 12) {
                            ForEach(Project.presetColors, id: \.self) { colorHex in
                                ColorButton(
                                    colorHex: colorHex,
                                    isSelected: selectedColor == colorHex,
                                    action: { selectedColor = colorHex }
                                )
                            }
                        }
                    }

                    // Preview
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Preview")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: selectedColor) ?? .red)
                                .frame(width: 12, height: 12)
                            Text(name.isEmpty ? "Project Name" : name)
                                .foregroundColor(name.isEmpty ? .secondary : .primary)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.1))
                        )
                    }

                    // Statistics (only for edit mode)
                    if let project = project {
                        Divider()

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Statistics")
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            StatRow(label: "Total Sessions", value: "\(project.totalSessions)")
                            StatRow(label: "Total Time", value: project.formattedTotalTime)
                            StatRow(label: "Completion Rate", value: project.formattedCompletionRate)
                        }

                        Divider()

                        // Archive/Delete buttons
                        VStack(spacing: 12) {
                            Button(action: toggleArchive) {
                                Label(
                                    project.isArchived ? "Unarchive Project" : "Archive Project",
                                    systemImage: project.isArchived ? "tray.and.arrow.up" : "archivebox"
                                )
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)

                            Button(role: .destructive) {
                                showingDeleteConfirmation = true
                            } label: {
                                Label("Delete Project", systemImage: "trash")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
                .padding()
            }
        }
        .frame(width: 350, height: 450)
        .onAppear {
            if let project = project {
                name = project.name
                selectedColor = project.colorHex
            }
        }
        .alert("Delete Project?", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteProject()
            }
        } message: {
            Text("This will delete the project. Sessions will become untagged.")
        }
    }

    private func save() {
        if case .create = mode {
            let newProject = Project(name: name, colorHex: selectedColor)
            modelContext.insert(newProject)
        } else if let project = project {
            project.name = name
            project.colorHex = selectedColor
        }

        try? modelContext.save()
        dismiss()
    }

    private func toggleArchive() {
        if let project = project {
            project.isArchived.toggle()
            try? modelContext.save()
            dismiss()
        }
    }

    private func deleteProject() {
        if let project = project {
            modelContext.delete(project)
            try? modelContext.save()
            dismiss()
        }
    }
}

extension ProjectEditorView.Mode {
    var isCreate: Bool {
        if case .create = self {
            return true
        }
        return false
    }
}

// MARK: - Color Button

struct ColorButton: View {
    let colorHex: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color(hex: colorHex) ?? .red)
                    .frame(width: 28, height: 28)

                if isSelected {
                    Circle()
                        .stroke(Color.primary, lineWidth: 2)
                        .frame(width: 34, height: 34)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Stat Row

struct StatRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
        }
        .font(.subheadline)
    }
}

#Preview {
    ProjectListView()
}
