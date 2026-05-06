# シレン5 セーブデータリストア
# セーブデータのコピーを取り
# バックアップした名前が一番大きいセーブデータをリストアする
$savedata = "C:\Program Files (x86)\Steam\userdata\107393237\1178790\remote\7GBAS6A997SBIOKASBC"

# PS1ファイルが置いてあるパス PS1でなければカレントディレクトリ
$backuppath = $PSScriptRoot
if ([string]::IsNullOrEmpty($PSScriptRoot)) {
    $backuppath = Get-Location
}

$latestbackupfile = (Get-ChildItem $backuppath 7GBAS6A997SBIOKASBC_backup_* | Sort-Object Name -Descending)[0].FullName

# 日付時刻をつける
# ここでバックアップしたファイルはリストア対象にしたいので
# バックアップしたセーブデータとは別の接頭辞をつける
$newbackupname = "7GBAS6A997SBIOKASBC" + "_restorebackup_" + (get-date -format "yyyyMMddHHmm") + ".bak"
$newbackupfile = Join-Path $backuppath $newbackupname

Copy-Item -Path $savedata -Destination $newbackupfile
Copy-Item -Path $latestbackupfile -Destination $savedata
