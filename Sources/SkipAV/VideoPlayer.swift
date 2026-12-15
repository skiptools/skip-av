// Copyright 2023–2026 Skip
#if !SKIP_BRIDGE
#if canImport(AVKit)
@_exported import AVKit
#elseif SKIP
import SwiftUI
import android.content.Context
import android.view.LayoutInflater
import androidx.compose.runtime.Composable
import androidx.compose.ui.viewinterop.AndroidView
import androidx.media3.ui.PlayerView
import androidx.media3.ui.AspectRatioFrameLayout

public struct VideoPlayer: View {

    let player: AVPlayer
    // SKIP @nobridge
    let contentMode: ContentMode
    let usesTextureSurface: Bool

    var isFullscreen: Binding<Bool>?

    public init(player: AVPlayer) {
        self.init(player: player, isFullscreen: nil, contentMode: .fit, usesTextureSurface: false)
    }

    /// Android-only API to handle fullscreen button
    public init(player: AVPlayer, isFullscreen: Binding<Bool>) {
        self.init(player: player, isFullscreen: isFullscreen, contentMode: .fit, usesTextureSurface: false)
    }

    public init(player: AVPlayer, bridgedContentMode: Int, usesTextureSurface: Bool) {
        self.init(player: player, isFullscreen: nil, contentMode: ContentMode(rawValue: bridgedContentMode) ?? .fit, usesTextureSurface: usesTextureSurface)
    }

    /// Android-only API to fill the frame with the video, cropping it as needed, and to render into a `TextureView`
    /// rather than a `SurfaceView` so that the video clips like other views, e.g. in rounded or scrolling cards.
    ///
    /// `usesTextureSurface` takes effect when the underlying player view is created.
    // SKIP @nobridge
    public init(player: AVPlayer, isFullscreen: Binding<Bool>? = nil, contentMode: ContentMode = .fit, usesTextureSurface: Bool = false) {
        self.player = player
        self.isFullscreen = isFullscreen
        self.contentMode = contentMode
        self.usesTextureSurface = usesTextureSurface
    }

    // SKIP @nobridge
    @Composable public override func ComposeContent(context: ComposeContext) {
        ComposeContainer(modifier: context.modifier, fillWidth: true, fillHeight: false) { modifier in
            AndroidView(factory: { ctx in
                let playerView = Self.makePlayerView(ctx, usesTextureSurface: usesTextureSurface)
                player.prepare(ctx)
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
                playerView.resizeMode = Self.resizeMode(for: contentMode)
            })
        }
    }

    // SKIP @nobridge
    static func makePlayerView(_ ctx: Context, usesTextureSurface: Bool) -> PlayerView {
        // PlayerView only takes its surface type from layout attributes. The layout is looked up by name because the
        // module's R class package depends on the Gradle namespace it is built with.
        let textureLayout = usesTextureSurface ? ctx.resources.getIdentifier("skipav_texture_player_view", "layout", ctx.packageName) : 0
        return textureLayout != 0 ? LayoutInflater.from(ctx).inflate(textureLayout, nil, false) as! PlayerView : PlayerView(ctx)
    }

    // SKIP @nobridge
    static func resizeMode(for contentMode: ContentMode) -> Int {
        return contentMode == .fill ? AspectRatioFrameLayout.RESIZE_MODE_ZOOM : AspectRatioFrameLayout.RESIZE_MODE_FIT
    }
}
#endif
#endif

#if SKIP_BRIDGE
import SkipFuseUI

public extension VideoPlayer {
    /// Android-only API to fill the frame with the video and to render into a `TextureView`.
    init(player: AVPlayer, contentMode: SkipSwiftUI.ContentMode, usesTextureSurface: Bool = false) {
        self.init(player: player, bridgedContentMode: contentMode.rawValue, usesTextureSurface: usesTextureSurface)
    }
}
#endif
