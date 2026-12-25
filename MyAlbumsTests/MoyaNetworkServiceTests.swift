//
//  MoyaNetworkServiceTests.swift
//  MyAlbumsTests
//

import XCTest
@testable import MyAlbums

final class MoyaNetworkServiceTests: XCTestCase {
    private var service: MoyaNetworkService!

    override func setUp() {
        super.setUp()
        URLProtocolStub.reset()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolStub.self]
        service = MoyaNetworkService(configuration: configuration)
    }

    override func tearDown() {
        service = nil
        super.tearDown()
    }

    func testPhotosRequestAndDecoding() async throws {
        URLProtocolStub.body = Data("""
        [{"albumId": 3, "id": 1, "title": "A photo",
          "url": "https://example.com/600", "thumbnailUrl": "https://example.com/150"}]
        """.utf8)

        let photos: [Photo] = try await service.request(.photos(albumID: 3))

        XCTAssertEqual(URLProtocolStub.lastRequestedURL?.absoluteString,
                       "https://jsonplaceholder.typicode.com/photos?albumId=3")
        XCTAssertEqual(photos.first?.title, "A photo")
        XCTAssertEqual(photos.first?.thumbnailUrl.absoluteString, "https://example.com/150")
    }

    func testUserWithIncompleteAddress() async throws {
        URLProtocolStub.body = Data("""
        {"id": 7, "name": "Someone", "address": {"street": "Main St", "city": "Cairo"}}
        """.utf8)

        let user: User = try await service.request(.user(id: 7))

        XCTAssertEqual(URLProtocolStub.lastRequestedURL?.path, "/users/7")
        XCTAssertEqual(user.address.fullAddress, "Main St, Cairo")
    }

    func testErrorsAreMapped() async {
        URLProtocolStub.statusCode = 500
        await assertRequestFails(with: .server(statusCode: 500))

        URLProtocolStub.statusCode = 200
        URLProtocolStub.body = Data("not json".utf8)
        await assertRequestFails(with: .invalidResponse)

        URLProtocolStub.error = URLError(.notConnectedToInternet)
        await assertRequestFails(with: .connection)
    }

    private func assertRequestFails(with expected: NetworkError, line: UInt = #line) async {
        do {
            let _: [Album] = try await service.request(.albums(userID: 1))
            XCTFail("The request should fail", line: line)
        } catch {
            XCTAssertEqual(error as? NetworkError, expected, line: line)
        }
    }
}
