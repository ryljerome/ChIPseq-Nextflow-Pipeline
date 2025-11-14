#!/usr/bin/env nextflow

process MULTIBWSUMMARY {
    label 'process_single'
    container "ghcr.io/bf528/deeptools:latest"
    publishDir params.outdir, mode: 'copy'

    input:
    path(files)

    output:
    path('*.npz')

    script:
    """
    multiBigwigSummary bins -b ${files.join(" ")} -o bw_all.npz
    """

    stub:
    """
    touch bw_all.npz
    """
}