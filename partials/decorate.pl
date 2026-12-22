#!/usr/bin/env perl
# Adds the visual layer to a built page: icons, photo headers, step diagrams,
# map, exam charts and catalog tiles. Called by build-page.sh, so the files in
# partials/main/ stay plain text and markup. Usage: decorate.pl <page.html>
use utf8; use strict; use warnings; use open qw(:std :utf8);
my $file=shift; my $page=$file; $page=~s/\.html$//; my $dir=$0; $dir=~s{[^/\\]*$}{};
sub slurp{local $/; open my $h,'<:utf8',$_[0] or die "$_[0]: $!"; my $s=<$h>; $s=~s/\r\n/\n/g; $s}
my $s=slurp($file);
my ($m0,$m1)=(index($s,'<main'),index($s,'</main>')); exit 0 if $m0<0;
my $m=substr($s,$m0,$m1-$m0);

# --- icon chosen from the English heading; first match wins -----------------
my @RULES=(
 [qr{^interactive learning}i,'puzzle'],[qr{^after the training}i,'trend'],[qr{^practitioner}i,'user'],[qr{^gather}i,'layers'],
 [qr{\bESG\b|sustainab|environment}i,"leaf"],[qr{finance and technology}i,"rocket"],[qr{foundations}i,"book"],[qr{measure}i,"chart"],[qr{promot}i,"rocket"], [qr/hong kong|speaker|keynote|present(ation|er)/i,'mic'],[qr/islamic|zakat/i,'scale'],[qr/listen|enquir|conversation|discussion|interview|feedback/i,'chat'],
 [qr/diagnos|assess|benchmark|scope|picture of|find|shortlist|review|audit|choose/i,'search'],[qr/customis|design|proposal|write|structure facilit|brief|personalised/i,'design'],
 [qr/deliver|classroom|instructor|expert-led|cohort|session|academ/i,'teach'],[qr/measure|report|proving|impact|analytic|statement|data|dashboard|model/i,'chart'],
 [qr/pay|fee|vat|price|budget|cash/i,'card'],[qr/digital|e-learning|online|self-paced|portal|virtual|libraries/i,'laptop'],[qr/fintech|emerging tech/i,'rocket'],
 [qr/\bAI\b|agent|prompt|automat/i,'ai'],[qr/blockchain|decentral|token|crypto/i,'chain'],[qr/qualif|certif|CFA|CISI|exam|charter|two decades|recogni/i,'award'],
 [qr/regulat|complian|governance|securit|cyber|AML|risk|inspection|supervis|readiness/i,'shield'],[qr/central bank|\bbanks?\b|frontline|banking|treasury/i,'bank'],
 [qr/sovereign|invest|wealth|portfolio|market|growth|competitive/i,'trend'],[qr/government|corporate|holding|company|institution|industry/i,'building'],
 [qr/graduate|academ|learning|orientation|foundation|introduc|knowledge|train/i,'cap'],[qr/leader|manage|executive|mandate|high-potential|succession/i,'flag'],
 [qr/coach|mentor|match|partner|relationship|client|customer|agree|register/i,'handshake'],[qr/skill|behaviour|team|people|group|role|audience|employee|staff|stakeholder/i,'users'],
 [qr/language|english|arabic/i,'language'],[qr/mission|goal|objective|outcome|target/i,'target'],[qr/value|motivat|engage|wellbeing/i,'heart'],[qr/vision|perspective|explain/i,'eye'],
 [qr/scenario|case|capstone|practice|interactive|role play|walk/i,'puzzle'],[qr/week|day|calendar|date|schedule/i,'calendar'],[qr/resource|material|outline|library/i,'book'],
 [qr/develop|launch|start|decision|deciding/i,'rocket'],[qr/method|step|process/i,'gear']);
my @FALL=qw(check bulb star layers compass puzzle); my $f=0;
sub icon{my $t=shift; for(@RULES){return $_->[1] if $t=~$_->[0]} return $FALL[$f++ % @FALL];}
sub ic{qq{<svg class="ic" aria-hidden="true"><use href="assets/icons.svg#$_[0]"></use></svg>}}

# --- photo headers ----------------------------------------------------------
my %PHOTO=(about=>'training-room','corporate-training'=>'group-laptops',assessments=>'charts-meeting','case-studies'=>'towers',contact=>'dubai-day',
 qualifications=>'graduation','virtual-training'=>'mentoring','booking-terms'=>'accounting',privacy=>'abudhabi-skyline',terms=>'towers',programs=>'workshop-wall',
 'course-strategic-talent-leadership'=>'presenting','course-cisi-uae-rules'=>'abudhabi-skyline','course-cisi-iisi'=>'charts-meeting','course-cisi-icwim'=>'two-talking',
 'course-cisi-kuwait-cma'=>'towers','course-cisi-risk'=>'candlestick','course-ai-chatgpt'=>'cyber','course-esg-awareness'=>'wind','course-negotiation'=>'two-talking','course-data-analysis'=>'dashboard',
 'program-agentic-ai'=>'cyber','program-bank-inspection'=>'charts-meeting','program-credit-analysis'=>'accounting','program-customer-experience'=>'workshop-wall','program-cybersecurity'=>'cyber',
 'program-data-science'=>'dashboard','program-financial-modelling'=>'charts-meeting','program-graduate-development'=>'graduation','program-relationship-management'=>'two-talking');
if(my $p=$PHOTO{$page}){ $m=~s{<section class="opener"([^>]*)>}{<section class="opener opener--photo"$1>\n      <div class="opener-photo" aria-hidden="true"><img src="assets/img/stock/$p.jpg" alt=""></div>}; }

# --- icons on headings in lists, steps and columns --------------------------
my $n=0;
$m=~s{(<(?:li|div|a)\b(?![^>]*(?:tile-body|session|wrap|aside|prose))[^>]*>(?:\s*<img[^>]*>)?)\s*<h3 data-i18n="([\w-]+)">([^<]*)</h3>}{my($a,$k,$t)=($1,$2,$3); my $i=icon($t); my $c=$n++%4+1; qq{$a<h3 class="hi hi--$c">}.ic($i).qq{<span data-i18n="$k">$t</span></h3>}}ge;
# steps with 3-5 items outside a split become a connected diagram
$m=~s{<ol class="steps">(.*?)</ol>}{my $b=$1; my $c=()=$b=~/<li\b/g; my $h=()=$b=~/class="hi/g; ($c>=3&&$c<=5&&$h==$c)?qq{<ol class="flow" style="--n: $c;">$b</ol>}:qq{<ol class="steps">$b</ol>}}gse;
# (the exam chart must run before the fact icons below)
# exam pages: the question table becomes gauges and a bar chart
my %EX=("course-cisi-iisi"=>[50,60,70],"course-cisi-icwim"=>[50,60,70],"course-cisi-kuwait-cma"=>[75,90,70]);
if(my $e=$EX{$page}){ $m=~s{<dl class="facts"[^>]*>((?:\s*<div><dt data-i18n="[^"]*">[^<]*</dt><dd>\d+</dd></div>)+)\s*</dl>}{exam($1,@$e)}e; }
sub exam{my($t,$q,$min,$p)=@_; my @r; push @r,[$1,$2,$3] while $t=~m{data-i18n="([^"]*)">([^<]*)</dt><dd>(\d+)</dd>}g; my($mx)=sort{$b<=>$a}map{$_->[2]}@r;
  return qq{<div class="exam"><div class="rings" data-reveal><div class="ring" style="--p: 100;"><b>$q</b><span data-i18n="ex_q">questions</span></div><div class="ring ring--2" style="--p: 100;"><b>$min</b><span data-i18n="ex_m">minutes</span></div><div class="ring ring--3" style="--p: $p;"><b>$p%</b><span data-i18n="ex_p">to pass</span></div></div><div class="bars" data-reveal="2">}
   .join('',map{qq{<div class="bar"><span data-i18n="$_->[0]">$_->[1]</span><i style="--w: }.int($_->[2]/$mx*100).qq{%;"></i><b>$_->[2]</b></div>}}@r).'</div></div>';}
# facts
$m=~s{<dt data-i18n="([\w-]+)">([^<]*)</dt>}{my($k,$t)=($1,$2); my $i=$t=~/date|when|next cohort|closes/i?'calendar':$t=~/duration|length|hours|time|access/i?'clock':$t=~/language/i?'language':$t=~/fee|price/i?'tag':$t=~/exam|certif/i?'award':$t=~/level/i?'chart':$t=~/group|who/i?'users':$t=~/deliver|format/i?'laptop':$t=~/status|registration/i?'check':$t=~/·|singapore|location/i?'pin':''; $i?qq{<dt class="hi-s">}.ic($i).qq{<span data-i18n="$k">$t</span></dt>}:qq{<dt data-i18n="$k">$t</dt>}}ge unless $page eq 'programs';
# figures: icon above each number
my @FI=qw(award users globe clock flag); my $x=0;
$m=~s{(<div class="figures".*?</div>\s*</div>)}{my $b=$1; $b=~s/<div><b/my $i=ic($FI[$x++%5]); "<div>$i<b"/ge; $b}gse;

# --- blocks -----------------------------------------------------------------
if($m=~/<!--MAP-->/){my $map=slurp("${dir}map.html"); my $svg=slurp("${dir}map-svg.html"); $map=~s/<!--SVG-->/$svg/; $m=~s/<!--MAP-->/$map/;}
if($m=~/<!--TICKER-->/){my $t=slurp("${dir}ticker.html"); $t=~s/\{\{(\w+)\}\}/ic($1)/ge; $m=~s/<!--TICKER-->/$t/;}
$m=~s{<!--MOSAIC:([\w,-]+)-->}{'<div class="mosaic" aria-hidden="true">'.join('',map{qq{<img src="assets/img/stock/$_.jpg" alt="" loading="lazy">}}split /,/,$1).'</div>'}ge;
$m=~s{\{\{ic:(\w+)\}\}}{ic($1)}ge;
# catalog: picture tiles that jump to each group
if($page eq 'programs'){
  my %G=(leadership=>['flag','presenting'],skills=>['chat','workshop-wall'],frontline=>['handshake','two-talking'],credit=>['bank','accounting'],finance=>['chart','charts-meeting'],risk=>['shield','towers'],markets=>['trend','candlestick'],investment=>['coins','market-chart'],tech=>['ai','cyber'],digital=>['rocket','dashboard'],qualifications=>['award','study-group'],talent=>['cap','graduation']);
  my $tiles='';
  while($m=~m{<section class="cat-group" id="g-(\w+)"(.*?)</section>}gs){my($g,$b)=($1,$2); next unless $G{$g}; my $c=()=$b=~/<details/g; my($t)=$b=~/data-i18n="pg_g_$g">([^<]*)/; $tiles.=qq{<a class="gtile" href="#g-$g"><img src="assets/img/stock/$G{$g}[1].jpg" alt="" loading="lazy">}.ic($G{$g}[0]).qq{<span class="gtile-n" data-i18n="pg_g_$g">$t</span><b>$c</b></a>};}
  $m=~s{(<div class="catalog-tools">)}{<div class="wrap"><nav class="gtiles" aria-label="Subjects">$tiles</nav></div>\n    $1};
  for my $g(keys %G){my $i=ic($G{$g}[0]); $m=~s{<h2 id="gh-$g" class="h3" data-i18n="pg_g_$g">([^<]*)</h2>}{<h2 id="gh-$g" class="h3 hi hi--1">$i<span data-i18n="pg_g_$g">$1</span></h2>};}
}
substr($s,$m0,$m1-$m0)=$m; open my $o,'>:utf8',$file or die; print $o $s;
