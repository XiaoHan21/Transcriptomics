#!/usr/bin/perl -w

die ("Argument error!") if (@ARGV!=1);
open (W_1,"> $ARGV[0]"); # merged.gene_fpkm.txt

#while (readpipe("ls .. \| cat")=~/(.+?)\n/g) {#print $1."ok\n";
#while (readpipe("ls -l ../ | grep \"^d\" | cut -f13 -d \" \"")=~/(.+?)\n/g) {
#while (readpipe("ls -l ../ | grep \"^d\" | awk -F\" \" \'{print \$NF}\'")=~/(.+?)\n/g) {
while (readpipe("ls -l ../ | grep \"^[dl]\" | awk -F\" \" \'{print \$NF}\'")=~/(.+?)\n/g) {
	if ($1 ne "m_merged") {
		$tt.=$1."\n";
	}
}

select W_1;

print "Gene_ID"."\t";

while ($tt=~/(.+?)\n/g) {
	$head.=$1."\t";
	$list.="../".$1."/gene_abund.uniq.sorted.tab ";
}

chop($list);
system ("paste $list > pre_merged.gene_fpkm.txt");
open (R_1,"< pre_merged.gene_fpkm.txt") || die ("Cannot open pre_merged.gene_fpkm.txt: $!\n");

chop($head);

print $head."\n";

while ($_=<R_1>) {
	chomp($_);
	@array_1=split(/\t/,$_);
	print $array_1[0]."\t";
	$num=@array_1;#print $num."\t".$array_1[1]."\n";
	for ($i=1;$i<=$num-1;$i+=2) {
		$tmp.=$array_1[$i]."\t";
	}
	chop($tmp);
	print $tmp."\n";
	$tmp="";
}


close R_1;
close W_1;


