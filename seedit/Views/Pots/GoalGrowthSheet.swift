import SwiftUI

struct VineGrowthView: View {
    let progress: Double
    let swayPhase: Double

    @Environment(\.seedAccent) private var accent

    var body: some View {
        Canvas { ctx, size in
            let width = size.width
            let height = size.height
            let groundY = height * 0.96

            let potTopWidth = width * 0.32
            let potBottomWidth = width * 0.22
            let potHeight = height * 0.15
            let potRect = CGRect(
                x: width / 2 - potTopWidth / 2,
                y: groundY - potHeight,
                width: potTopWidth,
                height: potHeight
            )
            let potPath = Path { path in
                let topLeft = CGPoint(x: potRect.minX, y: potRect.minY)
                let topRight = CGPoint(x: potRect.maxX, y: potRect.minY)
                let bottomRight = CGPoint(x: width / 2 + potBottomWidth / 2, y: potRect.maxY)
                let bottomLeft = CGPoint(x: width / 2 - potBottomWidth / 2, y: potRect.maxY)
                path.move(to: topLeft)
                path.addLine(to: topRight)
                path.addLine(to: bottomRight)
                path.addLine(to: bottomLeft)
                path.closeSubpath()
            }
            ctx.fill(potPath, with: .color(accent.opacity(0.85)))

            let rimRect = CGRect(
                x: potRect.minX - width * 0.02,
                y: potRect.minY - height * 0.025,
                width: potRect.width + width * 0.04,
                height: height * 0.035
            )
            let rimPath = Path(roundedRect: rimRect, cornerSize: CGSize(width: 6, height: 6))
            ctx.fill(rimPath, with: .color(accent))

            guard progress > 0 else { return }

            let baseX = width / 2
            let baseY = potRect.minY - height * 0.015
            let maxStemHeight = baseY - height * 0.18
            let stemHeight = max(maxStemHeight, 0) * progress

            let segments = 28
            let amplitude = width * 0.15 * progress
            let sway = sin(swayPhase * .pi * 2) * width * 0.015

            var stemPath = Path()
            stemPath.move(to: CGPoint(x: baseX, y: baseY))
            for i in 1...segments {
                let t = Double(i) / Double(segments)
                let y = baseY - stemHeight * t
                let x = baseX + sin(t * .pi * 3) * amplitude * t + sway * t
                stemPath.addLine(to: CGPoint(x: x, y: y))
            }
            ctx.stroke(stemPath, with: .color(accent), style: StrokeStyle(lineWidth: max(2, width * 0.012), lineCap: .round, lineJoin: .round))

            let leafCount = max(2, Int(round(progress * 7)))
            for i in 1...leafCount {
                let t = Double(i) / Double(leafCount + 1)
                let y = baseY - stemHeight * t
                let x = baseX + sin(t * .pi * 3) * amplitude * t + sway * t
                let side: CGFloat = i.isMultiple(of: 2) ? 1 : -1
                drawLeaf(ctx: ctx, at: CGPoint(x: x, y: y), side: side, size: width * 0.07 * (0.7 + progress * 0.6))
            }

            let topPoint = CGPoint(
                x: baseX + sin(.pi * 3) * amplitude + sway,
                y: baseY - stemHeight
            )
            if progress > 0.55 {
                let bloomT = min(max((progress - 0.55) / 0.35, 0), 1)
                let flowerSize = width * 0.13 * bloomT
                drawFlower(ctx: ctx, at: topPoint, size: flowerSize, rotation: swayPhase * .pi * 0.1)
            }
        }
    }

    private func drawLeaf(ctx: GraphicsContext, at point: CGPoint, side: CGFloat, size: CGFloat) {
        var leaf = Path()
        let tip = CGPoint(x: point.x + side * size, y: point.y - size * 0.3)
        leaf.move(to: point)
        leaf.addQuadCurve(
            to: tip,
            control: CGPoint(x: point.x + side * size * 0.4, y: point.y - size * 1.0)
        )
        leaf.addQuadCurve(
            to: point,
            control: CGPoint(x: point.x + side * size * 0.6, y: point.y + size * 0.3)
        )
        ctx.fill(leaf, with: .color(accent.opacity(0.85)))
    }

    private func drawFlower(ctx: GraphicsContext, at point: CGPoint, size: CGFloat, rotation: Double) {
        guard size > 0 else { return }
        let petalCount = 5
        let petalLength = size * 0.95
        let petalWidth = size * 0.45

        for i in 0..<petalCount {
            let angle = (Double(i) / Double(petalCount)) * .pi * 2 + rotation - .pi / 2
            let tip = CGPoint(
                x: point.x + cos(angle) * petalLength,
                y: point.y + sin(angle) * petalLength
            )
            let perpAngle = angle + .pi / 2
            let c1 = CGPoint(
                x: point.x + cos(angle) * petalLength * 0.5 + cos(perpAngle) * petalWidth,
                y: point.y + sin(angle) * petalLength * 0.5 + sin(perpAngle) * petalWidth
            )
            let c2 = CGPoint(
                x: point.x + cos(angle) * petalLength * 0.5 - cos(perpAngle) * petalWidth,
                y: point.y + sin(angle) * petalLength * 0.5 - sin(perpAngle) * petalWidth
            )
            var petal = Path()
            petal.move(to: point)
            petal.addQuadCurve(to: tip, control: c1)
            petal.addQuadCurve(to: point, control: c2)
            ctx.fill(petal, with: .color(accent.opacity(0.9)))
        }

        let centerRadius = size * 0.3
        let center = Path(ellipseIn: CGRect(
            x: point.x - centerRadius,
            y: point.y - centerRadius,
            width: centerRadius * 2,
            height: centerRadius * 2
        ))
        ctx.fill(center, with: .color(Color(red: 1.0, green: 0.92, blue: 0.55)))

        let highlightRadius = size * 0.1
        let highlight = Path(ellipseIn: CGRect(
            x: point.x - highlightRadius - size * 0.05,
            y: point.y - highlightRadius - size * 0.05,
            width: highlightRadius * 2,
            height: highlightRadius * 2
        ))
        ctx.fill(highlight, with: .color(Color.white.opacity(0.7)))
    }
}
