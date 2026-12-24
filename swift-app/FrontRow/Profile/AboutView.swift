import SwiftUI

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Front Row was built by fans, for fans. We wanted a better way to stay connected to the live events we love, so we built one ourselves. No corporate agenda, no boardroom decisions, just a genuine passion for bringing fans closer to the action.")
                Text("Front Row is completely free to use, with no ads, no premium tiers and no hidden costs. We believe great tools should be accessible to everyone. We're always looking to make the experience better, so if you have ideas, feedback or just want to say hi, please reach out.")
            }
            .font(.outfit(17))
            .lineSpacing(4)
            .foregroundStyle(Color.navy)
            .padding(20)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .safeAreaPadding(.bottom, FloatingTabBar.clearance)
        .background(Color.paper)
        .navigationTitle("About Front Row")
        .navigationBarTitleDisplayMode(.inline)
    }
}
