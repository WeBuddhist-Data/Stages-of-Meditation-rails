use strict; use warnings; use utf8; use open qw(:std :utf8);
my $k=shift;
sub norm { my $s=shift; $s=~s/[།༎༑\s]+/ /g; $s=~s/་ /་/g; $s=~s/ //g; return $s }
open my $s,'<:utf8',"c$k.md" or die; local $/; my $src=norm(<$s>); close $s; $/="\n";
open my $h,'<:utf8',"i$k.txt" or die;
my (@n,@cnt,@stack); my $prev=0; my %kids; 
while(<$h>){ chomp; next unless /\S/; /^( *)(\d+) (.+)$/ or die "bad $.: $_"; my($d,$l,$t)=(length($1)+1,$2,$3);
  die "depth jump line $.\n" if $d>$prev+1; $prev=$d;
  $#cnt=$d-1; $cnt[$d-1]++; my $num=join '.',@cnt; my $par=join '.',@cnt[0..$d-2];
  push @{$kids{$par}}, $l; push @n,[$num,$l,$t,$d];
  print "SHAD $num $t\n" unless $t=~/།$/ || $t=~/[གཀཤ]$/;
  print "SHAD2 $num $t\n" if $t=~/[གཀཤ]།$/ || $t=~/ང།$/;
  my $c=$t; $c=~s/་?།$//; $c=norm($c);
  print "NOATT $num $l $t\n" unless index($src,$c)>=0;
}
printf "nodes=%d maxdepth=%d\n", scalar @n, (sort{$b<=>$a} map{$_->[3]}@n)[0];
# announced counts
my %v=(གཉིས=>2,གསུམ=>3,བཞི=>4,ལྔ=>5,དྲུག=>6,བདུན=>7,བརྒྱད=>8);
open $s,'<:utf8',"c$k.md" or die; my %have; 
for my $p (keys %kids){ $have{$kids{$p}[0]}{scalar @{$kids{$p}}}++ }
while(my $x=<$s>){ my $ln=$.; while($x=~/ལ(?:ང་|་)(?:དོན་)?(གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད)(?=་ཏེ|་སྟེ|་ལས|།)/g){ my $c=$v{$1}; if($have{$ln}{$c}>0){ $have{$ln}{$c}-- } else { my $st=$-[0]>60?$-[0]-60:0; print "ANN $ln ($c): ",substr($x,$st,110),"\n" } } }
