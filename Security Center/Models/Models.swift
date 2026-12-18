//
//  Models.swift
//  Security Center
//
//  Created by George Babichev on 1/9/26.
//

import SwiftUI

#if os(iOS)
import UIKit
typealias PlatformImage = UIImage
#else
import AppKit
typealias PlatformImage = NSImage
#endif

enum SnapshotStatus {
    case loading
    case ok
    case failed
}

enum CameraFeedMode: String, CaseIterable, Identifiable, Hashable, Codable {
    case snapshotPolling
    case rtsp

    var id: String { rawValue }

    var title: String {
        switch self {
        case .snapshotPolling:
            return "Reolink JPG"
        case .rtsp:
            return "RTSP"
        }
    }

    var description: String {
        switch self {
        case .snapshotPolling:
            return "Refreshes still pictures."
        case .rtsp:
            return "Shows live video."
        }
    }
}

enum CameraKind: String, CaseIterable, Identifiable, Hashable, Codable {
    case reolink
    case genericRTSP

    var id: String { rawValue }

    var title: String {
        switch self {
        case .reolink:
            return "Reolink Camera"
        case .genericRTSP:
            return "Generic RTSP Stream"
        }
    }
}

enum CameraStreamVariant: String, CaseIterable, Identifiable, Hashable, Codable {
    case main
    case sub

    var id: String { rawValue }

    var title: String {
        switch self {
        case .main:
            return "Main Stream"
        case .sub:
            return "Substream"
        }
    }

    var pathSuffix: String {
        switch self {
        case .main:
            return "main"
        case .sub:
            return "sub"
        }
    }
}

enum CameraValidationError: LocalizedError {
    case missingHost
    case invalidURL
    case duplicateCamera
    case protocolMismatch(useHTTPS: Bool)
    case unauthorized
    case unexpectedStatus(Int)
    case invalidResponse
    case transport(String)

    var errorDescription: String? {
        switch self {
        case .missingHost:
            return "Enter camera IP address or host name."
        case .invalidURL:
            return "Camera address is not valid."
        case .duplicateCamera:
            return "Camera with same connection already exists."
        case .protocolMismatch(let useHTTPS):
            return useHTTPS ? "Try HTTPS instead." : "Try HTTP instead."
        case .unauthorized:
            return "Camera rejected username or password."
        case .unexpectedStatus(let statusCode):
            return "Camera returned HTTP \(statusCode)."
        case .invalidResponse:
            return "No snapshot image returned."
        case .transport(let message):
            return message
        }
    }
}

enum CameraNameLocation: String, CaseIterable, Identifiable, Hashable, Codable {
    case topLeft
    case topRight
    case bottomLeft
    case bottomRight

    var id: String { rawValue }

    var title: String {
        switch self {
        case .topLeft:
            return "Top Left"
        case .topRight:
            return "Top Right"
        case .bottomLeft:
            return "Bottom Left"
        case .bottomRight:
            return "Bottom Right"
        }
    }

    var alignment: Alignment {
        switch self {
        case .topLeft:
            return .topLeading
        case .topRight:
            return .topTrailing
        case .bottomLeft:
            return .bottomLeading
        case .bottomRight:
            return .bottomTrailing
        }
    }
}

struct GridLayout: Identifiable, Codable, Hashable {
    static let defaultGridID = UUID(uuidString: "8E21A9A6-4B46-4A16-B438-C8D0B3AE8E22")!

    var id = UUID()
    var name: String = ""
    var columns: Int
    var rows: Int

    init(id: UUID = UUID(), name: String = "", columns: Int, rows: Int) {
        self.id = id
        self.name = name
        self.columns = max(columns, 1)
        self.rows = max(rows, 1)
    }

    var title: String {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedName.isEmpty ? "\(columns)x\(rows)" : trimmedName
    }

    var maxItems: Int {
        columns * rows
    }

    static var defaultGrid: GridLayout {
        GridLayout(id: defaultGridID, name: "2x2", columns: 2, rows: 2)
    }
}

enum GridPictureStyle: String, CaseIterable, Identifiable, Hashable, Codable {
    case showWholePicture
    case fillEachBox

    var id: String { rawValue }

    var title: String {
        switch self {
        case .showWholePicture:
            return "Keep camera shape"
        case .fillEachBox:
            return "Match box shape"
        }
    }

    var description: String {
        switch self {
        case .showWholePicture:
            return "Keeps the camera's original shape, even if gaps appear."
        case .fillEachBox:
            return "Stretches the camera to match each box."
        }
    }
}

enum AppTheme: String, CaseIterable, Identifiable, Hashable, Codable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system:
            return "System"
        case .light:
            return "Light"
        case .dark:
            return "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}

enum ViewBackgroundStyle: String, CaseIterable, Identifiable, Hashable, Codable {
    case systemDefault = "default"
    case black
    case gray

    var id: String { rawValue }

    var title: String {
        switch self {
        case .systemDefault:
            return "Default"
        case .black:
            return "Black"
        case .gray:
            return "Gray"
        }
    }

    var color: Color? {
        switch self {
        case .systemDefault:
            return nil
        case .black:
            return .black
        case .gray:
            return .gray
        }
    }
}

struct QuietHoursSchedule: Codable, Hashable {
    var isEnabled: Bool = false
    var startMinutes: Int = 22 * 60
    var endMinutes: Int = 6 * 60

    var normalizedStartMinutes: Int {
        min(max(startMinutes, 0), 1_439)
    }

    var normalizedEndMinutes: Int {
        min(max(endMinutes, 0), 1_439)
    }

    var startLabel: String {
        Self.timeFormatter.string(from: date(for: normalizedStartMinutes))
    }

    var endLabel: String {
        Self.timeFormatter.string(from: date(for: normalizedEndMinutes))
    }

    func isActive(at date: Date, calendar: Calendar = .current) -> Bool {
        guard isEnabled else { return false }

        let minutes = Self.minutesSinceMidnight(for: date, calendar: calendar)
        let start = normalizedStartMinutes
        let end = normalizedEndMinutes

        if start == end {
            return false
        }
        if start < end {
            return minutes >= start && minutes < end
        }
        return minutes >= start || minutes < end
    }

    func date(for minutes: Int, calendar: Calendar = .current) -> Date {
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = minutes / 60
        components.minute = minutes % 60
        return calendar.date(from: components) ?? Date()
    }

    static func minutesSinceMidnight(for date: Date, calendar: Calendar = .current) -> Int {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }

    static func minutes(from date: Date, calendar: Calendar = .current) -> Int {
        minutesSinceMidnight(for: date, calendar: calendar)
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return formatter
    }()
}

enum SidebarItem: Hashable {
    case camera(CameraConfig.ID)
    case grid(GridLayout.ID)
}

/// Identifies the picture a cached backdrop belongs to, excluding labels and display preferences.
struct CameraBackdropSource: Hashable {
    let cameraID: UUID
    let feedMode: CameraFeedMode
    let url: URL?
    let isEnabled: Bool
}

struct CameraConfig: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var kind: CameraKind = .reolink
    var host: String
    var username: String
    var password: String
    var genericRTSPURL: String = ""
    var channel: Int
    var useHTTPS: Bool
    var feedMode: CameraFeedMode = .snapshotPolling
    var snapshotPollingIntervalSeconds: Int = 1
    var isEnabled: Bool = true
    var streamVariant: CameraStreamVariant = .main
    var isMuted: Bool = false
    var showsNameInDisplay: Bool = true
    var nameLocation: CameraNameLocation = .topLeft

    init(
        id: UUID = UUID(),
        name: String,
        kind: CameraKind = .reolink,
        host: String,
        username: String,
        password: String,
        genericRTSPURL: String = "",
        channel: Int,
        useHTTPS: Bool,
        feedMode: CameraFeedMode = .snapshotPolling,
        snapshotPollingIntervalSeconds: Int = 1,
        isEnabled: Bool = true,
        streamVariant: CameraStreamVariant = .main,
        isMuted: Bool = false,
        showsNameInDisplay: Bool = true,
        nameLocation: CameraNameLocation = .topLeft
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.host = host
        self.username = username
        self.password = password
        self.genericRTSPURL = genericRTSPURL
        self.channel = channel
        self.useHTTPS = useHTTPS
        self.feedMode = feedMode
        self.snapshotPollingIntervalSeconds = Self.clampedSnapshotPollingInterval(snapshotPollingIntervalSeconds)
        self.isEnabled = isEnabled
        self.streamVariant = streamVariant
        self.isMuted = isMuted
        self.showsNameInDisplay = showsNameInDisplay
        self.nameLocation = nameLocation
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case kind
        case host
        case username
        case password
        case genericRTSPURL
        case channel
        case useHTTPS
        case feedMode
        case snapshotPollingIntervalSeconds
        case isEnabled
        case streamVariant
        case isMuted
        case showsNameInDisplay
        case nameLocation
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try container.decode(String.self, forKey: .name)
        kind = try container.decodeIfPresent(CameraKind.self, forKey: .kind) ?? .reolink
        host = try container.decode(String.self, forKey: .host)
        username = try container.decode(String.self, forKey: .username)
        password = try container.decode(String.self, forKey: .password)
        genericRTSPURL = try container.decodeIfPresent(String.self, forKey: .genericRTSPURL) ?? ""
        channel = try container.decode(Int.self, forKey: .channel)
        useHTTPS = try container.decode(Bool.self, forKey: .useHTTPS)
        feedMode = try container.decodeIfPresent(CameraFeedMode.self, forKey: .feedMode) ?? .snapshotPolling
        snapshotPollingIntervalSeconds = Self.clampedSnapshotPollingInterval(
            try container.decodeIfPresent(Int.self, forKey: .snapshotPollingIntervalSeconds) ?? 1
        )
        isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        streamVariant = try container.decodeIfPresent(CameraStreamVariant.self, forKey: .streamVariant) ?? .main
        isMuted = try container.decodeIfPresent(Bool.self, forKey: .isMuted) ?? false
        showsNameInDisplay = try container.decodeIfPresent(Bool.self, forKey: .showsNameInDisplay) ?? true
        nameLocation = try container.decodeIfPresent(CameraNameLocation.self, forKey: .nameLocation) ?? .topLeft
    }

    var backdropSource: CameraBackdropSource {
        CameraBackdropSource(
            cameraID: id,
            feedMode: feedMode,
            url: feedMode == .rtsp ? rtspURL : snapshotURL,
            isEnabled: isEnabled
        )
    }

    var displayName: String {
        name.isEmpty ? "Camera" : name
    }

    var sanitized: CameraConfig {
        CameraConfig(
            id: id,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            kind: kind,
            host: host.trimmingCharacters(in: .whitespacesAndNewlines),
            username: username.trimmingCharacters(in: .whitespacesAndNewlines),
            password: password,
            genericRTSPURL: genericRTSPURL.trimmingCharacters(in: .whitespacesAndNewlines),
            channel: channel,
            useHTTPS: useHTTPS,
            feedMode: kind == .genericRTSP ? .rtsp : feedMode,
            snapshotPollingIntervalSeconds: Self.clampedSnapshotPollingInterval(snapshotPollingIntervalSeconds),
            isEnabled: isEnabled,
            streamVariant: streamVariant,
            isMuted: isMuted,
            showsNameInDisplay: showsNameInDisplay,
            nameLocation: nameLocation
        )
    }

    /// The camera's own web page. Never includes login details. A stream's port serves
    /// video rather than web pages, so generic links open the host's default web port.
    var webURL: URL? {
        let address: String
        let scheme: String
        switch kind {
        case .reolink:
            address = host.trimmingCharacters(in: .whitespacesAndNewlines)
            scheme = useHTTPS ? "https" : "http"
        case .genericRTSP:
            address = sanitized.rtspURL?.host ?? ""
            scheme = "http"
        }
        guard !address.isEmpty else { return nil }
        // A bare IPv6 address needs brackets; "host:port" has a single colon and is kept as is.
        let needsBrackets = !address.hasPrefix("[") && address.filter { $0 == ":" }.count > 1
        return URL(string: "\(scheme)://\(needsBrackets ? "[\(address)]" : address)")
    }

    /// Login for copying. Generic links carry theirs inside the address.
    var loginUsername: String {
        switch kind {
        case .reolink: return username
        case .genericRTSP: return URLComponents(string: genericRTSPURL.trimmingCharacters(in: .whitespacesAndNewlines))?.user ?? ""
        }
    }

    var loginPassword: String {
        switch kind {
        case .reolink: return password
        case .genericRTSP: return URLComponents(string: genericRTSPURL.trimmingCharacters(in: .whitespacesAndNewlines))?.password ?? ""
        }
    }

    var snapshotURL: URL? {
        guard kind == .reolink else { return nil }
        let scheme = useHTTPS ? "https" : "http"
        var components = URLComponents()
        components.scheme = scheme
        components.host = host
        components.path = "/cgi-bin/api.cgi"
        var queryItems = [
            URLQueryItem(name: "cmd", value: "Snap"),
            URLQueryItem(name: "channel", value: "\(max(channel, 0))"),
            URLQueryItem(name: "rs", value: id.uuidString.replacingOccurrences(of: "-", with: "")),
            URLQueryItem(name: "user", value: username),
            URLQueryItem(name: "password", value: password)
        ]
        if streamVariant == .sub {
            queryItems.append(URLQueryItem(name: "width", value: "640"))
            queryItems.append(URLQueryItem(name: "height", value: "480"))
        }
        components.queryItems = queryItems
        return components.url
    }

    var rtspURL: URL? {
        if kind == .genericRTSP {
            guard let url = URL(string: genericRTSPURL),
                  let scheme = url.scheme,
                  scheme.caseInsensitiveCompare("rtsp") == .orderedSame else {
                return nil
            }
            return url
        }
        var components = URLComponents()
        components.scheme = "rtsp"
        components.host = host
        components.port = 554
        components.user = username
        components.password = password
        // Reolink snapshot uses 0-based physical channels, while RTSP preview path is 1-based.
        components.path = "/Preview_\(String(format: "%02d", max(channel, 0) + 1))_\(streamVariant.pathSuffix)"
        return components.url
    }

    var hostSummary: String {
        switch kind {
        case .reolink:
            return host
        case .genericRTSP:
            return rtspURL?.host ?? genericRTSPURL
        }
    }

    var connectionSummary: String {
        let prefix = isEnabled ? "" : "Disabled • "
        switch kind {
        case .reolink:
            switch feedMode {
            case .snapshotPolling:
                return "\(prefix)\(useHTTPS ? "HTTPS" : "HTTP") JPG \(streamVariant == .main ? "main" : "sub")"
            case .rtsp:
                return "\(prefix)RTSP \(streamVariant == .main ? "main" : "sub")"
            }
        case .genericRTSP:
            return "\(prefix)Generic RTSP"
        }
    }

    var formattedSnapshotURL: String {
        guard kind == .reolink else {
            return "Camera link unavailable for this camera"
        }
        guard var components = snapshotURL.flatMap({ URLComponents(url: $0, resolvingAgainstBaseURL: false) }) else {
            return "Invalid camera address"
        }
        var queryItems = [
            URLQueryItem(name: "cmd", value: "Snap"),
            URLQueryItem(name: "channel", value: "\(max(channel, 0))"),
            URLQueryItem(name: "rs", value: id.uuidString.replacingOccurrences(of: "-", with: "")),
            URLQueryItem(name: "user", value: username),
            URLQueryItem(name: "password", value: password)
        ]
        if streamVariant == .sub {
            queryItems.append(URLQueryItem(name: "width", value: "640"))
            queryItems.append(URLQueryItem(name: "height", value: "480"))
        }
        components.queryItems = queryItems
        return components.string ?? "Invalid camera address"
    }

    var formattedRTSPURL: String {
        if kind == .genericRTSP {
            return rtspURL?.absoluteString ?? "Invalid camera link"
        }
        guard let host = rtspURL?.host,
              let path = rtspURL?.path else {
            return "Invalid camera address"
        }
        let credentials: String
        if username.isEmpty {
            credentials = ""
        } else if password.isEmpty {
            credentials = "\(username)@"
        } else {
            credentials = "\(username):\(password)@"
        }
        return "rtsp://\(credentials)\(host):554\(path)"
    }

    static var emptyDraft: CameraConfig {
        CameraConfig(
            name: "",
            kind: .reolink,
            host: "",
            username: "admin",
            password: "",
            genericRTSPURL: "",
            channel: 0,
            useHTTPS: false,
            feedMode: .snapshotPolling,
            snapshotPollingIntervalSeconds: 1,
            isEnabled: true,
            streamVariant: .main,
            isMuted: false,
            showsNameInDisplay: true,
            nameLocation: .topLeft
        )
    }

    static func clampedSnapshotPollingInterval(_ seconds: Int) -> Int {
        min(max(seconds, 1), 10)
    }
}

extension Data {
    var isJPEG: Bool {
        guard count >= 4 else { return false }
        return self[startIndex] == 0xFF
            && self[index(after: startIndex)] == 0xD8
            && self[index(before: endIndex)] == 0xD9
            && self[index(before: index(before: endIndex))] == 0xFF
    }
}
