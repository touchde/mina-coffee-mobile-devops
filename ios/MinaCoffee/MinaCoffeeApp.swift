import SwiftUI

@main
struct MinaCoffeeApp: App {
    /// The server: API_URL from Info.plist (Debug: this Mac, Release: the real server). A UI test
    /// may pass another one in the environment, such as a server on a different port.
    private let api: Api = {
        let info = Bundle.main.infoDictionary ?? [:]
        let url = ProcessInfo.processInfo.environment["API_URL"] ?? info["API_URL"] as! String
        let version = "\(info["CFBundleShortVersionString"] ?? "") (\(info["CFBundleVersion"] ?? ""))"
        return Api(url: URL(string: url)!, appVersion: version)
    }()

    var body: some Scene {
        WindowGroup {
            MenuView(api: api)
        }
    }
}
