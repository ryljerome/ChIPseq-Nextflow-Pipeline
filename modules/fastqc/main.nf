#!/usr/bin/env nextflow

process FASTQC {
    label 'process_low'
    container 'ghcr.io/bf528/fastqc:latest'
    publishDir params.outdir, mode:'copy', pattern: "*.html"

    input:
    tuple val(sample_id), path(read)

    output:
    tuple val(sample_id), path('*_fastqc.zip'), emit: zip
    tuple val(sample_id), path('*_fastqc.html'), emit: html

    script:
    """
    fastqc $read -t $task.cpus
    """


    stub:
    """
    touch stub_${sample_id}_fastqc.zip
    touch stub_${sample_id}_fastqc.html
    """
}