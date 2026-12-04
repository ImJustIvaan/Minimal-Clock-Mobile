import WidgetKit
import SwiftUI

@main
struct MinimalClockWidgetBundle: WidgetBundle {
    var body: some Widget {
        MinimalClockWidget()
        AnalogClockWidget()
        if #available(iOS 17.0, *) {
            CountdownWidget()
        }
        if #available(iOS 16.1, *) {
            TimerLiveActivity()
        }
    }
}
