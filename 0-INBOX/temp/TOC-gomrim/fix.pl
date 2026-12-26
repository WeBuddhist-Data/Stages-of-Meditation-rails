use strict; use warnings; use utf8; use open qw(:std :utf8);
open my $h,'<:utf8','i1.txt' or die; my @L=<$h>; close $h;
my ($a)=grep { $L[$_] =~ /233 རྟག་པ་འབྲས་བུ་/ } 0..$#L;
my ($b)=grep { $L[$_] =~ /229 རྟགས་བསྒྲུབ་བྱ་ལ་/ } 0..$#L;
my @seg=@L[$a..$b-1];
my @new=((' 'x15)."233 རྒྱུ་རྟག་པ་ལས་འབྱུང་བ་དགག་པ།\n");
my (@four,@rest,$inmi);
for my $l (@seg){
  if($l =~ /\d+ (རྟགས་འགོད|ཚུལ་སྒྲུབ|ཚད་མས|ལུང་དང་སྦྱར)/){ $l=~s/^ +//; push @four,(' 'x17).$l; next }
  if($l =~ /243 གཞན་ལས/){ $inmi=1 }
  if($inmi){ push @rest," $l" } else { $l=~s/^ +//; push @new,(' 'x16).$l }
}
splice @L,$a,$b-$a,@new,@four,(' 'x15)."243 རྒྱུ་མི་རྟག་པ་ལས་འབྱུང་བ་དགག་པ།\n",@rest;
open my $o,'>:utf8','i1.txt' or die; print $o @L;
