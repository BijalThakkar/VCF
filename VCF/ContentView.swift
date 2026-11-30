//
//  ContentView.swift
//  VCF
//
//  Created by Thakkar,Bijal Krushnakant on 4/29/25.
//

import SwiftUI

struct ContentView: View {
    @State private var animateHeader = false
    @State private var animateBackground = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Animated Gradient Background
                LinearGradient(
                    gradient: Gradient(colors: [.white, .brown, .green, .cyan]),
                    startPoint: animateBackground ? .topLeading : .bottomTrailing,
                    endPoint: animateBackground ? .bottomTrailing : .topLeading
                )
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 8).repeatForever(autoreverses: true), value: animateBackground)
                .onAppear {
                    animateBackground = true
                }

                ScrollView {
                    VStack(spacing: 25) {
                        // Animated Header
                        Text("Bioinformatics analysis on NGS datasets")
                            .font(.title)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                            .padding()
                            .foregroundStyle(.black)
                            .opacity(animateHeader ? 1 : 0)
                            .offset(y: animateHeader ? 0 : -20)
                            .animation(.easeInOut(duration: 1.0), value: animateHeader)
                            .onAppear {
                                animateHeader = true
                            }

                        // Navigation Buttons
                        Group {
                            NavigationLink(destination: ClinicalTargetedDNASequencingView()) {
                                Text("Clinical Targeted DNA Sequencing")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.blue)

                            NavigationLink(destination: WholeExomeSequencingView()) {
                                Text("Whole Exome Sequencing")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.brown)

                            NavigationLink(destination: DEGRNAseqView()) {
                                Text("DEG's from RNAseq")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.green)

                            NavigationLink(destination: SingleCellRNAseqView()) {
                                Text("Single Cell RNAseq")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.purple)

                            NavigationLink(destination: SpatialTranscriptomicsView()) {
                                Text("Spatial Transcriptomics")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)

                            NavigationLink(destination: SpatialProteomicsView()) {
                                Text("Spatial Proteomics")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.red)

                            NavigationLink(destination: IGVOpenerView()) {
                                Text("Integrative Genomics Viewer (IGV)")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.yellow)
                            
                            NavigationLink(destination: LymphGenAppView()) {
                                Text("LymphGen 2.0 Data Portal")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.gray)
                        }
                    }
                    .padding()
                    .frame(minHeight: UIScreen.main.bounds.height) // Ensures scroll even if content is short
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
