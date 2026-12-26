# usage: perl build.pl K   (run inside TX-gomrim)
use strict; use warnings; use utf8; use open qw(:std :utf8);
my $k=shift;
my @CN=(undef,"སྒོམ་རིམ་དང་པོའི་འགྲེལ་པ་ཞི་ལྷག་གསལ་བར་བྱེད་པའི་རྒྱན།","སྒོམ་རིམ་བར་པའི་འགྲེལ་པ་གནད་ཀྱི་ཟླ་ཟེར།","སྒོམ་རིམ་ཐ་མའི་འགྲེལ་པ་ལྷའི་རྔ་སྒྲ།");
my @RN=(undef,"སྒོམ་རིམ་དང་པོ།","སྒོམ་རིམ་བར་པ།","སྒོམ་རིམ་ཐ་མ།");
my ($cn,$rn)=($CN[$k],$RN[$k]);
sub fs { my $p=shift; utf8::encode($p); return $p }
sub slurp { my $f=shift; open my $h,'<:raw',$f or die "cannot read $f"; local $/; my $x=<$h>; close $h; utf8::decode($x); return $x }
sub segs { my $l=shift; return grep {/\S/} split /(?<=[།༎༑])(?![།༎༑\s])|(?<=[།༎༑]\s)(?![།༎༑\s])|(?<=[།༎༑]\s\s)(?![།༎༑\s])/, $l }

# live sources must still equal the snapshots the units were made from
my $csrc=slurp(fs("../../../1-SOURCES/Commentaries/$cn.md"));
my $rsrc=slurp(fs("../../../1-SOURCES/Text/$rn.md"));
die "commentary changed since snapshot\n" unless $csrc eq slurp("c$k.md");
die "root changed since snapshot\n" unless $rsrc eq slurp("r$k.md");

# root sentences -> block id
my @S=(undef);
open my $h,'<:utf8',"s$k.txt" or die; while(<$h>){ chomp; /^S(\d+) \^(\S+?)\| (.*)$/ or die "bad s line"; push @S,{b=>$2,t=>$3} } close $h;
my $N=$#S;
# raw text of each block, taken from the source
my (%raw,@order); { my $t=$rsrc; $t=~s/\r//g; $t=~s/\A---\n.*?\n---\n//s; my @buf;
  my @l=split /\n/,$t,-1; my $z=0;
  for my $i (0..$#l){ my $x=$l[$i]; if($x=~/^#/ || $x!~/\S/){ next }
    my $id; $id=$1 if $x=~s/\s*\^([\w-]+)\s*$//; $x=~s/\s+$//; push @buf,$x;
    if(!defined $id && ($i==$#l || $l[$i+1]!~/\S/)){ $z++; $id="x$z" }
    if(defined $id){ $raw{$id}=join("\n",@buf); push @order,$id; @buf=() } }
}
# locate every sentence inside its block
my %pos; for my $i (1..$N){ my $s=$S[$i]; my $b=$s->{b}; my $at=index($raw{$b},$s->{t},$pos{$b}||0); die "S$i not found in ^$b\n" if $at<0; $s->{a}=$at; $s->{z}=$at+length($s->{t}); $pos{$b}=$s->{z} }

# commentary segment positions
my @line=split /(?<=\n)/,$csrc; my (%off,%ord); my $o=0; my $abs=0; my $fm=0;
for my $i (0..$#line){ my $l=$line[$i]; my $ln=$i+1; (my $body=$l)=~s/\r?\n\z//;
  if($ln==1 && $body=~/^---/){$fm=1}
  elsif($fm){ $fm=0 if $body=~/^---/ }
  elsif($body=~/\S/){ my $j=0; my $p=0; for my $g (segs($body)){ $j++; my $at=index($body,$g,$p); die "seg L$ln.$j\n" if $at<0; $p=$at+length $g; $off{"L$ln.$j"}=$abs+$at; $ord{"L$ln.$j"}=++$o } }
  $abs+=length $l; }

# units
my @U; for my $p (1,2){ open $h,'<:utf8',"u${k}p$p.tsv" or die "no u${k}p$p.tsv"; while(<$h>){ s/\r?\n//; s/^\x{FEFF}//; next unless /\S/; my($a,$b,$L,$toc,$st,$note)=split /\t/; $a=~s/^S//; $b=~s/^S//; push @U,{a=>$a,b=>$b,L=>$L,toc=>$toc,st=>$st||'',note=>$note//'',p=>$p} } close $h }
@U=sort {$a->{a}<=>$b->{a}} @U;
my @err; my $next=1; my $prev=0;
for my $u (@U){ push @err,"coverage: expected S$next, unit S$u->{a}-S$u->{b} (part $u->{p}, $u->{L})" if $u->{a}!=$next; $next=$u->{b}+1;
  if(!exists $ord{$u->{L}}){ push @err,"unknown clause $u->{L} (S$u->{a})" } else { push @err,"order: S$u->{a} at $u->{L} goes backwards" if $ord{$u->{L}}<$prev; $prev=$ord{$u->{L}} } }
push @err,"coverage ends at S".($next-1)." of $N" if $next-1!=$N;
if(@err){ print "$_\n" for @err; die scalar(@err)," problems\n" }

# pieces per block
my %pieces; for my $u (@U){ my $i=$u->{a}; while($i<=$u->{b}){ my $b=$S[$i]{b}; my $j=$i; $j++ while $j<$u->{b} && $S[$j+1]{b} eq $b; my $pc={b=>$b,a=>$i,z=>$j}; push @{$pieces{$b}},$pc; push @{$u->{pc}},$pc; $i=$j+1 } }
my $splitname="$rn དུམ་བུ།"; my $splitlink="0-INBOX/$cn/$splitname.md"; my $srclink="1-SOURCES/Text/$rn.md";
my $split=""; my ($nsplit,$xn)=(0,0);
for my $b (@order){ my $P=$pieces{$b} or die "block ^$b unused\n"; my $title=$b=~/^x/;
  if(@$P==1 && !$title){ $P->[0]{link}="$srclink#^$b"; next }
  $nsplit++ unless $title; my $m=0;
  for my $pc (@$P){ $m++; my $id= $title ? "0-".(++$xn) : "$b-$m";
    my $from=$S[$pc->{a}]{a}; my $to= $pc==$P->[-1] ? length($raw{$b}) : $S[$pc->{z}]{z};
    my $txt=substr($raw{$b},$from,$to-$from); $txt=~s/\s+$//; $pc->{txt}=$txt; $split.="$txt ^$id\n\n"; $pc->{link}="$splitlink#^$id" }
  my $j=join('',map {$_->{txt}} @$P); (my $x=$j)=~s/\s+//g; (my $y=$raw{$b})=~s/\s+//g; die "split of ^$b loses text\n" unless $x eq $y; }

# insert
my %at; for my $u (@U){ push @{$at{$u->{L}}}, map {"![[$_->{link}]]"} @{$u->{pc}} }
my $out=$csrc; my $nl="\n";
for my $L (sort {$off{$b}<=>$off{$a}} keys %at){ my $p=$off{$L}; my $before=substr($out,0,$p); my $after=substr($out,$p);
  my $trim=$before; $trim=~s/\s+\z//;
  die "no shad before $L\n" unless $trim=~/[།༎༑]\z/ || $trim=~/[གཀཤ]\z/ || $trim=~/---\z/ || $trim eq '';
  $before=~s/[ \t\r\n]+\z//; $out=$before.($before eq ''?'':"$nl$nl").join($nl,@{$at{$L}}).$nl.$nl.$after; }

# verify: nothing but links and white space was added
my $chk=$out; $chk=~s/^!\[\[[^\n]*\]\]\n//mg; (my $x=$chk)=~s/\s+//g; (my $y=$csrc)=~s/\s+//g; die "commentary text differs\n" unless $x eq $y;
my @links=$out=~/^!\[\[([^\]]+)\]\]$/mg;
my %ids; $ids{"$splitlink#^$1"}=1 while $split=~/\^([\w-]+)$/mg; $ids{"$srclink#^$_"}=1 for grep {!/^x/} @order;
my $dead=grep {!$ids{$_}} @links;

my $dir="../../$cn"; -d fs($dir) or die "no dir";
open my $w,'>:utf8',fs("$dir/$cn-transcluded.md") or die; print $w $out; close $w;
open $w,'>:utf8',fs("$dir/$splitname.md") or die;
print $w "---\ntitle: $splitname\ntype: root-split-copy\nsource_file: \"$srclink\"\nstatus: draft\n---\n\n$split"; close $w;
open $w,'>:utf8',"report$k.txt" or die;
for my $u (@U){ printf $w "S%d-S%d\t%s\t%s\t%s\t%s\t%s\n",$u->{a},$u->{b},$u->{L},$u->{toc},join(',',map {(split /#\^/,$_->{link})[1]} @{$u->{pc}}),$u->{st},$u->{note} }
close $w;
my $chkn=grep {$_->{st} ne 'ok'} @U;
printf "k=%d units=%d points=%d links=%d blocks=%d split_blocks=%d dead=%d check=%d text=UNCHANGED\n",$k,scalar @U,scalar keys %at,scalar @links,scalar @order,$nsplit,$dead,$chkn;
