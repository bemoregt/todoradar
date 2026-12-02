import SwiftUI

/// 선호도 · 긴급성 · 난이도 3축 거미집(레이더) 차트.
struct RadarChartView: View {
    let preference: Double
    let urgency: Double
    let difficulty: Double
    var maxValue: Double = 5
    var size: CGFloat = 120
    var fillColor: Color = .accentColor
    var showLabels: Bool = true

    /// 난이도는 낮을수록 좋은 축이라 차트에는 "쉬움"(= maxValue + 1 - 난이도)으로 뒤집어서 그린다.
    private var axes: [(label: String, value: Double)] {
        [("선호", preference), ("긴급", urgency), ("쉬움", maxValue + 1 - difficulty)]
    }

    private let startAngle = -Double.pi / 2
    private let angleStep = 2 * Double.pi / 3

    var body: some View {
        Canvas { context, canvasSize in
            let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
            let radius = min(canvasSize.width, canvasSize.height) / 2 - (showLabels ? 20 : 4)

            func vertex(radius r: CGFloat, axisIndex: Int) -> CGPoint {
                let angle = startAngle + angleStep * Double(axisIndex)
                return CGPoint(x: center.x + r * CGFloat(cos(angle)), y: center.y + r * CGFloat(sin(angle)))
            }

            // 배경 그리드 (동심 삼각형)
            for ring in 1...4 {
                let ringRadius = radius * CGFloat(ring) / 4
                var path = Path()
                for i in 0..<3 {
                    let p = vertex(radius: ringRadius, axisIndex: i)
                    if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
                }
                path.closeSubpath()
                context.stroke(path, with: .color(.secondary.opacity(0.22)), lineWidth: 1)
            }

            // 축 선
            for i in 0..<3 {
                var path = Path()
                path.move(to: center)
                path.addLine(to: vertex(radius: radius, axisIndex: i))
                context.stroke(path, with: .color(.secondary.opacity(0.32)), lineWidth: 1)
            }

            // 데이터 다각형
            var dataPath = Path()
            for i in 0..<3 {
                let value = axes[i].value
                let r = radius * CGFloat(max(0, min(value, maxValue)) / maxValue)
                let p = vertex(radius: r, axisIndex: i)
                if i == 0 { dataPath.move(to: p) } else { dataPath.addLine(to: p) }
            }
            dataPath.closeSubpath()
            context.fill(dataPath, with: .color(fillColor.opacity(0.35)))
            context.stroke(dataPath, with: .color(fillColor), lineWidth: 2)

            // 꼭짓점 점
            for i in 0..<3 {
                let value = axes[i].value
                let r = radius * CGFloat(max(0, min(value, maxValue)) / maxValue)
                let p = vertex(radius: r, axisIndex: i)
                let dot = Path(ellipseIn: CGRect(x: p.x - 3, y: p.y - 3, width: 6, height: 6))
                context.fill(dot, with: .color(fillColor))
            }

            // 축 라벨
            if showLabels {
                for i in 0..<3 {
                    let p = vertex(radius: radius + 16, axisIndex: i)
                    context.draw(
                        Text(axes[i].label).font(.caption2).foregroundStyle(.secondary),
                        at: p
                    )
                }
            }
        }
        .frame(width: size, height: size)
    }
}
