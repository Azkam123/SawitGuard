Add-Type -AssemblyName System.IO.Compression.FileSystem

function Extract-DocxText($filePath, $outputPath) {
    $zip = [System.IO.Compression.ZipFile]::OpenRead($filePath)
    $entry = $zip.GetEntry('word/document.xml')
    $stream = $entry.Open()
    $reader = New-Object System.IO.StreamReader($stream)
    $xmlContent = $reader.ReadToEnd()
    $reader.Close()
    $stream.Close()
    $zip.Dispose()

    $xml = [xml]$xmlContent
    $ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
    $ns.AddNamespace('w', 'http://schemas.openxmlformats.org/wordprocessingml/2006/main')
    
    $paragraphs = $xml.SelectNodes('//w:p', $ns)
    $lines = @()
    foreach ($p in $paragraphs) {
        $lines += $p.InnerText
    }
    $text = $lines -join "`r`n"
    [System.IO.File]::WriteAllText($outputPath, $text, [System.Text.Encoding]::UTF8)
}

Extract-DocxText 'C:\SawitGuard IoT\Analisis Gap Skripsi IoT Sawit.docx' 'C:\SawitGuard IoT\extracted_analisis_gap.txt'
Extract-DocxText 'C:\SawitGuard IoT\Blueprint Aplikasi Mobile (Flutter & Firebase).md.docx' 'C:\SawitGuard IoT\extracted_blueprint.txt'
Write-Output "Extraction complete."
