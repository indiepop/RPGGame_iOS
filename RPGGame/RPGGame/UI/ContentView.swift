import SwiftUI

struct ContentView: View {
    @State private var player: Player?
    @State private var isLoading = true

    var body: some View {
        Group {
            if isLoading {
                loadingView
            } else if let player = player {
                GameView(player: player, onExit: {
                    SaveSystem.save(player.saveData)
                    self.player = nil
                    refreshSaves()
                })
            } else {
                CharacterSelectionView { selectedPlayer in
                    self.player = selectedPlayer
                }
            }
        }
        .onAppear {
            refreshSaves()
        }
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("加载中...")
                .foregroundColor(.secondary)
        }
    }

    private func refreshSaves() {
        isLoading = true
        DispatchQueue.global(qos: .userInitiated).async {
            _ = SaveSystem.listSaves()
            DispatchQueue.main.async {
                self.isLoading = false
            }
        }
    }
}

#Preview {
    ContentView()
}
