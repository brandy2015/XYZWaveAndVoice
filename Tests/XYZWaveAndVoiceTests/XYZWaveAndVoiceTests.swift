import XCTest
import UIKit
@testable import XYZWaveAndVoice

final class XYZWaveAndVoiceTests: XCTestCase {
    @MainActor func testAmplitudePreservesValidInput() {
        let view = XYZWaveformView()
        view.updateWithLevel(0.5)
        XCTAssertEqual(view.amplitude, 1.5, accuracy: 0.001)
    }

    @MainActor func testInvalidLevelsAndMultipliersStayFinite() {
        let view = XYZWaveformView()
        for level: CGFloat in [.nan, .infinity, -.infinity, -1] {
            view.updateWithLevel(level)
            XCTAssertTrue(view.amplitude.isFinite)
            XCTAssertGreaterThanOrEqual(view.amplitude, 0)
        }
        view._amplitudeMultiply = .infinity
        view.updateWithLevel(1)
        XCTAssertEqual(view.amplitude, 0)
    }

    @MainActor func testInvalidDrawingConfigurationReturnsWithoutHanging() {
        let view = XYZWaveformView(frame: CGRect(x: 0, y: 0, width: 120, height: 40))
        let renderer = UIGraphicsImageRenderer(size: view.bounds.size)
        for spacing: CGFloat in [0, -1, .nan, .infinity, .leastNonzeroMagnitude] {
            view.density = spacing
            _ = renderer.image { _ in view.draw(view.bounds) }
        }
        view.density = 5
        for count in [0, -1] {
            view.numberOfWaves = count
            _ = renderer.image { _ in view.draw(view.bounds) }
        }
    }
    @MainActor func testGradientWaveRendersWithExtremePublicValues() {
        let view = XYZWaveformView(frame: CGRect(x: 0, y: 0, width: 320, height: 160))
        view.numberOfWaves = Int.max
        view.primaryWaveLineWidth = .nan
        view.glowIntensity = .infinity
        view.updateWithLevel(0.8)
        let image = UIGraphicsImageRenderer(size: view.bounds.size).image { _ in
            view.draw(view.bounds)
        }
        XCTAssertEqual(image.size, view.bounds.size)
    }

}
