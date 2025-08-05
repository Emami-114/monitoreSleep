//
//  Sleep.swift
//  monitoreSleep
//
//  Created by emami-24 on 06.03.25.
//

import Foundation


class WebSocketManager: ObservableObject {
    @Published var message = ""
    @Published var isOpened: Bool = false
    var webSocketTask: URLSessionWebSocketTask?

    func connect() {
        let url = URL(string: "ws://192.168.0.237:81")!

        webSocketTask = URLSession.shared.webSocketTask(with: url)
        webSocketTask?.resume()
        self.ping()
        reciveMessage()
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            if self.webSocketTask?.state != .running {
                print("🔄 Versuche, WebSocket erneut zu verbinden...")
                self.connect()
            }
        }
    }

    func reciveMessage() {
        webSocketTask?.receive { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(.string(let text)):
                DispatchQueue.main.async {
                    self.message = text
                    print("Empfangen: \(text)")
                    if (Float(text) ?? 0.0 > 10 ) {
                        if (!self.isOpened) {
//                            self.openYouTube()
//                            self.lockScreen()
//                            self.sleepMac()
                            self.isOpened = true
                        }
                    }
                }
                self.reciveMessage()
            case .failure(let error):
                print("\(error.localizedDescription)")

            default:
                break
            }
        }
    }

    func ping() {
        webSocketTask?.sendPing { error in
            if let error = error {
                print("Ping fehlgeschlagen: \(error.localizedDescription)")
                self.connect()  // Falls der Ping fehlschlägt, verbinde erneut
            } else {
                print("✅ Ping erfolgreich")
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
            self.ping()
        }
    }
    
    
    func lockScreen() {
        let task = Process()
        task.launchPath = "/usr/bin/pmset"
        task.arguments = ["displaysleepnow"]
        task.launch()
    }

    func sleepMac() {
        let task = Process()
        task.launchPath = "/usr/bin/pmset"
        task.arguments = ["sleepnow"]
        task.launch()
    }

    func openYouTube() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        process.arguments = ["-a", "Google Chrome", "https://www.youtube.com"]

        do {
            try process.run()
        } catch {
            print("Fehler beim Öffnen von YouTube: \(error)")
        }
    }

    func pressMediaPauseKey() {
        let script = "tell application \"System Events\" to key code 16" // 16 = Play/Pause
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]

        do {
            try process.run()
        } catch {
            print("Fehler beim Drücken der Medientaste: \(error)")
        }
    }

    func pauseAllMedia() {
        let script = """
        -- Chrome: Alle Video- und Audio-Elemente pausieren
        tell application "Google Chrome"
            set allTabs to every tab of every window
            repeat with aTab in allTabs
                execute aTab javascript "document.querySelectorAll('video, audio').forEach(el => el.pause());"
            end repeat
        end tell

        -- Safari: Alle Video- und Audio-Elemente pausieren
        tell application "Safari"
            set allTabs to every tab of every window
            repeat with aTab in allTabs
                do JavaScript "document.querySelectorAll('video, audio').forEach(el => el.pause());" in aTab
            end repeat
        end tell
        """

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]

        do {
            try process.run()
        } catch {
            print("Fehler beim Pausieren der Medien: \(error)")
        }
    }
    
    
    func disconnect() {
        webSocketTask?.cancel()
    }
}


