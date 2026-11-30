import SwiftUI
import UniformTypeIdentifiers

struct SingleCellRNAseqView: View {
    @State private var expandedStep: Int? = nil
    @State private var showAlert = false
    @State private var showFilePicker = false
    @State private var selectedDirectoryURL: URL? = nil
    @State private var scriptPath: String = ""

    let steps = [
        ("Step 1: Cell Isolation", """
        • Isolate single cells using 10x Genomics Chromium or FACS.
        • Ensure high viability and cell concentration.
        • Reference: https://www.10xgenomics.com/
        """),

        ("Step 2: Library Preparation", """
        • Prepare libraries using 10x Genomics Single Cell 3’ or 5’ kit.
        • Barcodes and UMIs are incorporated at this stage.
        • Reference: https://www.10xgenomics.com/
        """),

        ("Step 3: Sequencing", """
        • Perform sequencing on Illumina platforms, e.g., NovaSeq.
        • Output: FASTQ files.
        • Reference: https://www.illumina.com/
        """),

        ("Step 4: Read Alignment and Quantification", """
        • Use Cell Ranger for alignment and quantification.
        • Command: cellranger count --id=sample --transcriptome=refdata-gex-GRCh38-2020-A --fastqs=fastq_path --sample=sample_name
        • Reference: https://support.10xgenomics.com/
        """),

        ("Step 5: Downstream Analysis", """
        • Analyze count matrix using Seurat or Scanpy.
        • Perform normalization, clustering, and marker detection.
        • Reference: https://satijalab.org/seurat/
        """)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Single-Cell RNA-seq Pipeline")
                    .font(.title)
                    .foregroundColor(.purple)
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
                                .foregroundColor(.purple)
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
                    .foregroundColor(.purple)
                
                Text("""
            Barcode\tGene\tUMI_Count
            AAACCTGAGAAACCAT-1\tCD3D\t10
            AAACCTGAGAAACCAT-1\tLYZ\t0
            """)
                .font(.system(.body, design: .monospaced))
                .padding()
                .foregroundColor(.purple)
                .background(Color(.systemGray5))
                .cornerRadius(8)
                
                Button(action: {
                    showFilePicker.toggle()
                }) {
                    Text("Choose Save Location and Generate Shell Script")
                        .font(.headline)
                        .padding()
                        .background(Color.purple)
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

        # Step 1: Run Cell Ranger
        cellranger count --id=sample \\
                         --transcriptome=refdata-gex-GRCh38-2020-A \\
                         --fastqs=fastq_path \\
                         --sample=sample_name

        # Step 2: Output filtered_feature_bc_matrix to downstream tool
        echo "Analyze matrix using Seurat or Scanpy"
        """

        let fileName = "scRNAseq_pipeline.sh"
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
    SingleCellRNAseqView()
}
