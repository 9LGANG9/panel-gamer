import SwiftUI

struct Profile: Identifiable, Codable, Equatable {
    var id = UUID()
    var game = "Free Fire"
    var name = "Perfil 1"
    var general = 50.0
    var red = 50.0
    var x2 = 50.0
    var x4 = 50.0
    var sniper = 50.0
    var gyro = 50.0
    var btnSize = 60.0
    var btnOpacity = 70.0
    var fingers = "3"
    var fps = "60"
    var gfx = "Alto"
    var gyroOn = false
    var notes = ""
}

final class PanelStore: ObservableObject {
    @Published var profiles: [Profile] { didSet { save() } }
    @Published var currentID: UUID {
        didSet { UserDefaults.standard.set(currentID.uuidString, forKey: "sgpanel.cur") }
    }

    private let key = "sgpanel.profiles.v1"

    init() {
        let loaded: [Profile]
        if let data = UserDefaults.standard.data(forKey: "sgpanel.profiles.v1"),
           let p = try? JSONDecoder().decode([Profile].self, from: data), !p.isEmpty {
            loaded = p
        } else {
            loaded = [Profile()]
        }
        var cur = loaded[0].id
        if let s = UserDefaults.standard.string(forKey: "sgpanel.cur"),
           let u = UUID(uuidString: s),
           loaded.contains(where: { $0.id == u }) {
            cur = u
        }
        profiles = loaded
        currentID = cur
    }

    private func save() {
        if let data = try? JSONEncoder().encode(profiles) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    var index: Int {
        profiles.firstIndex(where: { $0.id == currentID }) ?? 0
    }

    func binding<T>(_ kp: WritableKeyPath<Profile, T>) -> Binding<T> {
        Binding(
            get: { self.profiles[self.index][keyPath: kp] },
            set: { newValue in
                var all = self.profiles
                all[self.index][keyPath: kp] = newValue
                self.profiles = all
            }
        )
    }

    func add() {
        var n = Profile()
        n.game = profiles[index].game
        n.name = "Perfil \(profiles.count + 1)"
        profiles.append(n)
        currentID = n.id
    }

    func duplicate() {
        var c = profiles[index]
        c.id = UUID()
        c.name += " copia"
        profiles.append(c)
        currentID = c.id
    }

    func deleteCurrent() {
        let i = index
        if profiles.count == 1 {
            let n = Profile()
            profiles = [n]
            currentID = n.id
        } else {
            profiles.remove(at: i)
            currentID = profiles[min(i, profiles.count - 1)].id
        }
    }

    func summary() -> String {
        let p = profiles[index]
        var t = "\(p.game) · \(p.name)\n"
        t += "General: \(Int(p.general))\n"
        t += "Mira roja: \(Int(p.red))\n"
        t += "Mira 2x: \(Int(p.x2))\n"
        t += "Mira 4x: \(Int(p.x4))\n"
        t += "Francotirador: \(Int(p.sniper))\n"
        t += "Giroscopio: \(Int(p.gyro))\n"
        t += "Botón de disparo: \(Int(p.btnSize)) · Opacidad: \(Int(p.btnOpacity))\n"
        let gy = p.gyroOn ? "sí" : "no"
        t += "Dedos: \(p.fingers) · FPS: \(p.fps) · Gráficos: \(p.gfx) · Giroscopio: \(gy)"
        if !p.notes.isEmpty { t += "\nNotas: \(p.notes)" }
        return t + "\n— Made by SG"
    }

    func exportJSON() -> String {
        guard let data = try? JSONEncoder().encode(profiles),
              let s = String(data: data, encoding: .utf8) else { return "" }
        return s
    }

    func importJSON(_ text: String) -> Bool {
        guard let data = text.data(using: .utf8),
              let p = try? JSONDecoder().decode([Profile].self, from: data),
              !p.isEmpty else { return false }
        profiles = p
        currentID = p[0].id
        return true
    }
}
