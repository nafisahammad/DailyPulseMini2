import SwiftUI

struct SleepView: View {
    @StateObject var controller = SleepController()

    var body: some View {
        Form {
            Stepper("Hours slept: \(controller.hours, specifier: "%.1f")",
                    value: $controller.hours, in: 0...12, step: 0.5)

            Picker("Rest quality", selection: $controller.quality) {
                ForEach(controller.qualities, id: \.self) { q in
                    Text(q)
                }
            }
            .pickerStyle(.segmented)

            Button("Save") {
                Task { await controller.save() }
            }

            if !controller.message.isEmpty {
                Text(controller.message)
            }
        }
        .navigationTitle("Sleep Tracker")
        .task { await controller.load() }
    }
}
