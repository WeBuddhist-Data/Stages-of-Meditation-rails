use strict; use warnings; use utf8; use open qw(:std :utf8);
my ($k,$n)=@ARGV; $n||=6;
sub sylls { my $l=shift; my @r; while($l=~/([^་།༎༑༔༈༄༅\s,()\[\]༼༽"'“”]+)/g){ push @r,[$1,$-[0]] } return @r }
# root
open my $h,'<:utf8',"r$k.md" or die; my (@R,@blk,@buf); my $fm=0;
while(<$h>){ chomp; if($.==1 && /^---/){$fm=1;next} if($fm){ $fm=0 if /^---/; next } next if /^#/;
  my $id; $id=$1 if s/\s*\^([\w-]+)\s*$//; push @buf, map {$_->[0]} sylls($_);
  if(defined $id){ push @blk,[$id,scalar(@R),scalar(@R)+@buf-1]; push @R,@buf; @buf=() } }
# commentary
open $h,'<:utf8',"c$k.md" or die; my @C; $fm=0;
while(<$h>){ chomp; if($.==1 && /^---/){$fm=1;next} if($fm){ $fm=0 if /^---/; next } for my $s (sylls($_)){ push @C,[$s->[0],$.,$s->[1]] } }
my %g; for my $i (0..@R-$n){ push @{$g{join ' ',@R[$i..$i+$n-1]}},$i }
my @cov; for my $j (0..@C-$n){ my $key=join ' ', map {$_->[0]} @C[$j..$j+$n-1]; next unless $g{$key}; for my $i (@{$g{$key}}){ for my $d (0..$n-1){ push @{$cov[$i+$d]}, $j+$d } } }
my ($tot,$c)=(0,0);
for my $b (@blk){ my($id,$a,$z)=@$b; my $hit=0; my %ln; for my $i ($a..$z){ if($cov[$i]){ $hit++; $ln{$C[$cov[$i][0]][1]}++ } } $tot+=$z-$a+1; $c+=$hit;
  my @l=sort{$a<=>$b}keys %ln; printf "%s syl=%d cov=%d%% lines=%s\n",$id,$z-$a+1,100*$hit/($z-$a+1||1), join(',', map {"$_($ln{$_})"} grep {$ln{$_}>=5} @l); }
printf "root syll=%d covered=%d (%.1f%%) comm syll=%d\n",$tot,$c,100*$c/$tot,scalar @C;
