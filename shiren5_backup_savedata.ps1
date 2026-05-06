# シレン5 セーブデータバックアップ
# セーブデータのコピーを取る
$savedata = "C:\Program Files (x86)\Steam\userdata\107393237\1178790\remote\7GBAS6A997SBIOKASBC"

# PS1ファイルが置いてあるパス PS1でなければカレントディレクトリ
$backuppath = $PSScriptRoot
if ([string]::IsNullOrEmpty($PSScriptRoot)) {
    $backuppath = Get-Location
}

# 日付時刻をつける
$newbackupname = "7GBAS6A997SBIOKASBC" + "_backup_" + (get-date -format "yyyyMMddHHmm") + ".bak"
$newbackupfile = Join-Path $backuppath $newbackupname

Copy-Item -Path $savedata -Destination $newbackupfile
