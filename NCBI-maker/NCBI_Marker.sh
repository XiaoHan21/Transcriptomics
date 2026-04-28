# Genomice DNA sequence: genomic.fna.gz
# Feature table: feature_table.txt.gz
# gff: genomic.gff.gz
# pep: pep.fasta.gz

gunzip *.gz
mkdir 0_anno BLAST_database Bowtie2_index HISAT2_index SAMtools_index seq
cd 0_anno
mkdir 0_raw 1_chr_mt gff_to_intergenic gff_to_intron gff_to_locus Marker ss_and_exon
mv ../feature_table.txt ./
mv ../genomic.gff ./0_raw/
cd ..
cd seq
mkdir 01_genome_sequence 02_pep 03_CDS 04_cDNA 05_gene
mv ../genomic.fna ./01_genome_sequence/
mv ../pep.fasta ./02_pep/
cd 01_genome_sequence

################### genomic.fna to genomic.chr_mt.fa #################
perl ~/xiaohan/Software/NCBI-maker/FASTA_to_fa/FASTA_to_fa.1.pl genomic.fna genomic.fa
perl ~/xiaohan/Software/NCBI-maker/FASTA_to_fa/fa_to_Tab.pl genomic.fa genomic.Tab
grep -v "contig" genomic.Tab | grep -v "scaffold" | grep -v "patch" > genomic.chr_mt.Tab
perl ~/xiaohan/Software/NCBI-maker/FASTA_to_fa/Tab_to_fa.pl genomic.chr_mt.Tab genomic.chr_mt.fa
perl ~/xiaohan/Software/NCBI-maker/FASTA_to_fa/fa_Length.pl genomic.chr_mt.fa genomic.chr_mt.Len.txt
rm genomic.fa genomic.Tab genomic.fna genomic.chr_mt.Tab

################### genomic.gff to ss.exon.txt and exon.exon.txt #################
cd ../../0_anno/1_chr_mt/
grep ">" ../../seq/01_genome_sequence/genomic.chr_mt.fa | cut -f1 -d " " | cut -f2 -d ">" > chr_mt.txt
perl ~/xiaohan/Software/NCBI-maker/HISAT2/chr_mt.pl chr_mt.txt ../0_raw/genomic.gff genomic.chr_mt.gff
cd ../ss_and_exon/
grep -P "\texon\t.+?GeneID:.+?[,;]" ../1_chr_mt/genomic.chr_mt.gff > exon.gff
perl ~/xiaohan/Software/NCBI-maker/HISAT2/gff_to_gtf.pl exon.gff exon.gtf
~/xiaohan/Software/NCBI-maker/miniconda/envs/hisat2/bin/hisat2_extract_splice_sites.py exon.gtf > ss.exon.txt
~/xiaohan/Software/NCBI-maker/miniconda/envs/hisat2/bin/hisat2_extract_exons.py exon.gtf > exon.exon.txt

################### feature_table.txt to Marker.txt #################
cd ../Marker/
perl ~/xiaohan/Software/NCBI-maker/HISAT2/Marker.gene_transcript.pl ../1_chr_mt/chr_mt.txt ../ss_and_exon/exon.gtf ../feature_table.txt Marker.txt

################### NM_NP_Symbol_pep #################
cd ../../seq/02_pep/
grep -P "^CDS" ../../0_anno/feature_table.txt | awk -F"\t" '{print $13"\t"$11"\t"$15}' > NM_NP_Symbol.txt
perl ~/xiaohan/Software/NCBI-maker/FASTA_to_fa/FASTA_to_fa.1.pl pep.fasta pep.fa
perl ~/xiaohan/Software/NCBI-maker/FASTA_to_fa/fa_to_Tab.pl pep.fa pep.Tab
cut -f1 -d " " pep.Tab > a.txt
cut -f2 pep.Tab > b.txt
paste a.txt b.txt > pep.Tab
rm a.txt b.txt
# perl ~/xiaohan/Software/NCBI-maker/NCBI_Marker/NM_NP_Symbol_pep.pl pep.Tab NM_NP_Symbol.txt NM_NP_Symbol_pep.Tab
# dos2unix Representative_list.txt
# perl /home/sunhaixi/Tools/NCBI_Marker/Retrieve_pep.pl NM_NP_Symbol_pep.Tab Representative_list.txt Representative.NM_NP_Symbol_pep.Tab
# perl ~/Tools/FASTA/FASTA_to_fa/Tab_to_fa.pl Representative.NM_NP_Symbol_pep.Tab Representative.NM_NP_Symbol_pep.fa
