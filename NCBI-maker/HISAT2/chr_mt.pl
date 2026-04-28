#!/usr/bin/perl -w

die("Argument error!")if(@ARGV!=3);

open R_1,"< $ARGV[0]";# chr_mt.txt
open R_2,"< $ARGV[1]";# raw gff file
open W_1,"> $ARGV[2]";# output

select W_1;

while ($_=<R_1>){
 if($_=~/^(.+?)\r\n/){#print "ok\n";#key line
  $hash_1{$1}=$2;
 }
 elsif ($_=~/^(.+?)\n/) {
  $hash_1{$1}=$1;
 }
}

while ($_=<R_2>){
 if ($_=~/^(.+?)\t/) {
  $ttrr=$1;
  if(exists $hash_1{$ttrr}){
  	print $_;
 	}
 }
}

close R_1;
close R_2;
close W_1;

