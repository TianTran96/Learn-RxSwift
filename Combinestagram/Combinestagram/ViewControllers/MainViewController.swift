//
//  ViewController.swift
//  Combinestagram
//
//  Created by Trần Chí Thiện on 12/12/25.
//

import UIKit
import RxSwift
import RxCocoa

class MainViewController: UIViewController {

    @IBOutlet weak var imagePreview: UIImageView!
    @IBOutlet weak var buttonClear: UIButton!
    @IBOutlet weak var buttonSave: UIButton!
    @IBOutlet weak var itemAdd: UIBarButtonItem!
    
    //Khai báo túi rác disposebag
    //Khai báo resplay subject behavior replay
    private let disposeBag = DisposeBag()
    private let images = BehaviorRelay<[UIImage]>(value: [])
    private var imageCache = [Int]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //đăng ký nhận các sự kiện .next được phát ra bởi images
        //Với mỗi sự kiện, bạn tạo một ảnh ghép bằng phương thức trợ giúp collage(images:size:) được cung cấp cho mảng kiểu UIImage.
        images.subscribe(onNext: { [weak imagePreview] photos in
            guard let preview = imagePreview else { return }
            preview.image = photos.collage(size: preview.frame.size)
        }).disposed(by: disposeBag)
        
        //Update UI cho image
        images.asObservable()
            .subscribe(onNext: {
                [weak self] photos in
                self?.updateUI(photos: photos)
            }).disposed(by: disposeBag)
    }
    
    private func updateUI(photos: [UIImage]) {
        buttonSave.isEnabled = photos.count > 0 && photos.count % 2 == 0
        buttonClear.isEnabled = photos.count > 0
        itemAdd.isEnabled = photos.count < 6
        title = photos.count > 0 ? "\(photos.count) photos" : "Collage"
    }


    @IBAction func actionClear(_ sender: Any) {
        images.accept([])
        imageCache = []
    }
    
    @IBAction func actionSave(_ sender: Any) {
        guard let image = imagePreview.image else { return }
        PhotoWriter.save(image)
            .asSingle() // chuyen một subject hoặc một observable đặc biệt thành singlge trait
            .subscribe(onSuccess: { [weak self] id in
                //show thoong bao
                self?.showMessage("Saved with id: \(id)")
                //call hanh dong clear, reset trạng thái
                self?.actionClear(sender)
            }, onFailure: { [weak self] error in
                self?.showMessage("Error", description: error.localizedDescription)
            }).disposed(by: disposeBag)
    }
    
    // MARK: - Action Add
    @IBAction func actionAdd(_ sender: Any) {
        //Bước 1:Khi bấm add có nghĩa là bắt đầu emit data để phát đi dữ liệu sử dụng một ảnh mẫu để hiển thị ảnh lên trước
        //let newImages = images.value + [UIImage(named: "IMG_1907.jpg")!]
        //images.accept(newImages)
        //Bước 2 thay vì sử dụng dữ liệu mẫu chúng ta lấy imahe từ thiết bị
        let photosViewController = storyboard!.instantiateViewController(
        withIdentifier: "PhotosViewController") as! PhotosViewController
        navigationController!.pushViewController(photosViewController, animated:
        true)
        photosViewController.selectedPhotos
            .subscribe(onNext: {
                [weak self] newImage in
                guard let images = self?.images else { return }
                images.accept(images.value + [newImage])
            }, onDisposed: {
                print("Complete photo selection")
            }).disposed(by: disposeBag)
    }
    
    func showMessage(_ title: String, description: String? = nil) {
      // with rx ext
//      alert(title: title, text: description)
//        .subscribe()
//        .disposed(by: disposeBag)
      
      
       let alert = UIAlertController(title: title,
                                     message: description,
                                     preferredStyle: .alert)
       alert.addAction(UIAlertAction(title: "Close",
                                     style: .default,
                                     handler: { [weak self] _ in self?.dismiss(animated: true,
                                                                              completion: nil)}))
       present(alert, animated: true, completion: nil)
    }
}

