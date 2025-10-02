Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName PresentationFramework

# ==== 設定 ====
$base = "\\fileserver\shared\userA"
$username = "DOMAIN\userA"
$password = "password"

# ==== 選択肢 ====
$options = @("project1", "project2", "docs")

# ==== フォーム作成 ====
$form = New-Object System.Windows.Forms.Form
$form.Text = "マウント階層とドライブ選択"
$form.Size = New-Object System.Drawing.Size(350,200)
$form.StartPosition = "CenterScreen"

# 階層選択ラベル
$label1 = New-Object System.Windows.Forms.Label
$label1.Text = "マウントする階層："
$label1.AutoSize = $true
$label1.Location = New-Object System.Drawing.Point(10,20)
$form.Controls.Add($label1)

# プルダウン（ComboBox）
$comboBox = New-Object System.Windows.Forms.ComboBox
$comboBox.Location = New-Object System.Drawing.Point(10,40)
$comboBox.Size = New-Object System.Drawing.Size(310,20)
$comboBox.DropDownStyle = "DropDownList"
$comboBox.Items.AddRange($options)
$comboBox.SelectedIndex = 0
$form.Controls.Add($comboBox)

# ドライブ文字入力ラベル
$label2 = New-Object System.Windows.Forms.Label
$label2.Text = "使用するドライブ文字（例：P）:"
$label2.AutoSize = $true
$label2.Location = New-Object System.Drawing.Point(10,75)
$form.Controls.Add($label2)

# ドライブ文字入力欄（TextBox）
$textBox = New-Object System.Windows.Forms.TextBox
$textBox.Location = New-Object System.Drawing.Point(10,95)
$textBox.Size = New-Object System.Drawing.Size(50,20)
$textBox.Text = "P"
$form.Controls.Add($textBox)

# OKボタン
$okButton = New-Object System.Windows.Forms.Button
$okButton.Text = "OK"
$okButton.Location = New-Object System.Drawing.Point(180,130)
$okButton.Add_Click({
    $form.Tag = "OK"
    $form.Close()
})
$form.Controls.Add($okButton)

# キャンセルボタン
$cancelButton = New-Object System.Windows.Forms.Button
$cancelButton.Text = "キャンセル"
$cancelButton.Location = New-Object System.Drawing.Point(260,130)
$cancelButton.Add_Click({
    $form.Tag = "Cancel"
    $form.Close()
})
$form.Controls.Add($cancelButton)

# ==== フォーム表示 ====
$form.ShowDialog() | Out-Null
if ($form.Tag -ne "OK") {
    Write-Host "キャンセルされました。"
    exit
}

# ==== 入力取得と検証 ====
$selection = $comboBox.SelectedItem
$driveLetterRaw = $textBox.Text.Trim().ToUpper()

if ($driveLetterRaw.Length -ne 1 -or $driveLetterRaw -notmatch '^[A-Z]$') {
    [System.Windows.MessageBox]::Show("ドライブ文字は英字1文字で入力してください（例：P）", "入力エラー")
    exit
}
$drive = "${driveLetterRaw}:"
$remotePath = "$base\$selection"

# ==== 使用中チェック ====
$usedDrives = Get-PSDrive -PSProvider FileSystem | Select-Object -ExpandProperty Name
if ($usedDrives -contains $driveLetterRaw) {
    [System.Windows.MessageBox]::Show("指定されたドライブ文字 $drive は既に使用されています。", "エラー")
    exit
}

# ==== マウント実行 ====
$cmd = "net use $drive `"$remotePath`" $password /user:$username /persistent:no"
Invoke-Expression $cmd

# ==== 結果を表示 ====
if (Test-Path "$drive\") {
    [System.Windows.MessageBox]::Show("マウント成功: $drive → $remotePath", "成功")
} else {
    [System.Windows.MessageBox]::Show("マウントに失敗しました。", "失敗")
}
