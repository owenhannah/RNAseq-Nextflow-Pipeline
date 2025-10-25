#!/usr/bin/env nextflow

process CONCAT {
    label 'process_single'
    container 'ghcr.io/bf528/pandas:latest'
    publishDir params.outdir,  mode: 'copy'

    input:
    path(counts)
    
    output:
    path("all_counts.tsv"), emit: matrix

    shell:
    """
    concat.py -i ${counts.join(' ')} -o all_counts.tsv
    """

}