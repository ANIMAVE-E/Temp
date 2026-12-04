# Fix World-Writable Web Directory

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Security for DevSecOps |
| Skills | Directory Navigation, File Metadata, Permission Modes, Permission Modification, File Ownership, Connectivity Testing, Access Control Models |
| Lab page | [https://labex.io/labs/linux-fix-world-writable-web-directory-662311](https://labex.io/labs/linux-fix-world-writable-web-directory-662311) |

> Fix an overpermissive Linux uploads directory by removing world-write access while preserving the application's write path.

## Steps

1. Introduction
2. Remove the World-Write Permission *(checked)*
3. Summary

---

## 1. Introduction

You are reviewing a Linux web application after a hurried troubleshooting change. The application still needs to write generated files into its uploads directory, but the current directory mode is far too broad and allows any local user to modify that content.

Before the host is handed back, you need to restore a safer permission boundary without breaking the application's write path. This is a common integrity hardening task after temporary chmod-based fixes.

The boundary is write authority over web-served content: the application writer needs access, but every local user should not be able to modify uploads.

## 2. Remove the World-Write Permission

You are reviewing a web upload area after a temporary permissions change. The application still needs to write uploaded content, but the upload directory was opened to every local user, which weakens the integrity boundary around web-served files.

This fix is about tightening the directory without breaking the application writer. Inspect the current ownership, remove world-write, and then prove both the application write path and HTTP reads still behave normally.

The correct remediation should feel conservative: keep the path, owner, group workflow, and web behavior intact while removing only unnecessary write access.

### Current Situation

The project lives at `/home/labex/project`.

The site is already running on the exercise port. The upload path is `webroot/uploads`, and the project includes `app-write-check.sh` to simulate the application write path.

### Scope

Focus on port `18580`, `webroot/uploads`, and the provided write check script.

Leave other host paths alone. Do not move the uploads directory or replace it with a different path.

### Your Goal

- Move to `/home/labex/project`.
- Inspect `webroot/uploads` ownership and permissions.
- Correct the directory mode to drop world-write without breaking group access for `webapp`.
- Run `./app-write-check.sh` as the `webapp` user to prove writes still succeed.
- Fetch the site root and a file under uploads over HTTP on `18580`.

### Acceptance Criteria

- `webroot/uploads` is no longer world-writable.
- The `webapp` write path still succeeds through the provided check script.
- The site root and an uploaded file remain reachable over HTTP on port `18580`.
- The uploads directory remains in its original project path.

### Hints

<details>
<summary>How do I see the problem?</summary>

From the project directory, run `ls -ld webroot/uploads` and look for the world-write bit in the mode string.

</details>

<details>
<summary>What change keeps the app working?</summary>

The directory is owned by `labex:webapp`. After editing, owner and group still need write access, but others should not. Use `sudo chmod` on that directory only, then rerun `app-write-check.sh` and your `curl` smoke tests.

</details>

*This step is checked by the lab.*

## 3. Summary

In this challenge, you cleaned up a realistic post-troubleshooting permission problem on a Linux web application. You removed world-write access from the uploads directory, preserved the application's write path, and confirmed that the web content still worked. This is a common integrity hardening task: keep required application writes while removing overly broad local modification rights.

The upload path remains usable by the application role, but it is no longer writable by every local user.

