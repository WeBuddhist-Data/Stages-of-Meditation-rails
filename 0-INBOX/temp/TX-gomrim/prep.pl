use strict; use warnings; use utf8; use open qw(:std :utf8);
my $k=shift; my $n=6;
sub segs { my $l=shift; return grep {/\S/} split /(?<=[།༎༑])(?![།༎༑\s])|(?<=[།༎༑]\s)(?![།༎༑\s])|(?<=[།༎༑]\s\s)(?![།༎༑\s])/, $l }
sub sylls { my $l=shift; my @r=($l=~/[^་།༎༑༔༈༄༅\s,()\[\]༼༽"'“”]+/g); return @r }
# root sentences
open my $h,'<:utf8',"r$k.md" or die; my @S; my @pend; my $fm=0; my $z=0; my $ln=0;
while(my $l=<$h>){ $ln++; chomp $l; $l=~s/\r//; if($ln==1 && $l=~/^---/){$fm=1;next} if($fm){ $fm=0 if $l=~/^---/; next } next if $l=~/^#/ || $l!~/\S/;
  my $id; $id=$1 if $l=~s/\s*\^([\w-]+)\s*$//;
  push @pend, map { {t=>$_,ln=>$ln} } segs($l);
  if(defined $id){ $_->{b}=$id for @pend; push @S,@pend; @pend=() }
  else { # lines without ID: attach to next ID unless blank follows
    my $pos=tell $h; my $nx=<$h>; if(!defined $nx || $nx!~/\S/){ $z++; $_->{b}="x$z" for @pend; push @S,@pend; @pend=() } seek $h,$pos,0 } }
close $h;
open my $o,'>:utf8',"s$k.txt" or die; my $i=0; my @R; my @own;
for my $s (@S){ $i++; (my $t=$s->{t})=~s/\s+$//; print $o "S$i ^$s->{b}| $t\n"; for(sylls($t)){ push @R,$_; push @own,$i } }
close $o;
# commentary segments
open $h,'<:utf8',"c$k.md" or die; open $o,'>:utf8',"n$k.txt" or die; my @C; my @cid; $fm=0; $ln=0;
while(my $l=<$h>){ $ln++; chomp $l; $l=~s/\r//; if($ln==1 && $l=~/^---/){$fm=1;next} if($fm){ $fm=0 if $l=~/^---/; next } next unless $l=~/\S/;
  my $j=0; for my $g (segs($l)){ $j++; (my $t=$g)=~s/\s+$//; print $o "L$ln.$j| $t\n"; for(sylls($t)){ push @C,$_; push @cid,"L$ln.$j" } } }
close $o;
my %g; for my $x (0..@R-$n){ push @{$g{join ' ',@R[$x..$x+$n-1]}},$x }
my %hit;
for my $y (0..@C-$n){ my $key=join ' ',@C[$y..$y+$n-1]; next unless $g{$key}; next if @{$g{$key}}>3; for my $x (@{$g{$key}}){ for my $d (0..$n-1){ $hit{$own[$x+$d]}{$cid[$y+$d]}{$x+$d}=1 } } }
open $o,'>:utf8',"a$k.txt" or die; my %len; $len{$_}++ for @own;
for my $s (1..@S){ my $m=$hit{$s}||{}; my @top=(sort { keys %{$m->{$b}} <=> keys %{$m->{$a}} } keys %$m)[0..3]; @top=grep {defined} @top;
  print $o "S$s(^$S[$s-1]{b},$len{$s}) => ", join(' ', map { "$_(".scalar(keys %{$m->{$_}}).")" } @top), "\n" if defined $len{$s} }
close $o;
printf "k=%d root sentences=%d comm segments=%d\n",$k,scalar @S, scalar(do{my %u; @u{@cid}=(); keys %u});
