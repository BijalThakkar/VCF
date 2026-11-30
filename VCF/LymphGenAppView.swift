import SwiftUI

struct LymphGenAppView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                Text("open LymphGen 2.0 Portal in your browser.")
                    .font(.title2)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding()

                Button(action: {
                    openIGV()
                }) {
                    Text("Open LymphGen")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.gray)
                .padding(.horizontal)

                Divider()
                    .padding(.vertical)

                Text("Example Output")
                    .font(.headline)
                    .foregroundColor(.gray)

                Image("LymphGen_output")
                    .resizable()
                    .scaledToFit()
                    .cornerRadius(10)
                    .shadow(radius: 5)
                    .padding(.horizontal)
                
                Divider()
                
                Text("Required input files: \n 1. Sample Annotation File \n 2. Mutation Gene List \n 3. Mutation Flat File \n 4. Copy Number Class \n 5. Copy Number Gene List \n 6. Copy Number Flat File \n 7. Subtypes")
                    .font(.headline)
                    .foregroundColor(.gray)
            }
            .padding()
        }
    }

    private func openIGV() {
        guard let url = URL(string: "https://llmpp.nih.gov/lymphgen/lymphgendataportal.php#") else { return }
        #if canImport(UIKit)
        UIApplication.shared.open(url)
        #endif
    }
}

#Preview {
    LymphGenAppView()
}
