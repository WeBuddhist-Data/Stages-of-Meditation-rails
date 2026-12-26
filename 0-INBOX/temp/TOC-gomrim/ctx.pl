use strict; use warnings; use utf8;
# whole file as one stream; print each division marker with line:offset and following text
my $num='(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ[^་།]{0,6})';
my $ord='(?:དང་པོ|གཉིས་པ|གསུམ་པ|བཞི་པ|ལྔ་པ|དྲུག་པ|བདུན་པ|བརྒྱད་པ|དགུ་པ|བཅུ[^་།]{0,6}པ)';
open my $f,'<:utf8',$ARGV[0] or die; my $ln=0;
while(<$f>){ $ln++; s/\r?\n//; my $last=-1;
  while(/(ལ་(?:ཡང་|དོན་)?$num(?:་(?:སྟེ|ཏེ|ལས))?་?།|$ord(?:་ལ(?:འང|་ཡང)?|་ནི)[།་])/g){
    my $p=$-[0]; next if $p<$last; my $ann = $1=~/^ལ་/;
    my $s=$p-($ann?70:4); $s=0 if $s<0; my $len=$ann?230:100;
    my $t=substr($_,$s,$len); print "$ln:$p ",($ann?"A ":"o "),$t,"\n"; $last=$p+($ann?60:4);
  } }
