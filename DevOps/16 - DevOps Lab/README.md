# DevOps Lab

A full copy of the **DevOps Lab** from [algorithmxlr8.io](https://algorithmxlr8.io/devops/engineering/home/lab), plus a small runner so you can practise all 300 problems on your own machine.

| What | Count |
|---|---|
| Problems | 300 |
| Topics | 10 (30 problems each) |
| Levels | Level 1 = 100, Level 2 = 100, Level 3 = 100 |
| Starting files | 636 files, 442 folders, 11 symlinks |

- [`PROBLEMS.md`](PROBLEMS.md): every problem, grouped by topic
- `problems/<topic>/<number - slug>/README.md`: the task, checks, hints and starting files
- `problems/<topic>/<number - slug>/setup.sh`: rebuilds the exact starting files
- `problems.json`: all problems as data (title, topic, level, task, hints, checks)
- `lab.sh`: the runner · `Dockerfile`: a safe sandbox · `checks/`: automatic checks
- **[`BACKEND.md`](BACKEND.md): how the site's lab backend works, point by point, and how to build yours**
- **[`INTERFACE.md`](INTERFACE.md): the full lab screen, every button, tab, key, color and state, with screenshots**
- [`backend-starter/`](backend-starter/): a working API with the same routes as the site, plus 21 tests

---

## Part 1: How the lab works on the site

### What you see

Each problem gives you a real bash terminal with some files already in place. You read the task, look around with `ls` and `cat`, then fix or build what it asks. You press **Run** to see which checks pass, and **Submit** when they all pass.

```
┌─────────────── Browser ───────────────┐        ┌──────────── Server ────────────┐
│  Task text + hints + check list       │        │                                │
│  Terminal (you type commands)         │──run──▶│ 1. make a fresh sandbox        │
│  File viewer                          │──file─▶│ 2. put in the starting files   │
│  Run checks / Submit buttons          │─check─▶│ 3. replay ALL your commands    │
│                                       │◀───────│ 4. run the new command / check │
│  keeps the list of your commands      │        │ 5. send output, throw sandbox  │
└───────────────────────────────────────┘        └────────────────────────────────┘
```

### The key idea: the terminal does not stay alive

The site never keeps a shell running for you. The **browser keeps a list of every command you typed** (the *history*). On each action it sends that whole list to the server.

The server then:

1. starts a brand-new, empty sandbox (a new Linux user each time),
2. copies in the problem's starting files to `/tmp/home`,
3. runs your old commands again, in order,
4. runs the new command,
5. sends back the output and the new file tree, then deletes the sandbox.

That is why it is cheap and safe. Nothing lives between clicks, so a bad command (`rm -rf ~`) only hurts one throwaway sandbox.

### The API (what the page calls)

All calls go to `https://api.algorithmxlr8.io/api/devops-lab`.

| Call | Sends | Gets back |
|---|---|---|
| `GET /` | — | list of problems (slug, title, topic, level, locked) + which you solved |
| `GET /slug/<slug>` | — | task text, hints, check labels, home path, starting file tree |
| `POST /<slug>/run` | `{history, command}` | `output`, `exitCode`, `cwd`, new `tree`, `truncated`, `timedOut` |
| `POST /<slug>/file` | `{history, path}` | file `content` after your commands (for the file viewer) |
| `POST /<slug>/check` | `{history}` | each check: `{label, passed}`, plus `passedCount/totalCount` |
| `POST /<slug>/submit` | `{history}` | saves a submission if all checks pass |
| `GET /<slug>/submissions` | — | your past submissions |

Example check result for problem 1, before you do anything:

```json
{"results":[
  {"label":"`webapp/config` is a directory","passed":false},
  {"label":"`notes.txt` is still there","passed":true}],
 "passedCount":1,"totalCount":6,"timedOut":false}
```

### Sandbox rules seen on the site

- `bash 5.2` with GNU coreutils, working folder `/tmp/home`
- each call runs as a new random user id (for example `60954`, then `60955`)
- long output is cut short (`truncated: true`), and slow commands stop (`timedOut`)
- starting files are made fresh each run. Archives (`.tar.gz`) get a new timestamp each time, and "old" files get dates relative to *now* (for example "5 days ago").
- `401` means "log in", `403` means "needs the Full Access plan"

### One problem, as data

```json
{
  "slug": "create-project-skeleton", "order": 1, "difficulty": "Easy",
  "topic": "Files and Directories",
  "description": "Create this layout inside your home directory: webapp/config, ...",
  "hints":  ["`mkdir -p` creates parent directories ...", "`touch` creates an empty file ..."],
  "checks": ["`webapp/config` is a directory", "... `notes.txt` is still there"],
  "home": "/tmp/home",
  "tree": [{"path": "notes.txt", "type": "file", "mode": "644", "size": 34}]
}
```

---

## Part 2: Practise here (no internet needed)

You need Linux, macOS or WSL (or Git Bash on Windows). Docker is optional but safer.

```bash
cd "16 - DevOps Lab"
chmod +x lab.sh
./lab.sh list                  # all 300
./lab.sh list permissions      # filter by topic or word
./lab.sh show 101              # read a task
./lab.sh start 1               # fresh files + a shell; type 'exit' when done
./lab.sh check 1               # see if you passed
./lab.sh reset 1               # start the same problem again
./lab.sh random 3              # a random Level 3 problem
./lab.sh docker 1              # same, but inside a locked-down container
```

Your work goes to `~/.devops-lab/<slug>/home`. Set `LAB_ROOT` to use another folder.

**How exact are the starting files?** Each `setup.sh` was rebuilt from the site and checked against the site's own `md5sum`:

| Files | How | Match |
|---|---|---|
| 613 | exact bytes from the site | ✅ same md5 |
| 12 | archives saved from the site | ✅ same contents, only timestamps differ (the site does this too) |
| 6 | archives rebuilt from their verified inside files | ✅ same contents |
| 5 | `failed-checksum-backup` | ✅ taken together in one run, so `sha256sum -c` fails only for `wed.tar.gz`, as intended |

`find-corrupted-archive/week-3.tar.gz` is broken on purpose, and `split-large-archive` holds 350,000 random bytes, as on the site. File dates are set relative to when you run `setup.sh`, so "older than 7 days" tasks still work.

**About checks:** the site's check code is private. Only the check *labels* are known. Every problem lists them, and `./lab.sh check` shows them. Problem 1 has a full automatic check in [`checks/create-project-skeleton.sh`](checks/create-project-skeleton.sh). Copy that pattern to add more.

---

## Part 3: Build your own working lab (like the site)

### The parts

| Part | Job | Simple choice |
|---|---|---|
| Problem store | task, hints, checks, starting files | `problems.json` + `setup.sh` from this folder |
| Web page | task, terminal, file view, buttons | React + [xterm.js](https://xtermjs.org/) |
| API server | the 6 calls above | Node (Express) or Python (FastAPI) |
| Sandbox runner | runs commands safely | Docker, with no network and small limits |
| Checker | one test per check label | a `check.sh` per problem (see `checks/`) |
| Database | users, solved list, submissions | Postgres or SQLite |

### How one "Run" works

```
browser ──POST /run {history:[...], command}──▶ API
API:  docker run --rm --network none --memory 256m --pids-limit 128 --cpus 1
        --read-only --tmpfs /tmp:size=64m  devops-lab  bash -c '
          bash /lab/<problem>/setup.sh /tmp/home       # starting files
          cd /tmp/home
          for c in history: eval "$c" >/dev/null 2>&1   # replay, hide old output
          eval "$command"                                # show this output
          echo "__CWD__$PWD"'
API:  cut output to ~16 KB, kill after ~10 s, list the tree, return JSON
```

A "check" works the same way: replay the history, then run `checks/<slug>.sh`. Each line prints `PASS` or `FAIL`, and the API turns that into `{label, passed}`.

### Steps

1. **Data:** load `problems.json` into your database. Copy each `setup.sh` into the sandbox image (or mount this folder read-only, as `lab.sh docker` does).
2. **Sandbox image:** start from the `Dockerfile` here. Add only what tasks need: tar, gzip, bzip2, xz, zip, jq and python3.
3. **API:** build the 6 calls. Replay the history in a fresh container every time, and never reuse one.
4. **Safety limits:** set `--network none`, memory, PID and CPU limits, a time limit, an output size cap, and a non-root user. Cap the history length too (for example 200 commands).
5. **Checks:** write one `checks/<slug>.sh` per problem from its check labels. Most labels map to one line: `[ -d dir ]`, `[ "$(stat -c %a f)" = 640 ]`, `grep -q`, `cmp`, `diff`.
6. **Web page:** an xterm.js terminal that keeps the history in memory. Show a "Run checks" button, then "Submit".
7. **Progress:** save solved slugs per user. Group the page by the 10 topics and 3 levels.

### Tips

- Fresh-per-call plus replay is simple and safe. If it feels slow, keep a warm pool of started containers.
- Make starting files *relative to now* (`touch -d @$((NOW-5*86400))`) so date tasks never go stale.
- To test a check, run it once on the fresh files (it should FAIL) and once after the known answer (it should PASS).
