//
//  PhotosViewController.swift
//  Combinestagram
//
//  Created by Trần Chí Thiện on 12/12/25.
//

import UIKit
import Photos
import RxSwift

class PhotosViewController: UICollectionViewController {
    //Khởi tạo publish subject phát ra các ảnh đã chọn
    private let selectedPhotosSubject = PublishSubject<UIImage>()
    // selectedPhotos, hiển thị một thuộc tính có thể quan sát được của đối tượng.
    var selectedPhotos: Observable<UIImage> {
    return selectedPhotosSubject.asObservable()
    }
  // private properties
  private lazy var photos = PhotosViewController.loadPhotos()
  private lazy var imageManager = PHCachingImageManager()
  
  private lazy var thumbnailSize: CGSize = {
    let cellSize = (self.collectionViewLayout as! UICollectionViewFlowLayout).itemSize
    return CGSize(width: cellSize.width * self.traitCollection.displayScale,
                  height: cellSize.height * self.traitCollection.displayScale)
  }()
  
  static func loadPhotos() -> PHFetchResult<PHAsset> {
    let allPhotosOptions = PHFetchOptions()
    allPhotosOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]
    return PHAsset.fetchAssets(with: allPhotosOptions)
  }
  
  override func viewDidLoad() {
    super.viewDidLoad()

  }
  
  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
      
      selectedPhotosSubject.onCompleted()
   
  }
  
 
  // MARK: - UICollectionView
  
  override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    return photos.count
  }
  
  override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    
    let asset = photos.object(at: indexPath.item)
    let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! PhotoCell
    
    cell.representedAssetIdentifier = asset.localIdentifier
    imageManager.requestImage(for: asset,
                              targetSize: thumbnailSize,
                              contentMode: .aspectFill,
                              options: nil,
                              resultHandler: { image, _ in
      if cell.representedAssetIdentifier == asset.localIdentifier {
        cell.imageView.image = image
      }
    })
    
    return cell
  }
  
  override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
      let asset = photos.object(at: indexPath.item)
      
      imageManager.requestImage(for: asset,
                                targetSize: view.frame.size,
                                contentMode: .aspectFill,
                                options: nil,
                                resultHandler: { [weak self] image, info in
        guard let image = image, let info = info else { return }
        
          // Bạn sử dụng từ điển thông tin để kiểm tra xem hình ảnh là hình thu nhỏ hay phiên bản đầy đủ của tài sản.
        if let isThumbnail = info[PHImageResultIsDegradedKey as NSString] as? Bool, !isThumbnail {
            // Nếu bạn nhận được ảnh kích thước đầy đủ, bạn gọi onNext(_) trên đối tượng của mình và cung cấp cho nó ảnh đầy đủ.
          self?.selectedPhotosSubject.onNext(image)
        }
      })
  }
}
