#!/usr/bin/perl -w

die ("Argument error!") if (@ARGV!=2);
open (R_1,"< $ARGV[0]") || die ("Cannot open $ARGV[0]: $!\n");
open (W_1,"> $ARGV[1]");

select W_1;
$i=1;

while ($_=<R_1>) {
 if ($_=~/^\@(.+?)\n/) {
  if (($i%4==1)||($i%4==2)) {
   print ">$1\n";
   $n=1;
  }
 }
 elsif ($n==1) {
  print $_;
  $n=0;
 }
 $i++;
}

close R_1;
close W_1;


