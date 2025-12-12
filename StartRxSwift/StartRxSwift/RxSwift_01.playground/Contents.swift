import UIKit
import Foundation
import RxSwift

func example(of description: String, action: () -> Void) {
    print("\n--- Example of:", description, "---")
    action()
}

// MARK: - Observable
//example(of: "just, of, from") {
//    let one = 1
//    let two = 2
//    let three = 3
//    
//    //let observable = Observable<Int>.just(one)
//   let observable = Observable.of(one,two, three)
////    let observable3 = Observable.of([one, two, three])
////    let observable4 = Observable.from([one, two, three])
//    observable.subscribe { event in
//        print(event)
//    }
//    
//}


// MARK: - dispose
//example(of: "dispose") {
//// 1
//    let observable = Observable.of("A", "B", "C")
//    
//    let subscription = observable.subscribe { event in
//        print(event)
//    }.dispose()
//}
// MARK: - DisposeBag
example(of: "DisposeBag") {
// 1
let disposeBag = DisposeBag()
// 2
Observable.of("A", "B", "C")
.subscribe { // 3
print($0)
}
.disposed(by: disposeBag) // 4
}
