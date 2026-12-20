# build_cheats.ps1 - generates cheats/ULJM05957.ini for Valkyria Chronicles 3 EXTRA EDITION (PPSSPP).
#
# The right-stick camera is a small MIPS (Allegrex) routine placed in unused RAM at 0x08800100.
# It is hooked into the game's camera update (the call to the stick routine at 0x08891F20 / 0x08892084)
# and runs once per camera update (30 times per second). This script contains a tiny two-pass
# assembler for the handful of instructions needed, so the cheat code can be rebuilt and audited.
#
# Usage (PowerShell 5.1 or 7):   ./tools/build_cheats.ps1
# Output: cheats/ULJM05957.ini (overwritten)

param(
  [int[]]$Sensitivities = @(50, 75, 100, 125, 150, 200),  # percent; one complete cheat per level
  [int]$DefaultSensitivity = 100,                           # enabled by default
  [double]$BaseYawDegPerSec = 200,                          # turn speed at 100 % (full stick)
  [double]$BasePitchDegPerSec = 80,                         # tilt speed at 100 % (full stick)
  [double]$SmoothingSeconds = 0.05,                         # ease-in / ease-out time constant
  [string]$OutFile = (Join-Path $PSScriptRoot '..\cheats\ULJM05957.ini')
)

$CameraUpdatesPerSecond = 30.0
$UnitsPerDegree = 65536.0 / 360.0

function Build-CameraCode([double]$MaxYaw, [double]$MaxPitch, [double]$Alpha) {
$Regs = @{zero=0;at=1;v0=2;v1=3;a0=4;a1=5;a2=6;a3=7;t0=8;t1=9;t2=10;t3=11;t4=12;t5=13;t6=14;t7=15;s0=16;sp=29;ra=31}
  function F([string]$f) { [int]$f.Substring(1) }
  function Rg([string]$regname) { $Regs[$regname] }
  function I16([int]$v) { $v -band 0xFFFF }

  $CAVE = 0x08800100   # code cave
  $DATA = 0x08800400   # data / parameters
  $ORIG = 0x08837DD4   # original stick-normalisation routine, still called first

  # --- Program: one instruction per line, "label:" for labels ---
  $prog = @'
  stubA:
   lui t0, 0x0880
   lw t1, 0x430(t0)
   addiu t1, t1, 1
   j common
   sw t1, 0x430(t0)
  stubB:
   lui t0, 0x0880
   lw t1, 0x434(t0)
   addiu t1, t1, 1
   j common
   sw t1, 0x434(t0)
  common:
   addiu sp, sp, -16
   sw ra, 0(sp)
   jal ORIG
   nop
   sw v0, 4(sp)
   sw v1, 8(sp)
   swc1 f0, 12(sp)
   lui t0, 0x0880
   lui t2, 0x08D4
   lbu t3, 0x2F32(t2)
   lbu t4, 0x2F33(t2)
   addiu t3, t3, -128
   addiu t4, t4, -128
   subu t4, zero, t4
   mtc1 t3, f4
   cvt.s.w f4, f4
   mtc1 t4, f5
   cvt.s.w f5, f5
   lwc1 f6, 0x428(t0)
   mul.s f4, f4, f6
   mul.s f5, f5, f6
   mul.s f7, f4, f4
   mul.s f8, f5, f5
   add.s f7, f7, f8
   sqrt.s f7, f7
   lwc1 f8, 0x408(t0)
   mtc1 zero, f9
   mov.s f10, f9
   c.le.s f7, f8
   nop
   bc1t smooth
   nop
   sub.s f11, f7, f8
   lwc1 f12, 0x40C(t0)
   mul.s f11, f11, f12
   lwc1 f12, 0x42C(t0)
   c.lt.s f12, f11
   nop
   bc1f nocl
   nop
   mov.s f11, f12
  nocl:
   mul.s f11, f11, f11
   div.s f11, f11, f7
   mul.s f9, f4, f11
   mul.s f10, f5, f11
  smooth:
   lwc1 f12, 0x400(t0)
   mul.s f9, f9, f12
   lwc1 f12, 0x404(t0)
   mul.s f10, f10, f12
   lwc1 f13, 0x410(t0)
   lwc1 f14, 0x414(t0)
   sub.s f15, f9, f14
   mul.s f15, f15, f13
   add.s f14, f14, f15
   swc1 f14, 0x414(t0)
   lwc1 f16, 0x418(t0)
   sub.s f15, f10, f16
   mul.s f15, f15, f13
   add.s f16, f16, f15
   swc1 f16, 0x418(t0)
   lwc1 f17, 0x41C(t0)
   add.s f17, f17, f14
   trunc.w.s f18, f17
   mfc1 t5, f18
   cvt.s.w f18, f18
   sub.s f17, f17, f18
   swc1 f17, 0x41C(t0)
   lw t6, 0x598(s0)
   subu t6, t6, t5
   sw t6, 0x598(s0)
   lwc1 f17, 0x420(t0)
   add.s f17, f17, f16
   trunc.w.s f18, f17
   mfc1 t5, f18
   cvt.s.w f18, f18
   sub.s f17, f17, f18
   swc1 f17, 0x420(t0)
   lw t6, 0x594(s0)
   addu t6, t6, t5
   slti t7, t6, 3641
   bne t7, zero, c1
   nop
   addiu t6, zero, 3640
  c1:
   slti t7, t6, -3640
   beq t7, zero, c2
   nop
   addiu t6, zero, -3640
  c2:
   sw t6, 0x594(s0)
   lw v0, 4(sp)
   lw v1, 8(sp)
   lwc1 f0, 12(sp)
   lw ra, 0(sp)
   jr ra
   addiu sp, sp, 16
'@ -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }

  # Pass 1: resolve labels
  $labels = @{ ORIG = $ORIG }; $pc = $CAVE
  foreach ($l in $prog) { if ($l.EndsWith(':')) { $labels[$l.TrimEnd(':')] = $pc } else { $pc += 4 } }

  function Mem([string]$s) { if ($s -match '^(-?(?:0x[0-9A-Fa-f]+|\d+))\((\w+)\)$') { $off = $matches[1]; $reg = $matches[2]; return @((Num $off), (Rg $reg)) } throw "Mem? $s" }
  function Num([string]$s) { if ($s -match '^-?0x') { $neg = $s.StartsWith('-'); $v = [Convert]::ToInt32($s.TrimStart('-').Substring(2), 16); if ($neg) { -$v } else { $v } } else { [int]$s } }
  function Ity($op,$rs,$rt,$imm) { ($op -shl 26) -bor ($rs -shl 21) -bor ($rt -shl 16) -bor (I16 $imm) }
  function Cop($fmt,$ft,$fs,$fd,$fn) { (0x11 -shl 26) -bor ($fmt -shl 21) -bor ($ft -shl 16) -bor ($fs -shl 11) -bor ($fd -shl 6) -bor $fn }

  $words = New-Object System.Collections.Generic.List[uint32]; $pc = $CAVE
  foreach ($l in $prog) {
    if ($l.EndsWith(':')) { continue }
    $p = @($l -split '[\s,]+' | Where-Object { $_ -ne '' }); $op = $p[0]; $a = $p[1..($p.Count-1)]
    $br = { param($lab) [int](($labels[$lab] - ($pc + 4)) / 4) }
    $w = switch ($op) {
      'nop'   { 0 }
      'lui'   { Ity 0x0F 0 (Rg $a[0]) (Num $a[1]) }
      'addiu' { Ity 0x09 (Rg $a[1]) (Rg $a[0]) (Num $a[2]) }
      'slti'  { Ity 0x0A (Rg $a[1]) (Rg $a[0]) (Num $a[2]) }
      'lw'    { $m = Mem $a[1]; Ity 0x23 $m[1] (Rg $a[0]) $m[0] }
      'lbu'   { $m = Mem $a[1]; Ity 0x24 $m[1] (Rg $a[0]) $m[0] }
      'sw'    { $m = Mem $a[1]; Ity 0x2B $m[1] (Rg $a[0]) $m[0] }
      'lwc1'  { $m = Mem $a[1]; Ity 0x31 $m[1] (F $a[0]) $m[0] }
      'swc1'  { $m = Mem $a[1]; Ity 0x39 $m[1] (F $a[0]) $m[0] }
      'beq'   { Ity 0x04 (Rg $a[0]) (Rg $a[1]) (& $br $a[2]) }
      'bne'   { Ity 0x05 (Rg $a[0]) (Rg $a[1]) (& $br $a[2]) }
      'addu'  { ((Rg $a[1]) -shl 21) -bor ((Rg $a[2]) -shl 16) -bor ((Rg $a[0]) -shl 11) -bor 0x21 }
      'subu'  { ((Rg $a[1]) -shl 21) -bor ((Rg $a[2]) -shl 16) -bor ((Rg $a[0]) -shl 11) -bor 0x23 }
      'jr'    { ((Rg $a[0]) -shl 21) -bor 0x08 }
      'j'     { (0x02 -shl 26) -bor (($labels[$a[0]] -shr 2) -band 0x3FFFFFF) }
      'jal'   { (0x03 -shl 26) -bor (($labels[$a[0]] -shr 2) -band 0x3FFFFFF) }
      'mtc1'  { (0x11 -shl 26) -bor (4 -shl 21) -bor ((Rg $a[0]) -shl 16) -bor ((F $a[1]) -shl 11) }
      'mfc1'  { (0x11 -shl 26) -bor (0 -shl 21) -bor ((Rg $a[0]) -shl 16) -bor ((F $a[1]) -shl 11) }
      'add.s' { Cop 16 (F $a[2]) (F $a[1]) (F $a[0]) 0 }
      'sub.s' { Cop 16 (F $a[2]) (F $a[1]) (F $a[0]) 1 }
      'mul.s' { Cop 16 (F $a[2]) (F $a[1]) (F $a[0]) 2 }
      'div.s' { Cop 16 (F $a[2]) (F $a[1]) (F $a[0]) 3 }
      'sqrt.s'{ Cop 16 0 (F $a[1]) (F $a[0]) 4 }
      'mov.s' { Cop 16 0 (F $a[1]) (F $a[0]) 6 }
      'trunc.w.s' { Cop 16 0 (F $a[1]) (F $a[0]) 0x0D }
      'cvt.s.w'   { Cop 20 0 (F $a[1]) (F $a[0]) 0x20 }
      'c.lt.s'{ Cop 16 (F $a[1]) (F $a[0]) 0 0x3C }
      'c.le.s'{ Cop 16 (F $a[1]) (F $a[0]) 0 0x3E }
      'bc1f'  { (0x11 -shl 26) -bor (8 -shl 21) -bor (0 -shl 16) -bor (I16 (& $br $a[0])) }
      'bc1t'  { (0x11 -shl 26) -bor (8 -shl 21) -bor (1 -shl 16) -bor (I16 (& $br $a[0])) }
      default { throw "Unknown instruction: $l" }
    }
    $words.Add([uint32]([int64]$w -band 4294967295)); $pc += 4
  }


  function FH([single]$f) { '0x{0:X8}' -f [BitConverter]::ToUInt32([BitConverter]::GetBytes($f), 0) }
  function A([uint32]$addr) { '0x2{0:X7}' -f ($addr - 0x08800000) }

  $lines = @()
  for ($i = 0; $i -lt $words.Count; $i++) { $lines += ('_L {0} 0x{1:X8}' -f (A ($CAVE + 4*$i)), $words[$i]) }
  # parameters read by the routine
  $lines += ('_L {0} {1}' -f (A ($DATA+0x00)), (FH $MaxYaw))     # max turn per update (game units)
  $lines += ('_L {0} {1}' -f (A ($DATA+0x04)), (FH $MaxPitch))   # max tilt per update (game units)
  $lines += ('_L {0} {1}' -f (A ($DATA+0x08)), (FH 0.15))        # dead zone
  $lines += ('_L {0} {1}' -f (A ($DATA+0x0C)), (FH 1.25))        # 1 / (1 - dead zone - outer zone)
  $lines += ('_L {0} {1}' -f (A ($DATA+0x10)), (FH $Alpha))      # smoothing factor per update
  $lines += ('_L {0} {1}' -f (A ($DATA+0x28)), (FH (1.0/127)))   # stick byte -> -1..1
  $lines += ('_L {0} {1}' -f (A ($DATA+0x2C)), (FH 1.0))
  # hook: redirect both calls of the stick routine inside the camera function to our stubs
  $jalA = 0x0C000000 -bor (($labels['stubA'] -shr 2) -band 0x3FFFFFF)
  $jalB = 0x0C000000 -bor (($labels['stubB'] -shr 2) -band 0x3FFFFFF)
  $lines += '_L 0xD0091F22 0x00000E20'; $lines += ('_L 0x20091F20 0x{0:X8}' -f $jalA)
  $lines += '_L 0xD0092086 0x00000E20'; $lines += ('_L 0x20092084 0x{0:X8}' -f $jalB)
  # disable the button camera: nop the stores that apply the L/R (yaw) and Triangle/Cross (pitch) steps;
  # the L+R recenter code is left untouched
  $lines += @(
    '_L 0xD0091F16 0x0000AE04', '_L 0x20091F14 0x00000000'
    '_L 0xD0091FA2 0x0000AE04', '_L 0x20091FA0 0x00000000'
    '_L 0xD009207A 0x0000AE04', '_L 0x20092078 0x00000000'
    '_L 0xD0092106 0x0000AE04', '_L 0x20092104 0x00000000'
  )
  return $lines
}

$out = New-Object System.Collections.Generic.List[string]
$out.AddRange([string[]]@(
'_S ULJM-05957'
'_G Senjou no Valkyria 3 EXTRA EDITION'
'_C1 Analog movement (360 degrees, no stop when changing direction)'
'_L 0xD03B2A8A 0x00008488'
'_L 0x203B2A88 0x24080008'
'_L 0xD0037E7E 0x00003C05'
'_L 0x20037E7C 0x3C053C23'
'_L 0xD0037F8E 0x00003C04'
'_L 0x20037F8C 0x3C04BC23'
'_L 0xD0037FB6 0x00003C04'
'_L 0x20037FB4 0x3C04BC23'
'_L 0xD0130C62 0x00002884'
'_L 0x20130C60 0x28846000'
'_L 0xD0130C6E 0x00002884'
'_L 0x20130C6C 0x28846000'
'_C0 Faster character turning (x2) - enable only ONE turning option'
'_L 0xD012C9BA 0x00003C04'
'_L 0x2012C9B8 0x3C043C34'
'_C1 Much faster character turning (x3) - enable only ONE turning option'
'_L 0xD012C9BA 0x00003C04'
'_L 0x2012C9B8 0x3C043C87'
))

$alpha = 1.0 - [math]::Exp(-(1.0 / $CameraUpdatesPerSecond) / $SmoothingSeconds)
foreach ($p in $Sensitivities) {
  $yaw   = $BaseYawDegPerSec   * $p / 100.0 / $CameraUpdatesPerSecond * $UnitsPerDegree
  $pitch = $BasePitchDegPerSec * $p / 100.0 / $CameraUpdatesPerSecond * $UnitsPerDegree
  $on = if ($p -eq $DefaultSensitivity) { 1 } else { 0 }
  $out.Add(('_C{0} Right-stick camera {1}% ({2} deg/s, button camera off) - enable only ONE' -f $on, $p, [int]($BaseYawDegPerSec * $p / 100)))
  $out.AddRange([string[]](Build-CameraCode $yaw $pitch $alpha))
}



[IO.File]::WriteAllText([IO.Path]::GetFullPath($OutFile), ($out -join "`r`n") + "`r`n")
Write-Host "Written: $OutFile ($($out.Count) lines)"
