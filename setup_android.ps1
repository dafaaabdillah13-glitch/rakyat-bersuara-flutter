$ErrorActionPreference = 'Stop'

if (-not (Test-Path '.\pubspec.yaml')) {
  throw 'Jalankan script ini dari folder project yang berisi pubspec.yaml.'
}

if (-not (Test-Path '.\android')) {
  Write-Host 'Membuat konfigurasi Android untuk project Flutter...' -ForegroundColor Cyan
  flutter create --platforms=android .
}

$androidMain = '.\android\app\src\main'
$resPath = Join-Path $androidMain 'res'
$templatePath = '.\android_templates'

if (-not (Test-Path $androidMain)) {
  throw 'Folder android/app/src/main tidak ditemukan. Jalankan flutter create --platforms=android . terlebih dahulu.'
}
if (-not (Test-Path (Join-Path $templatePath 'AndroidManifest.xml'))) {
  throw 'Template AndroidManifest.xml tidak ditemukan di android_templates.'
}

Copy-Item -LiteralPath (Join-Path $templatePath 'AndroidManifest.xml') `
  -Destination (Join-Path $androidMain 'AndroidManifest.xml') -Force

New-Item -ItemType Directory -Force -Path $resPath | Out-Null
Copy-Item -Path (Join-Path $templatePath 'res\*') -Destination $resPath -Recurse -Force

# flutter_local_notifications 20.x memerlukan core library desugaring pada Android.
$gradleKts = '.\android\app\build.gradle.kts'
if (Test-Path $gradleKts) {
  $gradleText = Get-Content -LiteralPath $gradleKts -Raw

  if ($gradleText -notmatch 'isCoreLibraryDesugaringEnabled\s*=\s*true') {
    if ($gradleText -match 'compileOptions\s*\{') {
      $gradleText = [regex]::Replace(
        $gradleText,
        'compileOptions\s*\{',
        "compileOptions {`r`n        isCoreLibraryDesugaringEnabled = true",
        1
      )
    } else {
      throw 'Blok compileOptions tidak ditemukan di android/app/build.gradle.kts.'
    }
  }

  if ($gradleText -notmatch 'coreLibraryDesugaring\(') {
    if ($gradleText -match 'dependencies\s*\{') {
      $gradleText = [regex]::Replace(
        $gradleText,
        'dependencies\s*\{',
        "dependencies {`r`n    coreLibraryDesugaring(`"com.android.tools:desugar_jdk_libs:2.1.4`")",
        1
      )
    } else {
      $gradleText += "`r`ndependencies {`r`n    coreLibraryDesugaring(`"com.android.tools:desugar_jdk_libs:2.1.4`")`r`n}`r`n"
    }
  }

  if ($gradleText -notmatch 'multiDexEnabled\s*=\s*true') {
    if ($gradleText -match 'defaultConfig\s*\{') {
      $gradleText = [regex]::Replace(
        $gradleText,
        'defaultConfig\s*\{',
        "defaultConfig {`r`n        multiDexEnabled = true",
        1
      )
    }
  }

  Set-Content -LiteralPath $gradleKts -Value $gradleText -Encoding UTF8
  Write-Host 'Konfigurasi Android notification desugaring sudah diterapkan.' -ForegroundColor Cyan
} else {
  Write-Host 'build.gradle.kts tidak ditemukan; periksa konfigurasi Gradle Android secara manual.' -ForegroundColor Yellow
}

flutter pub get

Write-Host ''
Write-Host 'Konfigurasi Android selesai.' -ForegroundColor Green
Write-Host 'AndroidManifest.xml sudah menggunakan @mipmap/ic_launcher.'
Write-Host 'Launcher icon, notification icon, dan native splash screen sudah disalin.'
Write-Host 'Jalankan: adb devices, lalu flutter run -d ID_PERANGKAT.'
Write-Host 'SQLite dan foto bukti disimpan di penyimpanan privat aplikasi pada HP.'
