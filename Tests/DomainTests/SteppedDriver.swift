import LedgerKit

// TODO(AJScanlan/LedgerKit#2): delete this file once LedgerKit ships a public
// `ScriptedDriver` in a test-only product.

/// A generation driver that hands the store its deltas directly, with no
/// `LanguageModelSession` in between.
///
/// `ScriptedLanguageModel` runs inside a real session, and Foundation Models
/// hands out text on its own schedule, so a test can't see an exact partial
/// while that model is parked. This driver can: a delta reaches the store
/// before the driver parks at the next gate.
struct SteppedDriver: GenerationDriving {

    /// One thing the driver does, in order.
    enum Step: Sendable {
        /// Streams a fragment of the reply.
        case delta(String)
        /// Waits until the test opens the gate.
        case park(Gate)
    }

    let model = ModelDescriptor(provider: "whisper-tests", model: "stepped")
    let steps: [Step]

    init(_ steps: [Step]) {
        self.steps = steps
    }

    func generate(_ request: GenerationRequest, streamingInto channel: GenerationChannel) async -> Outcome {
        for step in steps {
            // A driver's whole obligation on a stop is to wind down and say so.
            if Task.isCancelled { return .cancelled }
            switch step {
            case .delta(let text): channel.emit(.delta(text))
            case .park(let gate): await gate.park()
            }
        }
        return .completed(StopInfo())
    }
}

/// A rendezvous between a parked driver and the test watching it.
///
/// Both sides wait: `reached()` returns once the driver has parked, so what
/// the test does next happens at a known point in the stream rather than one it
/// hoped for. `open()` lets the driver go, and is safe to call early.
actor Gate {
    private var arrived = false
    private var opened = false
    private var arrivalWaiters: [CheckedContinuation<Void, Never>] = []
    private var openWaiters: [CheckedContinuation<Void, Never>] = []

    /// Returns once the driver has parked here.
    func reached() async {
        if arrived { return }
        await withCheckedContinuation { arrivalWaiters.append($0) }
    }

    /// Lets a parked driver continue, or lets it straight through if it hasn't arrived.
    func open() {
        opened = true
        for waiter in openWaiters { waiter.resume() }
        openWaiters = []
    }

    /// The driver's side: announces arrival, then waits to be let go.
    fileprivate func park() async {
        arrived = true
        for waiter in arrivalWaiters { waiter.resume() }
        arrivalWaiters = []
        if opened { return }
        await withCheckedContinuation { openWaiters.append($0) }
    }
}
