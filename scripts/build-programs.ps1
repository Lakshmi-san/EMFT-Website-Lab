# EMFT — build the Program Catalog and the 9 program detail pages (redesign).
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/build-programs.ps1
#   then: bash scripts/build-programs.sh   (assembles pages with partials/build-page.sh)
#
# Sources (never edited by this script):
#   scripts/programs-src/programs-base.js  the original 75 programs (group, domain, audiences, EN/AR name, outcome)
#   scripts/programs-src/live.txt          programs and descriptions from emergingmarketft.com (merged in)
#   scripts/programs-src/*.js      the original per-program translation files (all program facts, EN + AR)
#   scripts/programs-src/*.html    the original program pages (structure: who / outcomes / outline / certs / JSON-LD)
# Outputs:
#   partials/main/programs.html, js/i18n-programs.js
#   partials/main/program-<slug>.html, partials/main/program-<slug>.ld.json, js/i18n-program-<slug>.js
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding $false
function Read-Text($p) { [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8) }
function Write-Text($p, $t) { [IO.File]::WriteAllText($p, $t, $utf8) }
function EscH($s) { if ($null -eq $s) { return '' }; return ($s -replace '&', '&amp;' -replace '<', '&lt;' -replace '>', '&gt;' -replace '"', '&quot;') }
function EscJ($s) { return ($s -replace '\\', '\\' -replace "'", "\'" -replace "`r?`n", ' ') }
function EscU($s) { return [Uri]::EscapeDataString($s) }

$src = Join-Path $root 'scripts/programs-src'

# --- Per-program facts from the original translation files -----------------
function Read-Dict($path) {
  $en = [ordered]@{}; $ar = [ordered]@{}; $cur = $null
  foreach ($line in [IO.File]::ReadAllLines($path, [Text.Encoding]::UTF8)) {
    if ($line -match '^\s+en: \{') { $cur = $en; continue }
    if ($line -match '^\s+ar: \{') { $cur = $ar; continue }
    if ($cur -ne $null -and $line -match "^\s+(\w+): '((?:[^'\\]|\\.)*)',?\s*$") {
      $cur[$matches[1]] = ($matches[2] -replace "\\'", "'" -replace '\\\\', '\')
    }
  }
  return @{ en = $en; ar = $ar }
}
function Keys-In($html, $startMarker, $endMarker, $pattern) {
  $i = $html.IndexOf($startMarker); if ($i -lt 0) { return @() }
  $j = $html.IndexOf($endMarker, $i); $chunk = $html.Substring($i, $j - $i)
  return @([regex]::Matches($chunk, $pattern) | ForEach-Object { $_.Groups[1].Value })
}

# New introductions in EMFT's voice. Facts are unchanged from the originals.
$LEDE = @{
 'agentic-ai' = @('Most professionals have used a chat assistant. Far fewer know how to set up an AI agent to research, draft, analyse or run a multi-step task, and how to supervise and govern it so that the work stays within the institution''s policies. This program teaches exactly that, and no coding is required.',
   'استخدم معظم المهنيين مساعداً للمحادثة، لكن قلّة منهم يعرفون كيف يُعدّون وكيلاً للذكاء الاصطناعي ليبحث أو يصوغ أو يحلّل أو يُنجز مهمة متعددة الخطوات، وكيف يشرفون عليه ويحوكمونه ليبقى العمل ضمن سياسات المؤسسة. وهذا تحديداً ما يعلّمه البرنامج، دون الحاجة إلى أي برمجة.')
 'bank-inspection' = @('Supervisors have to judge whether a bank''s numbers, controls and management can be trusted, and then put that judgement in writing. This phased program for central bank inspectors and supervisors is built on real, anonymised supervisory casework, following the same design we delivered for the supervision teams of a Gulf central bank.',
   'على المشرفين أن يحكموا على مدى إمكانية الوثوق بأرقام المصرف وضوابطه وإدارته، ثم أن يدوّنوا هذا الحكم كتابةً. يقوم هذا البرنامج المرحلي لمفتشي البنوك المركزية ومشرفيها على حالات رقابية حقيقية مجهولة الهوية، وفق التصميم نفسه الذي قدّمناه لفرق الرقابة في أحد البنوك المركزية الخليجية.')
 'credit-analysis' = @('Sound corporate lending rests on understanding where repayment will come from, not on the comfort of collateral. Led by experienced credit practitioners, the program builds the analysis, structuring and credit-writing skills behind good decisions, using cases from your own market.',
   'يقوم الإقراض المؤسسي السليم على فهم مصدر السداد، لا على الاطمئنان إلى الضمانات. يقود البرنامج ممارسون متمرسون في الائتمان، ويبني مهارات التحليل والهيكلة وكتابة المذكرات الائتمانية التي تقوم عليها القرارات السليمة، باستخدام حالات من سوقك أنت.')
 'customer-experience' = @('Customers judge a bank by the whole journey, not by a single product. In this practical program your teams map real journeys from end to end, find the moments where customers are lost, redesign them, and agree how to measure whether the change has worked.',
   'يحكم العملاء على المصرف من خلال الرحلة كاملة لا من خلال منتج واحد. في هذا البرنامج العملي يرسم فريقك رحلات حقيقية من بدايتها إلى نهايتها، ويحدد اللحظات التي يُفقد فيها العملاء، ويعيد تصميمها، ويتفق على طريقة قياس نجاح التغيير.')
 'cybersecurity' = @('Security teams need people who can do the work, not only pass a course. The program runs as two lab-based tracks: a defensive track from security fundamentals through Security+, ISO 27001 and Certified CyberDefender, and an offensive track that prepares penetration testers for eCPPT.',
   'تحتاج فرق الأمن إلى أشخاص قادرين على أداء العمل لا مجرد اجتياز دورة. يُقدَّم البرنامج في مسارين قائمين على المختبرات: مسار دفاعي يمتد من أساسيات الأمن مروراً بشهادات Security+ وISO 27001 وCertified CyberDefender، ومسار هجومي يُعدّ مختبري الاختراق لشهادة eCPPT.')
 'data-science' = @('Data only matters when management acts on it. This practitioner-led pathway takes participants from analytics foundations through machine learning to models your institution can govern, explain and actually put to use. Its depth, from five days to six months, depends on where your teams are starting.',
   'لا قيمة للبيانات ما لم تتحرك بها الإدارة. يأخذ هذا المسار، الذي يقوده ممارسون، المشاركين من أسس التحليلات مروراً بتعلّم الآلة وصولاً إلى نماذج تستطيع مؤسستك حوكمتها وتفسيرها واستخدامها فعلاً. ويتحدد عمقه، من خمسة أيام إلى ستة أشهر، بحسب نقطة انطلاق فرقك.')
 'financial-modelling' = @('A model is only useful if someone else can check it and trust it. This hands-on program takes participants from disciplined spreadsheet structure, through automation in VBA, to Power BI dashboards that support real decisions, working throughout on cases from your own market.',
   'لا يكون النموذج مفيداً إلا إذا استطاع غيرك التحقق منه والوثوق به. ينقل هذا البرنامج التطبيقي المشاركين من البناء المنضبط لجداول البيانات، مروراً بالأتمتة بلغة VBA، وصولاً إلى لوحات Power BI التي تدعم قرارات حقيقية، مع العمل طوال الوقت على حالات من سوقك أنت.')
 'graduate-development' = @('A graduate intake succeeds or fails long before the first day of training, at the point of selection. We design and run complete graduate journeys, from screening applicants to certification. It is the same model behind a leading Saudi bank''s one-year cybersecurity and Data & AI cohorts, selected from more than 200 applicants.',
   'ينجح برنامج الخريجين أو يفشل قبل اليوم الأول من التدريب بوقت طويل، عند الاختيار. نصمم رحلات الخريجين كاملة وندير تنفيذها، من فرز المتقدمين إلى الحصول على الشهادة، وهو النموذج نفسه الذي قامت عليه دفعتا الأمن السيبراني والبيانات والذكاء الاصطناعي لمدة عام لدى أحد البنوك السعودية الرائدة، اختيرت من بين أكثر من 200 متقدم.')
 'relationship-management' = @('Clients stay with a bank when their relationship manager understands their business and gives sound advice. This program for retail and corporate relationship managers builds the conversations, product knowledge and portfolio discipline that grow a bank''s share of each client''s business without adding risk.',
   'يبقى العملاء مع المصرف حين يفهم مدير العلاقة أعمالهم ويقدّم لهم مشورة سليمة. يبني هذا البرنامج لمديري العلاقات في قطاعي الأفراد والشركات مهارات الحوار والمعرفة بالمنتجات وانضباط إدارة المحفظة، بما ينمّي حصة المصرف من أعمال كل عميل دون إضافة مخاطر.')
}
$IMG = @{ 'agentic-ai'='program-agentic-ai.jpg'; 'bank-inspection'='case-meeting.jpg'; 'credit-analysis'='case-markets-analysis.jpg'; 'customer-experience'='program-cx.jpg'; 'cybersecurity'='program-cyber.jpg'; 'data-science'='program-data-science.jpg'; 'financial-modelling'='program-modelling.jpg'; 'graduate-development'='case-cohorts-tech.jpg'; 'relationship-management'='program-relationship.jpg' }
$BAND = @{ 'agentic-ai'='stock/professional-laptop.jpg'; 'bank-inspection'='stock/boardroom.jpg'; 'credit-analysis'='stock/table-discussion.jpg'; 'customer-experience'='stock/one-to-one.jpg'; 'cybersecurity'='stock/professional-laptop.jpg'; 'data-science'='stock/exam-study.jpg'; 'financial-modelling'='stock/exam-study.jpg'; 'graduate-development'='stock/table-discussion.jpg'; 'relationship-management'='stock/one-to-one.jpg' }

# --- Catalog groups ----------------------------------------------------------
$GROUPS = @(
 @{ k='leadership'; en='Leadership and management'; ar='القيادة والإدارة'; den='For managers and leaders at every level: stepping into a first management role, leading teams through change, and the commercial and strategic decisions that sit with senior management.'; dar='للمديرين والقادة في كل المستويات: من تولّي أول دور إداري، إلى قيادة الفرق خلال التغيير، وصولاً إلى القرارات التجارية والاستراتيجية التي تقع على عاتق الإدارة العليا.' }
 @{ k='skills'; en='Professional skills'; ar='المهارات المهنية'; den='The skills that make technical people effective with colleagues and clients: negotiating, influencing, presenting, writing, solving problems and running projects.'; dar='المهارات التي تجعل المتخصصين أكثر فاعلية مع زملائهم وعملائهم: التفاوض والتأثير والعرض والكتابة وحل المشكلات وإدارة المشاريع.' }
 @{ k='frontline'; en='Retail and frontline banking'; ar='الخدمات المصرفية للأفراد والخطوط الأمامية'; den='For branch, sales and relationship teams: the banking fundamentals, service and advice that customers experience directly.'; dar='لفرق الفروع والمبيعات والعلاقات: أساسيات العمل المصرفي والخدمة والمشورة التي يلمسها العملاء مباشرة.' }
 @{ k='credit'; en='Credit and corporate banking'; ar='الائتمان والخدمات المصرفية للشركات'; den='Analysing borrowers, structuring facilities, trade, asset and contract finance, Islamic finance, and managing credit risk across the portfolio.'; dar='تحليل المقترضين وهيكلة التسهيلات وتمويل التجارة والأصول والعقود والتمويل الإسلامي وإدارة مخاطر الائتمان على مستوى المحفظة.' }
 @{ k='finance'; en='Finance, accounting and reporting'; ar='المالية والمحاسبة والتقارير'; den='Reading and building financial information: accounting principles, IFRS, financial statement analysis, budgeting, modelling and the economics behind them.'; dar='قراءة المعلومات المالية وإعدادها: مبادئ المحاسبة والمعايير الدولية لإعداد التقارير المالية وتحليل القوائم المالية والموازنات والنمذجة والاقتصاد الذي يقف وراءها.' }
 @{ k='risk'; en='Risk, regulation and compliance'; ar='المخاطر والتنظيم والامتثال'; den='Governance, compliance, financial crime, supervision and inspection, treasury and ALM, and newer areas such as virtual assets and ESG.'; dar='الحوكمة والامتثال والجرائم المالية والإشراف والتفتيش والخزينة وإدارة الأصول والخصوم، ومجالات أحدث مثل الأصول الافتراضية والاستدامة.' }
 @{ k='markets'; en='Capital markets and treasury'; ar='أسواق رأس المال والخزينة'; den='How markets and their instruments work, from fixed income, equity and foreign exchange to derivatives, structured products and treasury. Programs are pitched at different levels of seniority and given a front, middle or back office perspective.'; dar='كيف تعمل الأسواق وأدواتها، من الدخل الثابت والأسهم والصرف الأجنبي إلى المشتقات والمنتجات المهيكلة والخزينة. تُقدَّم البرامج وفق مستويات وظيفية مختلفة ومن منظور المكاتب الأمامية أو الوسطى أو الخلفية.' }
 @{ k='investment'; en='Asset, wealth and investment management'; ar='إدارة الأصول والثروات والاستثمار'; den='For asset managers, sovereign wealth funds and wealth teams: choosing, valuing and combining investments, and measuring how they perform. Trainers have first-hand asset management experience.'; dar='لمديري الأصول وصناديق الثروة السيادية وفرق الثروات: اختيار الاستثمارات وتقييمها والجمع بينها وقياس أدائها. ويتمتع المدرّبون بخبرة مباشرة في إدارة الأصول.' }
 @{ k='tech'; en='Data, AI and technology'; ar='البيانات والذكاء الاصطناعي والتقنية'; den='Practical AI, data science, analytics, cloud and cybersecurity for people who work in and around financial institutions.'; dar='الذكاء الاصطناعي التطبيقي وعلم البيانات والتحليلات والحوسبة السحابية والأمن السيبراني للعاملين في المؤسسات المالية ومن حولها.' }
 @{ k='digital'; en='Digital banking and FinTech'; ar='الخدمات المصرفية الرقمية والتقنية المالية'; den='Digital transformation, open banking, blockchain and the product disciplines behind new digital services.'; dar='التحول الرقمي والمصرفية المفتوحة والبلوك تشين وأساليب إدارة المنتجات التي تقف وراء الخدمات الرقمية الجديدة.' }
 @{ k='qualifications'; en='Qualifications and exam training'; ar='الشهادات المهنية والتدريب على الامتحانات'; den='Preparation for recognised professional qualifications in investment, securities, information security and process improvement.'; dar='التحضير لشهادات مهنية معترف بها في الاستثمار والأوراق المالية وأمن المعلومات وتحسين العمليات.' }
 @{ k='talent'; en='Talent and graduates'; ar='المواهب والخريجون'; den='Complete programs for graduate intakes, nationalisation targets and high-potential employees, often running for several months.'; dar='برامج متكاملة لدفعات الخريجين وأهداف التوطين والموظفين ذوي الإمكانات العالية، وكثيراً ما تمتد لعدة أشهر.' }
)
$INTEREST = @{ leadership='Leadership and Professional Skills'; skills='Leadership and Professional Skills'; frontline='Technical Training'; credit='Technical Training'; finance='Technical Training'; risk='Technical Training'; investment='Technical Training'; markets='Technical Training'; tech='AI, Data and Cybersecurity'; digital='Technical Training'; qualifications='Professional Qualifications'; talent='Graduate Development' }
$AUD = [ordered]@{ banks=@('Banks','المصارف'); cb=@('Central banks and regulators','البنوك المركزية والجهات الرقابية'); swf=@('Sovereign wealth and investment','الثروة السيادية والاستثمار'); grad=@('Graduate and early-career','الخريجون وبدايات المسار المهني'); exec=@('Senior executives','القيادات العليا') }
$DOM = [ordered]@{ fin=@('Financial','مالي'); tech=@('Emerging technology','التقنيات الناشئة'); skills=@('Professional skills','المهارات المهنية') }

# --- Load catalog data -------------------------------------------------------
$dataTxt = Read-Text (Join-Path $src 'programs-base.js')
$programs = $dataTxt.Substring($dataTxt.IndexOf('['), $dataTxt.LastIndexOf(']') - $dataTxt.IndexOf('[') + 1) | ConvertFrom-Json

# --- Merge in the programs and descriptions from emergingmarketft.com --------
$programs = @($programs)
$WHO = @{}; $LEARN = @{}; $DUR = @{}; $CONFIRM = @{}
$added = New-Object System.Collections.ArrayList
foreach ($line in [IO.File]::ReadAllLines((Join-Path $src 'live.txt'), [Text.Encoding]::UTF8)) {
  if ($line -match '^\s*(#|$)') { continue }
  $c = $line.Split('|')
  switch ($c[0]) {
    'WHO'     { $WHO[$c[1]] = @($c[2], $c[3]) }
    'DUR'     { $DUR[$c[1]] = @($c[2], $c[3]) }
    'CONFIRM' { $CONFIRM[$c[1]] = 1 }
    'FILL'    { $LEARN[$c[1]] = @($c[2], $c[3]) }
    'ADD'     {
      if ($c.Count -ne 10) { throw "live.txt: expected 10 fields: $line" }
      $LEARN[$c[4]] = @($c[6], $c[9])
      $ge = $GROUPS | Where-Object { $_.k -eq $c[1] }
      if (-not $ge) { throw "live.txt: unknown group in: $line" }
      [void]$added.Add([pscustomobject][ordered]@{ g = $c[1]; d = $c[2]; w = $c[3]
        en = [pscustomobject][ordered]@{ tag = $ge.en; name = $c[4]; outcome = $c[5] }
        ar = [pscustomobject][ordered]@{ tag = $ge.ar; name = $c[7]; outcome = $c[8] } })
    }
  }
}
$baseNames = @($programs | ForEach-Object { $_.en.name })
foreach ($n in @($CONFIRM.Keys)) { if ($baseNames -notcontains $n) { throw "live.txt CONFIRM: no such program: $n" } }
foreach ($a in $added) { if ($baseNames -contains $a.en.name) { throw "live.txt ADD duplicates: $($a.en.name)" } }
$programs = @($programs) + @($added)
foreach ($n in @($LEARN.Keys) + @($DUR.Keys)) { if (-not ($programs | Where-Object { $_.en.name -eq $n })) { throw "live.txt: no such program: $n" } }
$json = ($programs | ForEach-Object { '  ' + ($_ | ConvertTo-Json -Depth 6 -Compress) }) -join ",`n"
Write-Text (Join-Path $root 'js/programs-data.js') "/* EMFT program catalog. GENERATED by scripts/build-programs.ps1: edit`n   scripts/programs-src/programs-base.js or live.txt instead. Read by`n   js/programs.js for names, summaries and search in both languages. */`nwindow.EMFT_PROGRAMS =`n[`n$json`n];`n"

# --- Load the 9 flagship programs -------------------------------------------
$FLAG = @{}
foreach ($f in Get-ChildItem $src -Filter 'program-*.html') {
  $slug = $f.BaseName -replace '^program-', ''
  $html = Read-Text $f.FullName
  $d = Read-Dict (Join-Path $src "i18n-program-$slug.js")
  $cert = $null
  if ($html -match 'data-i18n="pdCerts">[^<]*</h3>\s*<p data-i18n="(pd\d+)"') { $cert = $matches[1] }
  $outlineKeys = Keys-In $html 'class="process-steps"' '</section>' 'data-i18n="(pd\d+)"'
  $FLAG[$slug] = @{
    slug = $slug; d = $d; cert = $cert
    who = @(Keys-In $html 'domain-panel--navy' '</ul>' '<li data-i18n="(pd\d+)"')
    outcomes = @(Keys-In $html 'domain-panel--sand' '</ul>' '<li data-i18n="(pd\d+)"')
    outline = @($outlineKeys)
    ld = $(if ($html -match '(?s)<script type="application/ld\+json">(.*?)</script>') { $matches[1].Trim() } else { '' })
  }
}

# Which catalog group each flagship sits in (first program that links to it).
foreach ($p in $programs) { if ($p.url) { $s = ($p.url -replace '^program-', '' -replace '\.html$', ''); if ($FLAG[$s] -and -not $FLAG[$s].g) { $FLAG[$s].g = $p.g } } }

# =============================================================================
# Catalog page
# =============================================================================
$AR = [ordered]@{}
$sb = New-Object Text.StringBuilder
function Add-A($t) { [void]$sb.Append($t) }

$AR['pg_label'] = 'دليل البرامج'
$AR['pg_title'] = 'برامجنا نقاط انطلاق، نصوغها حول مؤسستك قبل تقديمها.'
$AR['pg_lead1'] = 'يضم هذا الدليل البرامج التي نقدّمها أكثر من غيرها، مقسّمة حسب الموضوع. افتح أي برنامج لترى ما يتعلّمه المشاركون، ولمن يُقدَّم عادةً، ومدته وصيغته المعتادتين حيث تتوفر لدينا. ولا يُقدَّم أي منها كما هو موصوف هنا تماماً: فقبل التقديم نكيّف المحتوى والحالات والعمق والمدة مع مؤسستك، وكثير من أعمالنا يجمع عدة برامج أو يُبنى من الصفر.'
$AR['pg_indTitle'] = 'تبحث عن دورة تنضم إليها بنفسك؟'
$AR['pg_indText'] = 'هذا الدليل مخصّص للبرامج التي تنظّمها المؤسسات لموظفيها. أما الدورات المجدولة عبر الإنترنت والتعلّم الإلكتروني ذاتي الإيقاع المفتوح للأفراد، مع رسومها ومواعيدها، فتجدها في صفحتي التدريب الافتراضي والشهادات المهنية.'
$AR['pg_toVirtual'] = 'التدريب الافتراضي'
$AR['pg_toQuals'] = 'الشهادات المهنية'
$AR['pg_searchLabel'] = 'ابحث في البرامج'
$AR['pg_searchPh'] = 'ابحث باسم البرنامج أو الموضوع'
$AR['pg_filterLabel'] = 'تصفية حسب المجال'
$AR['pg_all'] = 'الكل'
foreach ($k in $DOM.Keys) { $AR["pg_dom_$k"] = $DOM[$k][1] }
foreach ($k in $AUD.Keys) { $AR["pg_aud_$k"] = $AUD[$k][1] }
$AR['pg_learn'] = 'ما يتعلّمه المشاركون'
$AR['pg_who'] = 'لمن يُقدَّم'
$AR['pg_area'] = 'المجال'
$AR['pg_format'] = 'المدة والصيغة'
$AR['pg_flag'] = '[محتوى مطلوب: المدة والصيغة والمخطط التفصيلي]'
$AR['pg_flagD'] = '[محتوى مطلوب: وصف أوفى لما يتعلّمه المشاركون]'
$AR['pg_flagX'] = '[محتوى مطلوب: يعرض الموقع الحالي هنا وصف دورة أخرى بالخطأ. يُرجى تزويدنا بالوصف الصحيح]'
$AR['pg_flagC'] = '[للتأكيد: هذا البرنامج غير مدرج في موقع EMFT الحالي. هل يُدرج في الدليل؟]'
$AR['pg_flagT'] = '[محتوى مطلوب: المواضيع التي يغطيها البرنامج]'
$AR['pg_ws'] = 'يُقدَّم من خلال ورش عمل تفاعلية ودراسات حالة عملية وبإرشاد من خبراء، ويُحدَّد المحتوى بالاتفاق معك.'
$AR['pg_durSet'] = 'تُحدَّد معك عند تصميم البرنامج'
$AR['pg_delAny'] = 'حضورياً أو افتراضياً أو مدمجاً'
foreach ($k in $WHO.Keys) { $AR["pg_w_$k"] = $WHO[$k][1] }
$AR['pg_details'] = 'تفاصيل البرنامج كاملة'
$AR['pg_enquire'] = 'استفسر عن هذا البرنامج'
$AR['pg_none'] = 'لا توجد برامج تطابق بحثك. جرّب كلمة أخرى، أو أخبرنا بما تحتاجه وسنقترح البرنامج المناسب.'
$AR['pg_noneLink'] = 'أخبرنا بما تحتاجه'
$AR['pg_endT'] = 'لم تجد ما تحتاجه بالضبط؟'
$AR['pg_endP'] = 'معظم أعمالنا يُبنى حسب الطلب. أخبرنا بالقدرة التي تريد بناءها ولمن، وسنقترح برنامجاً يناسب مؤسستك، حتى لو لم يكن مدرجاً في هذا الدليل.'
$AR['pg_endBtn'] = 'ناقش احتياجاتك معنا'
$AR['pg_endLink'] = 'كيف نصمّم التدريب المؤسسي'

Add-A @"
  <main id="main" tabindex="-1">

    <section class="opener" aria-labelledby="pg-title">
      <div class="wrap">
        <span class="label" data-i18n="pg_label">Program catalog</span>
        <h1 id="pg-title" class="h1" data-i18n="pg_title">Our programs are starting points, shaped around your institution before they are delivered.</h1>
        <div class="opener-grid" style="margin-top: clamp(32px, 4vw, 48px); align-items: start;">
          <p class="lead" data-reveal data-i18n="pg_lead1">This catalog lists the programs we deliver most often, grouped by subject. Open any program to see what participants learn, who it is usually for and, where we have it, its typical length and format. None of them runs exactly as described here: before delivery we adapt the content, cases, depth and duration to your organisation, and much of our work combines several programs or is built from scratch.</p>
          <div class="prose" data-reveal="2" style="border-top: 1px solid var(--gold); padding-top: 18px;">
            <h2 class="h3" style="margin-bottom: 12px;" data-i18n="pg_indTitle">Looking for a course you can join yourself?</h2>
            <p data-i18n="pg_indText">This catalog is for programs that organisations arrange for their staff. Scheduled online courses and self-paced e-learning that individuals can book, with fees and dates, are on our Virtual training and Qualifications pages.</p>
            <p style="display: flex; gap: 24px; flex-wrap: wrap; margin: 0;"><a class="link" href="virtual-training.html" data-i18n="pg_toVirtual">Virtual training</a> <a class="link" href="qualifications.html" data-i18n="pg_toQuals">Qualifications</a></p>
          </div>
        </div>
      </div>
    </section>

    <div class="catalog-tools">
      <div class="wrap">
        <div class="search">
          <label class="visually-hidden" for="pg-search" data-i18n="pg_searchLabel">Search programs</label>
          <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/></svg>
          <input id="pg-search" type="search" autocomplete="off" placeholder="Search by program name or subject" data-ph-ar="ابحث باسم البرنامج أو الموضوع">
        </div>
        <div class="chips" role="group" aria-label="Filter by subject area" data-i18n-aria="pg_filterLabel" id="pg-chips">
          <button type="button" class="chip" data-d="all" aria-pressed="true" data-i18n="pg_all">All</button>
"@
foreach ($k in $DOM.Keys) { Add-A "          <button type=""button"" class=""chip"" data-d=""$k"" aria-pressed=""false"" data-i18n=""pg_dom_$k"">$(EscH $DOM[$k][0])</button>`n" }
Add-A @"
        </div>
        <p class="cat-count" id="pg-count" aria-live="polite">$($programs.Count) programs</p>
      </div>
    </div>

    <div class="wrap" id="catalog" style="padding-bottom: var(--sec);">
"@

$i = 0; $idx = @{}
foreach ($p in $programs) { $idx[[string]$i] = $p; $i++ }
$extraAnchors = @{ frontline = 'g-financial'; tech = 'g-emerging-tech'; risk = 'g-regulation' }
foreach ($g in $GROUPS) {
  $k = $g.k
  $AR["pg_g_$k"] = $g.ar; $AR["pg_gd_$k"] = $g.dar
  $members = New-Object System.Collections.ArrayList
  for ($n = 0; $n -lt $programs.Count; $n++) { if ($programs[$n].g -eq $k) { [void]$members.Add([pscustomobject]@{ n = $n; p = $programs[$n] }) } }
  if (-not $members.Count) { continue }
  $members = @($members | Sort-Object { $_.p.en.name })
  $anchor = if ($extraAnchors[$k]) { "<span id=""$($extraAnchors[$k])""></span>" } else { '' }
  Add-A @"
      <section class="cat-group" id="g-$k" aria-labelledby="gh-$k">$anchor
        <div class="cat-group-head" data-reveal>
          <h2 id="gh-$k" class="h3" data-i18n="pg_g_$k">$(EscH $g.en)</h2>
          <p data-i18n="pg_gd_$k">$(EscH $g.den)</p>
        </div>
        <div class="accordion" style="border-top-color: var(--navy);">

"@
  foreach ($m in $members) {
    $n = $m.n; $p = $m.p
    $slug = if ($p.url) { $p.url -replace '^program-', '' -replace '\.html$', '' } else { $null }
    $fl = if ($slug) { $FLAG[$slug] } else { $null }
    $intVal = if ($slug -eq 'relationship-management') { 'Relationship Management' } else { $INTEREST[$k] }
    $enq = "contact.html?interest=$(EscU $intVal)&amp;program=$(EscU $p.en.name)"
    $audHtml = if ($p.w) { "<span data-i18n=""pg_w_$($p.w)"">$(EscH $WHO[$p.w][0])</span>" } else { ($p.a | ForEach-Object { "<span data-i18n=""pg_aud_$_"">$(EscH $AUD["$_"][0])</span>" }) -join ' · ' }
    $L = $LEARN[$p.en.name]
    Add-A "          <details class=""prog"" data-i=""$n"" data-d=""$($p.d)"">`n"
    Add-A "            <summary><span class=""prog-name"">$(EscH $p.en.name)</span><span class=""prog-sum"">$(EscH $p.en.outcome)</span></summary>`n"
    Add-A "            <div class=""prog-body"">`n              <div>`n                <p class=""label"" style=""margin-bottom: 8px;"" data-i18n=""pg_learn"">What participants learn</p>`n"
    if ($fl) {
      $AR["pg_l_$slug"] = $LEDE[$slug][1]
      Add-A "                <p style=""color: var(--text);"" data-i18n=""pg_l_$slug"">$(EscH $LEDE[$slug][0])</p>`n"
    } elseif ($L -and $L[0] -eq '-') {
      Add-A "                <p style=""color: var(--text);"" data-i18n=""pg_ws"">Taught through interactive workshops and practical case studies, with expert guidance. The content is agreed with you.</p>`n"
      Add-A "                <p><span class=""content-flag"" data-i18n=""pg_flagT"">[Content needed: the topics this program covers]</span></p>`n"
    } elseif ($L -and $L[0] -eq '!') {
      Add-A "                <p><span class=""content-flag"" data-i18n=""pg_flagX"">[Content needed: the current website shows another course's description here by mistake. Please supply the right one]</span></p>`n"
    } elseif ($L) {
      $AR["pg_t_$n"] = $L[1]
      Add-A "                <p style=""color: var(--text);"" data-i18n=""pg_t_$n"">$(EscH $L[0])</p>`n"
    } else {
      Add-A "                <p><span class=""content-flag"" data-i18n=""pg_flagD"">[Content needed: a fuller description of what participants learn]</span></p>`n"
    }
    if ($CONFIRM[$p.en.name]) { Add-A "                <p><span class=""content-flag"" data-i18n=""pg_flagC"">[To confirm: this program is not listed on EMFT's current website. Should it be in the catalog?]</span></p>`n" }
    Add-A "              </div>`n              <dl>`n"
    Add-A "                <div><dt data-i18n=""pg_who"">Who it is for</dt><dd>$audHtml</dd></div>`n"
    Add-A "                <div><dt data-i18n=""pg_area"">Subject area</dt><dd data-i18n=""pg_dom_$($p.d)"">$(EscH $DOM["$($p.d)"][0])</dd></div>`n"
    if ($fl) {
      $AR["pg_dur_$slug"] = $fl.d.ar['pd4']; $AR["pg_del_$slug"] = $fl.d.ar['pdDeliveryVal']
      Add-A "                <div><dt data-i18n=""pg_format"">Duration and format</dt><dd><span data-i18n=""pg_dur_$slug"">$(EscH $fl.d.en['pd4'])</span> · <span data-i18n=""pg_del_$slug"">$(EscH $fl.d.en['pdDeliveryVal'])</span></dd></div>`n"
    } else {
      if ($DUR[$p.en.name]) { $AR["pg_dur_$n"] = $DUR[$p.en.name][1]; $durHtml = "<span data-i18n=""pg_dur_$n"">$(EscH $DUR[$p.en.name][0])</span>" }
      else { $durHtml = '<span data-i18n="pg_durSet">Agreed with you when we scope the program</span>' }
      Add-A "                <div><dt data-i18n=""pg_format"">Duration and format</dt><dd>$durHtml · <span data-i18n=""pg_delAny"">in person, live online or blended</span></dd></div>`n"
    }
    Add-A "              </dl>`n              <div class=""btn-row"" style=""grid-column: 1 / -1; margin-top: 4px;"">`n"
    if ($p.url) { Add-A "                <a class=""btn"" href=""$($p.url)"" data-i18n=""pg_details"">Full program details</a>`n" }
    $cls = if ($p.url) { 'link' } else { 'btn btn--line' }
    Add-A "                <a class=""$cls"" href=""$enq"" data-i18n=""pg_enquire"">Enquire about this program</a>`n"
    Add-A "              </div>`n            </div>`n          </details>`n"
  }
  Add-A "        </div>`n      </section>`n"
}
Add-A @"
      <p class="lead" id="pg-none" hidden style="margin-top: 48px;"><span data-i18n="pg_none">No programs match your search. Try another word, or tell us what you need and we will suggest the right program.</span> <a class="link" href="contact.html?interest=Technical%20Training" data-i18n="pg_noneLink">Tell us what you need</a></p>
    </div>

    <section class="endcap" aria-labelledby="pg-end">
      <div class="wrap endcap-grid">
        <div>
          <h2 id="pg-end" class="h1" data-reveal data-i18n="pg_endT">Not quite what you need?</h2>
          <p class="lead" data-reveal="2" data-i18n="pg_endP">Most of our work is built to order. Tell us the capability you want to build and who it is for, and we will propose a program that fits your institution, whether or not it appears in this catalog.</p>
          <div class="btn-row"><a class="btn btn--gold" href="contact.html?interest=Technical%20Training" data-i18n="pg_endBtn">Discuss your requirements</a></div>
        </div>
        <div class="contacts" data-reveal="3">
          <a href="corporate-training.html" data-i18n="pg_endLink">How we design corporate training</a>
          <a href="mailto:info@emergingmarketft.com" dir="ltr">info@emergingmarketft.com</a>
        </div>
      </div>
    </section>

  </main>
"@
Write-Text (Join-Path $root 'partials/main/programs.html') $sb.ToString()

function Write-I18n($path, $comment, $dict) {
  $lines = @(); foreach ($k in $dict.Keys) { $lines += "    '$($k)': '$(EscJ $dict[$k])'" }
  $body = $lines -join ",`n"
  Write-Text $path @"
/* EMFT — $comment, Arabic. English lives in the HTML.
   Generated by scripts/build-programs.ps1: edit the script, not this file. */
(function () {
  'use strict';
  if (!window.EMFT_I18N || !window.EMFT_I18N.registerArabic) return;
  window.EMFT_I18N.registerArabic({
$body
  });
})();

"@
}
Write-I18n (Join-Path $root 'js/i18n-programs.js') 'programs.html (catalog)' $AR

# =============================================================================
# Program detail pages
# =============================================================================
$SH = [ordered]@{
  pd_cat = @('Program catalog', 'دليل البرامج')
  pd_discuss = @('Discuss this program', 'ناقش هذا البرنامج')
  pd_back = @('Back to the catalog', 'العودة إلى الدليل')
  pd_dur = @('Duration', 'المدة'); pd_lvl = @('Level', 'المستوى'); pd_dlv = @('Delivery', 'طريقة التقديم'); pd_lng = @('Languages', 'اللغات'); pd_crt = @('Certifications', 'الشهادات')
  pd_whoL = @('Who it is for', 'لمن يُقدَّم')
  pd_whoT = @('Who usually takes part', 'من يشارك عادةً')
  pd_whoP = @('These are the participants we most often design this program for. We adjust the level and the cases to the group you actually have.', 'هؤلاء هم المشاركون الذين نصمم هذا البرنامج لهم في أغلب الأحيان، ونعدّل المستوى والحالات بحسب المجموعة التي لديك فعلاً.')
  pd_outL = @('What participants learn', 'ما يتعلّمه المشاركون')
  pd_outT = @('By the end of the program, participants should be able to:', 'في نهاية البرنامج، ينبغي أن يكون المشاركون قادرين على:')
  pd_olL = @('Program outline', 'مخطط البرنامج')
  pd_olT = @('An indicative outline', 'مخطط إرشادي')
  pd_olP = @('This is how the program usually runs. The modules, their order and their length are agreed with you before delivery.', 'هكذا يُقدَّم البرنامج عادةً، ونتفق معك على الوحدات وترتيبها ومدتها قبل التقديم.')
  pd_shL = @('Shaped around you', 'مصمَّم حولك')
  pd_shT = @('Nothing on this page is delivered exactly as written.', 'لا يُقدَّم شيء في هذه الصفحة كما هو مكتوب تماماً.')
  pd_shP = @('Before the first session we talk with you about the participants, your products, your market and your regulator, and where possible we look at examples of real work. We then set the content, the cases, the depth and the duration for your institution, and agree how we will judge whether the program has worked.', 'قبل الجلسة الأولى نتحدث معك عن المشاركين ومنتجاتك وسوقك وجهتك الرقابية، ونطّلع حيثما أمكن على نماذج من العمل الفعلي. ثم نحدد المحتوى والحالات والعمق والمدة بما يناسب مؤسستك، ونتفق على طريقة الحكم على نجاح البرنامج.')
  pd_endT = @('Interested in this program for your team?', 'هل يهمك هذا البرنامج لفريقك؟')
  pd_endP = @('Tell us who would attend, their current level and what should be different afterwards. We will come back with questions, then a tailored outline and proposal.', 'أخبرنا بمن سيحضر ومستواه الحالي وما الذي ينبغي أن يتغير بعد البرنامج، وسنعود إليك بأسئلتنا ثم بمخطط ومقترح مخصّصين.')
  pd_endBtn = @('Enquire about this program', 'استفسر عن هذا البرنامج')
}
foreach ($slug in $FLAG.Keys) {
  $F = $FLAG[$slug]; $en = $F.d.en; $ar = $F.d.ar; $g = $GROUPS | Where-Object { $_.k -eq $F.g } | Select-Object -First 1
  $A2 = [ordered]@{}
  foreach ($k in $SH.Keys) { $A2[$k] = $SH[$k][1] }
  $A2['pd_grp'] = $g.ar; $A2['pd_lede'] = $LEDE[$slug][1]
  foreach ($k in @('pd1','pd2','pd4','pd5','pdDeliveryVal','pdLangsVal')) { $A2["pd_$k"] = $ar[$k] }
  $intVal = if ($slug -eq 'relationship-management') { 'Relationship Management' } else { $INTEREST[$F.g] }
  $enq = "contact.html?interest=$(EscU $intVal)&amp;program=$(EscU $en['pd2'])"
  $b = New-Object Text.StringBuilder
  function Add-B($t) { [void]$b.Append($t) }
  $nf = if ($F.cert) { 5 } else { 4 }
  Add-B @"
  <main id="main" tabindex="-1">

    <section class="opener" aria-labelledby="pd-title">
      <div class="wrap">
        <p class="crumbs"><a href="programs.html" data-i18n="pd_cat">Program catalog</a> › <a href="programs.html#g-$($F.g)" data-i18n="pd_grp">$(EscH $g.en)</a></p>
        <span class="label" data-i18n="pd_pd1">$(EscH $en['pd1'])</span>
        <h1 id="pd-title" class="h1" data-i18n="pd_pd2">$(EscH $en['pd2'])</h1>
        <p class="lead" data-i18n="pd_lede">$(EscH $LEDE[$slug][0])</p>
        <div class="btn-row">
          <a class="btn" href="$enq" data-i18n="pd_discuss">Discuss this program</a>
          <a class="link" href="programs.html" data-i18n="pd_back">Back to the catalog</a>
        </div>
      </div>
    </section>

    <section class="sec--tight" aria-label="Key facts" style="padding-top: 0;">
      <div class="wrap">
        <dl class="facts" style="--n: $nf;" data-reveal>
          <div><dt data-i18n="pd_dur">Duration</dt><dd data-i18n="pd_pd4">$(EscH $en['pd4'])</dd></div>
          <div><dt data-i18n="pd_lvl">Level</dt><dd data-i18n="pd_pd5">$(EscH $en['pd5'])</dd></div>
          <div><dt data-i18n="pd_dlv">Delivery</dt><dd data-i18n="pd_pdDeliveryVal">$(EscH $en['pdDeliveryVal'])</dd></div>
          <div><dt data-i18n="pd_lng">Languages</dt><dd data-i18n="pd_pdLangsVal">$(EscH $en['pdLangsVal'])</dd></div>

"@
  if ($F.cert) { $A2["pd_$($F.cert)"] = $ar[$F.cert]; Add-B "          <div><dt data-i18n=""pd_crt"">Certifications</dt><dd style=""font-size: 17px;"" data-i18n=""pd_$($F.cert)"">$(EscH $en[$F.cert])</dd></div>`n" }
  Add-B @"
        </dl>
      </div>
    </section>

    <section class="sec sec--stone" aria-labelledby="pd-who">
      <div class="wrap split">
        <figure class="split-media" data-reveal style="margin: 0;"><img src="assets/img/$($IMG[$slug])" alt="" loading="lazy"></figure>
        <div data-reveal="2">
          <div class="ledger"><b>01</b> <span data-i18n="pd_whoL">Who it is for</span></div>
          <h2 id="pd-who" class="h2" data-i18n="pd_whoT">Who usually takes part</h2>
          <p class="lead" style="margin-bottom: 28px;" data-i18n="pd_whoP">These are the participants we most often design this program for. We adjust the level and the cases to the group you actually have.</p>
          <div class="cols" style="--n: 1; gap: 0;">

"@
  foreach ($k in $F.who) { $A2["pd_$k"] = $ar[$k]; Add-B "            <p style=""padding: 14px 0; margin: 0; color: var(--text);"" data-i18n=""pd_$k"">$(EscH $en[$k])</p>`n" }
  Add-B @"
          </div>
        </div>
      </div>
    </section>

    <section class="sec sec--dark" aria-labelledby="pd-out">
      <div class="wrap">
        <div class="ledger" data-reveal><b>02</b> <span data-i18n="pd_outL">What participants learn</span></div>
        <h2 id="pd-out" class="h2" style="max-width: 24ch; margin-bottom: clamp(32px, 4vw, 56px);" data-reveal data-i18n="pd_outT">By the end of the program, participants should be able to:</h2>
        <ol class="steps">

"@
  foreach ($k in $F.outcomes) { $A2["pd_$k"] = $ar[$k]; Add-B "          <li data-reveal><h3 data-i18n=""pd_$k"">$(EscH $en[$k])</h3></li>`n" }
  Add-B @"
        </ol>
      </div>
    </section>

    <section class="sec" aria-labelledby="pd-ol">
      <div class="wrap">
        <div class="ledger" data-reveal><b>03</b> <span data-i18n="pd_olL">Program outline</span></div>
        <div class="opener-grid" style="margin-bottom: clamp(32px, 4vw, 48px);">
          <h2 id="pd-ol" class="h2" data-reveal data-i18n="pd_olT">An indicative outline</h2>
          <p class="lead" data-reveal="2" data-i18n="pd_olP">This is how the program usually runs. The modules, their order and their length are agreed with you before delivery.</p>
        </div>
        <div class="accordion" data-reveal>

"@
  for ($n = 0; $n -lt $F.outline.Count; $n += 2) {
    $hk = $F.outline[$n]; $pk = $F.outline[$n + 1]
    $A2["pd_$hk"] = $ar[$hk]; $A2["pd_$pk"] = $ar[$pk]
    $open = if ($n -eq 0) { ' open' } else { '' }
    Add-B "          <details$open><summary data-i18n=""pd_$hk"">$(EscH $en[$hk])</summary><div class=""acc-body""><p data-i18n=""pd_$pk"">$(EscH $en[$pk])</p></div></details>`n"
  }
  Add-B @"
        </div>
      </div>
    </section>

    <section class="band" aria-labelledby="pd-shape">
      <div class="band-media" aria-hidden="true"><img src="assets/img/$($BAND[$slug])" alt="" loading="lazy"></div>
      <div class="wrap">
        <div class="label" style="margin-bottom: 24px;" data-i18n="pd_shL">Shaped around you</div>
        <h2 id="pd-shape" class="h2" data-reveal data-i18n="pd_shT">Nothing on this page is delivered exactly as written.</h2>
        <p class="lead" style="max-width: 60ch; margin-top: 24px;" data-reveal="2" data-i18n="pd_shP">Before the first session we talk with you about the participants, your products, your market and your regulator, and where possible we look at examples of real work. We then set the content, the cases, the depth and the duration for your institution, and agree how we will judge whether the program has worked.</p>
      </div>
    </section>

    <section class="endcap" aria-labelledby="pd-end">
      <div class="wrap endcap-grid">
        <div>
          <h2 id="pd-end" class="h1" data-reveal data-i18n="pd_endT">Interested in this program for your team?</h2>
          <p class="lead" data-reveal="2" data-i18n="pd_endP">Tell us who would attend, their current level and what should be different afterwards. We will come back with questions, then a tailored outline and proposal.</p>
          <div class="btn-row"><a class="btn btn--gold" href="$enq" data-i18n="pd_endBtn">Enquire about this program</a></div>
        </div>
        <div class="contacts" data-reveal="3">
          <a href="programs.html" data-i18n="pd_back">Back to the catalog</a>
          <a href="mailto:info@emergingmarketft.com" dir="ltr">info@emergingmarketft.com</a>
        </div>
      </div>
    </section>

  </main>
"@
  Write-Text (Join-Path $root "partials/main/program-$slug.html") $b.ToString()
  Write-Text (Join-Path $root "partials/main/program-$slug.ld.json") $F.ld
  Write-I18n (Join-Path $root "js/i18n-program-$slug.js") "program-$slug.html" $A2
  $meta = "$($en['pd2'])`t$($LEDE[$slug][0])"
  Write-Text (Join-Path $root "partials/main/program-$slug.meta") $meta
}
"catalog: $($programs.Count) programs; detail pages: $($FLAG.Count)"
