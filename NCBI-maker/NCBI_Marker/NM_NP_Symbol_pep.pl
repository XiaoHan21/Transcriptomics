#!/usr/bin/perl -w

die ("Argument error!") if (@ARGV!=3);
open (R_1,"< $ARGV[0]") || die ("Cannot open $ARGV[0]: $!\n"); # pep.Tab
open (R_2,"< $ARGV[1]") || die ("Cannot open $ARGV[1]: $!\n"); # NM_NP_Symbol.txt
open (W_1,"> $ARGV[2]"); # NM_NP_Symbol_pep.Tab

select W_1;

while ($_=<R_1>) {
	if ($_=~/^(.+?)\t(.+?)\n/) {
		$hash_1{$1}=$2;
	}
}

while ($_=<R_2>) {
	if ($_=~/^(.+?)\t(.+?)\t(.+?)\n/) {
		print $1."|".$2."|".$3."\t";
		if (exists($hash_1{$2})) {
			print $hash_1{$2}."\n";
		}
		else {
			print "#N/A"."\n";
		}
	}
}


close R_1;
close R_2;
close W_1;
