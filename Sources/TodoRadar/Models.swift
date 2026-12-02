import Foundation

struct TodoTask: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var preference: Double   // 선호도 1...5
    var urgency: Double      // 긴급성 1...5
    var difficulty: Double   // 난이도 1...5

    init(id: UUID = UUID(), title: String, preference: Double, urgency: Double, difficulty: Double) {
        self.id = id
        self.title = title
        self.preference = preference
        self.urgency = urgency
        self.difficulty = difficulty
    }

    static let scaleMax: Double = 5

    /// 난이도는 낮을수록 좋은(차트가 커지는) 축이라 안쪽/바깥쪽을 뒤집어서 쓴다.
    /// 난이도 1(쉬움) → 5(바깥 끝), 난이도 5(어려움) → 1(안쪽 끝).
    var easiness: Double {
        Self.scaleMax + 1 - difficulty
    }

    /// 3축(선호·긴급·쉬움)이 120도 간격으로 배치된 거미집(레이더) 차트에서,
    /// 세 변 값으로 만들어지는 삼각형의 실제 넓이.
    /// 넓이 = 1/2 * sin(120°) * (ab + bc + ca)
    var score: Double {
        let sinTheta = sin(2 * Double.pi / 3)
        return 0.5 * sinTheta * (preference * urgency + urgency * easiness + easiness * preference)
    }
}
