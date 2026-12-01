import SwiftUI

struct HydrationView: View {
    @StateObject var controller = HydrationController()

    var body: some View {
        VStack(spacing: 20) {
            Text("\(controller.waterMl) / \(controller.goal) ml")
                .font(.title).bold()

            ProgressView(value: controller.progress)
                .padding(.horizontal)

            HStack {
                Button("+250 ml") { controller.add(250) }
                Button("+500 ml") { controller.add(500) }
                Button("+1000 ml") { controller.add(1000) }
            }
            .buttonStyle(.borderedProminent)

            Button("Reset", role: .destructive) {
                controller.reset()
            }
        }
        .padding()
        .navigationTitle("Hydration")
        .task { await controller.load() }
    }
}
