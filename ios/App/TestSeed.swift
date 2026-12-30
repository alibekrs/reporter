#if DEBUG
import Foundation

/// Тур (UITests): каждая часть начинает с чистого приложения («empty») или с готовых данных («full»), поэтому
/// части не зависят друг от друга и сорвавшуюся можно повторить. В IPA (сборка Release) этого нет.
@MainActor
enum TestSeed {
    static let mode = ProcessInfo.processInfo.environment["REPORTER_SEED"]

    static func reset() {
        guard mode != nil else { return }
        try? FileManager.default.removeItem(at: Store.file)
        if let id = Bundle.main.bundleIdentifier { UserDefaults.standard.removePersistentDomain(forName: id) }
        for k in [AppLock.pinKey, RecoveryKey.keychain, BackupCrypto.passwordKey] { Keychain.set(k, "") }
    }

    /// То же, что первая часть тура заводит руками, плюс двенадцать сотрудников.
    static func fill(_ s: Store) {
        func add(_ last: String, _ first: String = "", _ middle: String = "", _ position: String = "") {
            var e = s.newEmployee(unitId: "")
            for (k, v) in ["last_name": last, "first_name": first, "middle_name": middle, "position": position] {
                e[k] = .string(v)
            }
            _ = s.saveEmployee(e)
        }
        let who = "Иванов Иван Петрович", day = Dates.workday(Date())
        add("Иванов", "Иван", "Петрович", "Инженер")
        for i in 1...12 { add(String(format: "Тестов %02ld", i)) }
        do {
            try s.saveEntry(uid: nil, date: day, employee: who, description: "Не печатает принтер",
                            actions: "Заменил картридж", result: "Печатает в штатном режиме")
            try s.saveEntry(uid: nil, date: day, employee: who, description: "Замятие бумаги в принтере",
                            actions: "Извлёк замятую бумагу, почистил ролики", result: "Принтер печатает в штатном режиме")
            _ = try s.saveCart(id: 0, date: Date(), employee: who, model: "285", qty: 1, note: "", allowUnknown: false)
        } catch { fatalError("данные для тура: \(error)") }
    }
}
#endif
