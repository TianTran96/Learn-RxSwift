//
//  PhotoWriter.swift
//  Combinestagram
//
//  Created by Trần Chí Thiện on 12/12/25.
//

import RxSwift
import UIKit
import Photos

class PhotoWriter {
    enum Errors: Error {
        case couldNotSavePhoto
    }
    
    
    static func save(_ image:UIImage) -> Observable<String> {
        return Observable.create { observer in
            
            var savedAssetId: String?
            
            PHPhotoLibrary.shared().performChanges({
                ///# Trong mệnh đề `performChanges(_:completionHandler:)` đầu tiên, bạn tạo một tài sản ảnh từ hình ảnh được cung cấp
                ///# Bạn tạo một tài sản ảnh mới bằng cách sử dụng `PHAssetChangeRequest.creationRequestForAsset(from:)`
                let request = PHAssetChangeRequest.creationRequestForAsset(from: image)
                
                ///# и сохраняете его `ID(String)` в `savedAssetId`
                savedAssetId = request.placeholderForCreatedAsset?.localIdentifier
                
            }, completionHandler: { success, error in
                
                ///tra ve hoac la Id hoac la loi Error
                DispatchQueue.main.async {
                    if success, let id = savedAssetId {
                        observer.onNext(id)
                        observer.onCompleted()
                    } else {
                        observer.onError(error ?? Errors.couldNotSavePhoto)
                    }
                }
            })
            return Disposables.create()
        }
    }
    
}
    

