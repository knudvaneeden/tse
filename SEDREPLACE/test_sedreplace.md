# SEDREPLACE test plan
Version 1.0.0.0.3 - 2026-12-08

Extract a fresh copy for each destructive test. Compile `sc32 sedreplace.s` and run the macro.

1. Default operation replace, foobar -> barfoo, ix, sample_archives, archives=no, hidden=no. Accept changes. Expect the ordinary sample files to change; all archive bytes unchanged. The CRLF sample becomes `barfoo and barfoo`, `barfoo barfoo`, `unchanged line` with original CRLF.
2. On fresh sample use `(foo)(bar)` -> `\2\1` with x. Expect lowercase foobar to change; uppercase FOOBAR remains.
3. Without x, replace foobar with `a&b\c` and verify literal output. With x, replace foobar with `<DELETE>` and verify deletion.
4. Reject changes with N, or stop with Q before accepting: originals unchanged. O accepts only one changed member; R accepts all remaining members.
5. Repeat with archives=yes. Inspect ZIP/JAR and nested ZIP first, then TAR/TGZ/7Z/RAR with the configured archive tools. Check that backups restore original contents. Verify no archive changes when no matches exist.
6. Set an invalid SedExecutable path, or use invalid regex `(` with x. Verify error and no original changes.
7. Verify logs include sed executable, script, accepted/updated physical files, and errors. Set CreateLog=false and repeat to check no new log is written.
8. Check inherited search operation separately (native TSE regex). Verify CtrlAlt G and clickable results.

The supplied original archive fixtures are unchanged from the template. The extra sedreplace_sample.txt contains two case variants and repeated matches. Windows tests are not yet executed.

Version 2 regression: verify that validation and both ordinary text files complete without the STDIN binary-mode error. Inspect the log for SED exit=0 and verify CRLF bytes and backups.

Version 3 regression: check validation and both ordinary files for SED exit=0, stdout bytes=0, and no bad file descriptor errors. Verify CRLF and backups. Test from TCC and CMD.
