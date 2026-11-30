import SwiftUI
import UniformTypeIdentifiers

struct WholeExomeSequencingView: View {
   @State private var expandedStep: Int? = nil
   @State private var showAlert = false
   @State private var showFilePicker = false
   @State private var selectedDirectoryURL: URL? = nil
   @State private var scriptPath: String = ""

   let steps = [
       ("Step 1: Extract DNA", """
       • Isolate genomic DNA from tissue or blood using a DNA extraction kit (e.g., Qiagen DNeasy).
       • Reference: https://www.qiagen.com/
       """),

       ("Step 2: Capture exons", """
       • Use capture kits like Agilent SureSelect or Roche NimbleGen to enrich coding regions.
       • Reference: https://www.agilent.com/
       """),

       ("Step 3: Sequence on NGS platform", """
       • Sequence the enriched library using Illumina NovaSeq or similar.
       • Output: FASTQ files.
       • Reference: https://www.illumina.com/
       """),

       ("Step 4: Align reads", """
       • Align FASTQ reads to reference genome using BWA.
       • Command: bwa mem ref.fa sample_R1.fastq.gz sample_R2.fastq.gz > sample.sam
       • Reference: https://github.com/lh3/bwa
       """),

       ("Step 5: Variant calling", """
       • Use GATK HaplotypeCaller for variant calling.
       • Command: gatk HaplotypeCaller -R ref.fa -I sample.bam -O sample.vcf
       • Reference: https://gatk.broadinstitute.org/
       """),

       ("Step 6: Annotation", """
       • Annotate variants using ANNOVAR or VEP.
       • Command: table_annovar.pl sample.vcf humandb/ -buildver hg38 -out sample -remove -protocol refGene -operation g
       • Reference: https://annovar.openbioinformatics.org/
       """)
   ]

   var body: some View {
       ScrollView {
           VStack(alignment: .leading, spacing: 10) {
               Text("Whole Exome Sequencing")
                   .font(.title)
                   .foregroundColor(.brown)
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
                               .foregroundColor(.brown)
                       }
                   )
                   .padding()
                   .background(Color(.systemGray6))
                   .cornerRadius(10)
               }

               Text("Example Output:")
                   .font(.headline)
                   .padding(.top)
                   .foregroundColor(.brown)

               Text("""
               #CHROM\tPOS\tREF\tALT\tQUAL
               7\t140453136\tA\tG\t99
               3\t37031229\tC\tT\t85
               """)
               .font(.system(.body, design: .monospaced))
               .foregroundColor(.brown)
               .padding()
               .background(Color(.systemGray5))
               .cornerRadius(8)

               Button(action: {
                   showFilePicker.toggle()
               }) {
                   Text("Choose Save Location and Generate Shell Script")
                       .font(.headline)
                       .padding()
                       .background(Color.brown)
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

       # Step 1: Align reads
       bwa mem ref.fa sample_R1.fastq.gz sample_R2.fastq.gz > sample.sam

       # Step 2: Convert SAM to BAM
       samtools view -Sb sample.sam > sample.bam

       # Step 3: Sort BAM
       samtools sort sample.bam -o sample_sorted.bam

       # Step 4: Variant calling with GATK
       gatk HaplotypeCaller -R ref.fa -I sample_sorted.bam -O sample.vcf

       # Step 5: Annotation with ANNOVAR
       table_annovar.pl sample.vcf humandb/ -buildver hg38 -out sample \
       -remove -protocol refGene -operation g
       """

       let fileName = "whole_exome_pipeline.sh"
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
   WholeExomeSequencingView()
}
