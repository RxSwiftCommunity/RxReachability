//
// The MIT License (MIT)
//
// Copyright (c) 2015 RxSwift Community
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//

import Foundation
import Reachability
import RxSwift

public extension ObservableType {

  /// Retries the source sequence when reachability reports a connection.
  ///
  /// - Parameter timeout: The maximum interval to wait for a connection event.
  /// - Returns: An observable that emits the source elements or fails with `RxError.timeout` if the wait expires.
  func retryOnConnect(timeout: DispatchTimeInterval) -> Observable<Element> {
    return retry { _ in
      return waitForConnection(timeout: timeout)
    }
  }

  /// Retries the source sequence on reconnect after an error matches the predicate.
  ///
  /// Errors rejected by the predicate are forwarded immediately.
  ///
  /// - Parameters:
  ///   - timeout: The maximum interval to wait for a connection event.
  ///   - predicate: A closure that returns `true` if the error should trigger a wait for reconnection.
  /// - Returns: An observable that emits the source elements or fails with `RxError.timeout` if the wait expires.
  func retryOnConnect(
    timeout: DispatchTimeInterval,
    predicate: @escaping (Swift.Error) -> Bool
  ) -> Observable<Element> {
    return retry {
      return $0.flatMap { error in
        guard predicate(error) else { throw error }
        return waitForConnection(timeout: timeout)
      }
    }
  }

  /// Retries on reconnect, replacing the previous wait whenever a new error matches the predicate.
  ///
  /// Errors rejected by the predicate are forwarded immediately.
  ///
  /// - Parameters:
  ///   - timeout: The maximum interval to wait for a connection event.
  ///   - predicate: A closure that returns `true` if the error should trigger a wait for reconnection.
  /// - Returns: An observable that emits the source elements or fails with `RxError.timeout` if the wait expires.
  func retryLatestOnConnect(
    timeout: DispatchTimeInterval,
    predicate: @escaping (Swift.Error) -> Bool
  ) -> Observable<Element> {
    return retry {
      return $0.flatMapLatest { error in
        guard predicate(error) else { throw error }
        return waitForConnection(timeout: timeout)
      }
    }
  }
}

private func waitForConnection(timeout: DispatchTimeInterval) -> Observable<Void> {
  return Reachability.rx.isConnected
    .timeout(timeout, scheduler: MainScheduler.asyncInstance)
}
