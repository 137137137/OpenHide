import SwiftUI

@main
struct OpenHideApp: App {
    @State private var model = Launch.model

    init() {
        Launch.begin()
    }

    var body: some Scene {
        MenuBarExtra {
            MenuContent()
                .environment(model)
        } label: {
            Image("MenuBarIcon")
                .accessibilityLabel("OpenHide")
            if let flash = model.flash {
                Text(flash)
            }
        }
        Settings {
            SettingsView()
                .environment(model)
        }
    }
}

enum Launch {
    static let model = AppModel(service: service)

    static var service: any AliasService {
        #if DEBUG
        if let shape = value(after: "--demo").flatMap(DemoService.Shape.init(rawValue:)) {
            return DemoService(shape: shape)
        }
        #endif
        return ICloudService()
    }

    static func begin() {
        Task {
            await model.start()
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("--signin") { model.beginSignIn() }
            if let name = value(after: "--snapshot") {
                await Snapshot.take(model: model, name: name)
            }
            #endif
        }
    }

    static func value(after flag: String) -> String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return nil }
        return arguments[index + 1]
    }
}
