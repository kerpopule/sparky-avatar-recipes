import Foundation
@main struct CheckVoices {
    static func main() throws {
        let key = "pv" + String(repeating:"a",count:32)
        var first = VoiceCatalog(id:"one",name:"Example",voice:key)
        var second = VoiceCatalog(id:"two",name:"Coat",voice:"am_michael")
        try VoiceCatalog.save([first,second])
        second.voice = key
        try VoiceCatalog.save([first,second])
        precondition(VoiceCatalog.all.map(\.voice) == [key,key])
        first.voice="af_heart";second.voice="am_fenrir"
        try VoiceCatalog.save([first,second])
        precondition(VoiceCatalog.library(VoiceCatalog.all)[key]=="Example")
        first.voice="pv" + String(repeating:"b",count:32)
        try VoiceCatalog.save([first,second])
        precondition(Set(VoiceCatalog.library(VoiceCatalog.all).values).contains("Example (2)"))
        print("Reassignment, detached profiles and duplicate names OK")
    }
}
