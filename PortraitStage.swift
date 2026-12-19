import SwiftUI
struct PortraitStage: View {
    let image: UIImage
    var body: some View {
        GeometryReader { g in
                    let w = g.size.width, h = g.size.height
                    ZStack {
                        if w < h * 0.8 || w > h {
                            Image(uiImage: image).resizable().scaledToFill().frame(width:w,height:h).clipped().blur(radius:36).opacity(0.55)
                        }
                        Image(uiImage:image).resizable().scaledToFill()
                            .frame(width:min(w,h),height:min(h,w*1.24)).clipped()
                            .mask(LinearGradient(stops:[.init(color:w>h ? .clear:.black,location:0),.init(color:.black,location:0.08),.init(color:.black,location:0.92),.init(color:w>h ? .clear:.black,location:1)],startPoint:.leading,endPoint:.trailing))
                            .mask(LinearGradient(colors:[.clear,.black,.black,.clear],startPoint:.top,endPoint:.bottom).overlay(LinearGradient(stops:[.init(color:.clear,location:0),.init(color:.black,location:0.07),.init(color:.black,location:0.92),.init(color:.clear,location:1)],startPoint:.top,endPoint:.bottom)))
                    }.frame(width:w,height:h).clipped().accessibilityHidden(true)
        }.background(.black)
    }
}
