# Builds the forum versions of the announcement from docs/announcement.md:
#   docs/announcement.html        Open it in a browser, copy the post and paste it into a rich text forum editor
#   docs/announcement.bbcode.txt  Paste it into a BBCode forum editor
#
# It converts only the Markdown that announcement.md uses: the "# " title, "## " headings, paragraphs, - and 1. lists,
# images on their own line, ---, and inline links, `code`, **bold** and *italic*. The title isn't part of the post, it
# goes in the forum's title field: the HTML shows it above the post, the BBCode leaves it out. `code` becomes "quoted
# text" in BBCode when it has a space, (a log line), and plain text when it doesn't, (a file name).
#
# Run it after changing announcement.md:
#   powershell -ExecutionPolicy Bypass -File tools/make-announcement.ps1

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root 'docs/announcement.md'
$htmlTarget = Join-Path $root 'docs/announcement.html'
$bbTarget = Join-Path $root 'docs/announcement.bbcode.txt'
$utf8 = New-Object System.Text.UTF8Encoding $false

function ConvertTo-Html([string]$text) {
	return $text.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;')
}

# Inline Markdown. Code spans are cut out first, so nothing inside them is converted.
function Convert-Inline([string]$text, [bool]$html) {
	# Each code span becomes a private use character followed by its number
	$mark = [string][char]0xE000
	$codes = New-Object System.Collections.Generic.List[string]
	$found = [regex]::Matches($text, '`([^`]+)`')
	for ($i = $found.Count - 1; $i -ge 0; $i--) {
		$m = $found[$i]
		$text = $text.Substring(0, $m.Index) + $mark + $i + $mark + $text.Substring($m.Index + $m.Length)
	}
	foreach ($m in $found) { $codes.Add($m.Groups[1].Value) }
	if ($html) { $text = ConvertTo-Html $text }
	if ($html) {
		$text = [regex]::Replace($text, '!\[([^\]]*)\]\(([^)]+)\)', '<img src="$2" alt="$1">')
		$text = [regex]::Replace($text, '\[([^\]]+)\]\(([^)]+)\)', '<a href="$2">$1</a>')
		$text = [regex]::Replace($text, '\*\*([^*]+)\*\*', '<b>$1</b>')
		$text = [regex]::Replace($text, '\*([^*]+)\*', '<i>$1</i>')
	} else {
		$text = [regex]::Replace($text, '!\[([^\]]*)\]\(([^)]+)\)', '[img]$2[/img]')
		$text = [regex]::Replace($text, '\[([^\]]+)\]\(([^)]+)\)', '[url=$2]$1[/url]')
		$text = [regex]::Replace($text, '\*\*([^*]+)\*\*', '[b]$1[/b]')
		$text = [regex]::Replace($text, '\*([^*]+)\*', '[i]$1[/i]')
	}
	for ($i = 0; $i -lt $codes.Count; $i++) {
		$code = $codes[$i]
		if ($html) { $code = '<code>' + (ConvertTo-Html $code) + '</code>' }
		elseif ($code.Contains(' ')) { $code = '"' + $code + '"' }
		$text = $text.Replace($mark + $i + $mark, $code)
	}
	return $text
}

$lines = [System.IO.File]::ReadAllLines($source, $utf8)

# Blocks: a run of lines without an empty line between them
$blocks = New-Object System.Collections.Generic.List[object]
$current = New-Object System.Collections.Generic.List[string]
foreach ($line in $lines) {
	if ($line.Trim() -eq '') {
		if ($current.Count -gt 0) { $blocks.Add($current); $current = New-Object System.Collections.Generic.List[string] }
	} else {
		$current.Add($line)
	}
}
if ($current.Count -gt 0) { $blocks.Add($current) }

$title = ''
$html = New-Object System.Collections.Generic.List[string]
$bb = New-Object System.Collections.Generic.List[string]

foreach ($block in $blocks) {
	$first = $block[0]
	if ($first -match '^# (.+)$') {
		$title = $Matches[1]
	} elseif ($first -match '^## (.+)$') {
		$html.Add('<h2>' + (Convert-Inline $Matches[1] $true) + '</h2>')
		$bb.Add('[size=5][b]' + (Convert-Inline $Matches[1] $false) + '[/b][/size]')
	} elseif ($first -eq '---') {
		$html.Add('<hr>')
	} elseif ($first -match '^(-|\d+\.) ') {
		$ordered = $first -match '^\d+\. '
		$htmlList = @($(if ($ordered) { '<ol>' } else { '<ul>' }))
		$bbList = @($(if ($ordered) { '[list=1]' } else { '[list]' }))
		foreach ($item in $block) {
			$text = $item -replace '^(-|\d+\.) ', ''
			$htmlList += '<li>' + (Convert-Inline $text $true) + '</li>'
			$bbList += '[*]' + (Convert-Inline $text $false)
		}
		$htmlList += $(if ($ordered) { '</ol>' } else { '</ul>' })
		$bbList += '[/list]'
		$html.Add($htmlList -join "`n")
		$bb.Add($bbList -join "`n")
	} else {
		$html.Add('<p>' + (($block | ForEach-Object { Convert-Inline $_ $true }) -join "<br>`n") + '</p>')
		$bb.Add(($block | ForEach-Object { Convert-Inline $_ $false }) -join "`n")
	}
}

$head = @"
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Battle Sense forum post</title>
<style>
  body { font-family: Arial, sans-serif; font-size: 15px; line-height: 1.5; max-width: 820px; margin: 24px auto; padding: 0 16px; color: #000; background: #fff; }
  .note { background: #fff6d6; border: 1px solid #e0c060; padding: 10px 14px; margin-bottom: 28px; font-size: 13px; }
  img { max-width: 100%; }
</style>
</head>
<body>

<div class="note">
<b>How to use:</b> the title line below goes in the forum's title field. Click <button id="copy">Copy post</button> and paste into the forum editor: headings, bold, lists, links and images come along. The button copies only the post, so nothing of this page, (like the border of this box), comes along. The images load from GitHub, so they must be pushed to the main branch before posting.
<span id="copied"></span>
</div>

<p><b>Title:</b> $(ConvertTo-Html $title)</p>

<hr>

<div id="post">
"@

# Copies the post's HTML, without the page's styles. Selecting the post by hand can catch the note's box, and a forum
# editor then pastes the whole post inside a box with its border.
$tail = @'
</div>

<script>
document.getElementById('copy').addEventListener('click', async () => {
	const post = document.getElementById('post');
	const status = document.getElementById('copied');
	try {
		await navigator.clipboard.write([new ClipboardItem({
			'text/html': new Blob([post.innerHTML], { type: 'text/html' }),
			'text/plain': new Blob([post.innerText], { type: 'text/plain' }),
		})]);
	} catch (e) {
		// Without the clipboard API, (some browsers on file:// pages), copy a selection of the post instead
		const range = document.createRange();
		range.selectNodeContents(post);
		const selection = window.getSelection();
		selection.removeAllRanges();
		selection.addRange(range);
		document.execCommand('copy');
		selection.removeAllRanges();
	}
	status.textContent = ' Copied.';
});
</script>

</body>
</html>
'@

$htmlText = $head + "`n" + ($html -join "`n`n") + "`n" + $tail + "`n"
[System.IO.File]::WriteAllText($htmlTarget, $htmlText, $utf8)
[System.IO.File]::WriteAllText($bbTarget, ($bb -join "`n`n") + "`n", $utf8)
Write-Host "Wrote $htmlTarget and $bbTarget"
