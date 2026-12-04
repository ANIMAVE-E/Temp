# Remove Exposed Backup Archive

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Security for DevSecOps |
| Skills | Directory Navigation, Connectivity Testing, Directory Listing, File Moving and Renaming, Attack Surface, Security Controls |
| Lab page | [https://labex.io/labs/linux-remove-exposed-backup-archive-662313](https://labex.io/labs/linux-remove-exposed-backup-archive-662313) |

> Clean up a Linux web root after troubleshooting by removing an exposed backup archive while keeping the public site available.

## Steps

1. Introduction
2. Remove the Exposed Backup Archive *(checked)*
3. Summary

---

## 1. Introduction

You are reviewing a Linux static site host after a troubleshooting session. The site itself must stay online, but a backup archive was left inside the served web root and is now downloadable over HTTP.

Before the host can be handed back to routine service, you need to confirm the exposure, identify why the file is public, move it into private storage, and verify that the site still works. This is a common cleanup task after emergency copies, snapshots, or one-off maintenance work.

The boundary is the document root: files inside it are public web content, while private backups should live outside that served tree.

## 2. Remove the Exposed Backup Archive

You are reviewing a public web root after a rushed backup handoff. The site still needs to serve normal pages, but a backup archive was left inside the served tree and can be downloaded by anyone who knows the URL.

This is a data exposure cleanup, not a service replacement. Confirm the archive is exposed, move it out of the document root into the prepared private area, and verify that the site still works after the file is no longer public.

Preserve the backup data. A good fix changes where the archive lives relative to the web server, not whether the backup exists at all.

### Current Situation

The project lives at `/home/labex/project`.

The public site is already running on the exercise port. The project contains a served `webroot/` and a `private-backups/` directory intended for files that should not be mapped by the web server.

### Scope

Focus on `site-backup.tar.gz`, the project `webroot/`, the existing `private-backups/` directory, and HTTP URLs on port `18380`.

Ignore unrelated host services. Do not delete the backup data.

### Your Goal

- Move to `/home/labex/project`.
- Confirm the backup is currently reachable at the obvious URL on port `18380`.
- Decide where it lives relative to the active document root.
- Relocate it into `private-backups/` without deleting the data.
- Confirm the public URL no longer serves the archive and the site root still works.

### Acceptance Criteria

- The public site remains available on port `18380`.
- The backup archive is no longer present under the served web root.
- The backup archive exists under `private-backups/`.
- The old public archive URL no longer serves the file.

### Hints

<details>
<summary>How do I prove the exposure?</summary>

Use `curl -i` against `http://127.0.0.1:18380/site-backup.tar.gz` and note a successful download before you move anything.

</details>

<details>
<summary>Where should the file end up?</summary>

The project already has `webroot/` for published content and `private-backups/` that the static server does not map. Move the archive between those directories on disk; you do not need to restart the server for a pure file move.

</details>

*This step is checked by the lab.*

## 3. Summary

In this challenge, you cleaned up a realistic post-troubleshooting exposure on a Linux web host. You identified a sensitive backup archive inside the public web root, moved it into private storage, and verified that the public site still worked. This is a common hardening task: remove accidental file exposure without disrupting normal content delivery.

The backup data is preserved, but it no longer sits inside the web server's published document boundary.

