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
    # Start-Process -FilePath "$env:USERPROFILE\Saved Games\PriScVista\PriScVista.exe"
    # & "$env:USERPROFILE\AppData\Local\Programs\AutoHotkey\v2\AutoHotkey64.exe" "$env:USERPROFILE\OneDrive\Documents\script\startup_auth.ahk"
    # &"C:\Program Files\LGHUB\system_tray\lghub_system_tray.exe" --background
    # &"C:\Users\anya\Saved Games\umado\Umado.exe"

    # Set-Location 'C:\Program Files\obs-studio\bin\64bit\'
    # Start-Process -FilePath "C:\Program Files\obs-studio\bin\64bit\obs64.exe" -ArgumentList "--disable-shutdown-check --startreplaybuffer --scene 'CaptureBoard' --startvirtualcam  --profile 'default'"

    # バックアップ系
    Copy-Item -Path "$env:USERPROFILE\AppData\Local\LGHUB\settings.db" -Destination "$env:USERPROFILE\OneDrive\Documents\backup\ghub\settings$((Get-Date).ToString("yyyyMMdd")).db"
    Copy-Item -Path "$env:USERPROFILE\AppData\Local\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json" -Destination "$env:USERPROFILE\OneDrive\Documents\backup\windowsterminal\settings$((Get-Date).ToString("yyyyMMdd")).json"
    Copy-Item -Path "$env:USERPROFILE\AppData\Local\Vivaldi\User Data\Default\Bookmarks" -Destination   "$env:USERPROFILE\OneDrive\Documents\backup\vivaldi\bookmarks$((Get-Date).ToString("yyyyMMdd")).json" -Force
    code --list-extensions > "$env:USERPROFILE\OneDrive\Documents\backup\vscode\vscode_extensions$((Get-Date).ToString("yyyyMMdd")).txt"
    robocopy "C:\Program Files (x86)\Steam\steamapps\common\SlayTheSpire\runs" "$env:USERPROFILE\OneDrive\Documents\backup\slaythespire" /S /R:3 /W:1
    # winget export --output "$env:USERPROFILE\OneDrive\Documents\backup\winget\winget$((Get-Date).ToString("yyyyMMdd")).json"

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

    # Obsidianメンテナンス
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

    # Obsidian Iconic プラグインの設定修正
    # $obsidianIconicConfigPath = "$env:USERPROFILE\Documents\obsidian\.obsidian\plugins\iconic\data.json"
    # if (Test-Path -Path $obsidianIconicConfigPath) {
    #     $obsidianIconicConfig = (Get-Content -Path $obsidianIconicConfigPath -Raw | ConvertFrom-Json)

    #     # $mergedRules = $obsidianIconicConfig.fileRules + $obsidianIconicConfig.folderRules | Sort-Object -Property 'id' -Unique
    #     # $obsidianIconicConfig.fileRules = $mergedRules
    #     # $obsidianIconicConfig.folderRules = $mergedRules
    #     $obsidianIconicConfig.folderRules = $obsidianIconicConfig.fileRules

    #     $obsidianIconicConfig | ConvertTo-Json -Depth 50 | Out-File $obsidianIconicConfigPath
    # }

    # アップデート系
    # Update-Module -Name Az -Force
    # az upgrade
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
