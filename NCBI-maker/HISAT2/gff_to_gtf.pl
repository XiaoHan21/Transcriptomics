#!/usr/bin/perl -w

die ("Argument error!") if (@ARGV!=2);
open (R_1,"< $ARGV[0]") || die ("Cannot open $ARGV[0]: $!\n");
open (W_1,"> $ARGV[1]");

select W_1;

while ($_=<R_1>) {
	@array_1=split(/\t/,$_);
	print $array_1[0]."\t".$array_1[1]."\t".$array_1[2]."\t".$array_1[3]."\t".$array_1[4]."\t".$array_1[5]."\t".$array_1[6]."\t".$array_1[7]."\t";
	if ($array_1[8]=~/GeneID:(.+?)[,;]/) {
		($gene_id,$transcript_id)=($1,$1);
		if ($array_1[8]=~/transcript_id=(.+?)\n/) {
			$transcript_id=$1;
		}
		if ($array_1[8]=~/gene=(.+?)[;\n]/) {
			$gene_name=$1;
		}
		print "gene_id \"$gene_id\"; transcript_id \"$transcript_id\"; gene_name \"$gene_name\";\n";
	}
}


close R_1;
close W_1;
