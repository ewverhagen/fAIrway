import SwiftUI

struct SettingsView: View {

    @EnvironmentObject
    private var appModel: AppModel

    @State
    private var apiKeyInput: String = ""

    @State
    private var isRevealed = false

    @State
    private var savedKeyPreview: String?

    @State
    private var saveConfirmation: String?

    @State
    private var savedGolf4WatchEmail: String?

    @State
    private var cacheClearedConfirmation: String?

    @State
    private var courses: [CourseRating] = []

    @State
    private var editingCourse: String?

    @State
    private var courseNameInput: String = ""

    @State
    private var courseRatingInput: String = ""

    @State
    private var slopeRatingInput: String = ""

    @State
    private var ratingBasisHolesInput: Int = 18

    @State
    private var noteInput: String = ""

    @State
    private var courseFormError: String?

    @State
    private var courseFormConfirmation: String?

    @State
    private var courseSearchQuery: String = ""

    @State
    private var courseSearchResults: [CourseSearchResult] = []

    @State
    private var isSearchingCourses = false

    @State
    private var courseSearchError: String?


    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: Design.Layout.sectionSpacing
            ) {

                VStack(
                    alignment: .leading,
                    spacing: Design.Spacing.xSmall
                ) {

                    Text("Settings")
                        .font(Design.Font.pageTitle)
                        .bold()

                }


                InfoCard(
                    title: "OpenAI API Key"
                ) {

                    VStack(
                        alignment: .leading,
                        spacing: Design.Spacing.medium
                    ) {

                        Text(
                            "Used to generate the AI insights on the Insights page. Stored in your Mac's Keychain, not in a plain file — only this app can read it back."
                        )
                        .font(Design.Font.caption)
                        .foregroundColor(Design.Color.secondaryText)


                        if let savedKeyPreview {

                            HStack {

                                Label(
                                    "Saved: \(savedKeyPreview)",
                                    systemImage: "checkmark.circle.fill"
                                )
                                .font(Design.Font.caption)
                                .foregroundColor(Design.Color.positive)

                                Spacer()

                                Button("Remove") {

                                    KeychainService.shared.deleteAPIKey()

                                    self.savedKeyPreview = nil
                                    self.apiKeyInput = ""
                                    self.saveConfirmation = nil

                                }
                                .buttonStyle(.plain)
                                .foregroundColor(Design.Color.negative)
                                .font(Design.Font.caption)

                            }

                        }


                        HStack {

                            Group {

                                if isRevealed {

                                    TextField(
                                        "sk-...",
                                        text: $apiKeyInput
                                    )

                                } else {

                                    SecureField(
                                        "sk-...",
                                        text: $apiKeyInput
                                    )

                                }

                            }
                            .textFieldStyle(.roundedBorder)
                            .font(Design.Font.monospaced)

                            Button {

                                isRevealed.toggle()

                            } label: {

                                Image(
                                    systemName: isRevealed
                                        ? "eye.slash"
                                        : "eye"
                                )

                            }
                            .buttonStyle(.plain)

                        }


                        HStack {

                            Button("Save") {

                                let trimmed = apiKeyInput.trimmingCharacters(
                                    in: .whitespacesAndNewlines
                                )

                                guard !trimmed.isEmpty else {
                                    return
                                }

                                KeychainService.shared.saveAPIKey(trimmed)

                                savedKeyPreview = Self.maskedPreview(
                                    of: trimmed
                                )

                                apiKeyInput = ""
                                isRevealed = false
                                saveConfirmation = "Saved."

                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(
                                apiKeyInput.trimmingCharacters(
                                    in: .whitespacesAndNewlines
                                ).isEmpty
                            )

                            if let saveConfirmation {

                                Text(saveConfirmation)
                                    .font(Design.Font.caption)
                                    .foregroundColor(Design.Color.secondaryText)

                            }

                        }

                    }

                }
                .frame(maxWidth: 520)


                InfoCard(
                    title: "Golf4Watch Account"
                ) {

                    VStack(
                        alignment: .leading,
                        spacing: Design.Spacing.medium
                    ) {

                        if let savedGolf4WatchEmail {

                            HStack {

                                Label(
                                    "Signed in as \(savedGolf4WatchEmail)",
                                    systemImage: "checkmark.circle.fill"
                                )
                                .font(Design.Font.caption)
                                .foregroundColor(Design.Color.positive)

                                Spacer()

                                Button("Forget Login") {

                                    KeychainService.shared.delete()

                                    self.savedGolf4WatchEmail = nil

                                }
                                .buttonStyle(.plain)
                                .foregroundColor(Design.Color.negative)
                                .font(Design.Font.caption)

                            }

                        } else {

                            Text(
                                "No saved login. Use \"Sync Golf4Watch\" in the sidebar to sign in — check \"remember me\" there to save it here."
                            )
                            .font(Design.Font.caption)
                            .foregroundColor(Design.Color.secondaryText)

                        }

                    }

                }
                .frame(maxWidth: 520)


                InfoCard(
                    title: "Course Ratings"
                ) {

                    VStack(
                        alignment: .leading,
                        spacing: Design.Spacing.medium
                    ) {

                        Group {

                        Text(
                            "Course Rating and Slope Rating for each course you've played — used for your handicap and Stableford points. Name must match exactly how Golf4Watch records it, including quirks like \"zonder hazards\"."
                        )
                        .font(Design.Font.caption)
                        .foregroundColor(Design.Color.secondaryText)


                        if courses.isEmpty {

                            Text("No courses configured yet.")
                                .font(Design.Font.caption)
                                .foregroundColor(Design.Color.secondaryText)

                        } else {

                            VStack(
                                alignment: .leading,
                                spacing: Design.Spacing.small
                            ) {

                                ForEach(courses) { course in

                                    VStack(
                                        alignment: .leading,
                                        spacing: Design.Spacing.xxSmall
                                    ) {

                                        HStack {

                                            VStack(
                                                alignment: .leading,
                                                spacing: Design.Spacing.xxSmall
                                            ) {

                                                Text(course.course)
                                                    .font(Design.Font.body)
                                                    .fontWeight(.medium)

                                                Text(
                                                    "CR \(course.courseRatingText) / Slope \(course.slopeRatingText) · \(course.ratingBasisHolesText)"
                                                )
                                                .font(Design.Font.caption)
                                                .foregroundColor(Design.Color.secondaryText)

                                            }

                                            Spacer()

                                            Button("Edit") {

                                                beginEditing(course)

                                            }
                                            .buttonStyle(.plain)
                                            .font(Design.Font.caption)

                                            Button("Delete") {

                                                Task {

                                                    try? await appModel.deleteCourseRating(
                                                        course: course.course
                                                    )

                                                    await reloadCourses()

                                                }

                                            }
                                            .buttonStyle(.plain)
                                            .foregroundColor(Design.Color.negative)
                                            .font(Design.Font.caption)

                                        }

                                        if let note = course.note, !note.isEmpty {

                                            Text(note)
                                                .font(Design.Font.footnote)
                                                .foregroundColor(Design.Color.tertiaryText)

                                        }

                                    }

                                    Divider()

                                }

                            }

                        }


                        Divider()


                        Text(
                            editingCourse == nil
                                ? "Add a Course"
                                : "Editing \"\(editingCourse ?? "")\""
                        )
                        .font(Design.Font.caption)
                        .fontWeight(.semibold)


                        if editingCourse == nil {

                            HStack {

                                TextField(
                                    "Search Golf4Watch by name or city",
                                    text: $courseSearchQuery
                                )
                                .textFieldStyle(.roundedBorder)
                                .onSubmit {

                                    runCourseSearch()

                                }

                                Button("Search") {

                                    runCourseSearch()

                                }
                                .disabled(
                                    courseSearchQuery.trimmingCharacters(
                                        in: .whitespaces
                                    ).isEmpty
                                    || isSearchingCourses
                                )

                            }

                            if isSearchingCourses {

                                ProgressView()
                                    .controlSize(.small)

                            }

                            if let courseSearchError {

                                Text(courseSearchError)
                                    .font(Design.Font.caption)
                                    .foregroundColor(Design.Color.negative)

                            }

                            if !courseSearchResults.isEmpty {

                                VStack(
                                    alignment: .leading,
                                    spacing: Design.Spacing.xxSmall
                                ) {

                                    ForEach(courseSearchResults) { result in

                                        Button {

                                            courseNameInput = result.name
                                            courseSearchResults = []
                                            courseSearchQuery = ""

                                        } label: {

                                            VStack(
                                                alignment: .leading,
                                                spacing: 2
                                            ) {

                                                Text(result.name)
                                                    .font(Design.Font.body)

                                                Text(result.locationText)
                                                    .font(Design.Font.caption)
                                                    .foregroundColor(Design.Color.secondaryText)

                                            }
                                            .frame(
                                                maxWidth: .infinity,
                                                alignment: .leading
                                            )

                                        }
                                        .buttonStyle(.plain)

                                        Divider()

                                    }

                                }
                                .padding(Design.Spacing.small)
                                .background(
                                    Color(nsColor: .controlBackgroundColor)
                                )
                                .cornerRadius(6)

                            }

                            Text(
                                "Search Golf4Watch to get the exact course name they use, or just type it below — either works, the name just has to match exactly."
                            )
                            .font(Design.Font.footnote)
                            .foregroundColor(Design.Color.tertiaryText)

                        }

                        }


                        TextField(
                            "Course name (exact Golf4Watch spelling)",
                            text: $courseNameInput
                        )
                        .textFieldStyle(.roundedBorder)

                        Text(
                            "Changing the name here adds a new entry rather than renaming — delete the old one separately if you rename a course."
                        )
                        .font(Design.Font.footnote)
                        .foregroundColor(Design.Color.tertiaryText)


                        HStack {

                            TextField(
                                "Course Rating (e.g. 70.0)",
                                text: $courseRatingInput
                            )
                            .textFieldStyle(.roundedBorder)

                            TextField(
                                "Slope Rating (e.g. 129)",
                                text: $slopeRatingInput
                            )
                            .textFieldStyle(.roundedBorder)

                        }


                        Picker(
                            "Numbers are for",
                            selection: $ratingBasisHolesInput
                        ) {

                            Text("9 holes").tag(9)
                            Text("18 holes").tag(18)

                        }
                        .pickerStyle(.segmented)


                        TextField(
                            "Note (optional) — source, confidence, tee used...",
                            text: $noteInput
                        )
                        .textFieldStyle(.roundedBorder)


                        HStack {

                            let saveButtonTitle = editingCourse == nil
                                ? "Add Course"
                                : "Save Changes"

                            Button(saveButtonTitle) {

                                saveCourseForm()

                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(
                                courseNameInput.trimmingCharacters(in: .whitespaces).isEmpty
                                || Double(courseRatingInput) == nil
                                || Int(slopeRatingInput) == nil
                            )

                            if editingCourse != nil {

                                Button("Cancel") {

                                    resetCourseForm()

                                }
                                .buttonStyle(.plain)

                            }

                            if let courseFormConfirmation {

                                Text(courseFormConfirmation)
                                    .font(Design.Font.caption)
                                    .foregroundColor(Design.Color.secondaryText)

                            }

                            if let courseFormError {

                                Text(courseFormError)
                                    .font(Design.Font.caption)
                                    .foregroundColor(Design.Color.negative)

                            }

                        }

                    }

                }
                .frame(maxWidth: 520)


                InfoCard(
                    title: "Cached Data"
                ) {

                    VStack(
                        alignment: .leading,
                        spacing: Design.Spacing.medium
                    ) {

                        Text(
                            "Round details are cached locally after the first time you open them, so reopening a round doesn't need Python again. Clear this if numbers look stale after a sync, or after an update changes how something's calculated."
                        )
                        .font(Design.Font.caption)
                        .foregroundColor(Design.Color.secondaryText)

                        HStack {

                            Button("Clear Cached Round Data") {

                                appModel.clearRoundDetailCache()

                                cacheClearedConfirmation = "Cleared."

                            }
                            .buttonStyle(.bordered)

                            if let cacheClearedConfirmation {

                                Text(cacheClearedConfirmation)
                                    .font(Design.Font.caption)
                                    .foregroundColor(Design.Color.secondaryText)

                            }

                        }

                    }

                }
                .frame(maxWidth: 520)


            }
            .padding(Design.Layout.pagePadding)
            .frame(
                maxWidth: Design.Layout.maxWidth,
                alignment: .topLeading
            )

        }
        .background(
            Color(
                nsColor: .windowBackgroundColor
            )
        )
        .onAppear {

            if let existing = KeychainService.shared.loadAPIKey() {

                savedKeyPreview = Self.maskedPreview(
                    of: existing
                )

            }

            if let credentials = KeychainService.shared.load() {

                savedGolf4WatchEmail = credentials.email

            }

            Task {

                await reloadCourses()

            }

        }

    }


    /// e.g. "sk-proj-abc123...xyz9" -> "sk-...xyz9" — enough to recognize
    /// which key it is without displaying the whole thing at rest.
    private static func maskedPreview(
        of key: String
    ) -> String {

        guard key.count > 8 else {

            return String(
                repeating: "•",
                count: key.count
            )

        }

        let prefix = key.prefix(3)
        let suffix = key.suffix(4)

        return "\(prefix)...\(suffix)"

    }


    // MARK: - Course Ratings Helpers

    private func reloadCourses() async {

        courses = await appModel.courseRatings()

    }

    private func runCourseSearch() {

        let query = courseSearchQuery.trimmingCharacters(
            in: .whitespaces
        )

        guard !query.isEmpty else {
            return
        }

        courseSearchError = nil
        isSearchingCourses = true

        Task {

            defer {

                isSearchingCourses = false

            }

            do {

                courseSearchResults = try await appModel.searchCourses(
                    query: query
                )

                if courseSearchResults.isEmpty {

                    courseSearchError = "No matches on Golf4Watch."

                }

            } catch {

                courseSearchResults = []

                courseSearchError = error.localizedDescription

            }

        }

    }

    private func beginEditing(
        _ course: CourseRating
    ) {

        editingCourse = course.course
        courseNameInput = course.course
        courseRatingInput = course.courseRatingText
        slopeRatingInput = course.slopeRatingText
        ratingBasisHolesInput = course.ratingBasisHoles
        noteInput = course.note ?? ""
        courseFormError = nil
        courseFormConfirmation = nil

    }

    private func resetCourseForm() {

        editingCourse = nil
        courseNameInput = ""
        courseRatingInput = ""
        slopeRatingInput = ""
        ratingBasisHolesInput = 18
        noteInput = ""
        courseFormError = nil
        courseFormConfirmation = nil
        courseSearchQuery = ""
        courseSearchResults = []
        courseSearchError = nil

    }

    private func saveCourseForm() {

        let name = courseNameInput.trimmingCharacters(
            in: .whitespaces
        )

        guard
            !name.isEmpty,
            let rating = Double(courseRatingInput),
            let slope = Int(slopeRatingInput)
        else {

            courseFormError = "Check the course name, rating, and slope."

            return

        }

        let note = noteInput.trimmingCharacters(
            in: .whitespaces
        )

        courseFormError = nil

        Task {

            do {

                try await appModel.saveCourseRating(
                    course: name,
                    courseRating: rating,
                    slopeRating: slope,
                    ratingBasisHoles: ratingBasisHolesInput,
                    note: note.isEmpty ? nil : note
                )

                await reloadCourses()

                resetCourseForm()

                courseFormConfirmation = "Saved."

            } catch {

                courseFormError = "Couldn't save — try again."

            }

        }

    }

}

struct SettingsView_Previews: PreviewProvider {

    static var previews: some View {

        SettingsView()
            .environmentObject(
                AppModel()
            )
            .frame(width: 700, height: 500)

    }

}

