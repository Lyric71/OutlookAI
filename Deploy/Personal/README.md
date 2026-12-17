# Building OutlookAI Personal

Use a Windows PowerShell 5.1 session with classic Outlook, Office 15 PIAs, VSTO and .NET Framework 4.8. Download the [original v2.3.1 deployment ZIP](https://github.com/kirklandsig/OutlookAI/releases/tag/v2.3.1), the .NET Framework compiler from Microsoft.Net.Compilers.Toolset 4.12.0 and Inno Setup 6.7.3 with French and English language files.

Provide a code-signing certificate with an RSA private key in CurrentUser/My for the VSTO manifests. The build never exports the private key. An example invocation follows.

```powershell
.\Deploy\Personal\Build.ps1 -ReleaseZip $zip -Csc $compiler -Iscc $innoCompiler -CertificateThumbprint $thumbprint
```

The script checks the original ZIP's SHA-256, uses its libraries and manifest templates, compiles the project with PERSONAL defined, updates the hashes and signs the VSTO manifests. It prints the fresh output directory. Supply the resulting EXE and its checksum together. The script does not Authenticode-sign the installer. If signing it separately, regenerate the checksum after signing.

The PERSONAL flag isolates the settings, cached catalogs and sign-in file under the user's local application data. Builds without this flag retain upstream shared settings. Never package an existing installation or a user profile.

Run `payload\Connect.exe --check` from the output directory to check profile isolation without opening the browser. Test the full wizard in a disposable Windows profile with classic Outlook. Check the refusal when the add-in already exists. Verify sign-in, draft insertion and uninstall. Avoid using live correspondence in tests.
