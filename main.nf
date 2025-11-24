#!/usr/bin/env nextflow
// Include your modules here

include {FASTQC} from './modules/fastqc'
include {BOWTIE2_BUILD} from './modules/bowtie2_build'
include {TRIM} from './modules/trimmomatic'
include {BOWTIE2_ALIGN} from './modules/bowtie2_align'
include {SAMTOOLS_IDX} from './modules/samtools_idx'
include {SAMTOOLS_SORT} from './modules/samtools_sort'
include {SAMTOOLS_FLAGSTAT} from './modules/samtools_flagstat'
include {MULTIQC} from './modules/multiqc'
include {BAMCOVERAGE} from './modules/deeptools_bamcoverage'
include {MULTIBWSUMMARY} from './modules/deeptools_multibwsummary'
include {PLOTCORRELATION} from './modules/deeptools_plotcorrelation'
include {TAGDIR} from './modules/homer_maketagdir'
include {FINDPEAKS} from './modules/homer_findpeaks'
include {POS2BED} from './modules/homer_pos2bed'
include {BEDTOOLS_INTERSECT} from './modules/bedtools_intersect'
include {BEDTOOLS_REMOVE} from './modules/bedtools_remove'
include {ANNOTATE} from './modules/homer_annotatepeaks'
include {COMPUTEMATRIX} from './modules/deeptools_computematrix'
include {PLOTPROFILE} from './modules/deeptools_plotprofile'
include {FIND_MOTIFS_GENOME} from './modules/homer_findmotifsgenome'

workflow {

    //Here we construct the initial channels we need
    
    Channel.fromPath(params.samplesheet)    // changing to full samples
    | splitCsv( header: true )
    | map{ row -> tuple(row.name, file(row.path)) }
    | set { read_ch }

     // QC and trim reads
    FASTQC(read_ch)
    TRIM(read_ch, params.adapter_fa)

    // build index and align to genome
    BOWTIE2_BUILD(params.genome)
    BOWTIE2_ALIGN(read_ch, BOWTIE2_BUILD.out)

    // sort then index BAM files
    SAMTOOLS_SORT(BOWTIE2_ALIGN.out)
    SAMTOOLS_IDX(SAMTOOLS_SORT.out.sorted)

    // samtools flagstat on pre-samtools sort & index
    SAMTOOLS_FLAGSTAT(BOWTIE2_ALIGN.out)

    // multiqc aggregation fastqc+trim+flagstat
    multiqc_ch = FASTQC.out.zip
    .map { sample, file -> file }   
    .mix(SAMTOOLS_FLAGSTAT.out)
    .mix(TRIM.out.log)           
    .collect()

    MULTIQC(multiqc_ch)

    // generate bigwig file
    BAMCOVERAGE(SAMTOOLS_IDX.out.index)

    BAMCOVERAGE.out
    .map { sample, file -> file }
    .collect()
    .set{ bw_files_ch }

    // plot correlation between bigwigs
    MULTIBWSUMMARY(bw_files_ch)             // matrix creation
    PLOTCORRELATION(MULTIBWSUMMARY.out)     // spearman correlation because its more robust to outliers than pearson

    // peak calling on BAM files
    TAGDIR(BOWTIE2_ALIGN.out)               // make tags

    TAGDIR.out
    .filter{ it =~ /INPUT/ }                 // group corresponding input and IP by replicate
    .map { id, dir -> 
            def name = id.replaceAll(/INPUT_/, '').replaceAll(/_subset/, '')
            tuple(name, dir) }
    .set { input_ch }

    TAGDIR.out
    .filter{ it =~ /IP/ }
    .map { id, dir -> 
            def name = id.replaceAll(/IP_/, '').replaceAll(/_subset/, '')
            tuple(name, dir) }
    .set { ip_ch }

    peaks_ch = input_ch.join(ip_ch)       // combine channels for [rep, input, ip] format (two total)

    FINDPEAKS(peaks_ch)                  // feed paired dirs into peak calling

    // convert homer peaks output txt into BED file
    FINDPEAKS.out
    .map { name, file -> file }
    .set { peakstxt }

    POS2BED(peakstxt)

    POS2BED.out
    .collect()
    .map { file1, file2 ->
        tuple(file1, file2)}
    .set { peaksbed }

    // Set of reproducible peaks
    BEDTOOLS_INTERSECT(peaksbed)

    // remove blacklist regions that the peaks overlap with by even 1bp (default setting)
    BEDTOOLS_REMOVE(BEDTOOLS_INTERSECT.out, params.blacklist)

    // assign peaks an identity based on their closest genomic feature
    ANNOTATE(BEDTOOLS_REMOVE.out, params.genome, params.gtf)

    // generate a matrix file containing the counts of reads falling into the regions in the bed files
    BAMCOVERAGE.out
    .filter{ it =~ /IP/ }
    .set { ip_bw_ch }                 // should only be done for the IP samples

    hg38_genes = hg38_genes = file('refs/hg38_genes.bed')

    COMPUTEMATRIX(ip_bw_ch, hg38_genes)

    PLOTPROFILE(COMPUTEMATRIX.out)      // visualization of the read counts from the IP samples across the body of genes from the hg38 reference

    // finding enriched motifs in reproducible and filtered peaks
    FIND_MOTIFS_GENOME(BEDTOOLS_REMOVE.out, params.genome)

    TRIM.out.fastq.view()

}   
