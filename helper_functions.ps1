function CreateBodyParaXml([string]$text) {
    $ns = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
    $escaped = [System.Security.SecurityElement]::Escape($text)
    return @"
<w:p xmlns:w="$ns">
  <w:pPr>
    <w:spacing w:line="360" w:lineRule="auto" />
    <w:ind w:firstLine="420" />
    <w:jc w:val="both" />
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:eastAsia="宋体" />
      <w:sz w:val="24" />
      <w:szCs w:val="24" />
    </w:rPr>
  </w:pPr>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:eastAsia="宋体" />
      <w:sz w:val="24" />
      <w:szCs w:val="24" />
    </w:rPr>
    <w:t>$escaped</w:t>
  </w:r>
</w:p>
"@
}

function CreateSubHeadingPara([xml]$docXml, $nsMan, [string]$text, [int]$bookmarkId) {
    $nsUri = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
    
    $p = $docXml.CreateElement("p", $nsUri)
    $pPr = $docXml.CreateElement("pPr", $nsUri)
    $pStyle = $docXml.CreateElement("pStyle", $nsUri)
    $pStyle.SetAttribute("val", $nsUri, "4")
    $pPr.AppendChild($pStyle) | Out-Null
    $spacing = $docXml.CreateElement("spacing", $nsUri)
    $spacing.SetAttribute("line", $nsUri, "360")
    $spacing.SetAttribute("lineRule", $nsUri, "auto")
    $pPr.AppendChild($spacing) | Out-Null
    $rPr1 = $docXml.CreateElement("rPr", $nsUri)
    $rFonts1 = $docXml.CreateElement("rFonts", $nsUri)
    $rFonts1.SetAttribute("ascii", $nsUri, "Times New Roman")
    $rFonts1.SetAttribute("hAnsi", $nsUri, "Times New Roman")
    $rFonts1.SetAttribute("eastAsia", $nsUri, "宋体")
    $rPr1.AppendChild($rFonts1) | Out-Null
    $b1 = $docXml.CreateElement("b", $nsUri)
    $rPr1.AppendChild($b1) | Out-Null
    $sz1 = $docXml.CreateElement("sz", $nsUri)
    $sz1.SetAttribute("val", $nsUri, "28")
    $rPr1.AppendChild($sz1) | Out-Null
    $szCs1 = $docXml.CreateElement("szCs", $nsUri)
    $szCs1.SetAttribute("val", $nsUri, "28")
    $rPr1.AppendChild($szCs1) | Out-Null
    $pPr.AppendChild($rPr1) | Out-Null
    $p.AppendChild($pPr) | Out-Null
    
    $bmStart = $docXml.CreateElement("bookmarkStart", $nsUri)
    $bmStart.SetAttribute("id", $nsUri, $bookmarkId.ToString())
    $bmStart.SetAttribute("name", $nsUri, "_Toc" + $bookmarkId.ToString())
    $p.AppendChild($bmStart) | Out-Null
    
    $r = $docXml.CreateElement("r", $nsUri)
    $rPr2 = $docXml.CreateElement("rPr", $nsUri)
    $rFonts2 = $docXml.CreateElement("rFonts", $nsUri)
    $rFonts2.SetAttribute("ascii", $nsUri, "Times New Roman")
    $rFonts2.SetAttribute("hAnsi", $nsUri, "Times New Roman")
    $rFonts2.SetAttribute("eastAsia", $nsUri, "宋体")
    $rPr2.AppendChild($rFonts2) | Out-Null
    $b2 = $docXml.CreateElement("b", $nsUri)
    $rPr2.AppendChild($b2) | Out-Null
    $sz2 = $docXml.CreateElement("sz", $nsUri)
    $sz2.SetAttribute("val", $nsUri, "28")
    $rPr2.AppendChild($sz2) | Out-Null
    $szCs2 = $docXml.CreateElement("szCs", $nsUri)
    $szCs2.SetAttribute("val", $nsUri, "28")
    $rPr2.AppendChild($szCs2) | Out-Null
    $r.AppendChild($rPr2) | Out-Null
    $t = $docXml.CreateElement("t", $nsUri)
    $t.InnerText = $text
    $r.AppendChild($t) | Out-Null
    $p.AppendChild($r) | Out-Null
    
    $bmEnd = $docXml.CreateElement("bookmarkEnd", $nsUri)
    $bmEnd.SetAttribute("id", $nsUri, $bookmarkId.ToString())
    $p.AppendChild($bmEnd) | Out-Null
    
    return $p
}

function ReplaceParaText([xml]$docXml, $nsMan, $para, [string]$newText) {
    # Remove all existing w:r elements
    $runs = $para.SelectNodes("w:r", $nsMan)
    foreach ($run in $runs) {
        [void]$para.RemoveChild($run)
    }
    
    # Create a new run with the text
    $nsUri = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
    $r = $docXml.CreateElement("r", $nsUri)
    $rPr = $docXml.CreateElement("rPr", $nsUri)
    $rFonts = $docXml.CreateElement("rFonts", $nsUri)
    $rFonts.SetAttribute("ascii", $nsUri, "Times New Roman")
    $rFonts.SetAttribute("hAnsi", $nsUri, "Times New Roman")
    $rFonts.SetAttribute("eastAsia", $nsUri, "宋体")
    $rPr.AppendChild($rFonts) | Out-Null
    $sz = $docXml.CreateElement("sz", $nsUri)
    $sz.SetAttribute("val", $nsUri, "24")
    $rPr.AppendChild($sz) | Out-Null
    $szCs = $docXml.CreateElement("szCs", $nsUri)
    $szCs.SetAttribute("val", $nsUri, "24")
    $rPr.AppendChild($szCs) | Out-Null
    $r.AppendChild($rPr) | Out-Null
    $t = $docXml.CreateElement("t", $nsUri)
    $t.InnerText = $newText
    $r.AppendChild($t) | Out-Null
    $para.AppendChild($r) | Out-Null
}

Write-Host "Helper functions defined"
