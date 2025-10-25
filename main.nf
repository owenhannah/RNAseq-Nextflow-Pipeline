#!/usr/bin/env nextflow

include {FASTQC} from './modules/fastqc'
include {PARSE_GTF} from './modules/parse_gtf'
include {INDEX} from './modules/star_index'
include {STAR_ALIGN} from './modules/star_align'
include {MULTIQC} from './modules/multiqc'
include {VERSE} from './modules/verse'
include {CONCAT} from './modules/concat'

workflow {

    Channel.fromFilePairs(params.reads).transpose().set{ fastqc_ch }
    Channel.fromFilePairs(params.reads).set{ align_ch }

    PARSE_GTF(params.gtf)
    FASTQC(fastqc_ch)
    INDEX(params.genome, params.gtf)

    STAR_ALIGN(align_ch, INDEX.out)

    multiqc_ch = FASTQC.out.zip
                    .map{sample_id, file -> file}
                    .mix(STAR_ALIGN.out.log.map { sample_id, file -> file })
                    .collect()


    MULTIQC(multiqc_ch)
    VERSE(STAR_ALIGN.out.bam, params.gtf)

    all_counts_ch = VERSE.out.counts.map{ name, file -> file }.collect()
    CONCAT(all_counts_ch)

}
