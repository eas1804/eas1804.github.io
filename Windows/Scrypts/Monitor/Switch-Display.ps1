$ErrorActionPreference = 'Stop'
$dpi = Join-Path $PSScriptRoot 'SetDpi.exe'
try {
 if (!(Test-Path -LiteralPath $dpi)) { throw 'SetDpi.exe is missing from this folder.' }
 Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class ScreenSwitch {
 [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
 public struct DEVMODE {
  [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string name;
  public short spec, driver, size, extra;
  public int fields, x, y, orientation, fixedOutput;
  public short color, duplex, yres, tt, collate;
  [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string form;
  public short logPixels;
  public int bpp, width, height, flags, frequency, icmMethod, icmIntent, media, dither, reserved1, reserved2, panningWidth, panningHeight;
 }
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern bool EnumDisplaySettings(string device, int mode, ref DEVMODE dev);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int ChangeDisplaySettings(ref DEVMODE dev, int flags);
 public static DEVMODE Current() { var d = new DEVMODE(); d.size=(short)Marshal.SizeOf(typeof(DEVMODE)); if (!EnumDisplaySettings(null,-1,ref d)) throw new Exception("Cannot read current display mode"); return d; }
 public static void Set(int w,int h) { var d=Current(); d.width=w; d.height=h; d.fields=0x180000; int t=ChangeDisplaySettings(ref d,2); if(t!=0) throw new Exception("Mode unsupported: "+t); int r=ChangeDisplaySettings(ref d,1); if(r!=0) throw new Exception("Display change failed: "+r); }
}
'@
 $old = [ScreenSwitch]::Current()
 if ($old.width -eq 3840 -and $old.height -eq 2160) { $w=1920; $h=1080; $scale=100 } else { $w=3840; $h=2160; $scale=200 }
 Write-Host "Setting ${w}x${h}, ${scale}%..."
 [ScreenSwitch]::Set($w,$h)
 Start-Sleep -Seconds 2
 & $dpi $scale
 Start-Sleep -Seconds 1
 $actual = (& $dpi value | Out-String).Trim()
 if ($actual -ne "$scale") { throw "Resolution changed, but scaling verification failed. Expected $scale, received $actual" }
 $mode = [ScreenSwitch]::Current()
 if ($mode.width -ne $w -or $mode.height -ne $h) { throw 'Resolution verification failed.' }
 Write-Host "OK: ${w}x${h}, ${scale}%"
 Start-Sleep -Seconds 2
} catch { Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red; Read-Host 'Press Enter to close'; exit 1 }
