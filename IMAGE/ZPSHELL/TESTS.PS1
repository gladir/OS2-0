# TESTS.PS1 - essais de Zero PowerSheller (ZPSHELL /TEST : sortie copiee sur COM1)
# Chaque essai affiche OK ou ECHEC ; le compte final donne le code de sortie.

$script:ok = 0
$script:ko = 0
function Verifie([string]$nom, $obtenu, $attendu) {
    if ("$obtenu" -eq "$attendu") { $script:ok++; "OK     $nom" }
    else { $script:ko++; "ECHEC  $nom : obtenu [$obtenu], attendu [$attendu]" }
}

"--- Langage ---"
$x = 6
Verifie 'variables et chaines' "x=$x, $($x * 7)" 'x=6, 42'
Verifie 'conversion [int]' ([int]'41' + 1) 42
Verifie 'tableau' (@(3, 1, 2) | Sort-Object) '1 2 3'
$h = @{ a = 1; b = 'deux' }
Verifie 'table de hachage' $h.b 'deux'
Verifie 'operateur -f' ('{0:D3}-{1}' -f 7, 'x') '007-x'
Verifie '-replace' ('OS2-Zero' -replace 'Zero', '0') 'OS2-0'
Verifie '-split / -join' (('a,b,c' -split ',') -join '+') 'a+b+c'
Verifie '-like / -match' (('abc' -like 'a*') -and ('abc' -match '^a.c$')) 'True'
Verifie 'intervalle' ((1..5 | Measure-Object -Sum).Sum) 15
function Fact([int]$n) { if ($n -le 1) { 1 } else { $n * (Fact ($n - 1)) } }
Verifie 'fonction recursive' (Fact 10) 3628800
$r = try { throw 'boum' } catch { "attrape $_" } finally { }
Verifie 'try/catch' $r 'attrape boum'
$s = switch (3) { 1 { 'un' } 3 { 'trois' } default { 'autre' } }
Verifie 'switch' $s 'trois'
$t = foreach ($i in 1..4) { if ($i -eq 2) { continue }; $i }
Verifie 'foreach/continue' $t '1 3 4'
Verifie '[math]' ([math]::Sqrt(144)) 12
Verifie 'methodes de chaine' ('bonjour'.ToUpper().Substring(0, 3)) 'BON'
$o = [pscustomobject]@{ Nom = 'Zero'; Valeur = 3 }
Verifie 'pscustomobject' $o.Nom 'Zero'
Verifie 'date' ((Get-Date -Year 2026 -Month 3 -Day 14).ToString('yyyy-MM-dd')) '2026-03-14'
Verifie 'scriptblock' (& { param($a) $a * 2 } 21) 42

"--- Tube d'objets ---"
$n = (Get-ChildItem C:\ -File | Where-Object Length -gt 100000 | Sort-Object Length -Descending | Select-Object -First 3).Count
Verifie 'Get-ChildItem | Where | Sort | Select' $n 3
Verifie 'ForEach-Object' ((1..3 | ForEach-Object { $_ * 10 }) -join ',') '10,20,30'
Verifie 'Group-Object' ((1..6 | Group-Object { $_ % 2 }).Count) 2
Get-ChildItem C:\*.SYS | Select-Object -First 3 | Format-Table Name, Length

"--- Fichiers ---"
Set-Content C:\ZPSTEST.TXT -Value 'abc' -NoNewline
Verifie 'SHA256' (Get-FileHash C:\ZPSTEST.TXT).Hash 'BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD'
Verifie 'SHA1' (Get-FileHash C:\ZPSTEST.TXT -Algorithm SHA1).Hash 'A9993E364706816ABA3E25717850C26C9CD0D89D'
Verifie 'MD5' (Get-FileHash C:\ZPSTEST.TXT -Algorithm MD5).Hash '900150983CD24FB0D6963F7D28E17F72'
Set-Content C:\ZPSTEST.TXT ((1..200 | ForEach-Object { "ligne $_ du fichier d'essai" }) -join "`n")
Add-Content C:\ZPSTEST.TXT 'fin'
Verifie 'Get-Content -Tail' (Get-Content C:\ZPSTEST.TXT -Tail 1) 'fin'
Verifie 'Select-String' ((Select-String -Path C:\ZPSTEST.TXT -Pattern 'ligne 1\d\d ').Count) 100
Compress-Archive -Path C:\ZPSTEST.TXT -DestinationPath C:\ZPSTEST.ZIP -Force
Expand-Archive C:\ZPSTEST.ZIP -DestinationPath C:\ZPSTMP -Force
Verifie 'ZIP aller-retour' ((Get-FileHash C:\ZPSTMP\ZPSTEST.TXT).Hash -eq (Get-FileHash C:\ZPSTEST.TXT).Hash) 'True'
Verifie 'ZIP compresse' ((Get-Item C:\ZPSTEST.ZIP).Length -lt (Get-Item C:\ZPSTEST.TXT).Length) 'True'
Set-Content C:\ZPSTMP\U16.TXT 'Hello' -Encoding Unicode -NoNewline
Verifie 'UTF-16 (octets)' (Get-Item C:\ZPSTMP\U16.TXT).Length 12
Verifie 'UTF-16 (texte)' (Get-Content C:\ZPSTMP\U16.TXT) 'Hello'
Remove-Item C:\ZPSTMP -Recurse
Remove-Item C:\ZPSTEST.ZIP
Verifie 'Test-Path' (Test-Path C:\ZPSTMP) 'False'

"--- Conversions ---"
$j = @{ nom = 'OS2-Zero'; liste = 1, 2, 3 } | ConvertTo-Json -Compress | ConvertFrom-Json
Verifie 'JSON aller-retour' ($j.liste -join '') '123'
$c = "n,v`n1,un`n2,deux" | ConvertFrom-Csv
Verifie 'CSV' $c[1].v 'deux'
Verifie 'Out-String' ((1, 2 | Out-String).Trim()) "1`n2"

"--- Programmes externes ---"
"zebre`nalpha`nmilieu" | Out-File C:\ZPSTEST.TXT
$e = (CMD.EXE /C TYPE C:\ZPSTEST.TXT | SORT.EXE) -join ' '
Verifie 'tube vers SORT.EXE' $e 'alpha milieu zebre'
CMD.EXE /C VER > C:\ZPSVER.TXT
Verifie 'redirection >' ((Get-Content C:\ZPSVER.TXT -Raw).Length -gt 0) 'True'
Remove-Item C:\ZPSVER.TXT, C:\ZPSTEST.TXT

"--- Systeme ---"
Verifie 'Get-Process' ((Get-Process).Count -gt 2) 'True'
Verifie 'Get-PSDrive C' ((Get-PSDrive C).Name) 'C'
Get-ComputerInfo | Select-Object OsName, CsName, OsTotalVisibleMemorySize | Format-List
$PSVersionTable

"--- Reseau (serveur HTTP de l'hote 10.0.2.2:8765) ---"
$ip = Get-NetIPAddress | Select-Object -First 1
"Adresse IP : $($ip.IPAddress)/$($ip.PrefixLength)"
$w = Invoke-WebRequest http://10.0.2.2:8765/index.html
Verifie 'Invoke-WebRequest' $w.StatusCode 200
Verifie 'liens de la page' ($w.Links[0].href) '/x'
$d = Invoke-RestMethod http://10.0.2.2:8765/donnees.json
Verifie 'Invoke-RestMethod (JSON)' "$($d.nom) $($d.version)" 'OS2-Zero 4'
Verifie 'Test-NetConnection' ((Test-NetConnection 10.0.2.2 -Port 8765).TcpTestSucceeded) 'True'

""
"RESULTAT : $($script:ok) reussis, $($script:ko) echecs"
exit $script:ko
