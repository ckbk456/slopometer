import SwiftUI
import WidgetKit

// The desktop puts a full-color widget on an opaque plate unless the widget asks for the
// host's glass, as Apple's own Batteries widget does. WidgetKit exports that request but
// leaves it out of its public interface, so `WidgetKitSPI` declares it. Everything here
// degrades to the plain widget: on macOS before 26, with an SDK before macOS 26 (CI uses
// Xcode 16.4), and if a later macOS drops the symbols.

#if compiler(>=6.2)
    import WidgetKitSPI

    enum HostGlass {
        /// Whether this system's WidgetKit still has every symbol the request needs.
        static let isAvailable: Bool = {
            let loadedImages = UnsafeMutableRawPointer(bitPattern: -2)  // RTLD_DEFAULT
            let symbols: [String] = [
                "$s7SwiftUI19WidgetConfigurationP0C3KitE24preferredBackgroundStyleyQrAD0cgH0OF",
                "$s7SwiftUI19WidgetConfigurationP0C3KitE24preferredBackgroundStyleyQrAD0cgH0OFQOMQ",
                "$s9WidgetKit0A15BackgroundStyleO4bluryA2CmFWC",
                "$s9WidgetKit0A15BackgroundStyleOMa",
            ]
            return symbols.allSatisfy { dlsym(loadedImages, $0) != nil }
        }()
    }

    /// The widget on the desktop's glass. Same kind as `SlopometerWidget`, so widgets
    /// already placed keep working whichever one runs.
    @available(macOS 26, *)
    struct GlassSlopometerWidget: Widget {
        var body: some WidgetConfiguration {
            SlopometerWidget.configuration(backing: .hostGlass)
                .preferredBackgroundStyle(.blur)
        }
    }
#endif

@main
enum SlopometerWidgetMain {
    @MainActor static func main() {
        #if compiler(>=6.2)
            if #available(macOS 26, *), HostGlass.isAvailable {
                GlassSlopometerWidget.main()
                return
            }
        #endif
        SlopometerWidget.main()
    }
}
