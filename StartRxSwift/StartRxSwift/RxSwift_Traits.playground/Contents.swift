import UIKit
import Foundation
import RxSwift


enum FileReadError: Error {
    case fileNotFound
    case unreadable
    case encodingFailed
}

let disposable = Disposables.create()

func loadText(_ name: String) -> Single<String> {
    return Single<String>.create { single in
        
        guard let path = Bundle.main.path(forResource: name, ofType: "txt") else {
            single(.failure(FileReadError.fileNotFound))
            return Disposables.create()
        }
        
        guard let data = FileManager.default.contents(atPath: path) else {
            single(.failure(FileReadError.unreadable))
            return Disposables.create()
        }
        
        guard let contents = String(data: data, encoding: .utf8) else {
            single(.failure(FileReadError.encodingFailed))
            return Disposables.create()
        }
        
        single(.success(contents))
        return Disposables.create()
    }
}

loadText("Copyright")
    .subscribe {
        switch $0 {
        case .success(let string):
            print(string)
        case .failure(let error):
            print(error)
        }
    }
