import SwiftData
import SwiftUI

/// The app's only screen: the list of timers.
struct TimerListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: [SortDescriptor(\TimerItem.sortIndex), SortDescriptor(\TimerItem.createdAt)])
    private var timers: [TimerItem]

    @FocusState private var focusedTimer: PersistentIdentifier?
    /// When the app last became active; the elapsed times jump to it without waiting for the next tick.
    @State private var activatedAt = Date.now

    private static let timelineStart = Date.now

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                TimelineView(.periodic(from: Self.timelineStart, by: 10)) { context in
                    let now = max(context.date, activatedAt)
                    List {
                        ForEach(timers) { timer in
                            TimerRow(timer: timer, now: now, focusedTimer: $focusedTimer)
                        }
                        .onDelete(perform: deleteTimers)
                        .onMove(perform: moveTimers)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: focusedTimer) { _, id in
                    guard let id else { return }
                    Task {
                        // Wait until the keyboard is up, then keep the edited row above it.
                        try? await Task.sleep(for: .milliseconds(400))
                        withAnimation {
                            proxy.scrollTo(id)
                        }
                    }
                }
                .navigationTitle("Life Timer")
                .toolbar {
                    if !timers.isEmpty {
                        ToolbarItem(placement: .topBarLeading) {
                            EditButton()
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Add Timer", systemImage: "plus") {
                            addTimer(scrollingWith: proxy)
                        }
                    }
                }
                .overlay {
                    if timers.isEmpty {
                        ContentUnavailableView(
                            "No Timers",
                            systemImage: "hourglass",
                            description: Text("Tap + to start your first timer.")
                        )
                    }
                }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                activatedAt = .now
            }
        }
    }

    /// Appends a timer started now, scrolls to it and focuses its title so it can be typed right away.
    private func addTimer(scrollingWith proxy: ScrollViewProxy) {
        let timer = TimerItem(title: "", sortIndex: (timers.last?.sortIndex ?? 0) + 1)
        modelContext.insert(timer)
        // Saving gives the timer its permanent ID; the temporary one would not match the row's focus value.
        try? modelContext.save()
        let id = timer.persistentModelID
        Task {
            // Give the list a moment to create the new row, and scroll to it so it exists on screen
            // and can take focus. Once the keyboard is up, `onChange(of: focusedTimer)` scrolls again.
            try? await Task.sleep(for: .milliseconds(100))
            proxy.scrollTo(id)
            focusedTimer = id
        }
    }

    private func deleteTimers(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(timers[index])
        }
    }

    private func moveTimers(from source: IndexSet, to destination: Int) {
        let changes = SortOrder.indexesAfterMove(timers.map(\.sortIndex), from: source, to: destination)
        for (position, sortIndex) in changes {
            timers[position].sortIndex = sortIndex
        }
    }
}

#if DEBUG
#Preview {
    TimerListView()
        .tint(Color(uiColor: .appTint))
        .modelContainer(SampleData.makeContainer())
}
#endif
