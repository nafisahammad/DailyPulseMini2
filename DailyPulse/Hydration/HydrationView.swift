import SwiftUI

struct HydrationView: View {
    @StateObject var controller = HydrationController()

    var body: some View {
        Form {
            Section("Today's Intake") {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(controller.waterMl) / \(controller.goal) ml")
                        .font(.title2).bold()

                    ProgressView(value: controller.progress)

                    HStack {
                        Button("+250 ml") { controller.add(250) }
                        Button("+500 ml") { controller.add(500) }
                        Button("+1000 ml") { controller.add(1000) }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(.vertical, 4)

                Button("Reset", role: .destructive) {
                    controller.reset()
                }
            }

            Section("Custom Entry") {
                HStack {
                    TextField("Amount (ml)", text: $controller.customAmount)
                        .keyboardType(.numberPad)

                    Button("Add") {
                        controller.addCustom()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(controller.validCustomAmount == nil)
                }
            }

            Section("Daily Target") {
                HStack {
                    TextField("Target (ml)", text: $controller.goalInput)
                        .keyboardType(.numberPad)

                    Button("Save") {
                        controller.updateGoal()
                    }
                    .buttonStyle(.bordered)
                    .disabled(controller.validGoalInput == nil)
                }

                if !controller.message.isEmpty {
                    Text(controller.message)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Hydration")
        .task { await controller.load() }
    }
}
