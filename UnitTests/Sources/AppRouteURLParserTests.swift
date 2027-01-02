//
// Copyright 2025 Element Creations Ltd.
// Copyright 2023-2025 New Vector Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

@testable import ForestNetwork
import Foundation
import Testing

@MainActor
struct AppRouteURLParserTests {
    var appSettings: AppSettings
    var appRouteURLParser: AppRouteURLParser
    
    init() {
        appSettings = AppSettings.volatile()
        appRouteURLParser = AppRouteURLParser(appSettings: appSettings)
    }
    
    @Test
    func oAuthCallbackRoute() {
        // Given an OAuth callback for this app.
        let callbackURL = appSettings.oAuthRedirectURL.appending(queryItems: [URLQueryItem(name: "state", value: "12345"),
                                                                              URLQueryItem(name: "code", value: "67890")])
        
        // When parsing that route.
        let route = appRouteURLParser.route(from: callbackURL)
        
        // Then it should be considered a valid OAuth callback.
        #expect(route == .oAuthCallback(url: callbackURL))
    }
    
    @Test
    func oAuthCallbackAppVariantRoute() {
        // Given an OAuth callback for a different app variant.
        let callbackURL = appSettings.oAuthRedirectURL
            .deletingLastPathComponent()
            .appending(component: "io.element.elementz")
            .appending(queryItems: [URLQueryItem(name: "state", value: "12345"),
                                    URLQueryItem(name: "code", value: "67890")])
        
        // When parsing that route in this app.
        let route = appRouteURLParser.route(from: callbackURL)
        
        // Then the route shouldn't be considered valid and should be ignored.
        #expect(route == nil)
    }
    
    @Test
    func matrixUserURL() throws {
        let userID = "@test:matrix.org"
        let url = try #require(URL(string: "https://matrix.to/#/\(userID)"))
        
        let route = appRouteURLParser.route(from: url)
        
        #expect(route == .userProfile(userID: userID))
    }
    
    @Test
    func matrixRoomIdentifierURL() throws {
        let id = "!abcdefghijklmnopqrstuvwxyz1234567890:matrix.org"
        let url = try #require(URL(string: "https://matrix.to/#/\(id)"))
        
        let route = appRouteURLParser.route(from: url)
        
        #expect(route == .room(roomID: id, via: []))
    }
    
    @Test
    func webRoomIDURL() throws {
        let id = "!abcdefghijklmnopqrstuvwxyz1234567890:matrix.org"
        let url = try #require(URL(string: "https://app.element.io/#/room/\(id)"))
        
        let route = appRouteURLParser.route(from: url)
        
        #expect(route == .room(roomID: id, via: []))
    }
    
    @Test(arguments: ["https://theforestnetwork.earth/village/open/",
                      "https://theforestnetwork.earth/village/open",
                      "\(InfoPlistReader.app.appScheme)://mobile.element.io/?account_provider=matrix.theforestnetwork.earth"])
    func openChatURL(base: String) throws {
        let roomID = "!abcdefghijklmnopqrstuvwxyz1234567890:theforestnetwork.earth"
        let eventID = "$abcdefghijklmnopqrstuvwxyz1234567890"
        
        let roomURL = try #require(URL(string: "\(base)#/room/\(roomID)"))
        #expect(appRouteURLParser.route(from: roomURL) == .room(roomID: roomID, via: []))
        
        let eventURL = try #require(URL(string: "\(base)#/room/\(roomID)/\(eventID)"))
        #expect(appRouteURLParser.route(from: eventURL) == .event(eventID: eventID, roomID: roomID, via: []))
    }
    
    @Test(arguments: ["https://theforestnetwork.earth/village/open/",
                      "https://theforestnetwork.earth/village/join/#/room/!abc:theforestnetwork.earth",
                      "https://example.org/village/open/#/room/!abc:theforestnetwork.earth"])
    func otherWebsiteURLs(string: String) throws {
        let url = try #require(URL(string: string))
        #expect(appRouteURLParser.route(from: url) == nil)
    }
    
    @Test
    func webUserIDURL() throws {
        let id = "@alice:matrix.org"
        let url = try #require(URL(string: "https://develop.element.io/#/user/\(id)"))
        
        let route = appRouteURLParser.route(from: url)
        
        #expect(route == .userProfile(userID: id))
    }
}
