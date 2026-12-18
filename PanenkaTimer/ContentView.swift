import SwiftUI
import UIKit

struct ContentView: View {
    @EnvironmentObject private var timerStore: CookingTimerStore
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView {
            CookingHomeView()
                .tabItem { Label("Vařit", systemImage: "flame") }
            SaucesView()
                .tabItem { Label("Omáčky", systemImage: "drop") }
            TipsView()
                .tabItem { Label("Tipy", systemImage: "sparkles") }
            HistoryView()
                .tabItem { Label("Historie", systemImage: "clock.arrow.circlepath") }
        }
        .tint(Palette.ember)
        .toolbarBackground(Palette.surface, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .onAppear { syncScreenAwake() }
        .onChange(of: timerStore.isCooking) { _ in syncScreenAwake() }
        .onChange(of: scenePhase) { phase in
            if phase == .active { timerStore.refresh() }
            syncScreenAwake()
        }
    }

    private func syncScreenAwake() {
        UIApplication.shared.isIdleTimerDisabled = timerStore.isCooking
    }
}
