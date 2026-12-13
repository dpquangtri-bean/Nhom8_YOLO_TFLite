# Sua cau hinh Android sau khi chay "flutter create":
#   - minSdk = 24 (goi ultralytics_yolo yeu cau toi thieu API 24)
#   - them quyen CAMERA vao AndroidManifest.xml
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

function Save-Text([string]$path, [string]$text) {
    # UTF-8 khong BOM
    [System.IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($false)))
}

# ---- 1. minSdk ----
$kts = Join-Path $root 'android\app\build.gradle.kts'
$groovy = Join-Path $root 'android\app\build.gradle'
if (Test-Path $kts) {
    $t = [System.IO.File]::ReadAllText($kts)
    $t = $t -replace 'minSdk\s*=\s*flutter\.minSdkVersion', 'minSdk = 24'
    Save-Text $kts $t
    if ($t -notmatch 'minSdk\s*=\s*(2[4-9]|3\d)') { Write-Warning "Hay kiem tra minSdk trong $kts" }
} elseif (Test-Path $groovy) {
    $t = [System.IO.File]::ReadAllText($groovy)
    $t = $t -replace 'minSdkVersion\s+flutter\.minSdkVersion', 'minSdkVersion 24'
    Save-Text $groovy $t
    if ($t -notmatch 'minSdkVersion\s+(2[4-9]|3\d)') { Write-Warning "Hay kiem tra minSdkVersion trong $groovy" }
} else {
    throw 'Khong tim thay android\app\build.gradle(.kts). Hay chay flutter create truoc.'
}
Write-Host 'Da dat minSdk = 24'

# ---- 1b. Tat R8 (thu gon code) cho ban release ----
# R8 doi ten lop cua WorkManager/Room (goi ultralytics_yolo dung toi) nen app
# release bi tat ngay khi mo: "Failed to create an instance of ... WorkDatabase".
if (Test-Path $kts) {
    $t = [System.IO.File]::ReadAllText($kts)
    if ($t -notmatch 'isMinifyEnabled') {
        $t = $t -replace '(signingConfig\s*=\s*signingConfigs\.getByName\("debug"\))', "`$1`n            isMinifyEnabled = false`n            isShrinkResources = false"
        Save-Text $kts $t
    }
} elseif (Test-Path $groovy) {
    $t = [System.IO.File]::ReadAllText($groovy)
    if ($t -notmatch 'minifyEnabled') {
        $t = $t -replace '(signingConfig\s+signingConfigs\.debug)', "`$1`n            minifyEnabled false`n            shrinkResources false"
        Save-Text $groovy $t
    }
}
Write-Host 'Da tat R8 cho ban release'

# ---- 2. Quyen CAMERA ----
$manifest = Join-Path $root 'android\app\src\main\AndroidManifest.xml'
$x = [System.IO.File]::ReadAllText($manifest)
if ($x -notmatch 'android\.permission\.CAMERA') {
    $line = '    <uses-permission android:name="android.permission.CAMERA" />'
    $re = [regex]'(<manifest[^>]*>)'
    $x = $re.Replace($x, "`$1`r`n$line", 1)
    Save-Text $manifest $x
}
Write-Host 'Da them quyen CAMERA'

# ---- 3. Ten app hien tren dien thoai ----
$x = [System.IO.File]::ReadAllText($manifest)
$x = $x -replace 'android:label="[^"]*"', 'android:label="NHOM8 HAIR STUDIO"'
Save-Text $manifest $x
Write-Host 'Da dat ten app: NHOM8 HAIR STUDIO'
# ---- 3. Tat R8 (minify) cho ban release ----
# R8 xoa nham lop WorkDatabase cua androidx.work => app vang ngay khi mo
# ("Failed to create an instance of class androidx.work.impl.WorkDatabase").
if (Test-Path $kts) {
    $t = [System.IO.File]::ReadAllText($kts)
    if ($t -notmatch 'isMinifyEnabled') {
        $re = [regex]'(signingConfig\s*=\s*signingConfigs\.getByName\("debug"\))'
        $t = $re.Replace($t, "`$1`r`n            isMinifyEnabled = false`r`n            isShrinkResources = false", 1)
        Save-Text $kts $t
    }
} elseif (Test-Path $groovy) {
    $t = [System.IO.File]::ReadAllText($groovy)
    if ($t -notmatch 'minifyEnabled') {
        $re = [regex]'(signingConfig\s+signingConfigs\.debug)'
        $t = $re.Replace($t, "`$1`r`n            minifyEnabled false`r`n            shrinkResources false", 1)
        Save-Text $groovy $t
    }
}
Write-Host 'Da tat minify cho ban release'
exit 0
