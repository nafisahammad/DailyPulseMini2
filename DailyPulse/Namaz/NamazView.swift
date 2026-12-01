import SwiftUI

struct NamazView: View {
    @StateObject var controller = NamazController()

    var body: some View {
        List {
            Section("Location") {
                TextField("City (e.g. Dhaka, London)", text: $controller.city)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.search)
                    .onSubmit { Task { await controller.updateLocation() } }

                TextField("Country (optional)", text: $controller.country)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.search)
                    .onSubmit { Task { await controller.updateLocation() } }

                Button("Update Location") {
                    Task { await controller.updateLocation() }
                }
                .disabled(
                    controller.city.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                    controller.isLoading
                )

                if !controller.message.isEmpty {
                    Text(controller.message)
                        .foregroundColor(.red)
                        .font(.caption)
                }
            }

            Section(controller.activeLocation.isEmpty ? "Today's Prayers" : "Today's Prayers • \(controller.activeLocation)") {
                if controller.isLoading {
                    HStack {
                        ProgressView()
                        Text("Loading prayer times...")
                            .foregroundColor(.secondary)
                    }
                }

                ForEach(controller.names, id: \.self) { name in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(name).font(.headline)
                            Text(controller.times?.time(for: name) ?? "--:--")
                                .font(.subheadline)
                        }
                        Spacer()
                        Button {
                            controller.toggle(name)
                        } label: {
                            Image(systemName: controller.done[name] == true ? "checkmark.circle.fill" : "circle")
                                .font(.title)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .navigationTitle("Namaz Tracker")
        .task { await controller.load() }
    }
}
