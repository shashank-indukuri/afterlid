# Security

Please report vulnerabilities through [GitHub private vulnerability reporting](https://github.com/shashank-indukuri/afterlid/security/advisories/new), not public issues.

## What Afterlid can do as root

Only what `/etc/sudoers.d/afterlid` allows: `/usr/bin/pmset -a disablesleep 0` and `/usr/bin/pmset -a disablesleep 1`, with exactly those arguments. There is no helper tool, no setuid binary and no script that root runs.

The file is created by **Enable Lid-Closed Mode** after an administrator password prompt. The user name in it is checked against `[A-Za-z0-9._-]`, and the file is validated with `visudo -c` before it is installed with mode 0440, owned by root:wheel.

## Data

Afterlid has no network code. Its event log stays in `~/Library/Logs/Afterlid` with mode 0600.

## Verifying a release

```
shasum -a 256 -c SHA256SUMS
gh attestation verify Afterlid-<version>.zip -R shashank-indukuri/afterlid
```
