import SwiftUI

struct NamazView: View {
    @StateObject var controller = NamazController()

    var body: some View {
        List {
            if !controller.message.isEmpty {
                Text(controller.message).foregroundColor(.red)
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
        .navigationTitle("Namaz Tracker")
        .task { await controller.load() }
    }
}
