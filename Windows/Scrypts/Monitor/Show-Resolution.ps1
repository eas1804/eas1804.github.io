Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

if (-not ('ScreenModeNative' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

public static class ScreenModeNative {
    // DEVMODEW: only the fields needed for this query.
    [StructLayout(LayoutKind.Explicit, Size = 220)]
    public struct Mode {
        [FieldOffset(68)]  public ushort Size;
        [FieldOffset(172)] public uint Width;
        [FieldOffset(176)] public uint Height;
    }

    [DllImport("user32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
    public static extern bool EnumDisplaySettingsW(
        string deviceName, int modeNumber, ref Mode mode);
}
'@
}

$screen = [System.Windows.Forms.Screen]::PrimaryScreen
$mode = New-Object 'ScreenModeNative+Mode'
$mode.Size = [System.Runtime.InteropServices.Marshal]::SizeOf($mode)
if (-not [ScreenModeNative]::EnumDisplaySettingsW($screen.DeviceName, -1, [ref]$mode)) {
    throw 'Could not read the current screen resolution.'
}

$form = New-Object System.Windows.Forms.Form
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'None'
$form.ClientSize = [System.Drawing.Size]::new(340, 95)
$form.TopMost = $true
$form.ShowInTaskbar = $false
$form.BackColor = [System.Drawing.Color]::FromArgb(32, 32, 32)

$label = New-Object System.Windows.Forms.Label
$label.Dock = 'Fill'
$label.TextAlign = 'MiddleCenter'
$label.ForeColor = [System.Drawing.Color]::White
$label.Font = [System.Drawing.Font]::new('Segoe UI', 28)
$label.Text = '{0} {1} {2}' -f $mode.Width, [char]0x00D7, $mode.Height
$form.Controls.Add($label)

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 3000
$timer.Add_Tick({ $timer.Stop(); $form.Close() })
$form.Add_Shown({ $timer.Start() })

try {
    [void]$form.ShowDialog()
} finally {
    $timer.Dispose()
    $form.Dispose()
}