# Convierte modelos/*.rbxmx en src/Moldes.lua. Ejecutar desde la carpeta del proyecto cada vez que cambie un modelo:
#   powershell -ExecutionPolicy Bypass -File herramientas\GenerarMoldes.ps1
$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture
$base = Split-Path $PSScriptRoot -Parent
$sb = New-Object Text.StringBuilder
[void]$sb.Append("-- Generado por herramientas/GenerarMoldes.ps1 desde modelos/*.rbxmx. No editar a mano.`n")
[void]$sb.Append("-- Cada pieza: { grupo, nombre, tamano, posicion y giro (12 numeros), color, forma }`nreturn {`n")
function Format-Num($s) { ([math]::Round([double]::Parse($s, $inv), 4)).ToString('0.####', $inv) }
foreach ($n in 'Obrera', 'Soldado', 'Supermajor', 'Reina') {
  [xml]$x = [IO.File]::ReadAllText("$base\modelos\$n.rbxmx")
  [void]$sb.Append("`t$n = {`n")
  foreach ($p in $x.SelectNodes("//Item[@class='Part']")) {
    $pr = $p.Properties
    $nombre = $pr.SelectSingleNode("string[@name='Name']").InnerText
    $grupo = $p.ParentNode.Properties.SelectSingleNode("string[@name='Name']").InnerText
    # en el Supermajor dos piezas de la cabeza quedaron dentro de una pata
    if ($grupo -like 'Pata*' -and $nombre -notin 'Femur', 'Tibia', 'Rodilla', 'Tarso') { $grupo = 'Cabeza' }
    $t = $pr.SelectSingleNode("Vector3[@name='size']")
    $c = $pr.SelectSingleNode("CoordinateFrame[@name='CFrame']")
    $cf = foreach ($e in 'X', 'Y', 'Z', 'R00', 'R01', 'R02', 'R10', 'R11', 'R12', 'R20', 'R21', 'R22') { Format-Num $c.$e }
    $color = [uint32]::Parse($pr.SelectSingleNode("Color3uint8").InnerText) -band 0xFFFFFF
    $f = $pr.SelectSingleNode("token[@name='shape']")
    $forma = if ($f) { $f.InnerText } else { '1' }
    [void]$sb.Append("`t`t{ `"$grupo`", `"$nombre`", Vector3.new($(Format-Num $t.X), $(Format-Num $t.Y), $(Format-Num $t.Z)), CFrame.new($($cf -join ', ')), 0x$($color.ToString('X6')), $forma },`n")
  }
  [void]$sb.Append("`t},`n")
}
[void]$sb.Append("}`n")
[IO.File]::WriteAllText("$base\src\Moldes.lua", $sb.ToString(), (New-Object Text.UTF8Encoding $false))
"Moldes.lua: $($sb.Length) caracteres"
