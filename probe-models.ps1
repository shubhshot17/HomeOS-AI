$lines = Get-Content d:\projects\HomeOS-AI\.env.local
$key = ($lines | Where-Object { $_ -match '^GEMINI_API_KEY=' } | Select-Object -First 1).Substring('GEMINI_API_KEY='.Length).Trim()

$models = @('gemini-2.5-flash', 'gemini-2.5-flash-lite', 'gemini-flash-latest', 'gemini-flash-lite-latest', 'gemini-2.5-pro')
foreach ($m in $models) {
  $uri = "https://generativelanguage.googleapis.com/v1beta/models/$($m):generateContent?key=$key"
  $body = @{ contents = @(@{ parts = @(@{ text = 'Reply with exactly: OK' }) }) } | ConvertTo-Json -Depth 6
  try {
    $r = Invoke-RestMethod -Uri $uri -Method POST -ContentType 'application/json' -Body $body -TimeoutSec 60
    $txt = $r.candidates[0].content.parts[0].text
    Write-Output "[$m] SUCCESS -> $txt"
  }
  catch {
    $code = $_.Exception.Response.StatusCode.value__
    $sr = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
    $b = $sr.ReadToEnd()
    $msg = ''
    try { $msg = ($b | ConvertFrom-Json).error.message } catch { $msg = $b }
    Write-Output "[$m] HTTP $code -> $msg"
  }
}
