use strict; use warnings; use utf8;
# usage: get.pl file line:off:len ...
my $file=shift; open my $f,'<:utf8',$file or die; my @l=<$f>; binmode STDOUT,':utf8';
for(@ARGV){ my ($n,$o,$len)=split /:/; my $s=$l[$n-1]; $s=~s/\r?\n//; print "== $n:$o (of ",length($s),")\n", substr($s,$o,$len),"\n"; }
