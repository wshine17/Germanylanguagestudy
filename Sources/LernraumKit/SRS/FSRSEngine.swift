import Foundation

/// Pure-Swift, deterministic FSRS-5 (Free Spaced Repetition Scheduler) engine.
/// Zero external dependencies; completely side-effect free and unit-tested.
public struct FSRSEngine: Sendable {
    /// Standard FSRS-5 default parameter weights (w0...w18).
    public static let defaultWeights: [Double] = [
        0.40255, 1.18385, 3.173, 15.69105,
        7.1949, 0.5345, 1.4604, 0.0046,
        1.54575, 0.1192, 1.01925, 1.9395,
        0.11, 0.29605, 2.2698, 0.2315,
        2.9898, 0.51655, 0.6621
    ]

    public let weights: [Double]
    public let maximumIntervalDays: Double

    private let decay: Double = -0.5
    private var factor: Double {
        pow(0.9, 1.0 / decay) - 1.0 // 19.0 / 81.0
    }

    public init(weights: [Double] = FSRSEngine.defaultWeights, maximumIntervalDays: Double = 3650) {
        self.weights = weights.count == 19 ? weights : FSRSEngine.defaultWeights
        self.maximumIntervalDays = maximumIntervalDays
    }

    /// Probability of recalling a memory after `elapsedDays` given stability `stability`.
    public func retrievability(elapsedDays: Double, stability: Double) -> Double {
        guard stability > 0 else { return 0 }
        let safeElapsed = max(0, elapsedDays)
        return pow(1.0 + factor * safeElapsed / stability, decay)
    }

    /// Optimal interval in days to hit `desiredRetention` (clamped between 1 and maximumIntervalDays).
    public func nextIntervalDays(stability: Double, desiredRetention: Double) -> Double {
        let clampedRetention = min(max(desiredRetention, 0.70), 0.98)
        let rawInterval = (stability / factor) * (pow(clampedRetention, 1.0 / decay) - 1.0)
        return min(max(1.0, rawInterval.rounded()), maximumIntervalDays)
    }

    /// Schedules the next FSRS state for a given rating.
    public func schedule(
        current: FSRSProgress,
        rating: FSRSRating,
        now: Date = Date(),
        desiredRetention: Double = 0.90
    ) -> FSRSProgress {
        var next = current
        let elapsedDays: Double
        if let last = current.lastReview {
            elapsedDays = max(0, now.timeIntervalSince(last) / 86_400.0)
        } else {
            elapsedDays = 0
        }

        next.elapsedDays = elapsedDays
        next.lastReview = now

        switch current.state {
        case .new:
            let s = initialStability(for: rating)
            let d = initialDifficulty(for: rating)
            next.stability = s
            next.difficulty = d
            next.reps = 1

            switch rating {
            case .again:
                next.state = .learning
                next.lapses = current.lapses + 1
                next.scheduledDays = 0
                next.dueDate = now.addingTimeInterval(60) // 1 min
            case .hard:
                next.state = .learning
                next.scheduledDays = 0
                next.dueDate = now.addingTimeInterval(5 * 60) // 5 min
            case .good:
                next.state = .learning
                next.scheduledDays = 0
                next.dueDate = now.addingTimeInterval(10 * 60) // 10 min
            case .easy:
                let days = nextIntervalDays(stability: s, desiredRetention: desiredRetention)
                next.state = .review
                next.scheduledDays = days
                next.dueDate = now.addingTimeInterval(days * 86_400.0)
            }

        case .learning, .relearning:
            let baseStability = max(0.1, current.stability)
            let baseDifficulty = current.difficulty > 0 ? current.difficulty : initialDifficulty(for: .good)
            let updatedD = nextDifficulty(current: baseDifficulty, rating: rating)
            let updatedS = shortTermStability(stability: baseStability, rating: rating)
            next.difficulty = updatedD
            next.stability = updatedS
            next.reps = current.reps + 1

            switch rating {
            case .again:
                next.state = current.state
                next.lapses = current.lapses + (current.state == .relearning ? 1 : 0)
                next.scheduledDays = 0
                next.dueDate = now.addingTimeInterval(2 * 60) // 2 min
            case .hard:
                next.state = current.state
                next.scheduledDays = 0
                next.dueDate = now.addingTimeInterval(10 * 60) // 10 min
            case .good:
                let days = nextIntervalDays(stability: updatedS, desiredRetention: desiredRetention)
                next.state = .review
                next.scheduledDays = days
                next.dueDate = now.addingTimeInterval(days * 86_400.0)
            case .easy:
                let boostedS = max(updatedS, initialStability(for: .easy))
                next.stability = boostedS
                let days = max(2.0, nextIntervalDays(stability: boostedS, desiredRetention: desiredRetention))
                next.state = .review
                next.scheduledDays = days
                next.dueDate = now.addingTimeInterval(days * 86_400.0)
            }

        case .review:
            let baseStability = max(0.1, current.stability)
            let baseDifficulty = current.difficulty > 0 ? current.difficulty : initialDifficulty(for: .good)
            let r = retrievability(elapsedDays: elapsedDays, stability: baseStability)
            let updatedD = nextDifficulty(current: baseDifficulty, rating: rating)
            next.difficulty = updatedD
            next.reps = current.reps + 1

            if rating == .again {
                let forgetS = nextForgetStability(difficulty: updatedD, stability: baseStability, retrievability: r)
                next.stability = forgetS
                next.lapses = current.lapses + 1
                next.state = .relearning
                next.scheduledDays = 0
                next.dueDate = now.addingTimeInterval(5 * 60) // 5 min
            } else {
                let recallS = nextRecallStability(
                    difficulty: updatedD,
                    stability: baseStability,
                    retrievability: r,
                    rating: rating
                )
                next.stability = recallS
                let baseDays = nextIntervalDays(stability: recallS, desiredRetention: desiredRetention)
                let adjustedDays: Double
                switch rating {
                case .hard:
                    adjustedDays = max(1.0, min(baseDays, max(1.0, (current.scheduledDays * 1.2).rounded())))
                case .good:
                    adjustedDays = max(1.0, baseDays)
                case .easy:
                    adjustedDays = max(baseDays + 1.0, (baseDays * 1.3).rounded())
                case .again:
                    adjustedDays = 1.0
                }
                next.state = .review
                next.scheduledDays = min(adjustedDays, maximumIntervalDays)
                next.dueDate = now.addingTimeInterval(next.scheduledDays * 86_400.0)
            }
        }

        return next
    }

    /// Computes preview interval strings for all 4 ratings (shown on review buttons).
    public func previewIntervals(
        for progress: FSRSProgress,
        now: Date = Date(),
        desiredRetention: Double = 0.90
    ) -> [FSRSRating: String] {
        var result: [FSRSRating: String] = [:]
        for rating in FSRSRating.allCases {
            let scheduled = schedule(current: progress, rating: rating, now: now, desiredRetention: desiredRetention)
            let seconds = max(60, scheduled.dueDate.timeIntervalSince(now))
            result[rating] = Self.formatInterval(seconds: seconds)
        }
        return result
    }

    public static func formatInterval(seconds: TimeInterval) -> String {
        if seconds < 3600 {
            let minutes = max(1, Int((seconds / 60.0).rounded()))
            return "\(minutes) 分钟"
        } else if seconds < 86_400 {
            let hours = max(1, Int((seconds / 3600.0).rounded()))
            return "\(hours) 小时"
        } else {
            let days = Int((seconds / 86_400.0).rounded())
            if days < 30 {
                return "\(days) 天"
            } else if days < 365 {
                let months = Double(days) / 30.0
                return String(format: "%.1f 个月", months)
            } else {
                let years = Double(days) / 365.0
                return String(format: "%.1f 年", years)
            }
        }
    }

    // MARK: - Internal FSRS-5 Math

    private func initialStability(for rating: FSRSRating) -> Double {
        let index = min(max(rating.rawValue - 1, 0), 3)
        return max(0.1, weights[index])
    }

    private func initialDifficulty(for rating: FSRSRating) -> Double {
        let d0 = weights[4] - exp(weights[5] * Double(rating.rawValue - 1)) + 1.0
        return clampDifficulty(d0)
    }

    private func nextDifficulty(current: Double, rating: FSRSRating) -> Double {
        let delta = -weights[6] * (Double(rating.rawValue) - 3.0)
        let damped = current + delta * (10.0 - current) / 9.0
        let meanTarget = initialDifficulty(for: .easy)
        let reverted = weights[7] * meanTarget + (1.0 - weights[7]) * damped
        return clampDifficulty(reverted)
    }

    private func shortTermStability(stability: Double, rating: FSRSRating) -> Double {
        let growth = exp(weights[17] * (Double(rating.rawValue) - 3.0 + weights[18]))
        return max(0.1, stability * growth)
    }

    private func nextRecallStability(
        difficulty: Double,
        stability: Double,
        retrievability: Double,
        rating: FSRSRating
    ) -> Double {
        let hardPenalty = rating == .hard ? weights[15] : 1.0
        let easyBonus = rating == .easy ? weights[16] : 1.0
        let multiplier = 1.0 + exp(weights[8])
            * (11.0 - difficulty)
            * pow(stability, -weights[9])
            * (exp((1.0 - retrievability) * weights[10]) - 1.0)
            * hardPenalty
            * easyBonus
        return max(stability, stability * multiplier)
    }

    private func nextForgetStability(
        difficulty: Double,
        stability: Double,
        retrievability: Double
    ) -> Double {
        let raw = weights[11]
            * pow(difficulty, -weights[12])
            * (pow(stability + 1.0, weights[13]) - 1.0)
            * exp((1.0 - retrievability) * weights[14])
        return max(0.1, min(raw, stability))
    }

    private func clampDifficulty(_ value: Double) -> Double {
        min(max(value, 1.0), 10.0)
    }
}
