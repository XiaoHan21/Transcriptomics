#!/usr/bin/bash

indir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/01.data/X401SC25041769-Z01-F002/'
wkdir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/02.script'
outdir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/03.result/01.fqQC'

echo `date`

mkdir -p $outdir & cd $outdir

meta='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/01.data/i1.meta.txt'

fastqc='/home/han_xiao/xiaohan/Software/miniconda3/envs/kneaddate/bin/fastqc'

${fastqc} -o . -t 47 $indir/01.RawData/*/*fq.gz

echo `date`