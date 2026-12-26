use strict; use warnings; use utf8; use open qw(:std :utf8);
my %sp=(1=>323,2=>437,3=>286);
for my $k (1..3){ my $L=$sp{$k};
  open my $h,'<:utf8',"a$k.txt" or die; my @A=<$h>; close $h;
  my ($last,$first)=(0,0);
  for(@A){ next unless /^S(\d+)\(.*=> L(\d+)\.\d+\((\d+)\)/ && $3>=12; if($2<$L){ $last=$1 if $1>$last } }
  for(@A){ next unless /^S(\d+)\(.*=> L(\d+)\.\d+\((\d+)\)/ && $3>=12; if($2>=$L && $1>$last-5 && !$first){ $first=$1 } }
  open $h,'<:utf8',"s$k.txt" or die; my @S=<$h>; close $h; open $h,'<:utf8',"n$k.txt" or die; my @N=<$h>; close $h;
  ($last,$first)=(523,529) if $k==1; ($last,$first)=(268,280) if $k==2;
  for my $p (1,2){
    my($lo,$hi)= $p==1 ? (1,$first+15) : ($last-15,scalar @S);
    $hi=@S if $hi>@S; $lo=1 if $lo<1;
    open my $o,'>:utf8',"n${k}p$p.txt" or die; for(@N){ /^L(\d+)/; print $o $_ if ($p==1 ? $1<$L : $1>=$L) } close $o;
    open $o,'>:utf8',"s${k}p$p.txt" or die; print $o @S[$lo-1..$hi-1]; close $o;
    open $o,'>:utf8',"a${k}p$p.txt" or die; for(@A){ /^S(\d+)/; print $o $_ if $1>=$lo && $1<=$hi } close $o;
  }
  print "k=$k splitL=$L last_before=$last first_after=$first total=",scalar @S,"\n";
}
