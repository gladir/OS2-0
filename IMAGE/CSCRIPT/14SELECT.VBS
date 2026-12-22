Rem 14SELECT.VBS - Apports du portage pour OS2-Zero : Select Case, And/Or,
Rem ^, Mod, objet Err, commentaires en fin de ligne et suite de ligne _

Option Explicit
Dim note, i, total, message, x

For Each note In Array(45, 68, 77, 92)
    Select Case note
        Case Is >= 90 : message = "excellent"
        Case 75 To 89 : message = "tres bien"
        Case 60, 65, 68 : message = "passable"
        Case Else : message = "a reprendre"
    End Select
    WScript.Echo "Note " & note & " : " & message
Next

total = 0
For i = 1 To 10
    If i Mod 2 = 0 And i > 4 Then total = total + i ^ 2 ' pairs de 6 a 10
Next
WScript.Echo "Somme des carres pairs > 4 : " & total

message = "Les booleens sont " & (1 < 2) & " et " & _
          (Not True) & "."
WScript.Echo message

On Error Resume Next
x = 10 / 0
If Err.Number <> 0 Then WScript.Echo "Erreur " & Err.Number & " : " & Err.Description
Err.Clear
On Error GoTo 0

WScript.Echo "Racine de 2 = " & 2 ^ 0.5 & ", &HFF = " & &HFF
WScript.Quit 0
