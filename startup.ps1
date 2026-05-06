$path = $PSScriptRoot + "\log\startup_ps1_log_$((Get-Date).ToString("yyyyMMdd")).log"
Start-Transcript -Path $path
try {
    # -WindowStyle Hidden -ExecutionPolicy Bypass C:\Users\anya\OneDrive\Documents\script\startup.ps1
    # -ExecutionPolicy Bypass C:\Users\anya\OneDrive\Documents\script\startup.ps1

    "startup.ps1"

    # ソフト起動系
    DisplaySwitch.exe /extend
    if (-Not(Get-Process -Name "vivaldi" -ErrorAction SilentlyContinue)) {
        &"$env:USERPROFILE\AppData\Local\Vivaldi\Application\vivaldi.exe"
    }
    # &"C:\Program Files\LGHUB\system_tray\lghub_system_tray.exe" --background
    # &"C:\Users\anya\Saved Games\umado\Umado.exe"

    # バックアップ系
    Copy-Item -Path "$env:USERPROFILE\AppData\Local\LGHUB\settings.db" -Destination "$env:USERPROFILE\OneDrive\Documents\backup\ghub\settings$((Get-Date).ToString("yyyyMM")).db"
    Copy-Item -Path "$env:USERPROFILE\AppData\Local\Vivaldi\User Data\Default\Bookmarks" -Destination "$env:USERPROFILE\OneDrive\Documents\backup\vivaldi\bookmarks$((Get-Date).ToString("yyyyMM")).json" -Force
    robocopy "C:\Program Files (x86)\Steam\steamapps\common\SlayTheSpire\runs" "$env:USERPROFILE\OneDrive\Documents\backup\slaythespire" /S /R:3 /W:1

    # 東方非Steamのバックアップ
    $touhouBackupPath = "$env:USERPROFILE\OneDrive\Documents\backup\touhou\東方妖々夢"
    $touhouBackupBkPath = "$env:USERPROFILE\OneDrive\Documents\backup\touhou\東方妖々夢bk"
    robocopy $touhouBackupPath $touhouBackupBkPath /MIR /R:3 /W:1
    robocopy "$env:USERPROFILE\AppData\Local\VirtualStore\Program Files (x86)\東方妖々夢" $touhouBackupPath /S /R:3 /W:1
    # code --list-extensions > "$env:USERPROFILE\OneDrive\Documents\backup\vscode\vscode_extensions$((Get-Date).ToString("yyyyMM")).txt"
    # Copy-Item -Path "$env:USERPROFILE\AppData\Local\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json" -Destination "$env:USERPROFILE\OneDrive\Documents\backup\windowsterminal\settings$((Get-Date).ToString("yyyyMM")).json"
    # winget export --output "$env:USERPROFILE\OneDrive\Documents\backup\winget\winget$((Get-Date).ToString("yyyyMM")).json"

    # Videosフォルダのメンテナンス
    # 映像なし画面のスクリーンショットを削除
    $sourceFiles = @("$env:USERPROFILE\OneDrive\Pictures\obs\black.png", "$env:USERPROFILE\OneDrive\Pictures\obs\GC552G2_No_Video.png")
    $TargetFiles = Get-ChildItem -Path "$env:USERPROFILE\Videos\*" -Include *.png, *.jpg
    foreach ($targetFile in $TargetFiles) {
        $willDelete = $false
        foreach ($sourceFile in $sourceFiles) {
            if (-not (Test-Path -Path $sourceFile) -or -not (Test-Path -Path $targetFile)) {
                continue
            }
            $result = [double](magick compare -metric AE $sourceFile $targetFile -format "%[distortion]" null:)
            if ($result -lt 0.0000001) {
                $willDelete = $true
                break
            }
        }
        if ($willDelete) {
            Write-Host "Deleting $targetFile (similar to $($sourceFile))"
            Remove-Item -Path $targetFile
        }
    }

    # 古い画像動画をバックアップフォルダに移動
    Get-ChildItem -Path "$env:USERPROFILE\Videos\*", "$env:USERPROFILE\Videos\steam\*" -Include *.png, *.jpg, *.mp4, *.mkv | Where-Object { $_.CreationTime -lt (Get-Date).AddHours(-24) } | Move-Item -Destination "$env:USERPROFILE\Videos\backup"
    Get-ChildItem -Path "$env:USERPROFILE\Videos\backup\*" -Include *.mp4, *.mkv | Where-Object {
        $_.CreationTime -lt (Get-Date).AddDays(-3)
    } | Remove-Item

    # Obsidianの空フォルダと容量4未満のmdファイルを削除
    $items = Get-ChildItem -Recurse -Path 'C:\Users\anya\Documents\obsidian' -Directory
    foreach ($item in $items) {
        if ((Get-ChildItem -Path $item.FullName | Measure-Object).Count -eq 0) {
            $item | Remove-Item
        }
    }
    $items = Get-ChildItem -Recurse -Path 'C:\Users\anya\Documents\obsidian' -Filter *.md -File
    foreach ($item in $items) {
        if ($item.Length -le 4) {
            $item | Remove-Item
        }
    }

    # アップデート系
    code --update-extensions
    wsl code --update-extensions
    winget upgrade --all
    wsl --update
}
catch {
    $error[0] | Out-String | Out-File "log\startup_ps1_error_$((Get-Date).ToString("yyyyMMdd")).log"
}
Stop-Transcript
(Get-Content -Path $path -Raw) -replace "`0", "" | Set-Content -Path $path
