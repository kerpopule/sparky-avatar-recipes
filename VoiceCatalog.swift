import Foundation
struct VoiceCatalog: Codable {
    let id:String
    var name:String
    var voice:String
    static var all:[Self] { (try? JSONDecoder().decode([Self].self,from:UserDefaults.standard.data(forKey:"af.faces") ?? Data())) ?? [] }
    static func library(_ faces:[Self])->[String:String] {
        var bank=UserDefaults.standard.dictionary(forKey:"af.voiceNames") as? [String:String] ?? [:]
        for f in faces where f.custom && f.voice.hasPrefix("pv") && bank[f.voice]==nil {
            var label=f.name;var n=1
            while bank.values.contains(label){n+=1;label=f.name+" (\(n))"}
            bank[f.voice]=label
        }
        return bank
    }
    static func save(_ faces:[Self]) throws {
        let data=try JSONEncoder().encode(faces)
        UserDefaults.standard.set(library(all+faces),forKey:"af.voiceNames")
        UserDefaults.standard.set(data,forKey:"af.faces")
    }
    var custom:Bool {id != "nova" && id != "mira"}
}
