#!/usr/bin/sh

cd ~/xiaohan/Database/GRCm39/HISAT2_index

source ~/xiaohan/Software/miniconda3/bin/activate
conda activate hisat2

hisat2-build -p 72 --ss ss.txt --exon exon.txt -f genomic.chr_mt.fa GRCm39

