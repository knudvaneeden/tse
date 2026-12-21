// taskbarorder 1.0.0.0.4
// Windows 11 native taskbar, no injection or Explorer restart.
// Compile with .NET Framework 4.x csc.exe; see build.bat.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Windows;
using System.Windows.Automation;
using Forms = System.Windows.Forms;

internal static class TaskbarOrder
{
    const string Version = "1.0.0.0.4";
    const int Unknown = Int32.MaxValue;
    static readonly string Folder = AppDomain.CurrentDomain.BaseDirectory;
    static readonly string IniPath = Path.Combine(Folder, "taskbarorder.ini");
    static readonly string LogPath = Path.Combine(Folder, "taskbarorder.log");
    static readonly StringBuilder Log = new StringBuilder();
    static Settings Opt;

    [StructLayout(LayoutKind.Sequential)] struct POINT {
        public int X, Y;
        public POINT(int x, int y) { X = x; Y = y; }
    }
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindow(string cls, string name);
    [DllImport("user32.dll")] static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] static extern bool GetCursorPos(out POINT point);
    [DllImport("user32.dll")] static extern short GetAsyncKeyState(int key);
    [DllImport("user32.dll")] static extern IntPtr WindowFromPoint(POINT point);
    [DllImport("user32.dll")] static extern IntPtr GetAncestor(IntPtr hwnd, uint flag);
    // Native INPUT contains an aligned MOUSEINPUT union. MOUSEINPUT is
    // the largest union member (40-byte INPUT on x64, 28-byte on x86).
    [StructLayout(LayoutKind.Sequential)] struct MOUSEINPUT {
        public int dx, dy;
        public uint mouseData, dwFlags, time;
        public UIntPtr dwExtraInfo;
    }
    [StructLayout(LayoutKind.Sequential)] struct INPUT {
        public uint type;
        public MOUSEINPUT mi;
    }
    [DllImport("user32.dll", SetLastError=true)]
    static extern uint SendInput(uint count, [In] INPUT[] inputs, int size);
    [DllImport("user32.dll")] static extern int GetSystemMetrics(int index);
    const uint MouseMove = 0x0001, LeftDown = 0x0002, LeftUp = 0x0004;
    const uint MoveNoCoalesce = 0x2000, VirtualDesk = 0x4000, Absolute = 0x8000;
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr context);

    sealed class Settings {
        public readonly SortedDictionary<int,string[]> Order = new SortedDictionary<int,string[]>();
        public readonly Dictionary<int,string[]> Processes = new Dictionary<int,string[]>();
        public bool RequireRunning = true, Confirm = false, ShowSuccess = false, Logging = false;
        public int DragSpeed = 200, Settle = 750, MaxMoves = 20;
        public string[] RunningMarkers = new string[] { "running window", "actief venster", "actieve vensters" };
    }
    sealed class Button {
        public string Name, Id, Help, ClassName, Why;
        public int Rank = Unknown;
        public Rect Bounds;
    }

    static void Add(string s) { Log.AppendLine(s); }
    static string Clean(string s) { return (s ?? "").Replace("\r"," ").Replace("\n"," "); }
    static void Flush() {
        if (Opt != null && Opt.Logging)
            File.WriteAllText(LogPath, Log.ToString(), new UTF8Encoding(true));
    }
    static string ReportNotice() {
        return Opt != null && Opt.Logging
            ? "Log (if written): " + LogPath
            : "File logging disabled. Set logging=1 in taskbarorder.ini for diagnostics.";
    }
    static void Box(string s, bool error) {
        Forms.MessageBox.Show(s, "taskbarorder " + Version,
            Forms.MessageBoxButtons.OK, error ? Forms.MessageBoxIcon.Warning : Forms.MessageBoxIcon.Information);
    }
    static string[] Alternatives(string s) {
        return s.Split('|').Select(x => x.Trim()).Where(x => x.Length != 0).ToArray();
    }
    static bool BoolValue(string s) {
        if (s == "1") return true;
        if (s == "0") return false;
        throw new FormatException("Expected 0 or 1, got: " + s);
    }
    static int Range(string s, int min, int max) {
        int n;
        if (!Int32.TryParse(s, NumberStyles.None, CultureInfo.InvariantCulture, out n) || n < min || n > max)
            throw new FormatException("Expected " + min + ".." + max + ", got: " + s);
        return n;
    }
    static Settings ReadSettings() {
        Settings s = new Settings();
        string section = "";
        HashSet<string> keys = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        int lineNo = 0;
        foreach (string raw in File.ReadAllLines(IniPath)) {
            ++lineNo;
            string line = raw.Trim();
            if (line.Length == 0 || line.StartsWith(";") || line.StartsWith("#")) continue;
            if (line.StartsWith("[") && line.EndsWith("]")) {
                section = line.Substring(1,line.Length-2).Trim().ToLowerInvariant();
                if (section != "order" && section != "processes" && section != "settings")
                    throw new FormatException("Unknown section on INI line " + lineNo);
                continue;
            }
            int eq = line.IndexOf('=');
            if (eq <= 0) throw new FormatException("Expected key=value on INI line " + lineNo);
            string key = line.Substring(0,eq).Trim().ToLowerInvariant();
            string value = line.Substring(eq+1).Trim();
            if (!keys.Add(section + ":" + key)) throw new FormatException("Duplicate INI key: " + key);
            if (section == "order" || section == "processes") {
                int n = Range(key, 1, 9999);
                string[] aliases = Alternatives(value);
                if (aliases.Length == 0) throw new FormatException("No aliases for INI line " + lineNo);
                if (section == "order") s.Order.Add(n,aliases); else s.Processes.Add(n,aliases);
            } else if (section == "settings") {
                switch (key) {
                    case "requirerunning": s.RequireRunning = BoolValue(value); break;
                    case "confirmrestore": s.Confirm = BoolValue(value); break;
                    case "showsuccess": s.ShowSuccess = BoolValue(value); break;
                    case "logging": s.Logging = BoolValue(value); break;
                    case "runningmarkers": s.RunningMarkers = Alternatives(value); break;
                    case "dragspeedpercent": s.DragSpeed = Range(value, 25, 300); break;
                    case "settlemilliseconds": s.Settle = Range(value, 500, 5000); break;
                    case "maxmoves": s.MaxMoves = Range(value, 1, 100); break;
                    default: throw new FormatException("Unknown INI setting: " + key);
                }
            } else throw new FormatException("INI key outside a section: " + key);
        }
        if (s.Order.Count == 0) throw new FormatException("[Order] is empty.");
        return s;
    }

    static bool Includes(string value, string[] terms) {
        return terms.Any(t => value.IndexOf(t, StringComparison.OrdinalIgnoreCase) >= 0);
    }
    static List<int> Matches(string value) {
        return Opt.Order.Where(kv => Includes(value,kv.Value)).Select(kv => kv.Key).ToList();
    }
    static bool HasMainWindow(int rank) {
        string[] names;
        if (!Opt.Processes.TryGetValue(rank,out names)) return false;
        foreach (string value in names) {
            Process[] processes = Process.GetProcessesByName(Path.GetFileNameWithoutExtension(value));
            try {
                foreach (Process proc in processes) {
                    try { if (proc.MainWindowHandle != IntPtr.Zero) return true; }
                    catch (InvalidOperationException) {}
                    catch (System.ComponentModel.Win32Exception) {}
                }
            } finally {
                foreach (Process proc in processes) proc.Dispose();
            }
        }
        return false;
    }
    static void Classify(Button b) {
        List<int> matched = Matches(b.Id);
        string basis = "AutomationId";
        if (matched.Count == 0) { matched = Matches(b.Name); basis = "Name"; }
        if (matched.Count == 0) { b.Why = "unlisted"; return; }
        if (matched.Count != 1) { b.Why = "ambiguous aliases; not moved directly"; return; }
        int rank = matched[0];
        if (Opt.RequireRunning && !Includes(b.Name + " " + b.Help, Opt.RunningMarkers) && !HasMainWindow(rank)) {
            b.Why = "match " + rank + ", running state not established";
            return;
        }
        b.Rank = rank;
        b.Why = "match by " + basis;
    }
    static bool IsTaskButton(string cls) {
        return String.Equals(cls, "Taskbar.TaskListButtonAutomationPeer", StringComparison.OrdinalIgnoreCase)
            || String.Equals(cls, "Taskbar.TaskListButton", StringComparison.OrdinalIgnoreCase);
    }
    static List<Button> Snapshot(bool diagnostic) {
        IntPtr tray = FindWindow("Shell_TrayWnd",null);
        if (tray == IntPtr.Zero) throw new InvalidOperationException("Primary taskbar (Shell_TrayWnd) not found.");
        AutomationElement root = AutomationElement.FromHandle(tray);
        Rect bar = root.Current.BoundingRectangle;
        if (bar.IsEmpty || bar.Width < bar.Height || bar.Height < 12)
            throw new InvalidOperationException("Only a visible horizontal primary taskbar is supported.");
        AutomationElementCollection items = root.FindAll(TreeScope.Descendants, Condition.TrueCondition);
        List<Button> buttons = new List<Button>();
        foreach (AutomationElement a in items) {
            string cls = a.Current.ClassName ?? "";
            Rect rect = a.Current.BoundingRectangle;
            if (diagnostic && a.Current.ControlType == ControlType.Button)
                Add("UIA button: class=" + Clean(cls) + " | id=" + Clean(a.Current.AutomationId)
                    + " | name=" + Clean(a.Current.Name) + " | rect=" + rect);
            if (!IsTaskButton(cls) || rect.IsEmpty || rect.Width < 8 || rect.Height < 8 || a.Current.IsOffscreen)
                continue;
            Point center = new Point(rect.X + rect.Width/2,rect.Y + rect.Height/2);
            if (!bar.Contains(center)) continue;
            if (buttons.Any(x => x.Bounds == rect)) continue;
            Button b = new Button { Name=Clean(a.Current.Name), Id=Clean(a.Current.AutomationId),
                Help=Clean(a.Current.HelpText), ClassName=cls, Bounds=rect };
            Classify(b);
            buttons.Add(b);
        }
        buttons = buttons.OrderBy(b => b.Bounds.X).ToList();
        if (buttons.Count == 0) throw new InvalidOperationException("No visible native Windows 11 task-list buttons detected. See the UIA button diagnostic in the log (run list).");
        for (int i=1;i<buttons.Count;i++) {
            if (buttons[i].Bounds.X < buttons[i-1].Bounds.Right - 2)
                throw new InvalidOperationException("Task buttons overlap or use a multi-row layout; not supported.");
        }
        return buttons;
    }
    static string RankText(Button b) { return b.Rank == Unknown ? "-" : b.Rank.ToString(); }
    static void Dump(string title, List<Button> buttons) {
        Add(""); Add(title);
        for (int i=0;i<buttons.Count;i++) {
            Button b = buttons[i];
            Add((i+1) + ". [" + RankText(b) + "] " + b.Name + " | id=" + b.Id
                + " | " + b.Why + " | help=" + b.Help + " | rect=" + b.Bounds);
        }
    }
    static string Summary(List<Button> buttons) {
        return String.Join(Environment.NewLine, buttons.Take(12).Select((b,i) =>
            (i+1) + ". [" + RankText(b) + "] " + (b.Name.Length > 90 ? b.Name.Substring(0,90)+"..." : b.Name)))
            + (buttons.Count > 12 ? Environment.NewLine + "... more in log" : "");
    }
    static long Inversions(IEnumerable<int> ranks) {
        int[] a = ranks.ToArray();
        long n = 0;
        for (int i=0;i<a.Length;i++) for (int j=i+1;j<a.Length;j++) if (a[i] > a[j]) ++n;
        return n;
    }
    static int[] Ranks(List<Button> b) { return b.Select(x=>x.Rank).ToArray(); }
    static bool SameRanks(List<Button> a, List<Button> b) {
        return Ranks(a).OrderBy(n=>n).SequenceEqual(Ranks(b).OrderBy(n=>n));
    }
    static bool KeyDown(int key) { return (GetAsyncKeyState(key) & 0x8000) != 0; }
    static void CheckInput() {
        if (KeyDown(0x1B) || KeyDown(1) || KeyDown(2) || KeyDown(4)
            || KeyDown(0x10) || KeyDown(0x11) || KeyDown(0x12) || KeyDown(0x5B) || KeyDown(0x5C))
            throw new OperationCanceledException("Escape or mouse/modifier button pressed. Operation stopped.");
    }
    static void Inject(uint flags, int x, int y) {
        INPUT input = new INPUT();
        input.type = 0;
        input.mi.dwFlags = flags;
        input.mi.dx = x;
        input.mi.dy = y;
        uint sent = SendInput(1,new INPUT[]{input},Marshal.SizeOf(typeof(INPUT)));
        if (sent != 1)
            throw new InvalidOperationException("SendInput rejected mouse event 0x" +
                flags.ToString("X") + "; Win32 error " + Marshal.GetLastWin32Error() +
                ". Check desktop permissions/integrity level.");
    }
    static int Normalize(int coordinate, int origin, int extent) {
        long offset = (long)coordinate - origin;
        if (extent <= 0 || offset < 0 || offset >= extent)
            throw new InvalidOperationException("Mouse point is outside the virtual desktop.");
        // Map to the middle of the pixel's normalized interval.
        return (int)Math.Min(65535, (offset * 65536 + 32768) / extent);
    }
    static void Position(POINT p) {
        int x = Normalize(p.X,GetSystemMetrics(76),GetSystemMetrics(78));
        int y = Normalize(p.Y,GetSystemMetrics(77),GetSystemMetrics(79));
        Inject(MouseMove | MoveNoCoalesce | VirtualDesk | Absolute,x,y);
    }
    static POINT Cursor() {
        POINT p;
        if (!GetCursorPos(out p)) throw new InvalidOperationException("Cannot read cursor position.");
        return p;
    }
    static string XY(POINT p) { return "(" + p.X + "," + p.Y + ")"; }
    static void CheckPosition(POINT expected) {
        POINT p = Cursor();
        if (Math.Abs(p.X-expected.X)>2 || Math.Abs(p.Y-expected.Y)>2)
            throw new InvalidOperationException("Mouse position mismatch. Expected " + XY(expected) +
                ", actual " + XY(p) + ". Stop to avoid an incorrect drag.");
    }
    static int ScaleDelay(int milliseconds, int speedPercent) {
        return Math.Max(1, (milliseconds * 100 + speedPercent / 2) / speedPercent);
    }
    static int DragDelay(int milliseconds) {
        return ScaleDelay(milliseconds,Opt.DragSpeed);
    }
    static void WaitEscape(int ms) {
        Stopwatch sw = Stopwatch.StartNew();
        while (sw.ElapsedMilliseconds < ms) {
            if (KeyDown(0x1B)) throw new OperationCanceledException("Escape pressed during drag.");
            Thread.Sleep(20);
        }
    }
    static bool OnTray(POINT p, IntPtr tray) {
        IntPtr hit = WindowFromPoint(p);
        return hit == tray || GetAncestor(hit,2) == tray;
    }
    static void Drag(Button from, Button before) {
        CheckInput();
        IntPtr tray = FindWindow("Shell_TrayWnd",null);
        POINT start = new POINT((int)(from.Bounds.X+from.Bounds.Width/2),(int)(from.Bounds.Y+from.Bounds.Height/2));
        POINT end = new POINT((int)(before.Bounds.X+before.Bounds.Width*0.15),(int)(before.Bounds.Y+before.Bounds.Height/2));
        if (tray == IntPtr.Zero || !OnTray(start,tray) || !OnTray(end,tray))
            throw new InvalidOperationException("Taskbar is covered or unavailable. No drag started.");
        POINT old = Cursor();
        int expectedSize=IntPtr.Size==8 ? 40 : 28;
        if (Marshal.SizeOf(typeof(INPUT))!=expectedSize)
            throw new InvalidOperationException("Unexpected native INPUT structure size.");
        Add("Timing: speed=" + Opt.DragSpeed + "% | hover/down=" + DragDelay(180) + " ms | step=" + DragDelay(35) + " ms | drop hold=" + DragDelay(600) + " ms | release hold=" + DragDelay(500) + " ms | settle=" + Opt.Settle + " ms");
        Add("SendInput drag: " + XY(start) + " -> " + XY(end) +
            " | INPUT size=" + expectedSize +
            " | virtual desktop=" + GetSystemMetrics(76) + "," + GetSystemMetrics(77) +
            "," + GetSystemMetrics(78) + "," + GetSystemMetrics(79));
        Flush();
        bool down = false;
        try {
            Position(start); WaitEscape(DragDelay(180)); CheckInput(); CheckPosition(start);
            if (!OnTray(start,tray) || !OnTray(end,tray))
                throw new InvalidOperationException("Taskbar changed before drag.");
            Inject(LeftDown,0,0); down = true;
            WaitEscape(DragDelay(180));
            Add("Mouse down inserted; async left button=" + KeyDown(1));
            Flush();
            // Move using real injected move events rather than SetCursorPos.
            int steps = Math.Max(12, Math.Min(120, Math.Abs(start.X-end.X)/7));
            for (int i=1;i<=steps;i++) {
                if (KeyDown(0x1B)) throw new OperationCanceledException("Escape pressed during drag.");
                Position(new POINT(start.X+(end.X-start.X)*i/steps,start.Y+(end.Y-start.Y)*i/steps));
                Thread.Sleep(DragDelay(35));
            }
            CheckPosition(end);
            Add("Reached drop target " + XY(Cursor()) + "; holding for " + DragDelay(600) + " ms.");
            Flush();
            WaitEscape(DragDelay(600));
            CheckPosition(end);
            Inject(LeftUp,0,0); down = false;
            Add("Mouse up inserted; leaving pointer at drop target for " + DragDelay(500) + " ms.");
            Flush();
            WaitEscape(DragDelay(500));
        } finally {
            if (down) {
                try { Inject(LeftUp,0,0); }
                catch (Exception ex) { Add("SendInput release failed: " + ex.Message); throw; }
            }
            // Only restore the pointer after the shell had time to finalize.
            SetCursorPos(old.X,old.Y);
        }
    }
    static int Restore(List<Button> before) {
        List<Button> current = before;
        for (int moves=0; ; moves++) {
            int[] ranks = Ranks(current);
            int[] sorted = ranks.OrderBy(x=>x).ToArray();
            if (ranks.SequenceEqual(sorted)) return moves;
            if (moves >= Opt.MaxMoves) throw new InvalidOperationException("Maximum move count reached.");
            int target = 0;
            while (ranks[target] == sorted[target]) target++;
            int source = Array.IndexOf(ranks,sorted[target],target+1);
            if (source < 0 || ranks[source] == Unknown) throw new InvalidOperationException("Invalid sorting plan.");
            // Re-read the live rectangles immediately before moving.
            List<Button> live = Snapshot(false);
            if (!Ranks(live).SequenceEqual(ranks)) throw new InvalidOperationException("Taskbar changed before drag; rerun.");
            Add("Move rank " + ranks[source] + " from position " + (source+1) + " before " + (target+1));
            Flush();
            Drag(live[source],live[target]);
            Thread.Sleep(Opt.Settle);
            List<Button> next = Snapshot(false);
            Dump("After drag " + (moves+1),next);
            Flush();
            if (!SameRanks(current,next) || Inversions(Ranks(next)) >= Inversions(ranks))
                throw new InvalidOperationException("Windows did not improve the order as expected. Stopped to avoid repeated incorrect drags.");
            current = next;
        }
    }
    static void SelfTest() {
        Opt = new Settings(); Opt.RequireRunning = false;
        if (ScaleDelay(600,100) != 600 || ScaleDelay(600,200) != 300 ||
            ScaleDelay(35,200) != 18 || ScaleDelay(600,50) != 1200 ||
            ScaleDelay(35,300) != 12 || ScaleDelay(180,25) != 720)
            throw new Exception("Drag speed scaling test failed.");
        Opt.Order.Add(1,new string[]{"Take Command","tcmd.exe"," - TCC","TCC.exe"});
        Opt.Order.Add(2,new string[]{"PaperPort"});
        Opt.Order.Add(3,new string[]{"Google Chrome"});
        Opt.Order.Add(4,new string[]{"SemWare","TSE Editor"});
        Button b = new Button { Id="C:\\Programs\\tcmd.exe", Name="Google Chrome", Help="" };
        Classify(b);
        if (b.Rank != 1) throw new Exception("Id precedence test failed.");
        b = new Button { Id="Window: 0xa7085a", Name="TC 36.52 - TCC - 1 running window", Help="" };
        Classify(b);
        if (b.Rank != 1) throw new Exception("Take Command/TCC regression test failed.");
        if (Marshal.SizeOf(typeof(INPUT)) != (IntPtr.Size == 8 ? 40 : 28))
            throw new Exception("Native INPUT size test failed.");
        if (Normalize(0,0,1920) < 0 || Normalize(1919,0,1920) > 65535 ||
            Normalize(-1920,-1920,3840) >= Normalize(0,-1920,3840))
            throw new Exception("Coordinate normalization test failed.");
        b = new Button { Id="", Name="PaperPort", Help="" }; Classify(b);
        if (b.Rank != 2) throw new Exception("Name matching test failed.");
        b = new Button { Id="", Name="PaperPort - Google Chrome", Help="" }; Classify(b);
        if (b.Rank != Unknown) throw new Exception("Ambiguous match test failed.");
        if (Inversions(new int[]{3,1,Unknown,2,4}) != 4 ||
            Inversions(new int[]{1,2,3,4,Unknown}) != 0)
            throw new Exception("Inversion test failed.");
        Add("Self-test passed (matching and sorting logic; no Windows taskbar movement tested).");
    }
    [STAThread]
    static int Main(string[] args) {
        bool owns = false;
        using (Mutex mutex = new Mutex(false, "Local\\TaskbarOrder-1.0.0.0.4")) {
            try {
                try { owns = mutex.WaitOne(0); } catch (AbandonedMutexException) { owns = true; }
                if (!owns) { Box("Another taskbarorder operation is running.",true); return 2; }
                string action = args.Length == 0 ? "restore" : args[0].ToLowerInvariant();
                if (args.Length > 1 || !new string[]{"restore","list","preview","selftest"}.Contains(action))
                    throw new ArgumentException("Use restore, list, preview or selftest.");
                Add("taskbarorder " + Version + " | " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
                Add("Action: " + action);
                if (action == "selftest") {
                    Settings saved = File.Exists(IniPath) ? ReadSettings() : new Settings();
                    try { SelfTest(); } finally { Opt = saved; }
                    Flush(); Box(Log.ToString(),false); return 0;
                }
                try { if (!SetProcessDpiAwarenessContext(new IntPtr(-4))) SetProcessDPIAware(); }
                catch (EntryPointNotFoundException) { SetProcessDPIAware(); }
                Opt = ReadSettings();
                List<Button> before = Snapshot(action == "list");
                Dump("Current order",before);
                List<Button> desired = before.OrderBy(b=>b.Rank).ToList();
                Dump("Proposed order",desired);
                Flush();
                if (action != "restore") {
                    Box((action == "list" ? "Current visible order:" : "Proposed order (no icons moved):")
                        + Environment.NewLine + Environment.NewLine + Summary(action=="list"?before:desired)
                        + Environment.NewLine + Environment.NewLine + ReportNotice(),false);
                    return 0;
                }
                if (!before.Any(b=>b.Rank != Unknown))
                    throw new InvalidOperationException("No configured running apps recognized. Run list and inspect the log.");
                if (Opt.Confirm && Inversions(Ranks(before)) > 0) {
                    if (Forms.MessageBox.Show("Proposed order:" + Environment.NewLine + Summary(desired)
                        + Environment.NewLine + Environment.NewLine + "Move icons now? Release the mouse and keys after clicking Yes."
                        + Environment.NewLine + "Hold Escape to stop.",
                        "taskbarorder " + Version, Forms.MessageBoxButtons.YesNo,
                        Forms.MessageBoxIcon.Question, Forms.MessageBoxDefaultButton.Button2) != Forms.DialogResult.Yes) {
                        Add("Cancelled by user."); Flush(); return 0;
                    }
                    Thread.Sleep(750);
                }
                List<Button> live = Snapshot(false);
                if (!Ranks(live).SequenceEqual(Ranks(before)))
                    throw new InvalidOperationException("Taskbar changed after preview; rerun.");
                int moved = Restore(live);
                List<Button> final = Snapshot(false);
                Dump("Final visible order",final);
                if (!SameRanks(live,final) || Inversions(Ranks(final)) != 0)
                    throw new InvalidOperationException("Taskbar changed before final verification.");
                Add("Order verified. Moves: " + moved);
                Flush();
                if (Opt.ShowSuccess) Box(moved==0 ? "taskbarorder: already in configured order." : "taskbarorder: order restored; moves: "+moved,false);
                return 0;
            } catch (Exception ex) {
                Add("STOP: " + ex.Message);
                try { Flush(); } catch { }
                Box(ex.Message + Environment.NewLine + ReportNotice(),true);
                return 1;
            } finally { if (owns) mutex.ReleaseMutex(); }
        }
    }
}
