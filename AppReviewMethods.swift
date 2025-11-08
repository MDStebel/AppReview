/// Call this once when the main app content is displayed
func requestReview(after seconds: TimeInterval) {
    // Delegate to standardized retry helper; first attempt uses randomized 90–120s.
    retryReviewRequest(attempt: 1, maxAttempts: 3)
}

/// Retry mechanism for when the app isn't in foreground when review is attempted
private func retryReviewRequest(attempt: Int, maxAttempts: Int) {
    guard attempt <= maxAttempts else { return }

    // First attempt: 90–120s randomized. Retries: fixed 45s.
    let delay: Duration = (attempt == 1)
        ? .seconds(Double.random(in: 90...120))
        : .seconds(45)

    Task {
        try await Task.sleep(for: delay)
        await MainActor.run {
            guard let scene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive }) else {
                // Not ready; schedule next retry
                retryReviewRequest(attempt: attempt + 1, maxAttempts: maxAttempts)
                return
            }

            if #available(iOS 18.0, *) {
                AppStore.requestReview(in: scene)
            } else {
                SKStoreReviewController.requestReview(in: scene)
            }
        }
    }
}
