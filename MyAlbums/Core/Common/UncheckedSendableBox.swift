//
//  UncheckedSendableBox.swift
//  MyAlbums
//

import Foundation

/// Carries a value of a system class to another thread. Only for values that the system hands
/// over completely, and that are not used on the first thread afterwards.
struct UncheckedSendableBox<Value>: @unchecked Sendable {
    let value: Value

    init(_ value: Value) {
        self.value = value
    }
}
