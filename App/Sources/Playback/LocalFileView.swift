import SwiftUI

/// A local file playing with the music removed: the player, the file's name, and the
/// Remove music switch (also in the player's menu).
struct LocalFileView: View {
    let url: URL
    var voicesOnly = false
    let player: PlayerModel

    var body: some View {
        VStack(spacing: 0) {
            PlayerSurface(player: player, thumbnail: nil, musicButton: !voicesOnly)
            List {
                Group {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(url.deletingPathExtension().lastPathComponent)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.ink)
                        Text("On this iPhone · \(url.pathExtension.uppercased())")
                            .font(.footnote)
                            .foregroundStyle(.muted)
                    }
                    if voicesOnly {
                        Label("Saved without music", systemImage: "music.note.slash").foregroundStyle(.muted)
                    } else {
                        RemoveMusicRow(player: player)
                    }
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
        }
        .paperPage()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(player.fullScreen ? .hidden : .visible, for: .navigationBar)
        .task { await player.playFile(url, voicesOnly: voicesOnly) }
        .fullScreenCover(isPresented: Binding(get: { player.fullScreen }, set: { player.fullScreen = $0 })) {
            if let layer = player.layer { FullScreenVideo(watch: player, layer: layer, musicButton: !voicesOnly) }
        }
        .onChange(of: player.fullScreen) { _, on in FullScreenVideo.rotate(on ? .landscape : .portrait) }
    }
}
