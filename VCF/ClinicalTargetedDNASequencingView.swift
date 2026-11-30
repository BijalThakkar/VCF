import SwiftUI
import UniformTypeIdentifiers
import Charts

struct Variant: Identifiable {
    var id = UUID()
    var chrom: String
    var count: Int
}

struct ClinicalTargetedDNASequencingView: View {
    @State private var expandedStep: Int? = nil
    @State private var showAlert = false
    @State private var showFilePicker = false
    @State private var selectedDirectoryURL: URL? = nil
    @State private var scriptPath: String = ""

    @State private var showVCFPicker = false
    @State private var vcfPreview: [String] = []
    @State private var variantCounts: [Variant] = []

    let steps = [
            ("Step 1: Extract DNA", """
            • Isolate DNA from clinical samples (blood, saliva, or FFPE tissues) using a validated extraction kit (e.g., Qiagen QIAamp).
            • Reference: https://www.qiagen.com/
            """),
            ("Step 2: Target specific genes", """
            • Use commercial targeted panels (e.g., Illumina TruSight, Thermo Fisher Oncomine) to enrich specific regions of interest.
            • Reference: https://www.illumina.com/, https://www.thermofisher.com/
            """),
            ("Step 3: Library preparation and sequencing", """
            • Prepare libraries and sequence on a clinical-grade NGS platform (e.g., Ion Torrent, MiSeq).
            • Output: FASTQ files.
            • Reference: https://www.thermofisher.com/, https://www.illumina.com/
            """),
            ("Step 4: Alignment", """
            • Align FASTQ reads to the reference genome using BWA or TMAP (for Ion Torrent).
            • Example command:
              bwa mem ref.fa sample_R1.fastq.gz sample_R2.fastq.gz > sample.sam
            • Reference: https://github.com/lh3/bwa
            """),
            ("Step 5: Variant calling", """
            • Use GATK HaplotypeCaller for high-confidence variant calling.
            • Example command:
              gatk HaplotypeCaller \\
                  -R ref.fa \\
                  -I sample.bam \\
                  -O sample.g.vcf.gz \\
                  -ERC GVCF
            • For multiple samples, perform joint genotyping:
              gatk GenotypeGVCFs \\
                  -R ref.fa \\
                  -V gendb://my_database \\
                  -O joint_variants.vcf
            • Reference: https://gatk.broadinstitute.org/
            """),
            ("Step 6: Clinical annotation", """
            • Annotate variants using ClinVar, COSMIC, and tools like ANNOVAR or VEP.
            • ANNOVAR command:
              table_annovar.pl sample.vcf humandb/ -buildver hg19 -out sample_anno \\
                  -remove -protocol refGene,clinvar_20220320,cosmic70 -operation g,f,f \\
                  -nastring . -vcfinput
            • VEP command:
              vep -i sample.vcf -o sample_vep.vcf --vcf --everything --cache
            • Reference: https://www.ncbi.nlm.nih.gov/clinvar/, https://cancer.sanger.ac.uk/cosmic, https://annovar.openbioinformatics.org/, https://www.ensembl.org/info/docs/tools/vep/
            """)
        ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Clinical Targeted DNA Sequencing")
                    .font(.title)
                    .foregroundColor(.blue)
                    .bold()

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
                        }
                    )
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }
                
                Text("Example Output:")
                .font(.headline)
                .foregroundColor(.blue)
                .padding(.top)

                Text("""
                #CHROM\tPOS\tGENE\tVARIANT\tCLINICAL_SIGNIFICANCE
                17\t7579472\tTP53\tc.215C>G (p.Pro72Arg)\tLikely Pathogenic
                7\t55249071\tEGFR\tc.2573T>G (p.Leu858Arg)\tPathogenic
                """)
                .font(.system(.body, design: .monospaced))
                .foregroundColor(.blue)
                .padding()
                .background(Color(.systemGray5))
                .cornerRadius(8)
                
                Divider()

                Text("Upload VCF File")
                    .font(.headline)
                    .padding(.top)

                Button("Select VCF File") {
                    showVCFPicker.toggle()
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
                .fileImporter(
                    isPresented: $showVCFPicker,
                    allowedContentTypes: [UTType(filenameExtension: "vcf")!],
                    allowsMultipleSelection: false
                ) { result in
                    switch result {
                    case .success(let urls):
                        if let fileURL = urls.first {
                            loadVCF(fileURL)
                        }
                    case .failure(let error):
                        print("VCF file selection error: \(error)")
                    }
                }

                if !vcfPreview.isEmpty {
                    Text("VCF Preview (First 5 Variants):")
                        .font(.subheadline)
                        .padding(.top)

                    ForEach(vcfPreview.prefix(5), id: \.self) { line in
                        Text(line)
                            .font(.system(.body, design: .monospaced))
                    }

                    Chart(variantCounts) { item in
                        BarMark(
                            x: .value("Chromosome", item.chrom),
                            y: .value("Variants", item.count)
                        )
                        .foregroundStyle(Color.blue)
                    }
                    .frame(height: 250)
                    .padding(.top)
                }

                Divider()

                Button(action: {
                    showFilePicker.toggle()
                }) {
                    Text("Choose Save Location and Generate Shell Script")
                        .font(.headline)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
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
                        message: Text("Saved at: \(scriptPath)"),
                        primaryButton: .default(Text("OK")),
                        secondaryButton: .default(Text("Copy Path")) {
                            copyPathToClipboard()
                        }
                    )
                }
            }
            .padding()
        }
    }

    func generateShellScript(at directoryURL: URL) {
        guard let directoryURL = selectedDirectoryURL else {
            print("No directory selected.")
            return
        }

        let script = """
        #!/bin/bash
        # Variant Calling and Annotation Pipeline

        gatk HaplotypeCaller \\
            -R ref.fa \\
            -I sample.bam \\
            -O sample.g.vcf.gz \\
            -ERC GVCF

        gatk GenotypeGVCFs \\
            -R ref.fa \\
            -V gendb://my_database \\
            -O joint_variants.vcf

        table_annovar.pl sample.vcf humandb/ -buildver hg19 -out sample_anno \\
            -remove -protocol refGene,clinvar_20220320,cosmic70 -operation g,f,f \\
            -nastring . -vcfinput

        vep -i sample.vcf -o sample_vep.vcf --vcf --everything --cache
        """

        let fileURL = directoryURL.appendingPathComponent("gatk_variant_calling.sh")

        do {
            try script.write(to: fileURL, atomically: true, encoding: .utf8)
            scriptPath = fileURL.path
            showAlert = true
        } catch {
            print("Script writing failed: \(error)")
        }
    }

    func copyPathToClipboard() {
        UIPasteboard.general.string = scriptPath
    }

    func loadVCF(_ url: URL) {
        do {
            let content = try String(contentsOf: url)
            let lines = content.split(separator: "\n").map { String($0) }
            vcfPreview = lines.filter { !$0.hasPrefix("#") }
            var counts: [String: Int] = [:]

            for line in vcfPreview.prefix(100) {  // Only first 100 for demo
                let cols = line.split(separator: "\t")
                if let chrom = cols.first {
                    counts[String(chrom), default: 0] += 1
                }
            }

            variantCounts = counts.map { Variant(chrom: $0.key, count: $0.value) }
        } catch {
            print("Error reading VCF file: \(error)")
        }
    }
}

#Preview {
    ClinicalTargetedDNASequencingView()
}
