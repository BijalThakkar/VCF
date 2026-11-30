import SwiftUI
import UniformTypeIdentifiers

struct SpatialProteomicsView: View {
    @State private var expandedStep: Int? = nil
    @State private var showFilePicker = false
    @State private var selectedDirectoryURL: URL? = nil
    @State private var showAlert = false
    @State private var scriptPath = ""

    let steps = [
        ("Step 1: Apply antibody panel", """
        • Use metal-tagged or fluorescently labeled antibodies targeting proteins of interest.
        • Panels are pre-validated for spatial proteomics platforms (e.g., CODEX, MIBI, IMC).
        • Reference: https://www.akoyabio.com/codex/ | https://ionpath.com/mibi/ | https://fluidigm.com/products/imc
        """),
        ("Step 2: Imaging mass cytometry", """
        • Image tissue using IMC (Fluidigm), MIBI (IonPath), or CODEX (Akoya).
        • Each uses different labeling and imaging strategies:
            - IMC uses metal isotope-tagged antibodies and laser ablation.
            - MIBI uses secondary ion mass spectrometry.
            - CODEX uses cyclic fluorescence with barcoded antibodies.
        """),
        ("Step 3: Protein detection via tags", """
        • Each antibody tag is detected by its unique signal.
        • The result is a multiplexed map of protein expression in spatial context.
        • Detection is based on mass spec or fluorescence.
        """),
        ("Step 4: Spatial registration", """
        • Align protein expression data with tissue morphology.
        • Tools like MIBItracker, CODEX Toolkit, and Histocat can help in registration.
        • Outputs include expression matrices with X-Y coordinates.
        """),
        ("Step 5: Quantification", """
        • Quantify expression per region or per cell.
        • Segmentation algorithms are applied for cell-level resolution (e.g., StarDist, Cellpose).
        • Outputs are tabular: protein per region or cell.
        """),
        ("Step 6: Visualization & analysis", """
        • Visualize using t-SNE, UMAP, or spatial maps.
        • Tools for analysis:
            - **Giotto** (supports protein data)
            - **Squidpy** (can handle spatial expression matrices)
            - **napari** (for visualization of high-res spatial data)
        • Reference: https://giottolab.github.io/ | https://squidpy.readthedocs.io/ | https://napari.org/
        """)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Spatial Proteomics")
                    .font(.title)
                    .foregroundColor(.red)

                ForEach(0..<steps.count, id: \.self) { index in
                    DisclosureGroup(
                        isExpanded: Binding(
                            get: { expandedStep == index },
                            set: { expandedStep = $0 ? index : nil }
                        ),
                        content: {
                            Text(steps[index].1)
                                .font(.body)
                                .padding(.top, 5)
                        },
                        label: {
                            Text(steps[index].0)
                                .font(.headline)
                                .foregroundColor(.red)
                        }
                    )
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }

                Text("Example Output:")
                    .font(.headline)
                    .padding(.top)
                    .foregroundColor(.red)

                Text("""
                Region\tCD3\tCD20\tCD68
                R1\t200\t50\t80
                R2\t150\t20\t90
                """)
                .font(.system(.body, design: .monospaced))
                .padding()
                .foregroundColor(.red)
                .background(Color(.systemGray5))
                .cornerRadius(8)

                Button(action: {
                    showFilePicker.toggle()
                }) {
                    Text("Choose Save Location and Generate Shell Script")
                        .font(.headline)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.top)
            }
            .padding()
        }
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [.folder],
            onCompletion: { result in
                switch result {
                case .success(let url):
                    selectedDirectoryURL = url
                    generateShellScript(at: url)
                case .failure(let error):
                    print("Error selecting directory: \(error)")
                }
            }
        )
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Script Generated"),
                message: Text("Shell script saved at: \(scriptPath)"),
                primaryButton: .default(Text("OK")),
                secondaryButton: .default(Text("Copy Path")) {
                    copyPathToClipboard()
                }
            )
        }
    }

    // Dummy implementation – you can replace with your actual shell generation logic
    private func generateShellScript(at directory: URL) {
        let examplePath = directory.appendingPathComponent("spatial_proteomics.sh")
        // Write to file, generate script, etc.
        scriptPath = examplePath.path
        showAlert = true
    }

    private func copyPathToClipboard() {
        #if os(iOS)
        UIPasteboard.general.string = scriptPath
        #elseif os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(scriptPath, forType: .string)
        #endif
    }
}

#Preview {
    SpatialProteomicsView()
}
