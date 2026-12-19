import SwiftUI
import UIKit
import Vision
import ImageIO
struct PortraitCamera:UIViewControllerRepresentable {
    let finish:(UIImage?)->Void
    final class Handler:NSObject,UINavigationControllerDelegate,UIImagePickerControllerDelegate {
        let finish:(UIImage?)->Void
        init(_ finish:@escaping (UIImage?)->Void){ self.finish=finish }
        func imagePickerControllerDidCancel(_ picker:UIImagePickerController){ finish(nil) }
        func imagePickerController(_ picker:UIImagePickerController,didFinishPickingMediaWithInfo info:[UIImagePickerController.InfoKey:Any]){ finish(info[.originalImage] as? UIImage) }
    }
    func makeCoordinator()->Handler {Handler(finish)}
    func makeUIViewController(context:Context)->UIImagePickerController {
        let p=UIImagePickerController();p.sourceType = .camera;p.delegate=context.coordinator
        if UIImagePickerController.isCameraDeviceAvailable(.front){p.cameraDevice = .front};return p
    }
    func updateUIViewController(_ p:UIImagePickerController,context:Context){}
}

enum SingleFace {
    static func crop(_ data:Data)throws->Data {
        guard data.count<40000000,let source=CGImageSourceCreateWithData(data as CFData,nil),let cg=CGImageSourceCreateThumbnailAtIndex(source,0,[kCGImageSourceCreateThumbnailFromImageAlways:true,kCGImageSourceCreateThumbnailWithTransform:true,kCGImageSourceThumbnailMaxPixelSize:2048] as CFDictionary) else {throw CocoaError(.fileReadCorruptFile)}
        let detect=VNDetectFaceRectanglesRequest();try VNImageRequestHandler(cgImage:cg,options:[:]).perform([detect])
        guard let faces=detect.results,faces.count==1,let face=faces.first else {throw CocoaError(.fileReadCorruptFile)}
        let w=CGFloat(cg.width),h=CGFloat(cg.height),b=face.boundingBox
        let side=min(w,h,max(w*b.width,h*b.height)*1.88).rounded(.down)
        guard side>=200 else {throw CocoaError(.fileReadCorruptFile)}
        let x=min(w-side,max(0,w*b.midX-side/2)).rounded(),y=min(h-side,max(0,h*(1-b.midY)-side*0.54)).rounded()
        guard let tile=cg.cropping(to:CGRect(x:x,y:y,width:side,height:side)) else {throw CocoaError(.fileReadCorruptFile)}
        let fmt=UIGraphicsImageRendererFormat();fmt.scale=1
        return UIGraphicsImageRenderer(size:CGSize(width:512,height:512),format:fmt).jpegData(withCompressionQuality:0.95){_ in UIImage(cgImage:tile).draw(in:CGRect(x:0,y:0,width:512,height:512))}
    }
}
