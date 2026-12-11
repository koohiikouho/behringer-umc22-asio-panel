# Opens the BEHRINGER USB AUDIO ASIO control panel (latency / buffer size) without any music software.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class AsioPanel {
    [DllImport("ole32.dll")] static extern int CoInitialize(IntPtr r);
    [DllImport("ole32.dll")] static extern int CoCreateInstance(ref Guid clsid, IntPtr outer, uint ctx, ref Guid iid, out IntPtr obj);
    [UnmanagedFunctionPointer(CallingConvention.ThisCall)] delegate int InitFn(IntPtr self, IntPtr hwnd);
    [UnmanagedFunctionPointer(CallingConvention.ThisCall)] delegate int PanelFn(IntPtr self);
    [UnmanagedFunctionPointer(CallingConvention.ThisCall)] delegate uint ReleaseFn(IntPtr self);
    static IntPtr Slot(IntPtr obj, int i) { return Marshal.ReadIntPtr(Marshal.ReadIntPtr(obj), i * IntPtr.Size); }
    public static string Open(string clsidText, IntPtr hwnd, Action waitWhileOpen) {
        CoInitialize(IntPtr.Zero);
        Guid clsid = new Guid(clsidText);   // ASIO uses the CLSID as the interface id too
        IntPtr drv;
        int hr = CoCreateInstance(ref clsid, IntPtr.Zero, 1, ref clsid, out drv);
        if (hr != 0) return "Could not load driver (0x" + hr.ToString("X8") + ")";
        try {
            var init = (InitFn)Marshal.GetDelegateForFunctionPointer(Slot(drv, 3), typeof(InitFn));
            if (init(drv, hwnd) == 0) return "Driver init failed - is the UMC22 plugged in?";
            var panel = (PanelFn)Marshal.GetDelegateForFunctionPointer(Slot(drv, 21), typeof(PanelFn));
            int r = panel(drv);
            waitWhileOpen();
            return r == 0 ? "OK" : "controlPanel returned " + r;
        } finally {
            ((ReleaseFn)Marshal.GetDelegateForFunctionPointer(Slot(drv, 2), typeof(ReleaseFn)))(drv);
        }
    }
}
"@

$clsid = (Get-ItemProperty 'HKLM:\SOFTWARE\ASIO\BEHRINGER USB AUDIO').CLSID
$form = New-Object System.Windows.Forms.Form
$form.Text = 'Behringer panel launcher'; $form.Width = 1; $form.Height = 1; $form.ShowInTaskbar = $false
$form.Show(); $form.Hide()
$wait = [Action]{ [System.Windows.Forms.MessageBox]::Show('The Behringer settings window is open. Click OK here when you are done.', 'Behringer UMC22') | Out-Null }
[AsioPanel]::Open($clsid, $form.Handle, $wait)
$form.Close()
