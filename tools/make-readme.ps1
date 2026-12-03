# Builds BattleSense/readme-BattleSense.html, the readme the installer offers to open, from README.md.
#
# It converts only the Markdown that README.md uses: headings, paragraphs, - and 1. lists, tables, fenced code blocks,
# images on their own line, and inline links, images, `code`, **bold** and *italic*. Headings get the ids GitHub gives
# them, so the links in the components table work. Images and links into the repository, (docs/images/...), point to
# GitHub, so the screenshots don't have to be in the release zip.
#
# Run it after changing README.md, before making a release:
#   powershell -ExecutionPolicy Bypass -File tools/make-readme.ps1

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root 'README.md'
$target = Join-Path $root 'BattleSense/readme-BattleSense.html'
$repoRaw = 'https://raw.githubusercontent.com/JasZy/BattleSense/main/'
$repoBlob = 'https://github.com/JasZy/BattleSense/blob/main/'

function Get-RepoUrl([string]$url, [bool]$image) {
	if ($url -match '^(https?:|mailto:|#)') { return $url }
	if ($image -or $url -match '\.(jpg|jpeg|png|gif)$') { return $repoRaw + $url }
	return $repoBlob + $url
}

function ConvertTo-Html([string]$text) {
	return $text.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;')
}

# Inline Markdown. Code spans are cut out first, so nothing inside them is converted.
function Convert-Inline([string]$text) {
	$parts = $text -split '`'
	$out = New-Object System.Text.StringBuilder
	for ($i = 0; $i -lt $parts.Length; $i++) {
		$part = ConvertTo-Html $parts[$i]
		if ($i % 2 -eq 1) {
			[void]$out.Append("<code>$part</code>")
			continue
		}
		$part = [regex]::Replace($part, '!\[([^\]]*)\]\(([^)]+)\)', {
			param($m) '<img src="' + (Get-RepoUrl $m.Groups[2].Value $true) + '" alt="' + $m.Groups[1].Value + '">'
		})
		$part = [regex]::Replace($part, '\[([^\]]+)\]\(([^)]+)\)', {
			param($m) '<a href="' + (Get-RepoUrl $m.Groups[2].Value $false) + '">' + $m.Groups[1].Value + '</a>'
		})
		$part = [regex]::Replace($part, '\*\*(.+?)\*\*', '<strong>$1</strong>')
		$part = [regex]::Replace($part, '(?<![\w*])\*([^*\s][^*]*?)\*(?![\w*])', '<em>$1</em>')
		[void]$out.Append($part)
	}
	return $out.ToString()
}

# The id GitHub gives a heading: lower case, punctuation dropped, spaces turned into hyphens.
function Get-HeadingId([string]$text) {
	$id = $text.ToLowerInvariant() -replace '`', ''
	$id = [regex]::Replace($id, '[^\w\- ]', '')
	return $id.Replace(' ', '-')
}

$lines = [System.IO.File]::ReadAllLines($source, [System.Text.Encoding]::UTF8)
$html = New-Object System.Collections.Generic.List[string]
$paragraph = New-Object System.Collections.Generic.List[string]
$list = $null
$title = 'Battle Sense'

function Close-Paragraph {
	if ($paragraph.Count -gt 0) {
		$html.Add('<p>' + (Convert-Inline ($paragraph -join ' ')) + '</p>')
		$paragraph.Clear()
	}
}

function Close-List {
	if ($script:list) {
		$html.Add("</$script:list>")
		$script:list = $null
	}
}

$i = 0
while ($i -lt $lines.Length) {
	$line = $lines[$i]

	if ($line -match '^```') {
		Close-Paragraph; Close-List
		$code = New-Object System.Collections.Generic.List[string]
		$i++
		while ($i -lt $lines.Length -and $lines[$i] -notmatch '^```') {
			$code.Add((ConvertTo-Html $lines[$i]))
			$i++
		}
		$html.Add('<pre>' + ($code -join "`r`n") + '</pre>')
		$i++
		continue
	}

	if ($line -match '^(#{1,6}) +(.*)$') {
		Close-Paragraph; Close-List
		$level = $Matches[1].Length
		$text = $Matches[2]
		if ($level -eq 1) { $title = $text }
		$html.Add("<h$level id=""$(Get-HeadingId $text)"">$(Convert-Inline $text)</h$level>")
		$i++
		continue
	}

	if ($line -match '^\|') {
		Close-Paragraph; Close-List
		$html.Add('<table>')
		$header = $true
		while ($i -lt $lines.Length -and $lines[$i] -match '^\|') {
			$row = $lines[$i].Trim()
			$i++
			if ($row -match '^\|[\s|:-]+\|$') { continue }
			$cells = $row.Trim('|') -split '\|'
			$tag = if ($header) { 'th' } else { 'td' }
			$html.Add('<tr>' + (($cells | ForEach-Object { "<$tag>$(Convert-Inline $_.Trim())</$tag>" }) -join '') + '</tr>')
			$header = $false
		}
		$html.Add('</table>')
		continue
	}

	if ($line -match '^(-|\d+\.) +(.*)$') {
		Close-Paragraph
		$kind = if ($Matches[1] -eq '-') { 'ul' } else { 'ol' }
		if ($list -ne $kind) {
			Close-List
			$html.Add("<$kind>")
			$list = $kind
		}
		$html.Add('<li>' + (Convert-Inline $Matches[2]) + '</li>')
		$i++
		continue
	}

	if ($line.Trim() -eq '') {
		Close-Paragraph; Close-List
		$i++
		continue
	}

	Close-List
	$paragraph.Add($line.Trim())
	$i++
}
Close-Paragraph; Close-List

$page = @"
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>$(ConvertTo-Html $title)</title>
<style>
	body { font-family: Segoe UI, Arial, sans-serif; font-size: 15px; line-height: 1.55; max-width: 900px; margin: 24px auto; padding: 0 20px; color: #1f2328; background: #fff; }
	h1, h2 { border-bottom: 1px solid #d8dee4; padding-bottom: 6px; }
	h2 { margin-top: 36px; }
	h3 { margin-top: 28px; }
	img { max-width: 100%; border: 1px solid #d8dee4; }
	table { border-collapse: collapse; margin: 12px 0; }
	th, td { border: 1px solid #d0d7de; padding: 6px 12px; text-align: left; vertical-align: top; }
	th { background: #f6f8fa; }
	code { background: #eff1f3; padding: 1px 5px; border-radius: 4px; font-size: 90%; }
	pre { background: #f6f8fa; padding: 12px 16px; overflow-x: auto; font-size: 13px; }
	a { color: #0969da; }
</style>
</head>
<body>
$($html -join "`r`n")
</body>
</html>
"@

[System.IO.File]::WriteAllText($target, $page.Replace("`r`n", "`n").Replace("`n", "`r`n"), (New-Object System.Text.UTF8Encoding $false))
Write-Host "Wrote $target"
