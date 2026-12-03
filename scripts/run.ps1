<#
.SYNOPSIS
    Launches the AcmePlex customer or admin client from the packaged JAR.

.DESCRIPTION
    Run from the repository root after scripts/build.ps1:
        powershell -ExecutionPolicy Bypass -File scripts/run.ps1            # customer client
        powershell -ExecutionPolicy Bypass -File scripts/run.ps1 -Admin     # admin panel

    The application loads images from MovieReservationApp/assets using paths
    relative to the repository root, so the working directory must be the root.
#>
param(
    [switch]$Admin,
    [string]$JavaFxLib = "MovieReservationApp/lib/javafx-sdk-13/lib"
)

$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)

if (-not (Test-Path "dist/acmeplex.jar")) {
    throw "dist/acmeplex.jar not found. Run scripts/build.ps1 first."
}

$main = if ($Admin) { "frontend.AdminView" } else { "frontend.MainEntryView" }

java --module-path $JavaFxLib --add-modules javafx.controls,javafx.fxml,javafx.graphics `
     -cp "dist/acmeplex.jar;MovieReservationApp/lib/*" $main
