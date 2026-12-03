# SANITYEXTRA 1.0.0.0.11

Final standalone SAL diagnostic release for now. No PowerShell or external watchdog.
Compile `sc32 sanityextra.s`, purge the old macro, and execute sanityextra.mac.
Keep the INI beside the compiled macro. The log is appended there, with ISO timestamps
and compiler-style source coordinates. Set log=false to disable file logging.

Default runtests=false performs environment diagnostics only. Set runtests=true
explicitly to run synchronous native tests. Save work and prefer a disposable TSE
session. No independent timeout is provided: even previously passing calls could hang.

Windows detection covers _WINDOWS_ and _WINDOWSNT_, with environment fallback.
With standard Microsoft CMD as COMSPEC, all eight native tests are enabled.
With tcc.exe as COMSPEC, echo, echo_flags and shell_spaces are skipped; the five
remaining tests are enabled. Other Windows COMSPEC values skip the suite.
Linux enables all eight tests when opted in. COMSPEC is never modified.
To compare CMD and TCC, start separate TSE sessions from the respective shells.

Version 10 observed results on clean TSE 4.50.33: CMD 8 passed; TCC 5 passed,
3 timed out (echo, echo_flags, shell_spaces). These are historical observations,
not version 11 results. Version 11 reports actual passed/failed/skipped counts;
a partial suite is not reported as a full pass. The previous watchdog and its
worker protocol are removed. No explicit TCC invocation experiments are included
because they would recreate the known hang without timeout protection.

Source is ASCII with CRLF. Compile/runtime validation of version 11 is pending.
