# OutlookAI Personal for classic Outlook on Windows

Independent public beta by **Lyric71**, based on [kirklandsig/OutlookAI](https://github.com/kirklandsig/OutlookAI). This build is distributed separately from the upstream releases. It is not affiliated with Microsoft or OpenAI.

[Download OutlookAI Personal for Windows](https://github.com/Lyric71/OutlookAI/releases/download/personal-v1.0.0-beta.2/OutlookAI-Personal-Setup.exe) · [SHA-256](https://github.com/Lyric71/OutlookAI/releases/download/personal-v1.0.0-beta.2/OutlookAI-Personal-Setup.exe.sha256)

**Compatibility** — Windows 10 or 11 with classic desktop Outlook, .NET Framework 4.7.2 or later, the VSTO Runtime and Microsoft Edge WebView2. The new Outlook, Outlook for Mac, browsers and mobile apps cannot load this VSTO add-in.

## What’s new in beta 2

**Message → AI Assistant** now works in the reading pane. With an inline reply open, **Draft in current reply** writes above existing text without changing the recipients, signature or conversation. Use **Insert into reply** under a chat response or **Insert into message** in a separate compose window. Check the text and recipients before sending. If you switch messages or close the draft during generation, the add-in stops insertion.

## Installation en français

- Enregistrez vos brouillons et fermez Outlook classique. Lancez le programme et sélectionnez Français.
- Cliquez sur **Installer**, puis **Connecter ChatGPT**. Connectez-vous à votre propre compte dans le navigateur. Vous pouvez reprendre cette étape dans le menu Démarrer, sous OutlookAI Personal.
- Ouvrez **Accueil → AI Assistant**. Sélectionnez un message et dictez une consigne. Choisissez **Reply with AI** ou **Reply All with AI**. Avec une réponse déjà ouverte, choisissez **Message → AI Assistant → Draft in current reply**. Le texte est inséré au-dessus de la signature et des échanges, sans modifier les destinataires. Pour reprendre une proposition du chat, cliquez sur **Insert into reply** ou **Insert into message**. L’envoi reste manuel.
- Dans **Settings**, remplacez le mot de passe initial `admin`. Choisissez un modèle disponible pour votre compte. La première connexion privilégie GPT-6.3-Astra si votre catalogue le propose.

Le programme est en bêta et le fichier EXE n’est pas signé par un éditeur vérifié. Windows ou Office peuvent afficher un avertissement. Vérifiez la provenance et l’empreinte avant de décider de l’installer. Ne désactivez aucune protection. Les menus du complément restent en anglais. Pour mettre à jour la bêta 1 de Personal, fermez Outlook et relancez le nouvel installateur sans désinstaller la version précédente. Une autre édition d’OutlookAI bloque l’installation.

## English setup

- Save your work, close classic Outlook and run the installer. Choose **Install**, then **Connect ChatGPT**. Sign in in your browser. Reopen **Connect ChatGPT** in the Windows Start menu to try again.
- Open **Home → AI Assistant**. Select one message, dictate or type your instructions and choose **Reply with AI** or **Reply All with AI**. Review the new reply in Outlook and send it yourself.
- In **Settings**, change the initial password `admin`. The first connection prefers GPT-6.3-Astra when listed for your account. Use **Update Models** to check availability.

**Privacy and access** — Installation is per Windows user. The add-in runs inside Outlook and can read your mailbox. Relevant email text and dictated audio go to OpenAI when you use the corresponding features. This software uses a community integration with ChatGPT OAuth. Account eligibility, limits and service availability can change. The local sign-in file and settings are readable by your Windows account, and are not encrypted by the add-in. Model-initiated mailbox writes start disabled. Do not use confidential mail without appropriate authorization.

**Beta status** — The EXE has no verified publisher signature. Windows or Office may show a warning. Check the source and hash and follow your organization's policies. To upgrade Personal beta 1, close Outlook and run the new installer without uninstalling first. Setup stops if a different OutlookAI installation is registered. The wizard and personal profile checks were tested separately. Clean-machine installation, the full live inline workflow, physical microphones and live distribution lists still need testing.

Remove the app in Windows Settings → Apps → Installed apps after closing Outlook. Removal clears the personal sign-in and settings. Reports and Outlook drafts remain.

SHA-256 — `55b98bb1c1be1d807e7ae13c61aeaeec2a5fb123f3c49034c749da7d5c43aefe`

## Building from source

See [the personal build instructions](Deploy/Personal/README.md) and [the original project documentation](UPSTREAM.md). The original RDS instructions apply to the upstream shared installation. Use the Personal setup above for this fork. The [upstream contribution](https://github.com/kirklandsig/OutlookAI/pull/17) covers dictation, replies and UI changes. The installer is specific to this distribution branch.
