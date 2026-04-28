#!/usr/bin/bash

ncpu=10

srr_info=/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/01.data/i1.meta.txt
wk=/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/03.result/02.ExpMat
fq=/home/han_xiao/xiaohan/Others/Kangxing/04.PvsA_Diet_RNA/01.data/X401SC25041769-Z01-F002/01.RawData

mkdir -p "$wk"

grep -v "#" "$srr_info" | while read i; do
    srr=$(echo "$i" | awk '{print $1}')
    org=$(echo "$i" | awk '{print $2}')
    queue=$(echo "$i" | awk '{print $3}')
    mkdir -p "$wk/$srr" && cd "$wk/$srr"

    if [ "$org" == "Homo" ]; then
        index="/home/han_xiao/xiaohan/Database/GRCh38.p14/HISAT2_index/GRCh38.p14"
        gtf="/home/han_xiao/xiaohan/Database/GRCh38.p14/0_anno/ss_and_exon/exon.gtf"
    elif [ "$org" == "Mus" ]; then
        index="/home/han_xiao/xiaohan/Database/GRCm39/HISAT2_index/GRCm39"
        gtf="/home/han_xiao/xiaohan/Database/GRCm39/0_anno/ss_and_exon/exon.gtf"
    fi
cat << EOF > "$wk/$srr/${srr}_RNA_process.sh"
#!/usr/bin/bash
echo ========== start at : \$(date) ==========
cd "$wk/$srr"

cpu=${ncpu}

fastp=/home/han_xiao/xiaohan/Software/miniconda3/envs/fastp/bin/fastp
\$fastp -i "$fq/$srr/${srr}_1.fq.gz" -I "$fq/$srr/${srr}_2.fq.gz" -o "${srr}_clean_1.fq.gz" -O "${srr}_clean_2.fq.gz" --trim_front1 10 --trim_front2 10

hisat2=/home/han_xiao/xiaohan/Software/miniconda3/envs/hisat2/bin/hisat2
index="$index"
\$hisat2 -k 1 -p \$cpu -x \$index -S accepted_hits.sam --novel-splicesite-outfile junctions.bed --no-unal --dta --un-conc-gz unmapped.fa.gz -1 "${srr}_clean_1.fq.gz" -2 "${srr}_clean_2.fq.gz"

rm -rf ${srr}_clean_1.fq.gz ${srr}_clean_2.fq.gz

samtools=/home/han_xiao/xiaohan/Software/miniconda3/envs/kneaddate/bin/samtools
\$samtools sort -@ \$cpu -o accepted_hits.sorted.bam accepted_hits.sam
\$samtools index accepted_hits.sorted.bam
rm accepted_hits.sam

stringtie=/home/han_xiao/xiaohan/Software/miniconda3/envs/StringTie221/bin/stringtie
gtf="$gtf"
\$stringtie -t -C cov_refs.gtf.txt -e -B -A gene_abund.tab -p \$cpu -G \$gtf -o Annotated.gtf accepted_hits.sorted.bam

rm -rf accepted_hits.sorted.bam

echo ========== end at : \$(date) ==========
EOF

chmod +x "$wk/$srr/${srr}_RNA_process.sh"

qsn1="qsub -P as_lkc_sunny.wong -q $queue -l select=1:ncpus=${ncpu}:mem=30gb -l walltime=120:00:00"

mkdir -p "$wk/log"
cd "$wk/$srr"
${qsn1} -N "$srr" -e "../log/${srr}.e" -o "../log/${srr}.o" "$wk/$srr/${srr}_RNA_process.sh"

done

