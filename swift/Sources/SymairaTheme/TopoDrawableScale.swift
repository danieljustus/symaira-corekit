import CoreGraphics

/// Pixel density at which a native topography surface allocates its drawable.
///
/// Every platform but tvOS renders at the screen's native scale. An Apple TV is
/// viewed from the couch and its compositor upscales a 1920x1080 drawable to the
/// 4K panel, so shading a quarter of the fragments looks the same; the shader
/// still receives the drawable scale, which keeps terrain, line widths and
/// protection margins at their point geometry.
enum TopoDrawableScale {
    /// Inputs a surface can pass. Separated from `UIUserInterfaceIdiom` so the
    /// policy is a pure function that also compiles and tests on macOS.
    enum Idiom: Equatable {
        case standard
        case television
    }

    /// `screenScale` is the point-to-pixel factor of the screen. Zero or
    /// negative means "unknown" and falls back to 1, as the surfaces did before.
    static func scale(idiom: Idiom, screenScale: CGFloat) -> CGFloat {
        switch idiom {
        case .television:
            return 1
        case .standard:
            return screenScale > 0 ? screenScale : 1
        }
    }
}
