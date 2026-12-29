using System;
using System.ComponentModel;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows.Forms;

[assembly: AssemblyVersion("1.1.0.0")]

internal sealed class HemttReleaseLauncher : Form
{
    private readonly CheckBox bundle = new CheckBox { Text = "Bundle A3OVG", Checked = true, AutoSize = true };
    private readonly TextBox version = new TextBox { Width = 120 };
    private readonly CheckBox noBin = new CheckBox { Text = "Skip binarization (test build)", AutoSize = true };
    private readonly Button build = new Button { Text = "Build release", AutoSize = true };
    private readonly Button install = new Button { Text = "Checking HEMTT...", AutoSize = true, Enabled = false };
    private readonly TabControl tabs = new TabControl { Dock = DockStyle.Fill };
    private readonly TextBox log = CreateLog();
    private readonly TextBox diagnostics = CreateLog();
    private readonly Label about = new Label { Dock = DockStyle.Fill, Padding = new Padding(12) };
    private bool running;
    private bool checking;
    private bool upToDate;

    private static string ToolsPath { get { return Path.GetDirectoryName(typeof(HemttReleaseLauncher).Assembly.Location); } }
    private static string UserHemtt {
        get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"Programs\HEMTT\hemtt.exe"); }
    }

    [STAThread]
    private static void Main()
    {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        Application.Run(new HemttReleaseLauncher());
    }

    private HemttReleaseLauncher()
    {
        Text = "Antistasi Ultimate - Release Builder";
        var launcherIcon = Icon.ExtractAssociatedIcon(typeof(HemttReleaseLauncher).Assembly.Location);
        Icon = launcherIcon;
        Disposed += (sender, args) => launcherIcon.Dispose();
        AutoScaleMode = AutoScaleMode.Font;
        ClientSize = new Size(740, 460);
        MinimumSize = new Size(560, 320);
        StartPosition = FormStartPosition.CenterScreen;

        var options = new FlowLayoutPanel { Dock = DockStyle.Top, AutoSize = true, Padding = new Padding(8) };
        options.Controls.AddRange(new Control[] {
            bundle, new Label { Text = "A3OVG tag (blank = latest):", AutoSize = true, Margin = new Padding(10, 6, 3, 0) },
            version, noBin
        });
        var actions = new FlowLayoutPanel { Dock = DockStyle.Bottom, AutoSize = true, Padding = new Padding(8) };
        actions.Controls.AddRange(new Control[] { build, install });
        AddTab("Output", log);
        AddTab("Diagnostics", diagnostics);
        AddTab("About", about);
        Controls.Add(tabs);
        Controls.Add(actions);
        Controls.Add(options);
        AcceptButton = build;

        bundle.CheckedChanged += (sender, args) => version.Enabled = bundle.Checked;
        build.Click += async (sender, args) => await RunAsync(false);
        install.Click += async (sender, args) => await RunAsync(true);
        SetAbout("Checking...", "Checking...");
        Shown += async (sender, args) => await RefreshHemttAsync();
        FormClosing += (sender, args) => {
            if (running) {
                args.Cancel = true;
                MessageBox.Show(this, "Wait for the current operation to finish.", Text);
            }
        };
    }

    private static TextBox CreateLog()
    {
        return new TextBox {
            Dock = DockStyle.Fill, Multiline = true, ReadOnly = true, ScrollBars = ScrollBars.Both,
            WordWrap = false, Font = new Font("Consolas", 9)
        };
    }

    private void AddTab(string title, Control content)
    {
        var page = new TabPage(title);
        page.Controls.Add(content);
        tabs.TabPages.Add(page);
    }

    private static string Quote(string argument)
    {
        return "'" + argument.Replace("'", "''") + "'";
    }

    private static ProcessStartInfo RedirectedProcess(string command, string arguments)
    {
        return new ProcessStartInfo {
            FileName = command, Arguments = arguments, WorkingDirectory = ToolsPath,
            UseShellExecute = false, CreateNoWindow = true,
            RedirectStandardOutput = true, RedirectStandardError = true,
            StandardOutputEncoding = Encoding.UTF8, StandardErrorEncoding = Encoding.UTF8
        };
    }

    private static ProcessStartInfo CreateStartInfo(bool installing, bool bundling, string tag, bool skipBin, bool latestOnly = false)
    {
        var script = Path.Combine(ToolsPath, installing ? "install-hemtt.ps1" : "hemtt-release.ps1");
        if (!File.Exists(script))
            throw new FileNotFoundException("Keep this executable in the checkout's Tools folder, alongside the PowerShell scripts.", script);

        var invocation = "& " + Quote(script);
        if (installing) {
            if (latestOnly)
                invocation += " -LatestVersion";
        } else {
            if (File.Exists(UserHemtt))
                invocation += " -Hemtt " + Quote(UserHemtt);
            if (!bundling)
                invocation += " -A3OVG:$false";
            else if (tag.Length != 0)
                invocation += " -A3OVGVersion " + Quote(tag);
            invocation += " -ReleaseArguments @('--no-color'";
            if (skipBin)
                invocation += ", '--no-bin'";
            invocation += ")";
        }

        var shell = installing ? Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe") : "pwsh.exe";
        // Set the child console encoding before PowerShell reads HEMTT's native output.
        var command = "[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false); " +
            "$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'; " +
            invocation + "; if (-not $?) { exit 1 }";
        var payload = Convert.ToBase64String(Encoding.Unicode.GetBytes(command));
        return RedirectedProcess(shell, "-NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -Command " +
            "\"& ([scriptblock]::Create([Text.Encoding]::Unicode.GetString([Convert]::FromBase64String('" +
            payload + "'))))\"");
    }

    private static string ReadVersion(ProcessStartInfo start)
    {
        using (var process = Process.Start(start)) {
            var output = process.StandardOutput.ReadToEndAsync();
            var errors = process.StandardError.ReadToEndAsync();
            if (!process.WaitForExit(20000)) {
                process.Kill();
                throw new TimeoutException("The version check timed out.");
            }
            if (process.ExitCode != 0)
                throw new InvalidOperationException(errors.Result.Trim());
            var match = Regex.Match(output.Result.Trim(), @"^(?:hemtt\s+)?v?([0-9][0-9A-Za-z.+-]*)$");
            if (!match.Success)
                throw new InvalidOperationException("Unexpected version response: " + output.Result.Trim());
            return match.Groups[1].Value;
        }
    }

    private static string ReadAuVersion()
    {
        var source = File.ReadAllText(Path.Combine(ToolsPath, @"..\A3A\addons\core\Includes\script_version.hpp"));
        var parts = new[] { "MAJOR", "MINOR", "PATCHLVL", "BUILD" };
        for (int index = 0; index < parts.Length; index++) {
            var match = Regex.Match(source, @"(?m)^\s*#define[ \t]+" + parts[index] + @"[ \t]+(\d+)\b");
            if (!match.Success)
                throw new InvalidDataException("Missing AU version field: " + parts[index]);
            parts[index] = match.Groups[1].Value;
        }
        return string.Join(".", parts);
    }

    private void SetAbout(string installed, string latest)
    {
        string au;
        try { au = ReadAuVersion(); }
        catch (IOException error) { au = "Unavailable (" + error.Message + ")"; }
        catch (InvalidDataException error) { au = "Unavailable (" + error.Message + ")"; }
        catch (UnauthorizedAccessException error) { au = "Unavailable (" + error.Message + ")"; }
        about.Text = "AU version: " + au + Environment.NewLine +
            "Builder version: " + typeof(HemttReleaseLauncher).Assembly.GetName().Version.ToString(3) + Environment.NewLine +
            "HEMTT version: " + installed + Environment.NewLine + "Latest HEMTT: " + latest;
    }

    private async Task RefreshHemttAsync()
    {
        checking = true;
        install.Enabled = false;
        var installedTask = Task.Run(() => ReadVersion(RedirectedProcess(
            File.Exists(UserHemtt) ? UserHemtt : "hemtt.exe", "--version")));
        var latestTask = Task.Run(() => ReadVersion(CreateStartInfo(true, false, "", false, true)));
        string installed = null, latest = null;
        bool present = true;
        try { installed = await installedTask; }
        catch (Win32Exception error) {
            if (error.NativeErrorCode == 2)
                present = false;
            else
                AppendLine(diagnostics, "Installed HEMTT check failed: " + error.Message);
        }
        catch (Exception error) { AppendLine(diagnostics, "Installed HEMTT check failed: " + error.Message); }
        try { latest = await latestTask; }
        catch (Exception error) { AppendLine(diagnostics, "Latest HEMTT check failed: " + error.Message); }

        upToDate = installed != null && installed == latest;
        install.Text = upToDate ? "HEMTT is up to date" :
            (!present ? "Install HEMTT" : (latest == null ? "Check for HEMTT update" : "Update HEMTT"));
        SetAbout(installed ?? (present ? "Unavailable" : "Not installed"), latest ?? "Unavailable");
        checking = false;
        install.Enabled = !running && !upToDate;
    }

    private async Task RunAsync(bool installing)
    {
        running = true;
        build.Enabled = install.Enabled = false;
        log.Clear();
        diagnostics.Clear();
        tabs.SelectedIndex = 0;
        try {
            var start = CreateStartInfo(installing, bundle.Checked, version.Text.Trim(), noBin.Checked);
            int result = await Task.Run(() => {
                using (var process = new Process { StartInfo = start }) {
                    process.OutputDataReceived += (sender, args) => RouteOutput(args.Data, false);
                    process.ErrorDataReceived += (sender, args) => RouteOutput(args.Data, true);
                    process.Start();
                    process.BeginOutputReadLine();
                    process.BeginErrorReadLine();
                    process.WaitForExit();
                    return process.ExitCode;
                }
            });
            log.AppendText(Environment.NewLine + (result == 0
                ? (installing ? "HEMTT installation completed." : @"Release complete. Find the ZIPs in A3A\releases.")
                : "Failed (exit code " + result + "). See the Diagnostics tab.") + Environment.NewLine);
            if (installing)
                await RefreshHemttAsync();
        }
        catch (Exception error) {
            log.AppendText("Unable to start the operation. See the Diagnostics tab." + Environment.NewLine);
            AppendLine(diagnostics, error.Message);
            if (!installing)
                AppendLine(diagnostics, "Building requires PowerShell 7 (pwsh.exe) on PATH and HEMTT.");
        }
        finally {
            running = false;
            build.Enabled = true;
            install.Enabled = !checking && !upToDate;
        }
    }

    private void RouteOutput(string line, bool isErrorStream)
    {
        if (line != null)
            BeginInvoke(new Action(() => AppendLine(
                isErrorStream || Regex.IsMatch(line, @"^\s*(?:WARN|ERROR)\s") ? diagnostics : log, line)));
    }

    private static void AppendLine(TextBox destination, string line)
    {
        destination.AppendText(line + Environment.NewLine);
    }
}
