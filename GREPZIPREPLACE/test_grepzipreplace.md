# GREPZIPREPLACE 1.0.0.0.7 tests

Compile with sc32 grepzipreplace.s and run grepzipreplace.mac. Test only disposable copies. Create a file containing foobar twice, set replacement barfoo, and test ixn (both changed with no confirmation), ix (N then Y changes second only), O (one then stop), R (all remaining), Q (stop, keeping prior accepted changes). Test literal i, regex ix, <DELETE>, and hidden yes/no. Restore or remove backups between runs. Repeat with sample archives including nested archives, using installed 7z.exe and rar.exe. Verify content and backups. Test search-only mode separately. Windows execution and SAL compilation are not verified here.


Version 5 regression checks: use a disposable text file with foobar, choose ixn and enter n/n, then restore and repeat with N/NO, false/0 and off/no. Test y/yes with archives and hidden files. Confirm the log records raw and normalized settings and UPDATED with backup. Enter invalid value to confirm a specific error and no writes. Set CreateLog=false and verify no new log is created. Test search log timestamp format and verify only one console return prompt.

Version 6: repeat the six-file sample run with i and R. Expect updated=6, failed=0 if all originals still contain foobar. Verify extracted archive text and ordinary file text, and original backup hashes. Leave version 5 backups in place to verify unique backup names. Repeat on NTFS and removable media; check COMMIT method and rollback logs. Windows execution remains unverified.

Version 7: use a fresh sample_archives directory. With archives enabled and foobar -> barfoo, expect eight physical files updated, zero failures, including grepzip_sample.zip and grepzip_sample_nested.zip. Independently extract both ZIP levels and check the text. Do not mix with previously modified samples.
