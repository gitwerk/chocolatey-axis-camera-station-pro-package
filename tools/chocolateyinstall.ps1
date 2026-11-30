$ErrorActionPreference = 'Stop'

$version  = '6.20.31541'
$checksum = 'E6F2CBE7717F0FE137CDB9876FD4D87F8B88BCF41340C86E09436B91247A4EBD'

$pp = Get-PackageParameters

# Axis redirects downloads to its EULA page (accepted through the package's requireLicenseAcceptance);
# the page's continue link carries a short-lived token
$url = "https://www.axis.com/ftp/pub_soft/cam_srv/cam_station_pro/$($version -replace '\.', '_')/AXISCameraStationProClient_$version.msi"
$request = [System.Net.WebRequest]::Create($url)
$request.Method = 'HEAD'
$request.AllowAutoRedirect = $false
$response = $request.GetResponse()
$location = $response.Headers['Location']
$response.Close()
if ($location -match 'return=([^&]+)') {
  # The return link may be absolute or relative to www.axis.com
  $url = [Uri]::new([Uri]'https://www.axis.com', [Uri]::UnescapeDataString($Matches[1])).AbsoluteUri
}

# Documented AXIS Camera Station Pro MSI properties (all default to 1 in the MSI)
$properties = @{
  LAUNCHCLIENT           = 0
  FEEDBACKPERMISSION     = [int]$pp.ContainsKey('Telemetry')
  DISABLETLSPERMISSION   = [int]$pp.ContainsKey('DisableTls')
  FIREWALLPERMISSION     = [int](-not $pp.ContainsKey('NoFirewall'))
  INSTALLDESKTOPSHORTCUT = [int](-not $pp.ContainsKey('NoDesktopShortcut'))
}
$propertyArgs = ($properties.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join ' '

$logFile = "$env:TEMP\$env:ChocolateyPackageName.$env:ChocolateyPackageVersion.MsiInstall.log"

Install-ChocolateyPackage -PackageName $env:ChocolateyPackageName `
  -FileType 'msi' `
  -Url64bit $url `
  -Checksum64 $checksum `
  -ChecksumType64 'sha256' `
  -SoftwareName 'AXIS Camera Station Pro*' `
  -SilentArgs "/qn /norestart $propertyArgs /l*v `"$logFile`"" `
  -ValidExitCodes @(0, 1641, 3010)
