import SwiftUI

/// Shown when the saved days cannot be read. It never deletes or replaces them.
struct CannotOpenView: View {
    let onRetry: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                TitleText("Your days could not be opened", .big)
                    .accessibilityAddTraits(.isHeader)
                Text("Nothing was deleted. Check that your iPhone has free storage, then try again.")
                    .type(.note)
                BlackButton(title: "Try again", action: onRetry)
                    .padding(.top, 12)
            }
            .padding(20)
            .padding(.top, 40)
        }
        .foregroundStyle(.black)
        .background(Color.white.ignoresSafeArea())
    }
}
