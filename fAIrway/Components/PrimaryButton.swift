import SwiftUI

struct PrimaryButton: View {

    let title: String
    let action: () -> Void

    var body: some View {

        Button(action: action) {

            HStack {

                Text(title)

                Image(systemName: "arrow.right")

            }
            .frame(maxWidth: .infinity)

        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)

    }

}

struct PrimaryButton_Previews: PreviewProvider {

    static var previews: some View {

        VStack {

            PrimaryButton(title: "Review Round") {

            }

        }
        .padding()

    }

}
