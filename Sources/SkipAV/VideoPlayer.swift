// Copyright 2023–2026 Skip
#if !SKIP_BRIDGE
#if canImport(AVKit)
@_exported import AVKit
#elseif SKIP
import SwiftUI
import androidx.compose.runtime.Composable
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.viewinterop.AndroidView
import androidx.media3.ui.PlayerView
import androidx.media3.ui.AspectRatioFrameLayout
import androidx.media3.ui.compose.ContentFrame
import androidx.media3.ui.compose.SURFACE_TYPE_TEXTURE_VIEW
import androidx.media3.ui.compose.PlayerSurface
import androidx.media3.ui.compose.SURFACE_TYPE_SURFACE_VIEW
import androidx.media3.ui.compose.modifiers.resizeWithContentScale
import androidx.media3.ui.compose.state.rememberPresentationState
import androidx.compose.ui.platform.LocalContext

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
        if usesTextureSurface {
            ComposeContainer(modifier: context.modifier, fillWidth: true, fillHeight: false) { modifier in
                ContentFrame(
                    player: player.mediaPlayer,
                    modifier: modifier,
                    surfaceType: SURFACE_TYPE_TEXTURE_VIEW,
                    contentScale: contentMode == .fill ? ContentScale.Crop : ContentScale.Fit
                )
            }
            return
        }

        ComposeContainer(modifier: context.modifier, fillWidth: true, fillHeight: false) { modifier in
            // we could use the newer Compose PlayerSurface, but unlike the older PlayerView, it doesn't include built-in playback controls, so we would need to create our own
            /*
            player.prepare(LocalContext.current)
            let presentationState = rememberPresentationState(player.mediaPlayer!)
            PlayerSurface(player: player.mediaPlayer!, surfaceType: SURFACE_TYPE_SURFACE_VIEW, modifier: modifier.resizeWithContentScale(ContentScale.Fit, presentationState.videoSizeDp))
             */

            AndroidView(factory: { ctx in
                let playerView = PlayerView(ctx)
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
