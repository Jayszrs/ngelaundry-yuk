param(
  [string]$Choice = ""
)

$ErrorActionPreference = "Stop"

function Run-FlutterVariant {
  param(
    [string]$Flavor,
    [string]$Audience
  )

  flutter run `
    --flavor $Flavor `
    --dart-define "APP_AUDIENCE=$Audience" `
    -d emulator-5554
}

if ([string]::IsNullOrWhiteSpace($Choice)) {
  Write-Host "Connected devices:"
  flutter devices
  Write-Host ""
  Write-Host "[5]: Android Emulator - LaundryUK Staff (admin + kasir)"
  Write-Host "[6]: Android Emulator - LaundryUK User"
  $Choice = Read-Host "Please choose one (or 'q' to quit)"
}

switch ($Choice.Trim().ToLowerInvariant()) {
  { $_ -in @("5", "staff", "admin", "kasir") } {
    Run-FlutterVariant -Flavor "staff" -Audience "staff"
    break
  }
  { $_ -in @("6", "user") } {
    Run-FlutterVariant -Flavor "user" -Audience "user"
    break
  }
  { $_ -in @("q", "quit", "exit") } {
    Write-Host "Cancelled."
    break
  }
  default {
    Write-Host "Pilihan tidak dikenal. Pakai 5 untuk Staff atau 6 untuk User."
    exit 1
  }
}
