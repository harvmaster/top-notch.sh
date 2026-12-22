import SwiftUI

/// An animation of the notch's size, and how much room it needs: SwiftUI can
/// draw past the target while a spring bounces, but not past the window.
struct NotchMotion {
    let animation: Animation
    /// How far a spring swings past its target, as a fraction of the distance.
    let overshoot: Double

    static func spring(response: Double, damping: Double) -> NotchMotion {
        // Without any damping (only possible by editing the file) it would never settle.
        let damping = max(damping, 0.1)
        return NotchMotion(
            animation: .spring(response: response, dampingFraction: damping),
            overshoot: damping < 1 ? exp(-.pi * damping / (1 - damping * damping).squareRoot()) : 0
        )
    }

    static func ease(duration: Double) -> NotchMotion {
        NotchMotion(animation: .easeInOut(duration: duration), overshoot: 0)
    }

    /// The largest size reached on the way from `start` to `target`. Shrinking
    /// counts too: a spring swings below the target first, then back above it.
    ///
    /// An animation that interrupts another takes over its speed, and swings
    /// further than it would from a standstill.
    func largestSize(from start: CGSize, to target: CGSize, interrupting: Bool = false) -> CGSize {
        let overshoot = interrupting ? overshoot * 1.5 : overshoot
        func largest(_ start: CGFloat, _ target: CGFloat) -> CGFloat {
            let swing = abs(target - start) * overshoot
            return max(start, target + (target > start ? swing : swing * overshoot))
        }
        return CGSize(
            width: largest(start.width, target.width).rounded(.up),
            height: largest(start.height, target.height).rounded(.up)
        )
    }
}
