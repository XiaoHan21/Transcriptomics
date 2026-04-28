#!/usr/bin/perl -w

die ("Argument error!") if (@ARGV!=2);
open (R_1,"< $ARGV[0]") || die ("Cannot open $ARGV[0]: $!\n");
open (W_1,"> $ARGV[1]");

select W_1;

while ($_=<R_1>) {
 if ($_=~/^>/) {
  print $_;
 }
 else {
  chomp ($_);
  $len_0=length($_);
  if ($len_0>70) {
   for ($len=$len_0;$len>70;$len-=70) {
    $seq=substr($_,0,70);
    print "$seq\n";
    $_=substr($_,70,$len-70);
   }
   print "$_\n";
  }
  else {
   print "$_\n";
  }
 }
}

close R_1;
close W_1;
