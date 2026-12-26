use strict; use warnings; use utf8;
# print sentences that announce or open divisions, with line:offset
my $num='(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ[^་།]*)';
my $ann=qr/(?:ལ་(?:ཡང་)?(?:དོན་)?$num(?:་(?:སྟེ|ཏེ|ལས|ཡོད|ཡིན))?[།་ ]|(?:དང་པོ|གཉིས་པ|གསུམ་པ|བཞི་པ|ལྔ་པ|དྲུག་པ|བདུན་པ|བརྒྱད་པ|དགུ་པ|བཅུ[^་།]*པ)(?:་ལ(?:འང|་ཡང)?|་ནི)[།་ ])/;
open my $f,'<:utf8',$ARGV[0] or die; my $ln=0; my $n=0; my $chars=0;
while(<$f>){ $ln++; s/\r?\n//; my $pos=0;
  for my $s (split /(?<=[།༑])(?![ ]*[།༑])/){ if($s=~$ann){ my $t=$s; $t=~s/^[ ]+//; $t="…".substr($t,-170) if length($t)>180; print "$ln:$pos\t$t\n"; $n++; $chars+=length($t) } $pos+=length($s) } }
print STDERR "$ARGV[0]: hits=$n chars=$chars lines=$ln\n";
