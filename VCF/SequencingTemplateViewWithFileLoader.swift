import SwiftUI
import UniformTypeIdentifiers

struct SequencingTemplateViewWithFileLoader: View {
    let title: String
    let exampleOutput: String
    let steps: [String]
    
    @State private var showSteps = false
    @State private var showImporter = false
    @State private var loadedContent: String = ""
    @State private var selectedFile: URL?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(title)
                    .font(.title2)
                    .bold()

                if !loadedContent.isEmpty {
                    VStack(alignment: .leading) {
                        Text("Loaded File: \(selectedFile?.lastPathComponent ?? "Unknown")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        ScrollView(.horizontal) {
                            Text(loadedContent)
                                .font(.system(.body, design: .monospaced))
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(8)
                        }
                    }
                } else {
                    Text(exampleOutput)
                        .font(.system(.body, design: .monospaced))
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(8)
                }

                Button("Load Input File") {
                    showImporter = true
                }
                .buttonStyle(.borderedProminent)

                Divider()

                VStack(alignment: .leading, spacing: 6) {
                    Text("Pipeline Steps")
                        .font(.headline)

                    ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                        HStack {
                            Image(systemName: showSteps ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(showSteps ? .green : .gray)
                                .animation(.easeInOut.delay(Double(index) * 0.2), value: showSteps)
                            Text(step)
                                .opacity(showSteps ? 1 : 0)
                                .animation(.easeInOut.delay(Double(index) * 0.2), value: showSteps)
                        }
                    }

                    Button(showSteps ? "Hide Steps" : "Show Steps") {
                        withAnimation { showSteps.toggle() }
                    }
                    .padding(.top)
                }
            }
            .padding()
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.plainText, .data, .commaSeparatedText, .json], // customize based on your needs
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    selectedFile = url
                    do {
                        loadedContent = try String(contentsOf: url)
                    } catch {
                        loadedContent = "Error loading file: \(error.localizedDescription)"
                    }
                }
            case .failure(let error):
                loadedContent = "Import failed: \(error.localizedDescription)"
            }
        }
        .navigationTitle(title)
    }
}

