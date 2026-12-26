use strict; use warnings; use utf8; use open qw(:std :utf8);
my ($f,$from,$to)=@ARGV;
open my $h,'<:utf8',$f or die; 
while(my $l=<$h>){ next if $. < $from or $. > $to;
  while($l =~ /ལ(?:ང་|་)(?:དོན་)?(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད)(?=་ཏེ|་སྟེ|་ལས|།|་དང)/g){
    my $p=$-[0]; my $s=$p>75?$p-75:0; my $rest=substr($l,$p,420);
    $rest =~ s/(ོ)།[ །].*/$1/s;
    my $head=substr($l,$s,$p-$s); $head=~s/.*[།]\s*//;
    print "$.: $head$rest\n";
  }
}
