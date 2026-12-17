# Run from a Windows PowerShell 5.1 console with classic Office, VSTO,
# the Office 15 PIAs and .NET Framework 4.8 installed.
param(
 [Parameter(Mandatory=$true)][string]$ReleaseZip,
 [Parameter(Mandatory=$true)][string]$Csc,
 [Parameter(Mandatory=$true)][string]$Iscc,
 [Parameter(Mandatory=$true)][string]$CertificateThumbprint
)
$ErrorActionPreference='Stop'
$ReleaseZip=(Resolve-Path -LiteralPath $ReleaseZip).Path
$Csc=(Resolve-Path -LiteralPath $Csc).Path
$Iscc=(Resolve-Path -LiteralPath $Iscc).Path
if ((Get-FileHash -LiteralPath $ReleaseZip).Hash -ne '0982b5a32bbe3a09023c83b18c036ef4095da176c81cf412e28809408fb22fa5') {
 throw 'Expected the original kirklandsig/OutlookAI v2.3.1 RDS release ZIP.'
}
$cert=Get-Item -LiteralPath "Cert:\CurrentUser\My\$CertificateThumbprint"
if (!$cert.HasPrivateKey) { throw 'A manifest signing key is required.' }
$repo=(Resolve-Path "$PSScriptRoot\..\..").Path
$build=Join-Path $env:TEMP ("OutlookAI-build-"+[Guid]::NewGuid().ToString('N'))
$dst=Join-Path $build 'base'
$src=Join-Path $build 'official'
Push-Location $repo
try {
New-Item -ItemType Directory -Path $dst,"$build\personal" | Out-Null
Expand-Archive -LiteralPath $ReleaseZip -DestinationPath $src
Copy-Item -LiteralPath "$src\OutlookAI.vsto","$src\Application Files" -Destination $dst -Recurse
$files="$dst\Application Files\OutlookAI_1_0_0_5"
Copy-Item -LiteralPath "$files\OutlookAI.dll.manifest" -Destination $dst
Get-ChildItem -LiteralPath $files -Filter '*.deploy' | ForEach-Object {
 Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $dst $_.BaseName)
}
$ErrorActionPreference='Stop'
Set-Location VSTO2\OutlookAI
$proj=([xml](Get-Content .\OutlookAI.csproj -Raw)).Project
$asm=[Reflection.Assembly]::LoadFrom("$dst\OutlookAI.dll")
$stream=$asm.GetManifestResourceStream('OutlookAI.Properties.Resources.resources')
$out=[IO.File]::Create("$build\Resources.resources")
$stream.CopyTo($out); $out.Dispose();$stream.Dispose()
$flags=@('/nologo','/target:library','/define:TRACE;VSTO40;PERSONAL','/optimize+','/deterministic','/langversion:latest',"/out:$build\personal\OutlookAI.dll","/resource:$build\Resources.resources,OutlookAI.Properties.Resources.resources",'/resource:Ribbon.xml,OutlookAI.Ribbon.xml')
foreach($resource in $proj.ItemGroup.EmbeddedResource){if($resource.LogicalName){$flags+="/resource:$($resource.Include),$($resource.LogicalName)"}}
$flags+=Get-ChildItem "$dst\*.dll" | Where-Object Name -notmatch '^OutlookAI.dll$' | ForEach-Object {"/r:$($_.FullName)"}
foreach($ref in 'Microsoft.Office.Tools','Microsoft.Office.Tools.Outlook','Microsoft.Office.Tools.Common','Microsoft.Office.Tools.v4.0.Framework','Microsoft.VisualStudio.Tools.Applications.Runtime','PresentationCore','WindowsBase','System.Xaml','netstandard','System.Speech','System.Net.Http','System.IO.Compression','System.IO.Compression.FileSystem'){
 $path=Get-ChildItem "$env:windir\Microsoft.NET\assembly\GAC_*\$ref\*\$ref.dll" | Select-Object -First 1
 if($path){$flags+="/r:$($path.FullName)"}
}
foreach($ref in 'Microsoft.Office.Interop.Outlook','Office'){
 $path=Get-ChildItem "$env:windir\assembly\GAC_MSIL\$ref\*\$ref.dll" | Select-Object -First 1
 $flags+="/link:$($path.FullName)"
}
$flags+='/r:C:\Windows\assembly\GAC\stdole\7.0.3300.0__b03f5f7f11d50a3a\stdole.dll'
$flags+=$proj.ItemGroup.Compile | ForEach-Object {if($_.Include){$_.Include}}
& $Csc @flags | Select-Object -First 30
if($LASTEXITCODE){throw "compilation failed"}

Set-Location $repo
$ErrorActionPreference='Stop'
$local="$build\payload"



if(!(Test-Path $local)){Copy-Item -LiteralPath $dst -Destination $local -Recurse}
$ver="$local\Application Files\OutlookAI_1_0_0_5"
Copy-Item -LiteralPath "$build\personal\OutlookAI.dll" -Destination "$local\OutlookAI.dll" -Force
Copy-Item -LiteralPath "$build\personal\OutlookAI.dll" -Destination "$ver\OutlookAI.dll.deploy" -Force
Add-Type -AssemblyName Microsoft.Build.Tasks.v4.0


function Write-OutlookLocalManifest([string]$name,[string]$target,[string]$token){
 $xml=[xml][IO.File]::ReadAllText("$dst\$name")
 $root=$xml.DocumentElement
 foreach($n in $root.SelectNodes("*[local-name()='publisherIdentity' or local-name()='Signature']")){[void]$root.RemoveChild($n)}
 $dep=$root.SelectSingleNode("//*[local-name()='dependentAssembly' and @codebase='$target']")
 if(!$dep){throw "missing dependency $target"}
 if($token){$dep.SelectSingleNode("*[local-name()='assemblyIdentity']").SetAttribute("publicKeyToken",$token)}
 $dep.SetAttribute("size",[string](Get-Item -LiteralPath "$local\$target").Length)
 $sha=[Security.Cryptography.SHA256]::Create()
 $digest=[Convert]::ToBase64String($sha.ComputeHash([IO.File]::ReadAllBytes("$local\$target")))
 $dep.SelectSingleNode(".//*[local-name()='DigestValue']").InnerText=$digest
 $xml.Save("$local\$name")
 [Microsoft.Build.Tasks.Deployment.ManifestUtilities.SecurityUtilities]::SignFile($cert,$null,"$local\$name")
 $signed=[xml][IO.File]::ReadAllText("$local\$name")
 $signed.DocumentElement.SelectSingleNode("*[local-name()='assemblyIdentity']").publicKeyToken
}
$pub=Write-OutlookLocalManifest "OutlookAI.dll.manifest" "OutlookAI.dll" ""
$pub
Copy-Item -LiteralPath "$local\OutlookAI.dll.manifest" -Destination $ver -Force
Write-OutlookLocalManifest "OutlookAI.vsto" "Application Files\OutlookAI_1_0_0_5\OutlookAI.dll.manifest" $pub
Copy-Item -LiteralPath "$local\OutlookAI.vsto" -Destination $ver -Force


& $csc /nologo /target:winexe /optimize+ "/out:$local\Connect.exe" /r:System.Net.Http.dll "/r:$local\OutlookAI.dll" Deploy\Personal\Connect.cs
if($LASTEXITCODE){throw 'helper compile'}
Copy-Item -LiteralPath LICENSE -Destination "$local\LICENSE.txt" -Force
Copy-Item -LiteralPath "$PSScriptRoot\THIRD-PARTY-NOTICES.txt" -Destination $local
[IO.File]::WriteAllText("$local\version.json",'{"tag":"v1.0.0-beta.1","repo":"Lyric71/OutlookAI","edition":"Personal"}')
& $Iscc /Q "/DPayload=$local" "/O$build" Deploy\Personal\Setup.iss
if($LASTEXITCODE){throw 'installer compile'}
Get-Item "$build\OutlookAI-Personal-Setup.exe" | Format-List FullName,Length

$exe="$build\OutlookAI-Personal-Setup.exe"
$hash=(Get-FileHash $exe).Hash.ToLowerInvariant()
[IO.File]::WriteAllText("$exe.sha256","$hash  OutlookAI-Personal-Setup.exe"+[Environment]::NewLine)
Write-Host "Output directory $build"
} finally { Pop-Location }
