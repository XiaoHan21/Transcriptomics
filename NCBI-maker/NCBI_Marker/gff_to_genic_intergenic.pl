#!/usr/bin/perl -w

################### pre_locus to locus ######################

#die ("Argument error!") if (@ARGV!=1);
#system("grep -P \"\tgene\t\" Raw_gtf.gtf > input.gtf");
open (R_1,"< pre_locus.txt") || die ("Cannot open pre_locus.txt: $!\n");
open (W_1,"> locus.txt");# locus.txt

select W_1;

while ($_=<R_1>) {
 chomp($_);
 if ($_=~/^(.+?)\t(.+?):(\d+)\-(\d+)\[(.)\]/) {
  ($gene_id,$chr,$start,$end,$strand)=($1,$2,$3,$4,$5);
  print "$gene_id\t$chr\t$start\t$end\t$strand\n";
 }
}

close R_1;
close W_1;

###################### locus.txt to locus.sorted.txt ################

system("sort -k2,2 -k3,3n -k4,4n locus.txt -o locus.sorted.txt");

###################### locus.sorted.txt to intergenic.sorted.txt #################

open (R_1,"< locus.sorted.txt") || die ("Cannot open locus.sorted.txt: $!\n"); # locus.sorted.txt
open (W_1,"> intergenic.sorted.txt"); # intergenic.sorted.txt

@lines_1=<R_1>;

select W_1;

for ($i=0;$i<=$#lines_1;$i++) {#print "ok";
 if ($lines_1[$i]=~/^(.+?)\t(.+?)\t(.+?)\t(.+?)\t.+?\n/) {#print "ok";
  ($id_0,$chr_0,$start_0,$end_0)=($1,$2,$3,$4);
  $start_0="";
  for ($j=1;$j<=$#lines_1-$i;$j++) {
   if ($lines_1[$i+$j]=~/^(.+?)\t(.+?)\t(.+?)\t(.+?)\t.+?\n/) {
    ($id_1,$chr_1,$start_1,$end_1)=($1,$2,$3,$4);
    if ($chr_0 eq $chr_1) {
     if ($end_0<$start_1-1) {#print "ok";
      $intergenic_start=$end_0+1;
      $intergenic_end=$start_1-1;
      if ($intergenic_start<$intergenic_end) {
       print "$id_0\-$id_1\t$chr_0:$intergenic_start\-$intergenic_end\n";
      }
      $i+=$j-1;
      $j+=$#lines_1;
     }
     elsif (($end_0>=$start_1-1)&&($end_0>=$end_1)) {
      ;
     }
     elsif (($end_0>=$start_1-1)&&($end_0<$end_1)) {#print "ok\n";
      $end_0=$end_1;
      $id_0=$id_1;
     }
    }
   }
  }
 }
}

close R_1;
close W_1;

###################### locus.sorted.txt to genic.sorted.txt #################

open (R_1,"< locus.sorted.txt") || die ("Cannot open locus.sorted.txt: $!\n"); # locus.sorted.txt
open (W_1,"> genic.sorted.txt"); # genic.sorted.txt

select W_1;

while ($_=<R_1>) {
	if ($_=~/^(.+?)\t(.+?)\t(.+?)\t(.+?)\t(.+?)\n/) {
		print $1."\t".$2.":".$3."-".$4."[".$5."]"."\n";
	}
}

###################### intergenic.sorted.txt to intergenic.sorted.add_chr.txt #####################

open (R_1,"< chrom.sizes") || die ("Cannot open chrom.sizes: $!\n");# chrom.sizes
open (R_2,"< genic.sorted.txt") || die ("Cannot open genic.sorted.txt: $!\n");# genic.sorted.txt
open (R_3,"< intergenic.sorted.txt") || die ("Cannot open intergenic.sorted.txt: $!\n");# intergenic.sorted.txt
open (W_1,"> intergenic.sorted.add_chr.txt");

select W_1;
@lines_3=<R_3>;

while ($_=<R_1>) {
 if ($_=~/(.+?)\t(.+?)\n/) {
  $hash_chr_size{$1}=$2;
 }
}

$chr0="";

while ($_=<R_2>) {
 if ($_=~/^(.+?)\t(.+?):(\d+)\-(\d+)\[.\]/) {
  ($gene,$chr,$start,$end)=($1,$2,$3,$4);
  if ($chr ne $chr0) {
  	$tmp_start=$start-1;
  	$hash_chr_start{$chr}=$chr."-".$gene."\t".$chr.":"."1"."-".$tmp_start;
  	$chr0=$chr;
  	$tmp_end=1;
  }
  else {
   if ($tmp_end<$end+1) {
  	$tmp_end=$end+1;
  	$hash_chr_end{$chr}=$gene."-".$chr."\t".$chr.":".$tmp_end."-".$hash_chr_size{$chr};
   }	
  }
 }
}


$chr0="";
#$lines_3[$#lines_3+1]=$lines_3[0];

for ($i=0;$i<$#lines_3;$i++) {
	if ($lines_3[$i]=~/\t(.+?):/) {
		$chr=$1;
		if ($chr ne $chr0) {
			print $hash_chr_start{$chr}."\n";
			$chr0=$chr;
		}
		print $lines_3[$i];
		if ($lines_3[$i+1]=~/\t(.+?):/) {
			$chr1=$1;
			if ($chr ne $chr1) {
				print $hash_chr_end{$chr}."\n";
			}
		}
	}
}

print $lines_3[$i];
print $hash_chr_end{$chr}."\n";

#system("rm genic.sorted.txt input.gtf intergenic.sorted.txt locus.txt locus.sorted.txt");
system("chmod +x intergenic.sorted.add_chr.txt");
system("chmod +x genic.sorted.txt");

close R_1;
close R_2;
close R_3;
close W_1;

