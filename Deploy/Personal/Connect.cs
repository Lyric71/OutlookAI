using System;
using System.Diagnostics;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Threading;
using System.Windows.Forms;
using OutlookAI;
using OutlookAI.Services;
using OutlookAI.Services.Models;

internal sealed class Connect : Form
{
    private static bool Fr => CultureInfo.CurrentUICulture.TwoLetterISOLanguageName == "fr";
    private static string L(string english, string french) => Fr ? french : english;
    private readonly CancellationTokenSource lifetime = new CancellationTokenSource();
    private readonly Button action = new Button();
    private readonly Label status = new Label();
    private bool ready;

    [STAThread]
    private static int Main(string[] args)
    {
        if (Config.CodexAuthPath != Path.Combine(Environment.GetFolderPath(
            Environment.SpecialFolder.LocalApplicationData), "OutlookAI", "Personal", "auth.json")) return 2;
        if (args.Contains("--check")) return 0;
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        Application.Run(new Connect());
        return 0;
    }

    private Connect()
    {
        Text = "OutlookAI Personal";
        Font = new Font("Segoe UI", 10);
        BackColor = Color.White;
        ForeColor = Color.FromArgb(24, 45, 72);
        StartPosition = FormStartPosition.CenterScreen;
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        ClientSize = new Size(510, 327);
        var heading = new Label { Text = L("Connect ChatGPT", "Connecter ChatGPT"),
            Font = new Font("Segoe UI Semibold", 17), Bounds = new Rectangle(24, 22, 460, 42) };
        var note = new Label { Bounds = new Rectangle(26, 78, 456, 102), Text = L(
            "Sign in through your browser. Your session is saved under this Windows profile. Using the assistant sends relevant email content and any dictated audio to OpenAI. Review each reply before sending.",
            "Connectez-vous dans votre navigateur. La session reste dans votre profil Windows. Le contenu utile des e-mails et les dictées sont transmis à OpenAI. Relisez chaque réponse avant l’envoi.") };
        status.Bounds = new Rectangle(26, 183, 452, 77);
        status.ForeColor = Color.FromArgb(66, 87, 113);
        status.Text = L("You can also connect later from the Windows Start menu.",
            "Vous pouvez aussi vous connecter plus tard depuis le menu Démarrer.");
        action.Text = L("Sign in with ChatGPT", "Connexion à ChatGPT");
        action.Bounds = new Rectangle(265, 263, 218, 39);
        action.FlatStyle = FlatStyle.Flat;
        action.ForeColor = Color.White;
        action.BackColor = Color.FromArgb(15, 100, 181);
        action.Click += OnClickAction;
        var close = new Button { Bounds = new Rectangle(26, 263, 112, 39), FlatStyle = FlatStyle.Flat,
            Text = L("Close", "Fermer"), DialogResult = DialogResult.Cancel };
        close.FlatAppearance.BorderColor = Color.FromArgb(212, 222, 234);
        CancelButton = close;
        AcceptButton = action;
        Controls.AddRange(new Control[] { heading, note, status, action, close });
        FormClosing += (s, e) => lifetime.Cancel();
    }

    private async void OnClickAction(object sender, EventArgs e)
    {
        action.Enabled = false;
        try
        {
            if (ready)
            {
                Process.Start(new ProcessStartInfo("outlook.exe", "/recycle") { UseShellExecute = true });
                Close();
                return;
            }
            using (var auth = new CodexAuthService(Config.CodexAuthPath))
            using (var http = new HttpClient())
            {
                status.Text = L("Finish signing in in your browser.", "Validez la connexion dans votre navigateur.");
                if (auth.GetStatus().State != AuthState.Authenticated)
                    await auth.SignInAsync(lifetime.Token);
                status.Text = L("Checking available models…", "Vérification des modèles disponibles…");
                var updater = new ModelCatalogUpdater(http, new ModelCatalogStore());
                using (var ct = CancellationTokenSource.CreateLinkedTokenSource(lifetime.Token))
                {
                    ct.CancelAfter(TimeSpan.FromSeconds(90));
                    var update = await updater.UpdateAsync(auth, Config.ModelCatalog, "", new string[0], ct.Token);
                    if (!update.Succeeded || !(update.Save.SharedSaved || update.Save.UserSaved))
                        throw new InvalidOperationException(L("Model refresh failed. Retry or use Settings in Outlook.",
                            "Actualisation impossible. Réessayez ou utilisez Settings dans Outlook."));
                    Config.ModelCatalog = update.Catalog;
                    Config.ReloadConfigFiles();
                    if (!Config.ModelsNamedInConfig.Any() && update.Catalog.ListedSlugs.Contains("gpt-6.3-astra"))
                    {
                        Config.Model = "gpt-6.3-astra";
                        var error = Config.SaveSettings(new[] { "Model" });
                        if (error != null) throw new InvalidOperationException(error);
                    }
                }
                ready = true;
                status.Text = L("Connected. Open Home → AI Assistant in classic Outlook. Model: ",
                    "Connexion réussie. Dans Outlook classique, ouvrez Accueil → AI Assistant. Modèle : ") + Config.EffectiveModel;
                action.Text = L("Open classic Outlook", "Ouvrir Outlook classique");
            }
        }
        catch (Exception ex)
        {
            if (!IsDisposed) status.Text = ex.Message;
        }
        finally { if (!IsDisposed) action.Enabled = true; }
    }
}
