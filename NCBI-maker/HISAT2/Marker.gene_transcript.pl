#!/usr/bin/perl -w

die ("Argument error!") if (@ARGV!=4);
open (R_0,"< $ARGV[0]") || die ("Cannot open $ARGV[0]: $!\n"); # chr_mt.txt
open (R_1,"< $ARGV[1]") || die ("Cannot open $ARGV[1]: $!\n"); # exon.gtf
open (R_2,"< $ARGV[2]") || die ("Cannot open $ARGV[2]: $!\n"); # feature table
open (W_1,"> $ARGV[3]");

select W_1;

while ($_=<R_0>) {
	if ($_=~/^(.+?)\n/) {
		$hash_chr_mt{$1}=$1;
	}
}

while ($_=<R_1>) {
	if ($_=~/gene_id "(.+?)"; transcript_id "(.+?)"/) {
		unless (exists($hash_2{$2})) {
			$hash_1{$1}.=$2."\n";
			$hash_2{$2}=$2;
		}
	}
}

while ($_=<R_2>) {
	@array_1=split(/\t/,$_);
	$feature=$array_1[0];
	$class=$array_1[1];
	($chr,$start,$end,$strand)=@array_1[6..9];
	if (exists($hash_chr_mt{$chr})) {
		$locus=$chr.":".$start."-".$end."[".$strand."]";
		$anno=$array_1[13];
		$symbol=$array_1[14];
		$gene_id=$array_1[15];
		$len=$array_1[17];
		$transcript_id=$array_1[10];
		$CDS_id=$array_1[12];
		if ($feature eq "gene") {
			$hash_class{$gene_id}=$class;
			$hash_symbol{$gene_id}=$symbol;
			$hash_anno{$gene_id}=$anno;
			$hash_locus{$gene_id}=$locus;
			$hash_len_gene{$gene_id}=$len;
		}
=pod
		elsif ($feature eq "mRNA") {
			$hash_symbol{$transcript_id}=$symbol;
			$hash_anno{$transcript_id}=$anno;
			$hash_locus{$transcript_id}=$locus;
			$hash_len_cDNA{$transcript_id}=$len;
		}
=cut
		elsif ($feature eq "CDS") {
			$hash_len_CDS{$CDS_id}=$len;
		}
		else {
			$hash_symbol{$transcript_id}=$symbol;
			$hash_anno{$transcript_id}=$anno;
			$hash_locus{$transcript_id}=$locus;
			$hash_len_cDNA{$transcript_id}=$len;
		}
	}
}

print "Gene_id"."\t"."Category"."\t"."Gene_symbol"."\t"."Gene_anno"."\t"."Gene_locus"."\t"."Gene_length"."\t";# gene
print "mRNA_id"."\t"."mRNA_locus"."\t"."mRNA_length"."\t"."mRNA_anno"."\t"; # transcript
print "CDS_length"."\n"; # CDS

while (($key,$value)=each(%hash_1)) {
	while ($value=~/(.+?)\n/g) {
		if ($hash_anno{$key} eq "") {
			$hash_anno{$key}="#N/A";
		}
		if ($hash_anno{$1} eq "") {
			$hash_anno{$1}="#N/A";
		}
		unless (exists($hash_len_CDS{$1})) {
			$hash_len_CDS{$1}=0;
		}
		unless (exists($hash_len_cDNA{$1})) {
			$hash_len_cDNA{$1}=$hash_len_gene{$1};
		}
		print $key."\t".$hash_class{$key}."\t".$hash_symbol{$key}."\t".$hash_anno{$key}."\t".$hash_locus{$key}."\t".$hash_len_gene{$key}."\t"; # gene
		#print $1."\t".$hash_locus{$1}."\t".$hash_len_cDNA{$1}."\t".$hash_anno{$1}."\t"; # transcript
		print $1."\t";
		print $hash_locus{$1}."\t";
		print $hash_len_cDNA{$1}."\t";
		print $hash_anno{$1}."\t"; # transcript
		print $hash_len_CDS{$1}."\n"; # CDS
		
	}
}

close R_1;
close R_2;
close W_1;
