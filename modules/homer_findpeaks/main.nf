#!/usr/bin/env nextflow

process FINDPEAKS {
    label 'process_medium'
    container "ghcr.io/bf528/homer_samtools:latest"
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(rep), path(input), path(ip)

    output:
    tuple val(rep), path("${rep}_peaks.txt")

    script:
    """
    findPeaks ${ip} -style factor -o ${rep}_peaks.txt -i ${input}
    """

    stub:
    """
    touch ${rep}_peaks.txt
    """
}


