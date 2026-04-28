#!/usr/bin/perl -w

die ("Argument error!") if (@ARGV!=2);
open (R_1,"< $ARGV[0]") || die ("Cannot open $ARGV[0]: $!\n");
open (W_1,"> $ARGV[1]");

select W_1;

while ($_=<R_1>) {
 chomp ($_);
 if ($_=~/^>(.+)/) {
  print "$1\t";
 }
 else {
  $Len=length($_);
  print "$Len\n";
 }
}

close W_1;
close R_1;
