import UIKit
import RxSwift

let bag = DisposeBag()

let replaySuubject = ReplaySubject<String>.create(bufferSize: 3)

replaySuubject.subscribe { value in
    print("Subscribe 1 received : \(value)")
}.disposed(by: bag)

//emit value
replaySuubject.onNext("API response 1")
replaySuubject.onNext("API response 2")
replaySuubject.onNext("API response 3")
replaySuubject.onNext("API response 4")

//second subscribe
replaySuubject.subscribe { value in
    print("Subscribe 2 received : \(value)")
}.disposed(by: bag)

//emit more data
replaySuubject.onNext("API response 5")

