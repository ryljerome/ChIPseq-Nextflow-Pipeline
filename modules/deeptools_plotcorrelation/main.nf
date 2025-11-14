#!/usr/bin/env nextflow

process PLOTCORRELATION {
    label 'process_single'
    container "ghcr.io/bf528/deeptools:latest"
    publishDir params.outdir, mode: 'copy'

    input:
    val(matrix)

    output:
    path('*.png')

    script:
    """
    plotCorrelation -in ${matrix} -c spearman -p heatmap -o correlation_plot.png --colorMap "coolwarm" --plotNumbers
    """

    stub:
    """
    touch correlation_plot.png
    """
}






