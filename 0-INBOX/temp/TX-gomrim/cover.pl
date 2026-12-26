use strict; use warnings; use utf8; use open qw(:std :utf8);
my %N=(1=>"སྒོམ་རིམ་དང་པོའི་འགྲེལ་པ་ཞི་ལྷག་གསལ་བར་བྱེད་པའི་རྒྱན།",2=>"སྒོམ་རིམ་བར་པའི་འགྲེལ་པ་གནད་ཀྱི་ཟླ་ཟེར།",3=>"སྒོམ་རིམ་ཐ་མའི་འགྲེལ་པ་ལྷའི་རྔ་སྒྲ།");
sub fs { my $p=shift; utf8::encode($p); return $p }
sub syl { my $t=shift; $t=~s/\s*\^[\w-]+\s*$//mg; return $t=~/[^་།༎༑༔༈༄༅\s,()\[\]༼༽"'“”]+/g }
sub grams { my @s=@_; my @g; push @g,join(' ',@s[$_..$_+3]) for 0..$#s-3; return @g }
for my $k (1..3){ my $n=$N{$k};
  my %root; open my $h,'<:utf8',fs("../../$n/".($k==1?"སྒོམ་རིམ་དང་པོ།":$k==2?"སྒོམ་རིམ་བར་པ།":"སྒོམ་རིམ་ཐ་མ།")." དུམ་བུ།.md") or die;
  while(<$h>){ $root{$2}=$1 if /^(.*) \^([\w-]+)\s*$/ } close $h;
  for my $src ("../../../1-SOURCES/Text/".($k==1?"སྒོམ་རིམ་དང་པོ།":$k==2?"སྒོམ་རིམ་བར་པ།":"སྒོམ་རིམ་ཐ་མ།").".md"){ open $h,'<:utf8',fs($src) or die; my @b; while(<$h>){ s/\r?\n//; next if /^#/||!/\S/; if(/^(.*?)\s*\^([\w-]+)\s*$/){ push @b,$1; $root{"S$2"}=join(' ',@b); @b=() } else { push @b,$_ } } close $h }
  open $h,'<:utf8',fs("../../$n/$n-transcluded.md") or die; my @g=(); while(<$h>){ s/\r?\n//; if(/^!\[\[(.*)#\^([\w-]+)\]\]$/){ my ($f,$id)=($1,$2); push @g,{r=>[],c=>''} if !@g || $g[-1]{c}=~/\S/; push @{$g[-1]{r}}, $f=~/^1-SOURCES/ ? $root{"S$id"} : $root{$id}; die "no root $id" unless defined $g[-1]{r}[-1] } elsif(@g){ $g[-1]{c}.="$_\n" } } close $h;
  my ($low,$tot,$hit)=(0,0,0); my @lows;
  for my $i (0..$#g){ my @rg=grams(syl(join(' ',@{$g[$i]{r}}))); next unless @rg>=6;
    my %c; $c{$_}=1 for grams(syl(join(' ',map {$g[$_]{c}} grep {$_<=$#g} $i..$i+1)));
    my $m=grep {$c{$_}} @rg; my $f=$m/@rg; $tot+=@rg; $hit+=$m;
    if($f<0.12){ $low++; push @lows,sprintf("  g%d %.2f %s | %s",$i,$f,substr(join(' ',@{$g[$i]{r}}),0,70),substr($g[$i]{c}=~s/\n+/ /gr,0,90)) } }
  printf "k=%d groups=%d root-grams found in following commentary=%.0f%% low=%d\n",$k,scalar @g,100*$hit/$tot,$low; print "$_\n" for @lows }
