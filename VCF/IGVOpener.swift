//
//  IGVOpener.swift
//  VCF
//
//  Created by Thakkar,Bijal Krushnakant on 4/30/25.
//

import SwiftUI

struct IGVOpenerView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                Text("To visualize BAM/VCF files, click the button below to open IGV in your browser.")
                    .font(.title2)
                    .foregroundColor(.yellow)
                    .multilineTextAlignment(.center)
                    .padding()

                Button(action: {
                    openIGV()
                }) {
                    Text("Open IGV")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.yellow)
                .padding(.horizontal)

                Divider()
                    .padding(.vertical)

                Text("Example Output 1:")
                    .font(.headline)
                    .foregroundColor(.yellow)

                Image("igv_example")
                    .resizable()
                    .scaledToFit()
                    .cornerRadius(10)
                    .shadow(radius: 5)
                    .padding(.horizontal)
                
                Text("Example Output 2:")
                    .font(.headline)
                    .foregroundColor(.yellow)

                Image("igv_example_1")
                    .resizable()
                    .scaledToFit()
                    .cornerRadius(10)
                    .shadow(radius: 5)
                    .padding(.horizontal)
            }
            .padding()
        }
    }

    private func openIGV() {
        guard let url = URL(string: "https://igv.org/app/") else { return }
        #if canImport(UIKit)
        UIApplication.shared.open(url)
        #endif
    }
}

#Preview {
    IGVOpenerView()
}
