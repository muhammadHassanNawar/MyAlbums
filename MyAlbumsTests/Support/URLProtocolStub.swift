//
//  URLProtocolStub.swift
//  MyAlbumsTests
//

import Foundation

/// Answers requests locally, so the network layer is tested without a connection.
final class URLProtocolStub: URLProtocol {
    static var statusCode = 200
    static var body = Data()
    static var error: Error?
    static var lastRequestedURL: URL?

    static func reset() {
        statusCode = 200
        body = Data()
        error = nil
        lastRequestedURL = nil
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lastRequestedURL = request.url
        if let error = Self.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }
        guard let url = request.url,
              let response = HTTPURLResponse(url: url,
                                             statusCode: Self.statusCode,
                                             httpVersion: nil,
                                             headerFields: nil) else { return }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Self.body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
