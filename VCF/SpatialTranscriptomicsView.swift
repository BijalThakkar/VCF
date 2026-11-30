import SwiftUI
import UniformTypeIdentifiers

struct SpatialTranscriptomicsView: View {
    @State private var expandedStep: Int? = nil
    @State private var showAlert = false
    @State private var showFilePicker = false
    @State private var selectedDirectoryURL: URL? = nil
    @State private var scriptPath: String = ""

    let steps = [
        ("Step 1: Tissue preparation and mRNA capture", """
        • Place tissue sections onto a specialized Nanostring CosMx slide.
        • Ensure proper orientation and proper fixation of the tissue.
        • Permeabilize tissue using Nanostring’s proprietary buffers.
        • Capture mRNA using barcoded probes specific to target genes or regions.
        • Each tissue spot is assigned a unique barcode.
        • Reverse transcribe mRNA to cDNA for amplification.
        • Reference: https://www.nanostring.com/products/cosmx-spatial-transcriptomics/
        """),
        
        ("Step 2: Prepare Input Data", """
        • Collect CosMx output files, including transcript location tables and segmentation masks.
        • Ensure cell segmentation (e.g., using Cellpose) if not already provided.
        """),

        ("Step 3: Count Transcripts per Cell", """
        • Use Python scripts to count transcripts inside each segmented cell.
        • Tools like `count_transcripts.py` can assign transcripts to cells.
        """),

        ("Step 4: Normalize and Format", """
        • Normalize the gene expression matrix using standard approaches.
        • Save in tab-delimited or CSV format for downstream use.
        """),

        ("Step 5: Spatial Analysis in Python (Squidpy)", """
        • Use Squidpy + Scanpy for spatial graph construction, neighborhood analysis, and visualization.
        • Requires spatial coordinates per cell.
        """),

        ("Step 6: Spatial Analysis in R (Giotto)", """
        • Use Giotto for spatial network creation, dimensionality reduction, and visualization.
        • Requires expression matrix and spatial position file.
        """)
    ]

    var body: some View {
        ScrollView{
            VStack(alignment: .leading, spacing: 10) {
                Text("Spatial Transcriptomics (CosMx Nanostring)")
                    .font(.title)
                    .foregroundColor(.orange)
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
                                .foregroundColor(.orange)
                        }
                    )
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }
                
                Spacer()
                Text("Example Output:")
                    .font(.headline)
                    .padding(.top)
                    .foregroundColor(.orange)
                
                Text("""
                        Cell_ID,Gene,Count
                        Cell_001,MALAT1,248
                        Cell_002,ACTB,312
                        """)
                .font(.system(.body, design: .monospaced))
                .padding()
                .foregroundColor(.orange)
                .background(Color(.systemGray5))
                .cornerRadius(8)
                
                Button(action: {
                    showFilePicker.toggle()
                }) {
                    Text("Choose Save Location and Generate Shell Script")
                        .font(.headline)
                        .padding()
                        .background(Color.orange)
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

    func generateShellScript(at directoryURL: URL) {
        let script = """
        #!/bin/bash

        # Step 1: Transcript Assignment to Cells
        python count_transcripts.py --input transcript_locations.csv --output gene_counts.tsv

        # Step 2: Optional Normalization in R
        Rscript normalize_counts.R gene_counts.tsv normalized_counts.tsv

        echo "==== Squidpy (Python) Example ===="
        echo "
        import squidpy as sq
        import scanpy as sc
        adata = sc.read_csv('normalized_counts.tsv', delimiter='\\t')
        adata.obsm['spatial'] = ...  # Add spatial coordinates
        sq.pl.spatial_scatter(adata, color='GeneX')
        sq.gr.spatial_neighbors(adata)
        sq.gr.spatial_autocorr(adata, mode='moran')
        "

        echo "==== Giotto (R) Example ===="
        echo '
        library(Giotto)
        expr_data <- fread(\"normalized_counts.tsv\")
        giotto_obj <- createGiottoObject(expression = expr_data)
        giotto_obj <- runPCA(giotto_obj)
        giotto_obj <- createSpatialNetwork(giotto_obj)
        giotto_obj <- runUMAP(giotto_obj)
        plotUMAP(giotto_obj)
        '
        """

        let fileName = "spatial_transcriptomics_pipeline.sh"
        let fileURL = directoryURL.appendingPathComponent(fileName)

        do {
            try script.write(to: fileURL, atomically: true, encoding: .utf8)
            scriptPath = fileURL.path
            showAlert = true
        } catch {
            print("Error writing shell script: \(error)")
        }
    }

    func copyPathToClipboard() {
        UIPasteboard.general.string = scriptPath
        if UIPasteboard.general.string == scriptPath {
            print("Path copied to clipboard: \(scriptPath)")
        } else {
            print("Failed to copy path to clipboard.")
        }
    }
}

#Preview {
    SpatialTranscriptomicsView()
}
