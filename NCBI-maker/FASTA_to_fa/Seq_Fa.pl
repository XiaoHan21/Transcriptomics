#!usr/bin/perl -w

die("Argument error!")if(@ARGV!=3);

open R_1,"< $ARGV[0]";#input the annotation file
open R_2,"< $ARGV[1]";#input the file containing transforming lists
open W_1,"> $ARGV[2]_Tab.txt";#output the transformed file
open W_2,"> $ARGV[2]_Line.txt";

@lines_1=<R_1>;
@lines_2=<R_2>;

for($i=0;$i<=$#lines_1;$i+=2){
 $lines=$lines_1[$i].$lines_1[$i+1];
 if($lines=~/^>(.+?)\s+.+?\n^(.+?)\n/m){#key line
  $hash_1{$1}=$2;
 }
}

for($i=0;$i<=$#lines_2;$i++){
 chomp($lines_2[$i]);
 print W_1 "$lines_2[$i]\t";
 print W_2 ">$lines_2[$i]\n";
 if(exists $hash_1{$lines_2[$i]}){
  print W_1 "$hash_1{$lines_2[$i]}\n";
  print W_2 "$hash_1{$lines_2[$i]}\n";
 }
 else{
  print W_1 "FALSE\n";
  print W_2 "FALSE\n";
 }
}

close R_1;
close R_2;
close W_1;
close W_2;
