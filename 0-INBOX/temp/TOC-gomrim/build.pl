use strict; use warnings; use utf8; use open qw(:std :utf8);
my @names=(undef,"སྒོམ་རིམ་དང་པོའི་འགྲེལ་པ་ཞི་ལྷག་གསལ་བར་བྱེད་པའི་རྒྱན།","སྒོམ་རིམ་བར་པའི་འགྲེལ་པ་གནད་ཀྱི་ཟླ་ཟེར།","སྒོམ་རིམ་ཐ་མའི་འགྲེལ་པ་ལྷའི་རྔ་སྒྲ།");
for my $k (1..3){
  my $name=$names[$k]; my $src="../../../1-SOURCES/Commentaries/$name.md";
  my $f=$src; utf8::encode($f); 
  open my $a,'<:raw',$f or die "no source $k"; local $/; my $x=<$a>; close $a;
  open $a,'<:raw',"c$k.md" or die; my $y=<$a>; close $a; $/="\n";
  print "source $k ", ($x eq $y ? "UNCHANGED" : "DIFFERS"), "\n";
  my $dir="../../$name"; my $d=$dir; utf8::encode($d); mkdir $d unless -d $d;
  my $p="$dir/$name TOC Tree.md"; utf8::encode($p); die "exists $k" if -e $p;
  open my $o,'>:utf8',$p or die;
  print $o "---\nsource_file: \"1-SOURCES/Commentaries/$name.md\"\nstage: toc-tree\ndate: 2026-12-26\nstatus: draft\n---\n\n## དཀར་ཆག\n\n";
  open my $h,'<:utf8',"i$k.txt" or die; my @c; my $n=0;
  while(<$h>){ chomp; next unless /\S/; /^( *)(\d+) (.+)$/ or die; my($d,$t)=(length($1)+1,$3); $#c=$d-1; $c[$d-1]++; print $o '   'x($d-1), "* ", join('.',@c), " $t\n"; $n++ }
  close $o; print "tree $k: $n entries\n";
}
