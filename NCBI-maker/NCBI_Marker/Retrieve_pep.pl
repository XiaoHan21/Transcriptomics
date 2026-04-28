# !/usr/bin/perl -w

die("Argument error!")if(@ARGV!=3);

open R_1,"< $ARGV[0]";#input the annotation file
open R_2,"< $ARGV[1]";#input the file containing transforming lists
open W_1,"> $ARGV[2]";#output the transformed file

select W_1;

while ($_=<R_1>){
 if($_=~/^(.+?)(\|.+?)\t(.+?)\n/){#print "ok\n";#key line
  $hash_1{$1}=$1.$2."\t".$3;
 }
}

while ($_=<R_2>){
 if ($_=~/^(.+?)\n/) {
  $ttrr=$1;
 }
 if(exists $hash_1{$ttrr}){
  print "$hash_1{$ttrr}\n";
 }
 else{
  print "#N/A\n";
 }
}

close R_1;
close R_2;
close W_1;
