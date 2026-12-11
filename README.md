# Behringer UMC22 ASIO panel launcher

Opens the latency / buffer-size settings window of the BEHRINGER USB AUDIO ASIO driver (v2.8.x) on Windows, without needing a DAW or other music software.

## Use

1. Plug in the UMC22.
2. Right-click `Open-BehringerPanel.ps1` and choose **Run with PowerShell**
   (or run `powershell -STA -ExecutionPolicy Bypass -File Open-BehringerPanel.ps1`).
3. Change the settings, then click **OK** in the small "click OK when you are done" box.

## How it works

The script reads the driver's CLSID from `HKLM\SOFTWARE\ASIO\BEHRINGER USB AUDIO`, creates the ASIO COM object, calls `init()` and then `controlPanel()`, which is the same thing a DAW's "ASIO settings" button does.
