// AppLogoView.swift
import SwiftUI

struct AppLogoView: View {
    @State private var isContentViewPresented = false

    var body: some View {
        if isContentViewPresented {
            ContentView() // Replace this with your actual main content view
        } else {
            VStack(spacing: 8) {
                Image(systemName: "eye.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
                    .foregroundStyle(LinearGradient(
                        gradient: Gradient(colors: [.blue, .purple]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing))
                    .onTapGesture {
                        withAnimation {
                            isContentViewPresented = true
                        }
                    }

                Text("Bioinformatics \nViewer")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
    }
}

#Preview {
    AppLogoView()
}
