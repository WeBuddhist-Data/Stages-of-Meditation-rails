use strict; use warnings; use utf8; use open qw(:std :utf8);
my %N=(1=>"སྒོམ་རིམ་དང་པོའི་འགྲེལ་པ་ཞི་ལྷག་གསལ་བར་བྱེད་པའི་རྒྱན།",2=>"སྒོམ་རིམ་བར་པའི་འགྲེལ་པ་གནད་ཀྱི་ཟླ་ཟེར།",3=>"སྒོམ་རིམ་ཐ་མའི་འགྲེལ་པ་ལྷའི་རྔ་སྒྲ།");
my %R=(1=>"སྒོམ་རིམ་དང་པོ།",2=>"སྒོམ་རིམ་བར་པ།",3=>"སྒོམ་རིམ་ཐ་མ།");
sub fs { my $p=shift; utf8::encode($p); return $p }
sub lines { my $f=shift; open my $h,'<:utf8',$f or die "no $f"; my @l=<$h>; close $h; s/\r?\n\z// for @l; return @l }
for my $k (1..3){ my $n=$N{$k};
  my @t=lines(fs("../../$n/$n-transcluded.md")); my @s=lines(fs("../../$n/$R{$k} དུམ་བུ།.md"));
  my ($noshad,$single,$opener,$head,$list,$cut)=(0,0,0,0,0,0);
  for my $i (0..$#t){ next unless $t[$i]=~/^!\[\[/; next if $i && $t[$i-1]=~/^!\[\[/;
    my $a=$i-1; $a-- while $a>=0 && $t[$a]!~/\S/; my $z=$i; $z++ while $z<=$#t && ($t[$z]=~/^!\[\[/ || $t[$z]!~/\S/);
    my ($p,$q)=($a>=0?$t[$a]:'', $z<=$#t?$t[$z]:''); $p=~s/\s+$//;
    my $show=sub { printf "  k=%d %s after «%s» before «%s»\n",$k,$_[0],substr($p,-60),substr($q,0,50) };
    if($p!~/[།༎༑གཀཤ]$/ && $p!~/^---/){ $noshad++; $show->("NOSHAD") }
    elsif($p=~/།$/ && $p!~/[།༎]\s*[།༎]$/ && $p!~/[གཀཤ]\s*།$/){ $single++; $show->("SINGLE") }
    if($p=~/(དང་པོ|གཉིས་པ|གསུམ་པ|བཞི་པ|ལྔ་པ|དྲུག་པ)་ནི།(\s*།)?$/){ $opener++; $show->("OPENER") }
    if($q=~/^#/){ $head++; $show->("BEFORE-HEADING") }
    if($p=~/^\s*([*+-]|\d+\.)\s/ && $q=~/^\s*([*+-]|\d+\.)\s/){ $list++; $show->("IN-LIST") } }
  for(@s){ next unless /^(.*) \^[\w-]+$/; my $x=$1; $x=~s/\s+$//; $cut++ unless $x=~/[།༎༑གཀཤ]$/ }
  printf "k=%d noshad=%d single_shad=%d after_opener=%d before_heading=%d in_list=%d root_cut_noshad=%d\n",$k,$noshad,$single,$opener,$head,$list,$cut }
