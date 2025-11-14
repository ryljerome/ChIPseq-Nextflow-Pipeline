#!/usr/bin/env nextflow

process COMPUTEMATRIX {
    label 'process_high'
    container "ghcr.io/bf528/deeptools:latest"
    publishDir params.outdir, mode:'copy'

    input:
    tuple val(sample_id), path(bw)
    path(hg38_bed)

    output:
    tuple val(sample_id), path("*_matrix.gz")

    shell:
    """ 
    computeMatrix scale-regions -S ${bw} -R ${hg38_bed} -o ${sample_id}_matrix.gz -b 2000 -a 2000
    """

    stub:
    """
    touch ${sample_id}_matrix.gz
    """
}