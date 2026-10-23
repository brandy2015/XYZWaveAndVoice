import UIKit

/// A layered, gradient waveform. Feed normalized microphone levels from the main thread.
@IBDesignable
public class XYZWaveformView: UIView {
    private var phase: CGFloat = 0
    private var displayedAmplitude: CGFloat = 0
    private var level: CGFloat = 0

    @IBInspectable public var waveColor: UIColor = UIColor(red: 0.20, green: 0.88, blue: 1, alpha: 1)
    @IBInspectable public var secondaryColor: UIColor = UIColor(red: 0.64, green: 0.35, blue: 1, alpha: 1)
    @IBInspectable public var numberOfWaves = 5
    @IBInspectable public var primaryWaveLineWidth: CGFloat = 2.5
    @IBInspectable public var secondaryWaveLineWidth: CGFloat = 1
    @IBInspectable public var idleAmplitude: CGFloat = 0.025
    @IBInspectable public var frequency: CGFloat = 1.25
    @IBInspectable public var density: CGFloat = 2
    @IBInspectable public var phaseShift: CGFloat = -0.055
    @IBInspectable public var _amplitudeMultiply: CGFloat = 3
    @IBInspectable public var glowIntensity: CGFloat = 0.65
    public var amplitude: CGFloat { level }

    public func updateWithLevel(_ value: CGFloat) {
        let safeValue = value.isFinite ? max(0, value) : 0
        let idle = idleAmplitude.isFinite ? max(0, idleAmplitude) : 0
        let multiplier = _amplitudeMultiply.isFinite ? max(0, _amplitudeMultiply) : 0
        let next = max(safeValue, idle) * multiplier
        level = next.isFinite ? next : 0
        // Faster attack and slower release keep quiet pauses fluid.
        let target = min(1, level)
        displayedAmplitude += (target - displayedAmplitude) * (target > displayedAmplitude ? 0.30 : 0.10)
        if phaseShift.isFinite { phase = (phase + phaseShift).truncatingRemainder(dividingBy: .pi * 2) }
        setNeedsDisplay()
    }

    override public func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.clear(bounds)
        if let backgroundColor = backgroundColor {
            context.setFillColor(backgroundColor.cgColor)
            context.fill(bounds)
        }
        guard numberOfWaves > 0, density.isFinite, density > 0,
              bounds.width.isFinite, bounds.width > 0,
              bounds.height.isFinite, bounds.height > 0, frequency.isFinite else { return }
        let width = bounds.width
        let center = bounds.midY
        let count = min(numberOfWaves, 24)
        let samples = max(16, min(1024, Int(min(1024, width / max(0.5, density)))))
        let colors = [waveColor.cgColor, secondaryColor.cgColor, waveColor.cgColor] as CFArray
        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 0.58, 1]) else { return }
        context.setLineCap(.round)
        context.setLineJoin(.round)
        for index in (0..<count).reversed() {
            let depth = CGFloat(index) / CGFloat(max(1, count - 1))
            let path = CGMutablePath()
            for sample in 0...samples {
                let t = CGFloat(sample) / CGFloat(samples)
                let envelope = pow(sin(.pi * t), 2)
                let angle = t * .pi * 2 * frequency + phase + depth * 1.7
                let carrier = sin(angle) * 0.72 + sin(angle * 1.85 - phase * 0.65) * 0.28
                let height = min(bounds.height * 0.38, bounds.height / 2) * (0.16 + displayedAmplitude * 0.84)
                let point = CGPoint(x: t * width, y: center + carrier * envelope * height * (1 - depth * 0.48))
                if sample == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            let stroke = index == 0 ? primaryWaveLineWidth : secondaryWaveLineWidth
            let safeStroke = stroke.isFinite ? min(20, max(0.5, stroke)) : 1
            // A translucent ribbon adds depth without obscuring other layers.
            let ribbon = path.mutableCopy()!
            ribbon.addLine(to: CGPoint(x: width, y: center))
            ribbon.addLine(to: CGPoint(x: 0, y: center))
            ribbon.closeSubpath()
            context.saveGState()
            context.addPath(ribbon)
            context.clip()
            context.setAlpha(0.035 + (1 - depth) * 0.025)
            context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: center), end: CGPoint(x: width, y: center), options: [])
            context.restoreGState()
            let glow = glowIntensity.isFinite ? min(1, max(0, glowIntensity)) : 0
            if glow > 0 {
                context.saveGState()
                context.addPath(path)
                context.setStrokeColor(waveColor.withAlphaComponent((1 - depth * 0.6) * glow * 0.20).cgColor)
                context.setLineWidth(safeStroke + 5)
                context.setShadow(offset: .zero, blur: 14, color: secondaryColor.withAlphaComponent(glow).cgColor)
                context.strokePath()
                context.restoreGState()
            }
            context.saveGState()
            context.addPath(path.copy(strokingWithWidth: safeStroke, lineCap: .round, lineJoin: .round, miterLimit: 1))
            context.clip()
            context.setAlpha(1 - depth * 0.65)
            context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: center), end: CGPoint(x: width, y: center), options: [])
            context.restoreGState()
        }
    }
}
