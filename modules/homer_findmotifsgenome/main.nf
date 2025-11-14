#!/usr/bin/env nextflow

process FIND_MOTIFS_GENOME {
    label 'process_high'
    container "ghcr.io/bf528/homer_samtools:latest"
    publishDir params.outdir, mode: 'copy'

    input:
    path(filteredpeaks)
    path(genome)

    output:
    path("motifs/*")

    script:
    """
    mkdir motifs
    findMotifsGenome.pl ${filteredpeaks} ${genome} motifs -size 200
    """

    stub:
    """
    mkdir motifs
    """
}


