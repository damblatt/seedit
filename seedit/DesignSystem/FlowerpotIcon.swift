import SwiftUI

struct FlowerpotShape: Shape {
    var lineWidth: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let width = rect.width
        let height = rect.height
        let inset = lineWidth / 2

        let topWidth = width * 0.85
        let bottomWidth = width * 0.62
        let bodyTopY = height * 0.32
        let bodyBottomY = height * 0.92

        let topLeft = CGPoint(x: rect.minX + (width - topWidth) / 2, y: rect.minY + bodyTopY)
        let topRight = CGPoint(x: rect.minX + (width + topWidth) / 2, y: rect.minY + bodyTopY)
        let bottomRight = CGPoint(x: rect.minX + (width + bottomWidth) / 2, y: rect.minY + bodyBottomY - inset)
        let bottomLeft = CGPoint(x: rect.minX + (width - bottomWidth) / 2, y: rect.minY + bodyBottomY - inset)

        var path = Path()
        path.move(to: topLeft)
        path.addLine(to: topRight)
        path.addLine(to: bottomRight)
        path.addLine(to: bottomLeft)
        path.closeSubpath()

        let rimHeight = height * 0.14
        let rimRect = CGRect(
            x: rect.minX + (width - topWidth) / 2 - width * 0.04,
            y: rect.minY + bodyTopY - rimHeight,
            width: topWidth + width * 0.08,
            height: rimHeight
        )
        path.addRoundedRect(in: rimRect, cornerSize: CGSize(width: rimHeight / 2, height: rimHeight / 2))

        return path
    }
}

@MainActor
enum FlowerpotTabIcon {
    static let inactive: Image = render(
        fill: Color.black,
        stroke: Color.white
    )

    static func active(accent: Color) -> Image {
        render(
            fill: accent,
            stroke: Color(red: 235/255, green: 237/255, blue: 232/255)
        )
    }

    private static func render(fill: Color, stroke: Color?) -> Image {
        let lineWidth: CGFloat = 1.8
        let renderer = ImageRenderer(content:
            ZStack {
                FlowerpotShape().fill(fill)
                if let stroke {
                    FlowerpotShape(lineWidth: lineWidth).stroke(stroke, lineWidth: lineWidth)
                }
            }
            .frame(width: 28, height: 28)
            .padding(2)
        )
        renderer.scale = 3
        if let uiImage = renderer.uiImage?.withRenderingMode(.alwaysOriginal) {
            return Image(uiImage: uiImage)
        }
        return Image(systemName: "tray")
    }
}

struct FlowerpotIcon: View {
    var size: CGFloat = 24
    var filled: Bool = true

    var body: some View {
        Group {
            if filled {
                FlowerpotShape().fill()
            } else {
                FlowerpotShape(lineWidth: max(1, size * 0.06))
                    .stroke(lineWidth: max(1, size * 0.06))
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: 16) {
        FlowerpotIcon(size: 24)
        ZStack {
            FlowerpotIcon(size: 40)
                .foregroundStyle(.black)
            FlowerpotIcon(size: 40, filled: false)
                .foregroundStyle(.white)
        }
        ZStack {
            FlowerpotIcon(size: 80)
                .foregroundStyle(.black)
            FlowerpotIcon(size: 80, filled: false)
                .foregroundStyle(.white)
        }
    }
    .padding()
    .background(Color.seedBackground)
}
