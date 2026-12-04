# SANITYEXTRA 1.0.0.0.12

Standalone SAL; no PowerShell or external watchdog. Compile `sc32 sanityextra.s`,
purge the old macro and execute sanityextra.mac. Keep the INI beside the MAC.
Logging defaults to on and appends to sanityextra.log beside the MAC.

Default runtests=false performs diagnostics only. Set runtests=true to execute
native tests. Save work and use a disposable TSE session for the first run.
No independent timeout exists. A synchronous Capture or Shell call can hang.

Windows CMD and TCC environments use identical tests: explicit System32 cmd.exe
/d /c for both echo tests, and /d /s /c for the script with spaces in its path.
COMSPEC is not changed. The other five tests retain their native calls.
This tests functional compatibility in a TCC environment, NOT native TCC echo
or batch handling. If System32 cmd.exe is missing, the three shell tests skip.
Unknown COMSPEC names skip the Windows suite. Linux retains the existing tests.

Version 10 observed CMD 8 passes and TCC 5 passes with 3 timeouts. Version 12
is an unverified workaround for the three timeouts, not a fix in TSE itself.
Check the BEGIN log records if a call hangs. Expected 8 passes in both environments
is a target, not a verified result. Source is ASCII with CRLF line endings.
