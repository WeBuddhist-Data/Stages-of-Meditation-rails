use strict; use warnings; use utf8; use open qw(:std :utf8);
my @n=(undef,"སྒོམ་རིམ་དང་པོའི་འགྲེལ་པ་ཞི་ལྷག་གསལ་བར་བྱེད་པའི་རྒྱན།","སྒོམ་རིམ་བར་པའི་འགྲེལ་པ་གནད་ཀྱི་ཟླ་ཟེར།","སྒོམ་རིམ་ཐ་མའི་འགྲེལ་པ་ལྷའི་རྔ་སྒྲ།");
for my $k (1..3){
  my $p="../../$n[$k]/$n[$k] TOC Tree.md"; utf8::encode($p); open my $t,'<:utf8',$p or die "no tree $k"; my @T=grep {/^\s*\* /} <$t>; close $t;
  open my $i,'<:utf8',"../TOC-gomrim/i$k.txt" or die; my @I=grep {/\S/} <$i>; close $i;
  print "k=$k tree=",scalar @T," i=",scalar @I,"\n";
  open my $o,'>:utf8',"toc$k.txt" or die; my $diff=0;
  for my $x (0..$#T){ my($num,$title)= $T[$x]=~/\* ([\d.]+) (.+?)\s*$/; my($line,$t2)= $I[$x]=~/(\d+) (.+?)\s*$/; $diff++ unless $title eq $t2; print $o "$num $title  [L$line]\n" }
  print "differs=$diff\n";
}
