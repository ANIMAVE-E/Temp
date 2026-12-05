# Disable Web Directory Listing

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Security for DevSecOps |
| Skills | Directory Navigation, Connectivity Testing, Terminal File Editing, Service Control, Web Application Risks, Attack Surface |
| Lab page | [https://labex.io/labs/linux-disable-web-directory-listing-662309](https://labex.io/labs/linux-disable-web-directory-listing-662309) |

> Harden a Linux download area after a content sync by disabling directory listing while keeping normal file access working.

## Steps

1. Introduction
2. Disable the Directory Listing *(checked)*
3. Summary

---

## 1. Introduction

You are reviewing a Linux static content host after a content sync for a new download area. The site itself should stay public, but the `/downloads/` path is currently revealing a browsable index that exposes internal file names and structure.

Before the rollout is signed off, you need to confirm the current behavior, find the setting that enables the listing, disable it, and make sure direct links to intended files still work. This mirrors a common web hardening task after static content or artifact publishing changes.

The boundary is discovery: the download area may serve known files, but it should not expose a browsable inventory of everything in the directory.

## 2. Disable the Directory Listing

You are checking a small static site before it is handed back to the application team. The site itself is expected to stay online, but the `/downloads/` directory is exposing a browsable index instead of only serving known files.

Start by reproducing the behavior over HTTP, then change the server configuration that controls directory indexes. The fix should remove the listing without turning the whole site or the direct download path into an outage.

Keep the distinction clear while you work: `/downloads/` should stop listing the directory, but `/downloads/release-notes.txt` should remain available as an explicit file request.

### Current Situation

The project lives at `/home/labex/project`.

The web server is already running on the exercise port, and its behavior is controlled by the project environment file plus a restart helper.

### Scope

Only port `18280`, the site root, `/downloads/`, and `/downloads/release-notes.txt` are in scope.

Work with `server.env` and `restart-server.sh` rather than spawning a different web server.

### Your Goal

- Move to `/home/labex/project`.
- Use HTTP to confirm how `/downloads/` behaves before any change.
- Change the project configuration so directory listing is off.
- Apply the change through the project restart helper.
- Re-check `/downloads/` and confirm `release-notes.txt` and the site root still succeed.

### Acceptance Criteria

- The site root still responds on port `18280`.
- `/downloads/` no longer returns a browsable HTML index.
- `/downloads/release-notes.txt` remains directly accessible.
- The directory-listing behavior is changed through the existing project configuration.

### Hints

<details>
<summary>How do I see the listing behavior?</summary>

Use `curl -i` against `http://127.0.0.1:18280/downloads/` and read the status line and body. After your fix, the same URL should no longer return an HTML index.

</details>

<details>
<summary>Where is listing controlled?</summary>

The server reads `server.env` in this project, including the flag that turns directory indexes on or off. Edit that file, run `./restart-server.sh`, then repeat the `curl` checks.

</details>

*This step is checked by the lab.*

## 3. Summary

In this challenge, you handled a realistic web hardening cleanup after a content rollout. You disabled a browsable directory listing, restarted the service through the existing helper script, and verified that legitimate file delivery still worked. This is a practical DevSecOps task: reduce unnecessary information exposure without breaking normal content access.

The site remains useful to visitors, but the directory structure is no longer exposed as an index.

