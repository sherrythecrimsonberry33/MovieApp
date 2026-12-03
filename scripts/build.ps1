<#
.SYNOPSIS
    Compiles AcmePlex, runs the JUnit suite and packages a runnable JAR.

.DESCRIPTION
    Run from the repository root:
        powershell -ExecutionPolicy Bypass -File scripts/build.ps1
        powershell -ExecutionPolicy Bypass -File scripts/build.ps1 -SkipTests

    Output:
        out/classes        compiled application classes
        out/test-classes   compiled test classes
        dist/acmeplex.jar  runnable application JAR (entry point: frontend.MainEntryView)

.PARAMETER JavaFxLib
    Path to the JavaFX SDK "lib" folder. Defaults to the bundled Windows SDK 13.
#>
param(
    [string]$JavaFxLib = "MovieReservationApp/lib/javafx-sdk-13/lib",
    [switch]$SkipTests
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

$App     = "MovieReservationApp"
$Lib     = "$App/lib"
$Out     = "out"
$Dist    = "dist"
$Modules = "javafx.controls,javafx.fxml,javafx.graphics"
$CP      = "$Lib/*;$JavaFxLib/*"

if (-not (Test-Path $JavaFxLib)) {
    throw "JavaFX SDK not found at '$JavaFxLib'. Pass -JavaFxLib <path-to-javafx-sdk>/lib."
}

Write-Host "==> Cleaning output folders"
Remove-Item -Recurse -Force $Out, $Dist -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force "$Out/classes", "$Out/test-classes", $Dist | Out-Null

Write-Host "==> Compiling application sources"
$sources = Get-ChildItem -Recurse "$App/src" -Filter *.java | ForEach-Object { $_.FullName }
javac -encoding UTF-8 -d "$Out/classes" --module-path $JavaFxLib --add-modules $Modules -cp $CP $sources
if ($LASTEXITCODE -ne 0) { throw "Compilation of application sources failed." }

if (-not $SkipTests) {
    Write-Host "==> Compiling tests"
    $tests = Get-ChildItem "$App/tests" -Filter *.java | ForEach-Object { $_.FullName }
    javac -encoding UTF-8 -d "$Out/test-classes" -cp "$Out/classes;$CP" $tests
    if ($LASTEXITCODE -ne 0) { throw "Compilation of tests failed." }

    Write-Host "==> Running JUnit suite"
    $testCp = @(
        "$Out/classes", "$Out/test-classes",
        "$Lib/mysql-connector-j-9.1.0.jar", "$Lib/javax.mail.jar",
        "$Lib/itextpdf-5.5.13.4.jar", "$Lib/jakarta.activation-1.2.2.jar",
        "$JavaFxLib/javafx.base.jar", "$JavaFxLib/javafx.graphics.jar", "$JavaFxLib/javafx.controls.jar"
    ) -join ";"
    java -jar "$Lib/junit-platform-console-standalone-1.11.3.jar" execute `
        --class-path $testCp --scan-class-path --disable-banner --details=tree
    if ($LASTEXITCODE -ne 0) { Write-Warning "Some tests failed (see report above). Packaging continues." }
}

Write-Host "==> Packaging $Dist/acmeplex.jar"
jar --create --file "$Dist/acmeplex.jar" --main-class frontend.MainEntryView -C "$Out/classes" .
if ($LASTEXITCODE -ne 0) { throw "Packaging failed." }

Write-Host "Build complete. Launch with: powershell -ExecutionPolicy Bypass -File scripts/run.ps1"
