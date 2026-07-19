$doc = "D:\hhh\docx_extracted"
$xmlPath = "$doc\word\document.xml"

[xml]$xml = Get-Content $xmlPath -Encoding UTF8 -Raw
$ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
$ns.AddNamespace("w", "http://schemas.openxmlformats.org/wordprocessingml/2006/main")
$ns.AddNamespace("w14", "http://schemas.microsoft.com/office/word/2010/wordml")
$nsUri = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"

$body = $xml.SelectSingleNode("//w:body", $ns)
$paras = @($xml.SelectNodes("//w:p", $ns))

# === SECTION 3: Replace body paragraphs with enhanced content ===
# Body paragraphs are at odd indices (subsequent after heading)

# P106: （一）用户模块 -> body at P107
# Enhanced: add more detail about registration with role, login with role-redirect, session management
$p107 = $paras[107]
$texts107 = $p107.SelectNodes(".//w:t", $ns)
$text107 = ($texts107 | ForEach-Object { $_.InnerText }) -join ""
Write-Host "P107 current text: $($text107.Substring(0, [Math]::Min(50, $text107.Length)))"

# P108: （二）店铺管理模块（卖家端） -> body at P109
$p109 = $paras[109]
$texts109 = $p109.SelectNodes(".//w:t", $ns)
$text109 = ($texts109 | ForEach-Object { $_.InnerText }) -join ""
Write-Host "P109 current text: $($text109.Substring(0, [Math]::Min(50, $text109.Length)))"

# P110: （三）菜品商品模块（卖家端） -> body at P111
$p111 = $paras[111]
$texts111 = $p111.SelectNodes(".//w:t", $ns)
$text111 = ($texts111 | ForEach-Object { $_.InnerText }) -join ""
Write-Host "P111 current text: $($text111.Substring(0, [Math]::Min(50, $text111.Length)))"

Write-Host "`nFound all target paragraphs"
