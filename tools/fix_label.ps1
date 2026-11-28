$p = Join-Path (Split-Path $PSScriptRoot -Parent) 'android\app\src\main\AndroidManifest.xml'
if (Test-Path $p) {
  $c = [IO.File]::ReadAllText($p)
  $c = $c -replace 'android:label="[^"]*"', 'android:label="MMA Coach"'
  [IO.File]::WriteAllText($p, $c)
}
