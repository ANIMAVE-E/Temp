# DevOps Lab: How the Backend Works (and How to Build It)

This guide explains, point by point, how the DevOps Lab backend on algorithmxlr8.io works, and how to build your own copy. Everything marked **[seen]** was tested live against the site on 2026-12-03. Everything marked **[design]** is our recommendation for your version.

A working starter backend is included in [`backend-starter/`](backend-starter/). It uses the same routes and JSON shapes as the site and passes 21 behaviour tests.

---

## Contents

1. [The big picture](#1-the-big-picture)
2. [What the site really runs on](#2-what-the-site-really-runs-on)
3. [The session model: replay, not a live shell](#3-the-session-model-replay-not-a-live-shell)
4. [One request, step by step](#4-one-request-step-by-step)
5. [API reference](#5-api-reference)
6. [The sandbox: limits and tools](#6-the-sandbox-limits-and-tools)
7. [Input rules and errors](#7-input-rules-and-errors)
8. [Starting files](#8-starting-files)
9. [Checks, Submit and verdicts](#9-checks-submit-and-verdicts)
10. [Users, plans and access](#10-users-plans-and-access)
11. [Rate limiting](#11-rate-limiting)
12. [Security: threats and defences](#12-security-threats-and-defences)
13. [Data model](#13-data-model)
14. [What the browser must do](#14-what-the-browser-must-do)
15. [Build it: step by step](#15-build-it-step-by-step)
16. [The starter backend](#16-the-starter-backend)
17. [Writing checks for all 300 problems](#17-writing-checks-for-all-300-problems)
18. [Running it in production](#18-running-it-in-production)
19. [Known gaps](#19-known-gaps)
20. [Final checklist](#20-final-checklist)

---

## 1. The big picture

```
 ┌──────────── Browser ────────────┐     ┌────────── Lab API ──────────┐     ┌──────── Sandbox engine ────────┐
 │ task text · hints · check list  │     │ auth · plan check · limits  │     │  Piston: one fresh box per call │
 │ terminal (xterm-style)          │ ──▶ │ builds ONE bash script:     │ ──▶ │  /box/submission/main.sh        │
 │ file tree + file viewer         │     │  1. starting files          │     │  bash 5.2 · no network          │
 │ Run checks · Submit · Reset     │     │  2. replay history (quiet)  │     │  3 s · 64 procs · 10 MB files   │
 │                                 │ ◀── │  3. new command / checks    │ ◀── │  stdout back, box deleted       │
 │ keeps history[] in memory       │     │  4. parse → JSON            │     └────────────────────────────────┘
 └─────────────────────────────────┘     │ saves submissions (DB)      │
                                         └─────────────────────────────┘
```

The browser holds the state. The server holds nothing between clicks. Every click builds a brand-new box, rebuilds the state from scratch, does one thing, and throws the box away.

---

## 2. What the site really runs on

These facts come from running commands inside the site's own terminal **[seen]**:

| What we ran | What came back | What it tells us |
|---|---|---|
| `echo $PATH` | `/piston/packages/bash/5.2.0/bin:...` | The sandbox engine is **[Piston](https://github.com/engineer-man/piston)**, with its `bash 5.2.0` package |
| `echo $0`, `ls -la /proc/$$/fd` | `main.sh`, `255 -> /box/submission/main.sh (deleted)` | Each call is **one file named `main.sh`**, sent as a Piston job. Piston deletes it once bash opens it. |
| `id` | `uid=60970`, then `60982`, `60983`... | A **new user id for every call**, so every call gets its own box |
| `hostname`, `uname -a` | `ea2ad7ec6975`, `Linux ... 6.8.0-1066-aws` | Runs in a **Docker container on AWS** |
| `cat /etc/os-release` | `Debian GNU/Linux 10 (buster)` | The base image of the Piston container |
| `nproc`, `free -m`, `df -h /tmp` | `2` CPUs, `1916` MB RAM, `/tmp` on a 20 GB overlay | Machine size (shared by all jobs) |
| `ulimit -a` | 64 user processes, 2048 open files, file size 10000 blocks | **Piston's default limits** |
| `sleep 2.9` vs `sleep 20` | first OK (3.2 s), second killed at about 3 s | **Run timeout is 3 seconds**, which is Piston's default `run_timeout` |
| `echo > /dev/tcp/1.1.1.1/80` | `Network is unreachable`, and no DNS | **No network**, Piston's default `disable_networking` |
| `read x` | returns at once with nothing | **stdin is empty/closed**. Nothing can wait for typing. |
| the whole `/` listing | `/box`, `/piston`, `/tmp` owned by the job user | `/tmp/home` is the work folder inside the box |

So the backend is a small API in front of Piston. It does not keep its own containers. It builds a script and asks Piston to run it.

---

## 3. The session model: replay, not a live shell

### 3.1 The rule

There is **no shell that stays alive**. The browser keeps a list of every command you typed, called the `history`. Each call sends the full list. The server runs it all again, in a fresh box.

### 3.2 How the replay behaves **[seen]**

| Test | Result | Why |
|---|---|---|
| history `mkdir -p a/b`, `cd a/b`, then `pwd` | `/tmp/home/a/b`, and `cwd` is `/tmp/home/a/b` | The history runs **in the same bash process**, so `cd` sticks |
| history `export FOO=bar`, `X=1`, then `echo $FOO $X` | `FOO=bar X=1` | Variables (even un-exported ones) stick, for the same reason |
| history `echo SHOULD_NOT_SHOW`, then `echo shown` | only `shown` | **Old output is thrown away**. You only see the new command. |
| history `exit 1`, then `echo after-exit` | `after-exit` | An `exit` in the history **does not end the session** |
| `false` | `exitCode: 1` | The exit code of the **last command only** is returned |
| `ls /nope` | error text inside `output`, `exitCode: 2` | **stdout and stderr are merged** into one `output` |

### 3.3 What this means

1. **Every call is fast and stateless.** It took 120–220 ms per call **[seen]**.
2. **A bad command only hurts one box.** `rm -rf ~` costs nothing. Next call starts clean.
3. **The cost grows with history.** Command 80 replays 79 old ones. That is why the history is capped at **80 commands** **[seen]**.
4. **Anything random changes each call.** Archives built at setup time get a new gzip timestamp. File dates set as "5 days ago" move with the clock. Random filler data changes. Design your tasks and checks so they do not depend on exact bytes of generated archives.
5. **Background jobs die.** The box is gone after each call, so `cmd &` never survives to the next one.
6. **Reset = empty the history.** The site shows "Reset the lab to start a fresh session" when you hit the cap.
7. **The time limit covers the whole replay.** If history + new command take more than 3 s, the call fails with `timedOut: true`.

### 3.4 Why not keep a real shell open?

| Option | Good | Bad |
|---|---|---|
| **Replay per call** (site) | No state on the server, easy to scale, safe, cheap | Slower as history grows, random data changes, no background jobs |
| Live shell per user (WebSocket + container) | Real terminal feel, `top`, `vim`, background jobs | One container per user, idle cost, cleanup, much harder to secure and scale |

Start with replay. Move to live shells only if you need interactive tools.

---

## 4. One request, step by step

Take `POST /api/devops-lab/create-project-skeleton/run` with `{"history":["mkdir -p webapp/src"],"command":"ls webapp"}`.

1. **Auth.** The browser sends the login cookie (`credentials: 'include'`). No cookie → `401`. The problem needs Full Access and the user lacks it → `403`.
2. **Find the problem** by slug. Unknown → `404 {"message":"Problem not found"}`.
3. **Validate.** `history` is a list of strings. At most 80. Each command under 2000 characters. Otherwise → `400` with a message.
4. **Rate limit.** Too many calls → `429`.
5. **Build `main.sh`:**
   1. make `/tmp/home` and `cd` into it,
   2. write the problem's starting files (contents, modes, dates, links),
   3. replay each history command with its output thrown away and stdin closed,
   4. run the new command with output kept, and save its exit code,
   5. print a trailer: exit code, current folder, and a file tree of `/tmp/home`.
6. **Send to Piston:** `POST /api/v2/execute` with `language: bash`, `version: 5.2.0`, `files: [{name: "main.sh", content}]`, `run_timeout: 3000`.
7. **Piston** makes a fresh box, runs `bash main.sh`, collects output, kills it at 3 s, and deletes the box.
8. **Parse** the output: split the user's output from the trailer. Cut long output and set `truncated`. Turn the tree lines into objects.
9. **Reply** with JSON (see 5.4).

`/file`, `/check` and `/submit` follow the same steps 1–8. Only step 5.4 and the reply change.

---

## 5. API reference

Base: `https://api.algorithmxlr8.io/api/devops-lab` **[seen]**. Every call sends the login cookie.

### 5.1 `GET /` — list problems

```json
{
  "data": [
    { "slug": "create-project-skeleton", "order": 1, "title": "Create a Project Skeleton",
      "difficulty": "Easy", "topic": "Files and Directories", "isPremium": false, "locked": false }
  ],
  "solved": ["create-project-skeleton"],
  "hasAccess": true
}
```

- `difficulty` is `Easy` / `Medium` / `Hard`. The page shows these as Level 1 / 2 / 3.
- `locked` is true when the user's plan cannot open it.
- `solved` lists slugs with at least one Accepted submission.

### 5.2 `GET /slug/:slug` — one problem

```json
{ "data": {
  "slug": "create-project-skeleton", "order": 1, "title": "Create a Project Skeleton",
  "difficulty": "Easy", "topic": "Files and Directories", "isPremium": false,
  "description": "Markdown task text ...",
  "hints": ["`mkdir -p` creates parent directories ...", "..."],
  "checks": ["`webapp/config` is a directory", "...", "`notes.txt` is still there"],
  "home": "/tmp/home",
  "tree": [{ "path": "notes.txt", "type": "file", "mode": "644", "size": 34 }],
  "treeTruncated": false
}}
```

`checks` holds **labels only**. The test code behind them never leaves the server.

### 5.3 `POST /:slug/run` — run one command

Request:

```json
{ "history": ["mkdir -p a/b", "cd a/b"], "command": "pwd" }
```

### 5.4 Run reply

```json
{
  "output": "/tmp/home/a/b\n",
  "outputBytes": 14,
  "truncated": false,
  "exitCode": 0,
  "cwd": "/tmp/home/a/b",
  "tree": [
    { "path": "a", "type": "dir", "mode": "755", "size": 4096 },
    { "path": "a/b", "type": "dir", "mode": "755", "size": 4096 },
    { "path": "notes.txt", "type": "file", "mode": "644", "size": 34 }
  ],
  "treeTruncated": false,
  "timedOut": false
}
```

| Field | Meaning |
|---|---|
| `output` | stdout + stderr of the **new** command only |
| `outputBytes` | full size before cutting (we saw `588895` for `seq 1 100000`) |
| `truncated` | `true` when `output` was cut; the start and the end are kept |
| `exitCode` | exit code of the new command; `null` when it timed out |
| `cwd` | folder after the command, so the prompt can show it |
| `tree` | every path under `/tmp/home` after the command: `type` is `file` / `dir` / `link`, `mode` is octal |
| `timedOut` | `true` if the 3 s limit hit. Then `output` is empty and `tree` is `[]` **[seen]**. |

### 5.5 `POST /:slug/file` — read one file after the history

Request `{ "history": [...], "path": "notes.txt" }`. Reply:

```json
{ "content": "The new service lives in ~/webapp\n", "bytes": 34, "truncated": false, "missing": false, "timedOut": false }
```

- Missing file → `content: ""`, `missing: true`.
- Big file → cut like `output`, with `truncated: true` and the full `bytes`.
- ⚠️ The site accepts `../../etc/passwd` and returns the box's `/etc/passwd` **[seen]**. It is harmless inside a throwaway box. Still, **block it in yours**: refuse absolute paths and `..`.

### 5.6 `POST /:slug/check` — run the checks, save nothing

Request `{ "history": [...] }`. Reply:

```json
{ "results": [
    { "label": "`webapp/config` is a directory", "passed": false },
    { "label": "`notes.txt` is still there", "passed": true } ],
  "passedCount": 1, "totalCount": 6, "timedOut": false }
```

### 5.7 `POST /:slug/submit` — run the checks and save a verdict

Same request. The reply adds `verdict` **[seen]**:

```json
{ "verdict": "Accepted", "results": [ ... ], "passedCount": 6, "totalCount": 6, "timedOut": false }
```

`verdict` is `Accepted` when all checks pass, else `Wrong Answer`. A failed Submit **is saved too**.

### 5.8 `GET /:slug/submissions` and `GET /:slug/submissions/:id`

```json
{ "data": [
  { "_id": "6b11b8e75c666c904bd96f78", "verdict": "Accepted",     "passedCount": 6, "totalCount": 6, "createdAt": "2026-12-03T18:45:59.088Z" },
  { "_id": "6b11b8e55c666c904bd96f74", "verdict": "Wrong Answer", "passedCount": 1, "totalCount": 6, "createdAt": "2026-12-03T18:45:57.086Z" }
]}
```

Newest first. The `:id` route returns one full submission.

---

## 6. The sandbox: limits and tools

### 6.1 Limits **[seen]**

| Limit | Value | What the user sees when it hits |
|---|---|---|
| Run time (whole script) | **3 s** | `timedOut: true`, empty output |
| Processes per box | **64** | `fork: retry: Resource temporarily unavailable` |
| Open files | **2048** | `Too many open files` |
| File size | **10,240,000 bytes** (`ulimit -f 10000`) | `File size limit exceeded`, file stops at 10,240,000 bytes |
| Network | **none** | `Network is unreachable`, no DNS |
| stdin | empty | `read` gets nothing at once |
| CPU / RAM | 2 CPUs, about 1.9 GB, shared | slow when many jobs run |
| History | **80** commands | `400` "This session has more than 80 commands. Reset the lab to start a fresh session." |
| One command | **under 2000** characters | `400` "A command must be under 2000 characters" |
| Output | cut, start + end kept | `truncated: true` |

### 6.2 Tools inside the box **[seen]**

| Present | Missing |
|---|---|
| bash 5.2, GNU coreutils, `find`, `xargs`, `sed`, `awk` (mawk), `grep`, `tar`, `gzip`, `bzip2`, `xz`, `python3` | `jq`, `gawk`, `zip`, `unzip`, `curl`, `wget`, `git`, `vim`, `nano`, `less`, `sudo`, `crontab`, `systemctl`, `docker` |

So **every task must be solvable with the present tools only**. If you add tasks that need `jq` or `zip`, add those tools to your image first.

---

## 7. Input rules and errors

| Case | Status | Body |
|---|---|---|
| Not logged in | `401` | the page shows "Log in to use the DevOps Lab terminal" |
| Plan too low | `403` | the page shows "This problem needs the Full Access plan" |
| Unknown slug | `404` | `{"message":"Problem not found"}` |
| More than 80 history items | `400` | `{"message":"This session has more than 80 commands. Reset the lab to start a fresh session."}` |
| Command 2000+ chars | `400` | `{"message":"A command must be under 2000 characters"}` |
| Too many calls | `429` | rate limit (see 11) |
| Command fails | `200` | normal reply with `exitCode` ≠ 0. A failing command is **not** an API error. |
| Command too slow | `200` | `timedOut: true` |

**[design]** Also reject: `history` that is not a list of strings, an empty `command`, a body over about 256 KB, and `\0` in any string.

---

## 8. Starting files

Each problem starts with files already in `/tmp/home`. The site rebuilds them **on every call**. In this repo, each problem's `setup.sh` does the same.

What `setup.sh` must recreate:

1. **Folders**, including empty ones.
2. **Files, byte for byte.** Text is written as base64, so tabs, `\r\n` and odd bytes survive.
3. **Big zero files** with `truncate -s SIZE`, never as megabytes of base64.
4. **Archives** (`.tar.gz`), built at setup time from known inside files.
5. **Symlinks** with `ln -sfn TARGET PATH`, including broken ones on purpose.
6. **Modes** (`chmod 4755`, `2775`, `1777`, `600`...). Set file modes first, and folder modes last from deepest up, so a `700` or `000` folder does not block writing inside it.
7. **Dates.** "Relative" dates use `touch -d @$((NOW - SECONDS))`, so "older than 7 days" stays true forever. "Fixed" dates (like Sep 2026) use `touch -d @EPOCH`.

The site does all of this too. It is why an archive's checksum changes on every call **[seen]**.

How exact our copies are (checked against the site's own `md5sum`):

| Files | Match |
|---|---|
| 613 | same bytes |
| 23 archives | same contents, new timestamps (the site does this too) |

---

## 9. Checks, Submit and verdicts

### 9.1 What a check is

Each problem has a list of **labels** (public) and **tests** (private). A test is a short bash command. It passes when it exits `0`.

```json
[
  { "label": "`webapp/config` is a directory",        "test": "[ -d webapp/config ]" },
  { "label": "`webapp/src/main.py` is an empty file",  "test": "[ -f webapp/src/main.py ] && [ ! -s webapp/src/main.py ]" },
  { "label": "`notes.txt` is still there",             "test": "[ -f notes.txt ]" }
]
```

### 9.2 How checks run

1. Same box rules: fresh box, starting files, replay the history.
2. Then run each test **from `/tmp/home`, in a subshell**, with output thrown away.
3. Print one line per test: `index` and `pass/fail`.
4. The API maps those to `{label, passed}`.

Rules:

- **The user never sees test code or test output.** Only labels and true/false.
- **Run tests after the replay, in the same script**, so they see the final state.
- **Each test runs in its own subshell**, so one test cannot break the next.
- **Always include "do not break" checks** (like "`notes.txt` is still there"). Fresh files pass them, so a new problem shows 1/6 at the start **[seen]**.
- **Avoid checks on exact bytes of generated files.** Check contents instead: `tar tzf`, `gzip -t`, `sha256sum -c`.

### 9.3 Verdicts

| Verdict | When |
|---|---|
| `Accepted` | every check passed |
| `Wrong Answer` | at least one failed |
| `Time Limit Exceeded` **[design]** | the run timed out |

Every Submit is saved, pass or fail **[seen]**. A problem counts as solved after its first `Accepted`.

### 9.4 Tests that need the user's script

Many "Shell Scripting" problems ask for a script (like `~/greet.sh`). The test then **runs it**:

```bash
[ -x greet.sh ] && [ "$(./greet.sh Asha)" = "Hello, Asha!" ] && [ "$(./greet.sh)" = "Usage: greet.sh NAME" ]
```

Keep each test fast. All tests share the same 3 s budget as the replay.

---

## 10. Users, plans and access

**[seen]**

- Login is a cookie sent with every call. The site's own user call is `GET /me`.
- The plan comes from `GET /api/payment/subscription-details/<userId>`. The account we tested had `"planType":"STUDENT_PLAN","status":"active"`.
- Each problem has `isPremium`. The list has `locked` per problem and a top-level `hasAccess`.
- `401` → "Log in to use the DevOps Lab terminal". `403` → "This problem needs the Full Access plan".

**[design]**

1. Use a signed, `HttpOnly`, `Secure`, `SameSite=Lax` cookie (a JWT or session id).
2. Check the plan on **every** call, not just on the list. The site checks on `/slug/:slug` and on every action.
3. Free problems: let anyone read the task, and require login for `run`/`check`/`submit`.

---

## 11. Rate limiting

**[seen]** Fast requests get `429`. Our downloader hit it after a few hundred quick calls in a row. The site also sometimes blocked all API calls for a few minutes, and a page reload fixed it.

⚠️ The site's `429` reply has **no CORS headers**, so the browser shows `TypeError: Failed to fetch` instead of a clear message. In yours, **add CORS headers to error replies too**.

**[design]** Good limits for a lab:

| Bucket | Limit |
|---|---|
| `run` + `file` per user | 60 per minute |
| `check` + `submit` per user | 20 per minute |
| per IP (all users) | 300 per minute |
| jobs running at once per user | 2 |

Reply `429` with `Retry-After`, and a message like "Too many commands, wait a few seconds".

---

## 12. Security: threats and defences

| Threat | Example | Defence |
|---|---|---|
| Fork bomb | `:(){ :|:& };:` | process limit 64 **[seen]** |
| Fill the disk | `yes > big` | file size limit 10 MB **[seen]**, small `/tmp` |
| Run forever | `while true; do :; done` | 3 s kill **[seen]** |
| Reach the internet / attack others | `curl evil.com`, port scans | no network **[seen]** |
| Read secrets | `env`, `/proc`, `/etc` | run as a random non-root user; **never put secrets in the sandbox env** |
| Break out of the box | kernel exploits | Piston runs jobs in isolated boxes; keep the host kernel patched; never run as root; consider gVisor |
| Bypass checks | user writes `exit()` or overrides `[` | run each test in a **fresh subshell started after** the replay; reset key builtins first (see 15.4) |
| Huge payload | 10 MB history | body limit, 80 commands, 2000 chars each **[seen]** |
| Path tricks in `/file` | `../../etc/passwd` | refuse absolute paths and `..` (the site does not) |
| Shell injection in your server | building the script with string concat | **base64-encode every user string** before putting it in the script (the starter does this) |
| Abuse at scale | many accounts | per-IP rate limits, captcha on signup, queue length limits |
| Leaking the tests | user runs `cat main.sh` during run | **never put test code in a `/run` script**; only `/check` and `/submit` scripts hold tests, and their output is never returned |

---

## 13. Data model

**[design]** Postgres tables (the site uses Mongo-style `_id`s):

```sql
CREATE TABLE lab_problem (
  slug        text PRIMARY KEY,
  ord         int  NOT NULL,
  title       text NOT NULL,
  topic       text NOT NULL,
  difficulty  text NOT NULL CHECK (difficulty IN ('Easy','Medium','Hard')),
  is_premium  boolean NOT NULL DEFAULT false,
  description text NOT NULL,          -- markdown
  hints       jsonb NOT NULL DEFAULT '[]',
  setup_sh    text NOT NULL,          -- the problem's setup.sh
  updated_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE lab_check (
  slug   text REFERENCES lab_problem(slug) ON DELETE CASCADE,
  idx    int  NOT NULL,
  label  text NOT NULL,               -- public
  test   text NOT NULL,               -- private bash
  PRIMARY KEY (slug, idx)
);

CREATE TABLE lab_submission (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      text NOT NULL,
  slug         text NOT NULL REFERENCES lab_problem(slug),
  verdict      text NOT NULL,         -- Accepted | Wrong Answer | Time Limit Exceeded
  passed_count int  NOT NULL,
  total_count  int  NOT NULL,
  history      jsonb NOT NULL,        -- so you can replay and show it later
  results      jsonb NOT NULL,
  created_at   timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ON lab_submission (user_id, slug, created_at DESC);

CREATE TABLE lab_solved (              -- fast "solved" list
  user_id text, slug text, first_solved_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, slug)
);
```

Load `lab_problem` from `problems.json` + each `setup.sh`, and `lab_check` from `checks/<slug>.json`.

---

## 14. What the browser must do

1. **Keep `history[]` in memory** (and in `localStorage` per slug, so a page reload keeps the session).
2. **On Enter:** send `{history, command}` to `/run`. Show `output`. Then **add the command to `history` only if the call worked** (`200`, and not `timedOut`).
3. **Prompt:** show `cwd` with `/tmp/home` shown as `~`.
4. **File tree:** draw `tree` after each run. Clicking a file calls `/file`.
5. **Run checks** → `/check`. Show ✅/❌ next to each label.
6. **Submit** → `/submit`. Show the verdict. Refresh the solved list.
7. **Reset** → clear `history`. Show the starting tree from `/slug/:slug`.
8. **At 80 commands**, show the reset message and keep the buttons working.
9. **Ignore empty lines** (do not send them). Handle `clear` in the browser.
10. **Show `truncated`** ("output cut, showing start and end") and **`timedOut`** ("stopped after 3 s").
11. **Up/Down arrows** browse `history`.

---

## 15. Build it: step by step

### 15.1 Phase 0: tools

- Linux host (or WSL), Docker, Node 18+.

### 15.2 Phase 1: start Piston (the sandbox engine)

```bash
mkdir -p piston-packages
docker run --privileged -dit --name piston_api \
  -v "$PWD/piston-packages:/piston/packages" \
  -p 127.0.0.1:2000:2000 \
  ghcr.io/engineer-man/piston

# install bash 5.2.0 (the same version the site uses)
curl -s -X POST http://127.0.0.1:2000/api/v2/packages \
  -H 'Content-Type: application/json' -d '{"language":"bash","version":"5.2.0"}'

# test
curl -s -X POST http://127.0.0.1:2000/api/v2/execute -H 'Content-Type: application/json' \
  -d '{"language":"bash","version":"5.2.0","files":[{"name":"main.sh","content":"id; echo hi"}]}'
```

Notes:

- `--privileged` is needed by Piston to make its boxes. Keep port `2000` on `127.0.0.1` only. **Never expose Piston to the internet.**
- Piston's defaults already match the site: `run_timeout` 3000 ms, 64 processes, 2048 open files, 10 MB file size, networking off.
- Want `jq` or `zip`? Build your own Piston image with them installed, or use the Docker executor (15.5).

### 15.3 Phase 2: run the starter API

```bash
cd "16 - DevOps Lab/backend-starter"
EXECUTOR=piston PISTON_URL=http://127.0.0.1:2000 node server.js
# → DevOps Lab API on http://127.0.0.1:8080/api/devops-lab

curl -s http://127.0.0.1:8080/api/devops-lab/slug/create-project-skeleton | head -c 400
curl -s -X POST http://127.0.0.1:8080/api/devops-lab/create-project-skeleton/run \
  -H 'Content-Type: application/json' -d '{"history":["mkdir -p a/b","cd a/b"],"command":"pwd"}'
```

### 15.4 Phase 3: harden the script builder

The starter already:

- base64-encodes **every** user string, so nothing is ever pasted raw into the script,
- runs history with `</dev/null >/dev/null 2>&1`,
- shadows `exit` and `logout` with functions, so an `exit` in history cannot stop the trailer from printing,
- runs each check in its own subshell, from `/tmp/home`.

Add before checks **[design]**, so a user cannot fake a pass by redefining builtins:

```bash
unset -f [ test cd echo printf cat grep find stat 2>/dev/null
unalias -a 2>/dev/null
PATH=/usr/local/bin:/usr/bin:/bin     # (plus the Piston bash bin if you use Piston)
```

### 15.5 Phase 4: choose the executor

| `EXECUTOR` | What | Use for |
|---|---|---|
| `piston` | Piston job per call | production (same as the site) |
| `docker` | `docker run --rm --network none --memory 256m --pids-limit 64 ...` per call | simple self-host, with your own tools in the image (`Dockerfile` here) |
| `local` | plain bash on your machine, fresh temp folder | **tests only**, no isolation |

### 15.6 Phase 5: write checks

Write `checks/<slug>.json` for each problem (see 17). Until a problem has one, `/check` and `/submit` return `501`.

### 15.7 Phase 6: auth, plans, DB

1. Swap the starter's `x-lab-user` header for your real login (JWT cookie).
2. Add the plan check (`isPremium` and the user's plan).
3. Move submissions from `data/submissions.json` to Postgres (section 13).

### 15.8 Phase 7: frontend

Use [xterm.js](https://xtermjs.org/) for the terminal, and follow section 14 point by point.

### 15.9 Phase 8: ship

See section 18.

---

## 16. The starter backend

```
backend-starter/
  server.js       # routes, validation, limits, submissions (no npm packages)
  lab-script.js   # builds main.sh for run / file / check, parses the trailer
  executor.js     # piston | docker | local
  test.js         # 21 behaviour tests
  package.json
```

Run the tests (Linux, macOS, WSL or Git Bash):

```bash
cd backend-starter
EXECUTOR=local node test.js
```

Result on our machine:

```
PASS list has 300 problems              PASS file shows content after history
PASS detail has starting tree           PASS missing file flagged
PASS run shows file content             PASS path escape refused
PASS cd from history persists           PASS check on fresh files: 1/6
PASS export from history persists       PASS submit right answer: Accepted
PASS old output is hidden               PASS submit wrong answer: Wrong Answer
PASS exit in history does not end ...   PASS submissions listed
PASS stderr shown + exit code           PASS 81 commands refused
PASS read does not hang                 PASS 2001-char command refused
PASS timeout is reported                PASS problem without checks says 501
PASS big output is cut                  ALL PASSED
```

How `main.sh` looks for a Run (simplified):

```bash
#!/bin/bash
H="${LAB_HOME:-/tmp/home}"; rm -rf "$H"; mkdir -p "$H"; export HOME="$H"
printf '%s' '<base64 of setup.sh>' | base64 -d > /tmp/.lab_setup.sh
bash /tmp/.lab_setup.sh "$H" >/dev/null 2>&1; cd "$H"
exit() { return "${1:-0}"; }
__lab_eval() { eval "$(printf %s "$1" | base64 -d)"; }
__lab_eval '<base64 history 1>' </dev/null >/dev/null 2>&1
__lab_eval '<base64 history 2>' </dev/null >/dev/null 2>&1
__lab_eval '<base64 new command>' </dev/null 2>&1; __rc=$?
printf '\n__LAB_META__\t%s\t%s\n' "$__rc" "$PWD"
cd "$H" && find . -mindepth 1 -printf '%P\t%y\t%m\t%s\n' | head -501
```

---

## 17. Writing checks for all 300 problems

Each problem's `README.md` lists its check labels. Turn each label into one test. Most labels fit one of these patterns:

| Label says | Test |
|---|---|
| `X` is a directory | `[ -d X ]` |
| `X` is an empty file | `[ -f X ] && [ ! -s X ]` |
| `X` exists / is still there | `[ -e X ]` |
| `X` is gone | `[ ! -e X ]` |
| `X` has mode `640` | `[ "$(stat -c %a X)" = 640 ]` |
| `X` is executable | `[ -x X ]` |
| `X` is a symlink to `Y` | `[ -L X ] && [ "$(readlink X)" = Y ]` |
| `X` matches the template `T` | `cmp -s X T` |
| `X` contains `text` | `grep -qF 'text' X` |
| `X` has exactly N lines | `[ "$(wc -l < X)" -eq N ]` |
| `answer.txt` holds the count | `[ "$(tr -d ' \n' < answer.txt)" = "$(grep -c ERROR logs/app.log)" ]` |
| archive is valid and has `f` | `tar tzf A.tar.gz | grep -qx 'f'` |
| no `.pyc` files remain | `[ -z "$(find app -name '*.pyc')" ]` |
| script prints `Hello, Asha!` | `[ "$(bash greet.sh Asha)" = "Hello, Asha!" ]` |
| `.bashrc` sets `X` | `[ "$(bash -ic 'echo $X' 2>/dev/null)" = value ]` |

Tips:

1. **Compute the expected answer from the starting files** (as in the `answer.txt` row), never from a hand-typed number. Then the check survives changes to the data.
2. **Test the test both ways:** fresh files must FAIL, and the known answer must PASS. The starter's `test.js` shows how.
3. **Keep every test under about 0.2 s**, because all tests share the 3 s budget.
4. **One label = one test.** Never merge two labels into one test.

A full example is in [`checks/create-project-skeleton.json`](checks/create-project-skeleton.json).

---

## 18. Running it in production

| Part | Choice |
|---|---|
| API | 2+ copies of `server.js` behind a load balancer (stateless, so any copy can serve any call) |
| Sandbox | 1+ Piston hosts on a **private network only**; add hosts as traffic grows |
| Queue | if Piston is busy, put jobs in a small queue (Redis/BullMQ) and cap jobs per user |
| DB | Postgres for problems, checks, submissions |
| Cache | problem list and detail (they rarely change) |
| Logs | one line per call: user, slug, action, ms, exitCode, timedOut, truncated. **Never log full output** (it can hold user secrets). |
| Metrics | calls/min, p95 time, timeouts, 429s, Piston queue length, Accepted rate per problem |
| Alerts | Piston down, p95 > 1.5 s, timeout rate > 5% |
| Updates | load new problems from this repo's `problems.json`, `setup.sh` and `checks/` with one script |
| Backups | daily DB backup; submissions are the only user data |

Sizing hint: one call took about 150 ms on a 2-CPU host **[seen]**, so one such host can serve roughly 10 calls per second, which covers several hundred users typing at once.

---

## 19. Known gaps

1. **The site's test code is private.** We only have the labels (exact) and the starting files (exact). Problem 1 has a full test file. The other 299 need writing (section 17).
2. **The exact output cut size is unclear.** We saw cuts at different sizes. Use about 16 KB with start + end kept.
3. **How the site builds its starting files is unknown.** Our `setup.sh` files match its results (613 exact, 23 archives same contents).
4. **Rate-limit numbers are unknown.** We only saw that fast bursts get `429`.

---

## 20. Final checklist

- [ ] Piston running, bash 5.2.0 installed, port on `127.0.0.1` only
- [ ] `node test.js` shows ALL PASSED with your executor
- [ ] every user string base64-encoded before it enters `main.sh`
- [ ] history ≤ 80, command < 2000 chars, body size limit
- [ ] 3 s timeout, 64 processes, 10 MB files, no network
- [ ] `/file` refuses absolute paths and `..`
- [ ] test code only in check/submit scripts; outputs hidden; builtins reset first
- [ ] `exit` in history cannot cut off the trailer
- [ ] login on every action; plan check on premium problems
- [ ] rate limits with `Retry-After`; CORS headers on errors too
- [ ] submissions saved for pass **and** fail; solved list updated on first Accepted
- [ ] checks written for each problem, tested fail-then-pass
- [ ] frontend: history in memory + localStorage, cwd prompt, tree, file viewer, Run checks, Submit, Reset
- [ ] logs without full output, metrics, alerts, DB backups
