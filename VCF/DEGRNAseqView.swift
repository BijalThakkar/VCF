import SwiftUI
import UniformTypeIdentifiers

struct DEGRNAseqView: View {
    @State private var expandedStep: Int? = nil
    @State private var showAlert = false
    @State private var showFilePicker = false
    @State private var selectedDirectoryURL: URL? = nil
    @State private var scriptPath: String = ""

    let steps = [
        ("Step 1: RNA Extraction", """
        • Extract total RNA using kits like TRIzol or RNeasy.
        • Reference: https://www.thermofisher.com/
        """),

        ("Step 2: Library Preparation", """
        • Use a poly-A selection or rRNA depletion protocol.
        • Prepare libraries using NEBNext Ultra RNA Library Prep Kit.
        • Reference: https://www.neb.com/
        """),

        ("Step 3: Sequencing", """
        • Sequence using Illumina platform, paired-end 150 bp reads.
        • Output: FASTQ files.
        • Reference: https://www.illumina.com/
        """),

        ("Step 4: Alignment", """
        • Align reads to the genome using STAR.
        • Command: STAR --genomeDir genome_index --readFilesIn sample_R1.fastq.gz sample_R2.fastq.gz --outFileNamePrefix sample_
        • Reference: https://github.com/alexdobin/STAR
        """),

        ("Step 5: Quantification", """
        • Count gene expression with featureCounts.
        • Command: featureCounts -a annotation.gtf -o counts.txt sample_Aligned.out.sam
        • Reference: http://subread.sourceforge.net/
        """),

        ("Step 6: Differential Expression", """
        • Perform differential expression using DESeq2 in R.
        • Reference: https://bioconductor.org/packages/release/bioc/html/DESeq2.html
        """)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Differential Expression RNA-seq Pipeline")
                    .font(.title)
                    .foregroundColor(.green)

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
                                .foregroundColor(.green)
                        }
                    )
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }

                Text("Example Output:")
                    .font(.headline)
                    .padding(.top)
                    .foregroundColor(.green)

                Text("""
                Gene\tlog2FoldChange\tpadj
                ACTB\t1.3\t0.001
                GAPDH\t-2.1\t0.02
                """)
                .font(.system(.body, design: .monospaced))
                .padding()
                .foregroundColor(.green)
                .background(Color(.systemGray5))
                .cornerRadius(8)

                Button(action: {
                    showFilePicker.toggle()
                }) {
                    Text("Choose Save Location and Generate Shell Script")
                        .font(.headline)
                        .padding()
                        .background(Color.green)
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

        # Step 1: Alignment with STAR
        STAR --genomeDir genome_index \\
             --readFilesIn sample_R1.fastq.gz sample_R2.fastq.gz \\
             --outFileNamePrefix sample_

        # Step 2: Quantification with featureCounts
        featureCounts -a annotation.gtf -o counts.txt sample_Aligned.out.sam

        # Step 3: Differential Expression with DESeq2
        echo "Run DESeq2 in R using counts.txt"
        """

        let fileName = "degrnaseq_pipeline.sh"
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
    DEGRNAseqView()
}
