#!/usr/bin/bash

## step 01. Raw data QC

task_name='s01_beforeQC'
indir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/01.data/X401SC25041769-Z01-F002/'
script='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/02.script/s01.QC.sh'
outdir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/03.result/01.fqQC'

chmod +x $script

cpu=47
qsn3="qsub -P as_lkc_sunny.wong -q qcradle -l select=1:ncpus=$cpu:mem=50gb -l walltime=120:00:00 "

$qsn3 -N $task_name -e $task_name.e -o $task_name.o $script

## Step 02. Multi QC

multiqc='/home/han_xiao/xiaohan/Software/miniconda3/envs/multiqc/bin/multiqc'

cd $outdir 
$multiqc .

mkdir beforeQC && mv * beforeQC

## Step 03. Exp2Mat

task_name='Exp2Mat'
indir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/01.data/X401SC25041769-Z01-F002/01.RawData'
# script='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/02.script/s02.Exp2Mat.sh'
script='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/02.script/s02.Exp2Mat.st221.sh'

outdir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/03.result/02.Exp2Mat'

chmod +x $script

bash $script

# find . -name "*.sh" | grep "R_OIDG" | tail -8|head -3| while read script; do srr=$(basename "$script" | sed 's/_RNA_process\.sh//g');qsub -P as_lkc_sunny.wong -q qintel_wfly -l select=1:ncpus=10:mem=50gb -l walltime=120:00:00 -N $srr -e "../log/${srr}.e" -o "../log/${srr}.o" $script; done

# cd /home/han_xiao/xiaohan/Others/Kangxing/03.GLP1_CRC/03.result/02.rnaseq/02.ExpMat

# find . -name "*.sh" | grep -f log/rerun.txt | while read script; do srr=$(basename "$script" | sed 's/_RNA_process\.sh//g');qsub -P as_lkc_sunny.wong -q qcradle -l select=1:ncpus=10:mem=100gb -l walltime=120:00:00 -N $srr -e "../log/${srr}.e" -o "../log/${srr}.o" $script; done

## Step 04. Recheck QC

task_name='s04_afterQC'
indir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/03.result/02.Exp2Mat'
script='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/02.script/s03.afterQC.sh'
outdir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/03.result/01.fqQC'

chmod +x $script

cpu=47
qsn3="qsub -P as_lkc_sunny.wong -q qcradle -l select=1:ncpus=$cpu:mem=50gb -l walltime=120:00:00 "

$qsn3 -N $task_name -e $task_name.e -o $task_name.o $script

multiqc='/home/han_xiao/xiaohan/Software/miniconda3/envs/multiqc/bin/multiqc'

## Step 05. Merge result into matrix

task_name='s05_MergeMat'
indir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/03.result/02.ExpMat/'
wkdir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/03.result/02.ExpMat/'
outdir='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/03.result/03.DESeq/'

meta='/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/01.data/i1.meta.txt'

cd $wkdir

cat $meta |grep -v "#"|cut -f 1 |while read srr;do
    mkdir -p $outdir/$srr
    perl /home/han_xiao/xiaohan/Software/UsefulCodes/sumifs.TPM.pl \
    $indir/$srr/gene_abund.tab $outdir/$srr/gene_abund.uniq.tab
    sort -k1,1 $outdir/$srr/gene_abund.uniq.tab > $outdir/$srr/gene_abund.uniq.sorted.tab
done

cd $outdir && mkdir -p m_merged && cd m_merged
perl /home/han_xiao/xiaohan/Software/UsefulCodes/m_merged.pl merged.gene_tpm.txt

# StringTie v2.2.1

conda activate StringTie221
/home/han_xiao/xiaohan/Software/miniconda3/envs/StringTie221/bin/prepDE.py -i $indir

