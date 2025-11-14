# To find significant differentially expressed genes, we used 0.01 for adjusted p-value and >1 log2 fold change
# (F) Bar graph showing RUNX1 peak binding +/− 5kb of transcriptional start site (TSS),
# or +/− 20kb of the gene bodies of up- and down-regulated genes.

import pandas as pd

deRNA = pd.read_csv("project-3-ryljerome/refs/GSE75070_MCF7_shRUNX1_shNS_RNAseq_log2_foldchange.txt", sep='\t')
peaks = pd.read_csv("project-3-ryljerome/results/annotated_peaks.txt", sep='\t' )

significant_deRNA_up = deRNA[(deRNA["padj"] < 0.01) & (deRNA["log2FoldChange"] > 1)]
significant_deRNA_down = deRNA[(deRNA["padj"] < 0.01) & (deRNA["log2FoldChange"] < -1)]


# annotated_peaks columns of interest:
# col1: PeakID (cmd=annotatePeaks.pl repr_peaks_filtered.bed GRCh38.primary_assembly.genome.fa -gtf gencode.v45.primary_assembly.annotation.gtf -cpu 8)	
# Distance to TSS
# Gene Name


# all peaks annotated +/- 5kb of TSS
peaks_5kb = peaks[(peaks["Distance to TSS"] < 5000) & (peaks["Distance to TSS"] > -5000)]

# separate into counts for downregulated and upregulated
counter = 0
for gene in list(significant_deRNA_up["genename"]):
    if gene in list(peaks_5kb["Gene Name"]):
        counter += 1
    else: 
        counter = counter
counter_5kb_upregulated_bound = counter # RUNX1 bound
counter_5kb_upregulated_notbound = len(significant_deRNA_up) - counter_5kb_upregulated_bound # RUNX1 not bound

counter = 0
for gene in list(significant_deRNA_down["genename"]):
    if gene in list(peaks_5kb["Gene Name"]):
        counter += 1
    else: 
        counter = counter
counter_5kb_downregulated_bound = counter # RUNX1 bound
counter_5kb_downregulated_notbound = len(significant_deRNA_down) - counter_5kb_downregulated_bound # RUNX1 not bound


# all peaks +/-20kb of whole gene