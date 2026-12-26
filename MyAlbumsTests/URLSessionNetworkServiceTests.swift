//
//  URLSessionNetworkServiceTests.swift
//  MyAlbumsTests
//

import Testing
import Foundation
@testable import MyAlbums

extension UnitTests {
    struct URLSessionNetworkServiceTests {
        private let service: URLSessionNetworkService

        init() {
            URLProtocolStub.reset()
            let configuration = URLSessionConfiguration.ephemeral
            configuration.protocolClasses = [URLProtocolStub.self]
            service = URLSessionNetworkService(configuration: configuration)
        }

        @Test func photosRequestAndDecoding() async throws {
            URLProtocolStub.body = Data("""
            [{"albumId": 3, "id": 1, "title": "A photo",
              "url": "https://example.com/600", "thumbnailUrl": "https://example.com/150"}]
            """.utf8)

            let photos: [PhotoResponse] = try await service.request(.photos(albumIDs: [3, 4]))

            let address = "https://jsonplaceholder.typicode.com/photos?albumId=3&albumId=4"
            #expect(URLProtocolStub.lastRequestedURL?.absoluteString == address)
            #expect(photos.first?.title == "A photo")
        }

        @Test func userWithIncompleteAddress() async throws {
            URLProtocolStub.body = Data("""
            {"id": 7, "name": "Someone", "address": {"street": "Main St", "city": "Cairo"}}
            """.utf8)

            let user: UserResponse = try await service.request(.user(id: 7))

            #expect(URLProtocolStub.lastRequestedURL?.absoluteString == "https://jsonplaceholder.typicode.com/users/7")
            #expect(user.address.fullAddress == "Main St, Cairo")
        }

        @Test func badResponses() async {
            URLProtocolStub.statusCode = 500
            await assertRequestFails(with: .server(statusCode: 500))
            URLProtocolStub.statusCode = 200
            URLProtocolStub.body = Data("not json".utf8)
            await assertRequestFails(with: .invalidResponse)
        }

        @Test func connectionErrorsAreToldApart() async {
            let expected: [(URLError.Code, NetworkError)] = [
                (.notConnectedToInternet, .offline),
                (.timedOut, .timeout),
                (.cannotFindHost, .unreachable),
                (.secureConnectionFailed, .insecureConnection),
                (.badURL, .unexpected)
            ]
            for (code, networkError) in expected {
                URLProtocolStub.error = URLError(code)
                await assertRequestFails(with: networkError)
            }
            let messages = Set(expected.map { ErrorMessage($0.1).title })
            #expect(messages.count == expected.count, "Each error needs its own title")
        }

        @Test func cancellationIsNotReportedAsNetworkError() async {
            URLProtocolStub.error = URLError(.cancelled)
            do {
                let _: [AlbumResponse] = try await service.request(.albums(userID: 1))
                Issue.record("The request should be cancelled")
            } catch {
                #expect(error is CancellationError)
            }
        }

        private func assertRequestFails(with expected: NetworkError) async {
            do {
                let _: [AlbumResponse] = try await service.request(.albums(userID: 1))
                Issue.record("The request should fail")
            } catch {
                #expect(error as? NetworkError == expected)
            }
        }
    }
}
