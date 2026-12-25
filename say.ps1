param(
  [Parameter(Mandatory=$true)][string]$Text
)

$ErrorActionPreference = 'Stop'

$apiKey = $env:MINIMAX_API_KEY
$voiceId = $env:MINIMAX_VOICE_ID
if (-not $apiKey -or -not $voiceId) { throw 'set MINIMAX_API_KEY and MINIMAX_VOICE_ID first' }

# 1. TTS (MiniMax)
$body = @{
  model = 'speech-2.8-turbo'
  text = $Text
  stream = $false
  voice_setting = @{ voice_id = $voiceId; speed = 0.95; vol = 1; pitch = 1 }
  audio_setting = @{ sample_rate = 32000; bitrate = 128000; format = 'mp3' }
} | ConvertTo-Json -Depth 6 -Compress

$r = Invoke-RestMethod -Uri 'https://api.minimaxi.com/v1/t2a_v2' -Method Post -Headers @{ Authorization = "Bearer $apiKey"; 'Content-Type' = 'application/json' } -Body ([Text.Encoding]::UTF8.GetBytes($body)) -TimeoutSec 120

$mp3 = Join-Path $env:TEMP 'yan_say.mp3'
[IO.File]::WriteAllBytes($mp3, [System.Runtime.Remoting.Metadata.W3cXsd2001.SoapHexBinary]::Parse($r.data.audio).Value)
$wav = Join-Path $env:TEMP 'yan_say.wav'

# 2. mp3 -> wav
python (Join-Path $PSScriptRoot 'to_wav.py') $mp3 $wav

# 3. hold Right Alt, play wav, release
Add-Type @'
using System;
using System.Runtime.InteropServices;
public class Kbd {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
'@
$sp = New-Object System.Media.SoundPlayer($wav)
$sp.Load()
[Kbd]::keybd_event(0xA5, 0x38, 1, [UIntPtr]::Zero)
Start-Sleep -Milliseconds 800
$sp.PlaySync()
Start-Sleep -Milliseconds 700
[Kbd]::keybd_event(0xA5, 0x38, 3, [UIntPtr]::Zero)
