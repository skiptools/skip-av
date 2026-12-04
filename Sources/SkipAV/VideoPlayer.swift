// Copyright 2023–2026 Skip
#if !SKIP_BRIDGE
#if canImport(AVKit)
@_exported import AVKit
#elseif SKIP
import SwiftUI
import android.view.LayoutInflater
import androidx.compose.runtime.Composable
import androidx.compose.ui.viewinterop.AndroidView
import androidx.media3.ui.PlayerView
import androidx.media3.ui.AspectRatioFrameLayout

public struct VideoPlayer: View {
    
    let player: AVPlayer
    // SKIP @nobridge
    let contentMode: ContentMode
    private let usesTextureSurface: Bool
    
    var isFullscreen: Binding<Bool>?

    public init(player: AVPlayer) {
        self.init(player: player, contentMode: .fit)
    }

    public init(player: AVPlayer, bridgedContentMode: Int, usesTextureSurface: Bool) {
        self.init(
            player: player,
            contentMode: ContentMode(rawValue: bridgedContentMode) ?? .fit,
            usesTextureSurface: usesTextureSurface
        )
    }

    /// Android-only content mode.
    // SKIP @nobridge
    public init(player: AVPlayer, contentMode: ContentMode, usesTextureSurface: Bool = false) {
        self.player = player
        self.contentMode = contentMode
        self.usesTextureSurface = usesTextureSurface
        self.isFullscreen = nil
    }
    
    /// Android-only API to handle fullscreen button
    public init(player: AVPlayer, isFullscreen: Binding<Bool>) {
        self.init(player: player, isFullscreen: isFullscreen, contentMode: .fit)
    }

    // SKIP @nobridge
    public init(
        player: AVPlayer,
        isFullscreen: Binding<Bool>,
        contentMode: ContentMode
    ) {
        self.player = player
        self.contentMode = contentMode
        self.isFullscreen = isFullscreen
        self.usesTextureSurface = false
    }

    // SKIP @nobridge
    @Composable public override func ComposeContent(context: ComposeContext) {
        ComposeContainer(modifier: context.modifier, fillWidth: true, fillHeight: false) { modifier in
            AndroidView(factory: { ctx in
                let textureLayout = usesTextureSurface
                    ? ctx.resources.getIdentifier("skipav_texture_player_view", "layout", ctx.packageName)
                    : 0
                let playerView: PlayerView
                if textureLayout != 0 {
                    playerView = LayoutInflater.from(ctx).inflate(textureLayout, nil, false) as! PlayerView
                } else {
                    playerView = PlayerView(ctx)
                }
                player.prepare(ctx)
                playerView.resizeMode = contentMode == .fill
                    ? AspectRatioFrameLayout.RESIZE_MODE_ZOOM
                    : AspectRatioFrameLayout.RESIZE_MODE_FIT
                playerView.controllerAutoShow = false // hide controls initially, like on iOS
                playerView.player = player.mediaPlayer
                // Enable fullscreen button and handle fullscreen transitions
                if let isFullscreenBinding = self.isFullscreen {
                    playerView.setControllerOnFullScreenModeChangedListener { isFullScreen in
                        isFullscreenBinding.wrappedValue = isFullScreen
                    }
                }
                return playerView
            }, modifier: modifier, update: { playerView in
                playerView.resizeMode = contentMode == .fill
                    ? AspectRatioFrameLayout.RESIZE_MODE_ZOOM
                    : AspectRatioFrameLayout.RESIZE_MODE_FIT
            })
        }
    }
}
#endif
#endif

#if SKIP_BRIDGE
import SkipFuseUI

public extension VideoPlayer {
    init(player: AVPlayer, contentMode: SkipSwiftUI.ContentMode, usesTextureSurface: Bool = false) {
        self.init(
            player: player,
            bridgedContentMode: contentMode.rawValue,
            usesTextureSurface: usesTextureSurface
        )
    }
}
#endif
