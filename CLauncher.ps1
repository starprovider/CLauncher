Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$configPath = "$env:APPDATA\CLauncher_Config.txt"
$startupPath = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\CLauncher.lnk"
$exePath = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName
$regPath = "HKCU:\Software\CLauncher"

$lang = "vietnamese"
if (Test-Path $regPath) {
    $savedLang = (Get-ItemProperty -Path $regPath -Name "Language" -ErrorAction SilentlyContinue).Language
    if ($savedLang) { $lang = $savedLang }
}

function Get-UIStrings($currentLang) {
    if ($currentLang -eq "english") {
        return @{
            FormTitle = "CLauncher - Control Panel"
            Tab1      = "Control"
            Tab2      = "Settings"
            Startup   = "Run automatically with Windows (Startup)"
            RunNow    = "Test Run Now"
            TitleLbl  = "Dialog Title:"
            MsgLbl    = "Notification Message:"
            AppLbl    = "Application / URL to launch:"
            LangLbl   = "Interface Language:"
            SaveBtn   = "Save Settings"
            SavedMsg  = "Settings saved successfully!"
            SavedCap  = "Completed"
        }
    } else {
        return @{
            FormTitle = "CLauncher - Bảng Điều Khiển"
            Tab1      = "Điều khiển"
            Tab2      = "Cài đặt"
            Startup   = "Tự động chạy cùng Windows (Startup)"
            RunNow    = "Chạy thử ngay bây giờ"
            TitleLbl  = "Tiêu đề hộp thoại:"
            MsgLbl    = "Nội dung thông báo:"
            AppLbl    = "Ứng dụng / Link web mở kèm:"
            LangLbl   = "Ngôn ngữ giao diện:"
            SaveBtn   = "Lưu cấu hình"
            SavedMsg  = "Đã lưu cài đặt thành công!"
            SavedCap  = "Hoàn tất"
        }
    }
}

$ui = Get-UIStrings $lang

if (-not (Test-Path $configPath)) {
    if ($lang -eq "english") {
        "Notification|Opening Google Chrome...|chrome.exe" | Out-File $configPath -Encoding UTF8
    } else {
        "Thông báo|Đang mở trình duyệt Chrome...|chrome.exe" | Out-File $configPath -Encoding UTF8
    }
}
$config = (Get-Content $configPath -Encoding UTF8) -split "\|"

if ($args -contains "-silent") {
    Start-Process $config[2]
    [System.Windows.Forms.MessageBox]::Show($config[1], $config[0], 0, 64)
    exit
}

$form = New-Object System.Windows.Forms.Form
$form.Text = $ui.FormTitle
$form.Size = New-Object System.Drawing.Size(420, 365)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false

$tabControl = New-Object System.Windows.Forms.TabControl
$tabControl.Size = New-Object System.Drawing.Size(385, 275)
$tabControl.Location = New-Object System.Drawing.Point(10, 10)

$tab1 = New-Object System.Windows.Forms.TabPage
$tab1.Text = $ui.Tab1

$chkStartup = New-Object System.Windows.Forms.CheckBox
$chkStartup.Text = $ui.Startup
$chkStartup.Location = New-Object System.Drawing.Point(20, 25)
$chkStartup.Size = New-Object System.Drawing.Size(320, 25)
$chkStartup.Checked = Test-Path $startupPath

$btnRunNow = New-Object System.Windows.Forms.Button
$btnRunNow.Text = $ui.RunNow
$btnRunNow.Location = New-Object System.Drawing.Point(20, 70)
$btnRunNow.Size = New-Object System.Drawing.Size(160, 35)
$btnRunNow.Add_Click({
    Start-Process $txtApp.Text
    [System.Windows.Forms.MessageBox]::Show($txtMsg.Text, $txtTitle.Text, 0, 64)
})

$tab1.Controls.AddRange(@($chkStartup, $btnRunNow))

$tab2 = New-Object System.Windows.Forms.TabPage
$tab2.Text = $ui.Tab2

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = $ui.TitleLbl
$lblTitle.Location = New-Object System.Drawing.Point(15, 15)
$lblTitle.Size = New-Object System.Drawing.Size(340, 20)
$txtTitle = New-Object System.Windows.Forms.TextBox
$txtTitle.Text = $config[0]
$txtTitle.Location = New-Object System.Drawing.Point(15, 35)
$txtTitle.Size = New-Object System.Drawing.Size(340, 22)

$lblMsg = New-Object System.Windows.Forms.Label
$lblMsg.Text = $ui.MsgLbl
$lblMsg.Location = New-Object System.Drawing.Point(15, 65)
$lblMsg.Size = New-Object System.Drawing.Size(340, 20)
$txtMsg = New-Object System.Windows.Forms.TextBox
$txtMsg.Text = $config[1]
$txtMsg.Location = New-Object System.Drawing.Point(15, 85)
$txtMsg.Size = New-Object System.Drawing.Size(340, 22)

$lblApp = New-Object System.Windows.Forms.Label
$lblApp.Text = $ui.AppLbl
$lblApp.Location = New-Object System.Drawing.Point(15, 115)
$lblApp.Size = New-Object System.Drawing.Size(340, 20)
$txtApp = New-Object System.Windows.Forms.TextBox
$txtApp.Text = $config[2]
$txtApp.Location = New-Object System.Drawing.Point(15, 135)
$txtApp.Size = New-Object System.Drawing.Size(340, 22)

$lblLang = New-Object System.Windows.Forms.Label
$lblLang.Text = $ui.LangLbl
$lblLang.Location = New-Object System.Drawing.Point(15, 165)
$lblLang.Size = New-Object System.Drawing.Size(340, 20)
$cmbLang = New-Object System.Windows.Forms.ComboBox
$cmbLang.Location = New-Object System.Drawing.Point(15, 185)
$cmbLang.Size = New-Object System.Drawing.Size(340, 22)
$cmbLang.DropDownStyle = "DropDownList"
[void]$cmbLang.Items.Add("Tiếng Việt")
[void]$cmbLang.Items.Add("English")
$cmbLang.SelectedIndex = if ($lang -eq "english") { 1 } else { 0 }

$tab2.Controls.AddRange(@($lblTitle, $txtTitle, $lblMsg, $txtMsg, $lblApp, $txtApp, $lblLang, $cmbLang))

$tabControl.TabPages.AddRange(@($tab1, $tab2))
$form.Controls.Add($tabControl)

$btnSave = New-Object System.Windows.Forms.Button
$btnSave.Text = $ui.SaveBtn
$btnSave.Location = New-Object System.Drawing.Point(295, 293)
$btnSave.Size = New-Object System.Drawing.Size(100, 30)
$btnSave.Add_Click({
    "$($txtTitle.Text)|$($txtMsg.Text)|$($txtApp.Text)" | Out-File $configPath -Encoding UTF8
    
    if (-not (Test-Path $regPath)) { New-Item -Path $regPath -Force | Out-Null }
    $selectedLangCode = if ($cmbLang.SelectedIndex -eq 1) { "english" } else { "vietnamese" }
    Set-ItemProperty -Path $regPath -Name "Language" -Value $selectedLangCode

    # Cập nhật giao diện trực tiếp ngay lập tức
    $newUI = Get-UIStrings $selectedLangCode
    $form.Text = $newUI.FormTitle
    $tab1.Text = $newUI.Tab1
    $tab2.Text = $newUI.Tab2
    $chkStartup.Text = $newUI.Startup
    $btnRunNow.Text = $newUI.RunNow
    $lblTitle.Text = $newUI.TitleLbl
    $lblMsg.Text = $newUI.MsgLbl
    $lblApp.Text = $newUI.AppLbl
    $lblLang.Text = $newUI.LangLbl
    $btnSave.Text = $newUI.SaveBtn

    if ($chkStartup.Checked) {
        $WshShell = New-Object -ComObject WScript.Shell
        $Shortcut = $WshShell.CreateShortcut($startupPath)
        $Shortcut.TargetPath = $exePath
        $Shortcut.Arguments = "-silent"
        $Shortcut.Save()
    } else {
        if (Test-Path $startupPath) { Remove-Item $startupPath -Force }
    }
    [System.Windows.Forms.MessageBox]::Show($newUI.SavedMsg, $newUI.SavedCap, 0, 64)
})
$form.Controls.Add($btnSave)

[void]$form.ShowDialog()
