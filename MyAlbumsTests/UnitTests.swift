//
//  UnitTests.swift
//  MyAlbumsTests
//

import Testing

/// Holds every unit test. The suites run one after another, because the ones that put a
/// window on screen or stub the network share state that belongs to the whole process.
@Suite(.serialized)
struct UnitTests {}
