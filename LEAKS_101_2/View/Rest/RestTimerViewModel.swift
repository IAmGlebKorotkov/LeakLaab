import Foundation

final class RestTimerViewModel {
    
    let state = Observable<TimerState>(.idle)
    let quoteText = Observable<String>("Сделайте передышку.")
    let timerCommand = Observable<TimerCommand?>(nil)
    let triggerAlarm = Observable<Void>(())
    
    private let motivationService: MotivationService
    private let alarmService: AlarmService
    
    private var quoteRefetchTask: Task<Void, Never>?
    
    init(motivationService: MotivationService = URLSessionMotivationService(),
         alarmService: AlarmService = AVAlarmService()) {
        self.motivationService = motivationService
        self.alarmService = alarmService
    }
    
    func toggleAction() {
        switch state.value {
        case .idle:
            state.value = .running
            timerCommand.value = .start(60)
            startRefetchingQuotes()
            fetchSingleQuote()
            
        case .running:
            state.value = .paused
            timerCommand.value = .pause
            quoteRefetchTask?.cancel()
            
        case .paused:
            state.value = .running
            timerCommand.value = .resume
            startRefetchingQuotes()
        }
    }
    
    func stopAction() {
        state.value = .idle
        timerCommand.value = .stop
        quoteRefetchTask?.cancel()
        quoteText.value = "Перерыв отменен."
    }
    
    func timerFinished() {
        state.value = .idle
        quoteRefetchTask?.cancel()
        quoteText.value = "Перерыв окончен! За работу!"
        
        alarmService.playAlarmSound {
            self.triggerAlarm.value = ()
        }
    }
    
    private func fetchSingleQuote() {
        quoteText.value = "Собираем мотивационные цитаты..."
        Task {
            let quote = await motivationService.fetchQuote()
            self.quoteText.value = quote
        }
    }
    
    private func startRefetchingQuotes() {
        quoteRefetchTask?.cancel()
        quoteRefetchTask = Task { [weak self] in
            await self?.scheduleNextQuoteFetch()
        }
    }
    
    private func scheduleNextQuoteFetch() async {
        do {
            try await Task.sleep(nanoseconds: 10_000_000_000)
        } catch {
            print("Quote polling cancelled: \(error.localizedDescription)")
            return
        }
        
        guard !Task.isCancelled else { return }
        
        let quote = await self.motivationService.fetchQuote()
        
        guard !Task.isCancelled else { return }
        
        await MainActor.run {
            self.quoteText.value = quote
        }
        
        await scheduleNextQuoteFetch()
    }
}
