# DevOps Lab: The Full Interface Report

This file explains the DevOps Lab solve page on algorithmxlr8.io in full detail: every button, tab, key, color, size, message and state.
It was written by using the live page at
[algorithmxlr8.io/solve-devops/create-project-skeleton](https://algorithmxlr8.io/solve-devops/create-project-skeleton)
(problem 1), clicking every control, and reading the page's own JavaScript bundle.

See also: [`README.md`](README.md) (how the lab works), [`BACKEND.md`](BACKEND.md) (the server side), [`backend-starter/`](backend-starter/) (a working copy of the API).

---

## Contents

1. [Quick facts](#1-quick-facts)
2. [Screen map](#2-screen-map)
3. [Top bar](#3-top-bar)
4. [Panel layout and resizing](#4-panel-layout-and-resizing)
5. [Left panel: Description tab](#5-left-panel-description-tab)
6. [Left panel: Submissions tab](#6-left-panel-submissions-tab)
7. [Left panel: Notes tab](#7-left-panel-notes-tab)
8. [Terminal panel](#8-terminal-panel)
9. [Keyboard shortcuts (all of them)](#9-keyboard-shortcuts-all-of-them)
10. [Bottom console: Files tab](#10-bottom-console-files-tab)
11. [Bottom console: Checks tab](#11-bottom-console-checks-tab)
12. [Bottom console: Test Result tab](#12-bottom-console-test-result-tab)
13. [Problem list drawer](#13-problem-list-drawer)
14. [Study timer](#14-study-timer)
15. [Xelgorithm helper (AI panel)](#15-xelgorithm-helper-ai-panel)
16. [Report an issue](#16-report-an-issue)
17. [Themes: Dark, Eye Protection, Light](#17-themes-dark-eye-protection-light)
18. [Fonts, colors and sizes](#18-fonts-colors-and-sizes)
19. [Page states: loading, logged out, premium, errors](#19-page-states-loading-logged-out-premium-errors)
20. [What is saved in the browser](#20-what-is-saved-in-the-browser)
21. [Which button calls which API](#21-which-button-calls-which-api)
22. [Walkthrough: solving problem 1 click by click](#22-walkthrough-solving-problem-1-click-by-click)
23. [Tech stack behind the page](#23-tech-stack-behind-the-page)
24. [Small details and quirks](#24-small-details-and-quirks)
25. [Rebuild checklist](#25-rebuild-checklist)
26. [Screenshot index](#26-screenshot-index)

---

## 1. Quick facts

| Item | Value |
|---|---|
| URL pattern | `/solve-devops/<problem-slug>` |
| Page title | `<Problem title> - AlgorithmXlr8` (e.g. "Create Project Skeleton - AlgorithmXlr8") |
| App type | React single-page app built with Vite |
| Main code chunk | `SolveDevOpsLabPage-BBmRtaGV.js` (46,726 bytes) |
| Layout library | `react-resizable-panels` |
| Icons | lucide-react |
| Shell | Real bash 5.2 in a sandbox on the server |
| Problems | 300 (first 2 free, the rest need the Full Access plan) |
| Login | Needed to run commands, check, submit and save notes |
| Tested screen | 1707 × 721 CSS pixels, device pixel ratio 0.8 |

---

## 2. Screen map

![Start screen](interface-screenshots/01-start.png)

```
+--------------------------------------------------------------------------------------------+
| [Logo] [DevOps Lab] [<] [>] [shuffle]     [ > Run ] [ Submit ]  [bird]   [CodEyes] [clock] [theme] |   <- top bar, 48px
+-------------------------------------------+------------------------------------------------+
| Description | Submissions | Notes         | [>_] Terminal                     [Full screen] |
|-------------------------------------------| Bash 5.2                          [X] [reset]   |
|                                           |                                                |
| 1. Create a Project Skeleton   Solved v   | Real bash 5.2 sandbox. Type a command ...      |
| [Level 1] [Files and Directories] [Bash]  | learner@devops-lab:~$ _                        |
|                                           |                                                |
| task text ...                             |                                                |
| ```tree```                                | Saved · 3 commands in this session    ~/webapp |
| What gets checked:                        +================================================+  <- drag bar
|  - ...                                    | Files | Checks | Test Result              [v]  |
| Note: ...                                 |                                                |
| > Hint 1                                  | ~ (/tmp/home)          |  file preview          |
| > Hint 2                                  |  webapp/               |                        |
|-------------------------------------------|   src/                 |                        |
| [like] [dislike]          [bug] Report    |                        |                        |
+-------------------------------------------+------------------------------------------------+
            left 42%            ||                         right 58%
                           drag bar (8px)
```

- Left column: the problem (Description, Submissions, Notes).
- Right column, top: the terminal (60% of the height).
- Right column, bottom: the console (Files, Checks, Test Result), 40% of the height.
- An optional third column on the far right holds the Xelgorithm AI helper.

---

## 3. Top bar

Height 48px, padding 0 12px, same background as the page. Items from left to right:

| # | Control | Look | What it does |
|---|---|---|---|
| 1 | AlgorithmXlr8 logo | Logo image link | Goes to `/` (home) |
| 2 | **DevOps Lab** button | List icon + text, 118×32px, 14px, weight 500, radius 8px | Opens the problem list drawer (section 13) |
| 3 | Previous (chevron left) | Icon button | Tooltip "No previous problem" on problem 1 and the button is disabled; otherwise "Previous: <title>" |
| 4 | Next (chevron right) | Icon button | Tooltip "Next: Copy a Config Template" on problem 1; opens the next problem |
| 5 | Shuffle | Shuffle icon | Tooltip "Pick a random problem"; opens a random lab problem |
| 6 | **Run** (center) | Play icon + "Run", 71×32px, bg `rgb(34,34,34)` in dark, radius 10px, 14px, weight 500 | Runs the checks without saving a submission. Tooltip "Run the checks (Ctrl + Enter)" |
| 7 | **Submit** (center) | Send icon + "Submit", 95×32px, bg `#0A84FF` (dark) / `#007AFF` (light), white text, weight 600 | Runs the checks and saves a submission. Tooltip "Submit (Ctrl + Shift + Enter)" |
| 8 | Xelgorithm | Small bird mascot icon | Tooltip "Xelgorithm, your coding helper"; opens/closes the AI panel |
| 9 | CodEyes.in | Logo link | Tooltip "CodEyes.in. All your coding profiles in one place"; external site |
| 10 | Study timer | Clock icon | Opens the study timer popover (section 14) |
| 11 | Theme toggle | Moon / eye / sun icon | Cycles Dark → Eye Protection → Light → Dark. Tooltip names the current one and the next, e.g. "Dark (click for Eye Protection)" |

While Run or Submit is working, both buttons are disabled so you cannot click twice.

---

## 4. Panel layout and resizing

| Panel | Default size | Min | Max | Notes |
|---|---|---|---|---|
| Left (problem) | 42% of width | 25% | – | 36% when the AI panel is open |
| Right (terminal + console) | 58% of width | 30% | – | 44% when the AI panel is open |
| AI panel (Xelgorithm) | 20% of width | 16% | 32% | Only when opened |
| Terminal (right, top) | 60% of height | 20% | – | Takes 100% when the console is collapsed |
| Console (right, bottom) | 40% of height | 15% | – | Can collapse |

- **Drag bars** are 8px wide. On the tested screen the vertical bar sat at x = 715 and the horizontal bar at y = 442. Drag them to resize.
- **Panel cards**: white in light mode, `#262626` in dark mode, rounded corners (`rounded-lg`, 8px), with a small gap between them on a `#0f0f0f` (dark) / `#f0f0f0` (light) page.
- **Focus border**: when you click inside a panel (mouse down), that panel gets a 1px border `#d4d4d4` (light) / `#565656` (dark). The other panels get a transparent border. This shows which panel is active.
- **Collapse console**: the chevron at the right end of the console tab bar. Tooltip "Collapse" when open, "Expand" when closed.

---

## 5. Left panel: Description tab

![Hints open and a file preview](interface-screenshots/02-hints-and-file-preview.png)

### Tab bar

Three tabs, 13px text, each with a blue icon (`#007aff` light / `#0a84ff` dark):

| Tab | Icon |
|---|---|
| Description | scroll-text |
| Submissions | clock / list |
| Notes | notebook-pen |

Active tab: white text, weight 600. Inactive tab: text at 60% opacity.

### Content, top to bottom

1. **Title**: "1. Create a Project Skeleton", 24px, weight 600. The number is the problem number.
2. **Solved badge**: "Solved" with a check, green, shown only when you already got Accepted.
3. **Chips** (small rounded pills):
   - "Level 1" in teal (Level 2 yellow, Level 3 red, same colors as the drawer).
   - "Files and Directories" with a tag icon (the topic).
   - "Bash 5.2" with a terminal icon (the shell).
4. **Task text**: Markdown. Inline code (`webapp`, `mkdir -p`) is shown as small gray code chips. Code blocks have background `rgba(255,255,255,.07)`, radius 10px, padding 10px × 12px, font ui-monospace 13px. Problem 1 shows the folder tree to build:
   ```
   webapp/
   ├── src/
   ├── tests/
   ├── docs/
   └── README.md
   ```
5. **"What gets checked:"**: a list; each line starts with a list-check icon. These are the same lines as the Checks tab.
6. **Note box**: "Your terminal session is saved in this browser. Editors like vim and nano are not available, so change files with commands like sed, printf or a heredoc."
7. **Hints**: accordions "Hint 1", "Hint 2" (lightbulb icon on the left, chevron on the right, closed by default). Click to open.
   - Hint 1: "`mkdir -p` creates parent directories when they are missing, and it accepts several paths at once."
   - Hint 2: "`touch` creates an empty file when the file does not exist yet."

### Footer bar (bottom of the left panel)

- **Like** (thumbs-up) and **Dislike** (thumbs-down) buttons.
- **Report an issue with this problem** (bug icon) on the right. Opens the report popover (section 16).

---

## 6. Left panel: Submissions tab

![Submissions tab](interface-screenshots/05-submissions-tab.png)

- Header: "3 SUBMISSIONS" (count + word, uppercase, 11.5px, gray, letter spacing).
- One card per submission, newest first. Each card:

| Part | Detail |
|---|---|
| Verdict icon | Check / X / clock inside a colored circle |
| Verdict text | "Accepted" (green), "Wrong Answer" (red), "Time Limit Exceeded" (orange) |
| Shell chip | "Bash 5.2" |
| Score | e.g. "6/6 checks" |
| Time (right side) | Relative: "just now", "5m ago", "9h ago", "3d ago"; after 30 days it shows the date. Hover shows the full date and time. |
| **Load session ›** | Link under the time |

- **Load session** fetches that submission's commands and replaces your current session with them. The terminal shows the note:
  "Session restored from a submission (N commands). Your files now match that session."
  Focus moves to the terminal so you can keep typing.
- **Empty state**: "No submissions yet. Hit Submit to record your first attempt here."
- The list refreshes on its own after each Submit.

---

## 7. Left panel: Notes tab

![Notes tab](interface-screenshots/06-notes-tab.png)

- Heading: "Notes for **Create a Project Skeleton**" (title in bold).
- One big textarea that fills the panel.
- Placeholder (two lines):
  - "Write your approach, the tricky edge cases and the mistake you made last time."
  - "These notes are only for you and they save on their own."
- **Autosave**: no Save button. Text saves by itself (debounced) through the topic notes API, under the key `devops-lab:<slug>` (e.g. `devops-lab:create-project-skeleton`). The notes come back when you open the problem again, on any device.
- Needs login.

---

## 8. Terminal panel

![Terminal after running commands](interface-screenshots/03-run-test-result.png)

### Header

- Left: green terminal icon (`#02b128`) + "Terminal".
- Right: **Full screen** button (maximize icon). It uses the browser Fullscreen API on the terminal panel only. While full screen, the icon turns into minimize and the tooltip says "Exit full screen". Press Esc or click again to leave.

![Full screen attempt](interface-screenshots/12-terminal-full-screen.png)

> When tested by automation, the browser refused full screen ("Permissions check failed / not granted") because the click did not come from a real user. A real click works.

### Sub-bar

- Left: "Bash 5.2".
- Right:
  - **Clear the screen** (X icon): empties the visible output only. History and files stay.
  - **Reset the lab to its starting state** (rotate-ccw icon): asks first with a browser confirm box:
    "Reset the lab? Your commands and every change you made to the files will be cleared."
    If you press OK, it clears the command history, the screen, the cached file tree and the test result. The next command starts from the original files.

### Body

- Intro line (60% opacity):
  "Real bash 5.2 sandbox. Type a command and press Enter. Use Up and Down for history, Tab to complete file names, and clear to clean the screen."
- **Prompt**: `learner@devops-lab:~$`
  - `learner@devops-lab` in green `rgb(42,194,69)`
  - `:~` path part in blue `rgb(10,132,255)` (shows the current folder, e.g. `~/webapp`)
  - `$` and the typed command in `rgb(239,241,246)` (dark theme)
- **Input**: a plain `<input>` with `aria-label="Terminal input"`, no border, same 13px monospace font, sits right after the prompt.
- **Output**: each command's output in a `<pre>` block below its prompt line. Standard error is mixed in with standard output, same color.
- **Pending command**: shows the prompt line with the command while the server works.
- **Click to focus**: clicking anywhere in the terminal puts the cursor in the input, unless you were selecting text (so copy still works).
- **Auto scroll**: always scrolls to the newest line.
- **Notes under a command** (small gray text):
  - Timed out: "This command was not kept in your session." (it is not added to the history, so it will not replay).
  - Failed request: "Command failed" with the error.
  - Big output: cut off and marked as truncated.

### Footer

- Left: "Saved · 3 commands in this session" (the number of commands kept).
- Right: the current folder, e.g. `~/webapp`.
- Logged out: left side reads "Log in to run commands", and the terminal body shows a **Log in to start the terminal** button that opens the login modal.

### How a command really runs

The site has no live shell. Every time you press Enter, the browser sends **all** your past commands plus the new one to the server (`POST /run {history, command}`). The server builds a fresh sandbox, sets up the starting files, replays the history, runs the new command and returns its output, the new folder and the file tree. That is why `cd` remembers where you are and why a timed-out command is dropped from history. Full details are in [`BACKEND.md`](BACKEND.md).

---

## 9. Keyboard shortcuts (all of them)

### In the terminal input

| Key | Action |
|---|---|
| Enter | Run the typed command (ignored when Ctrl or Cmd is held, so Ctrl+Enter goes to Run checks) |
| Up arrow | Previous command from history |
| Down arrow | Next command from history (back to an empty line at the end) |
| Tab | Complete a file or folder name (see below) |
| Ctrl+C | Prints `^C`, clears the current line, nothing is sent |
| Ctrl+L | Clears the screen (same as `clear`) |
| Paste with several lines | Each line is queued and run one after another |

### Commands handled in the browser (never sent to the server)

| Command | Action |
|---|---|
| `clear` | Clears the screen |
| `history` | Prints your commands as a numbered list, numbers padded to 5 characters, like real bash |
| (empty line) | Prints a new empty prompt |

### Tab completion rules

- Uses the file tree the server sent last time (no extra request).
- Completes the last word, relative to the current folder.
- One match: fills it in; folders get a trailing `/`.
- Several matches: fills in the shared start, then prints all matches on a new line (folders end with `/`).
- Hidden files (starting with `.`) are only offered when you typed a `.` first.
- Tested: `cd web` + Tab → `cd webapp/`.

### Anywhere on the page

| Key | Action |
|---|---|
| Ctrl+Enter (Cmd+Enter on Mac) | **Run** the checks |
| Ctrl+Shift+Enter (Cmd+Shift+Enter) | **Submit** |
| Esc | Closes the problem drawer / popovers |

---

## 10. Bottom console: Files tab

The console tab bar has three tabs with green icons, plus the collapse chevron on the right:

| Tab | Icon |
|---|---|
| Files | folder-tree |
| Checks | list-checks |
| Test Result | square-check-big |

### Files tab

- Left side: the file tree.
  - Header: `~ (/tmp/home)` (your home folder is `/tmp/home` inside the sandbox).
  - Built from the tree the server returns after each command, so it updates after every command.
  - Folders first, then files, each sorted by name.
  - 14px indent per level.
  - Files show their size: `B`, `KB` or `MB`.
  - An empty folder shows the word "empty" under it.
- Right side: the preview.
  - Before you pick: "Pick a file to preview it".
  - Click a file: header shows the path (e.g. `~/notes.txt`) and a "read only" tag; the body shows the file text in monospace. The text comes from `POST /file {history, path}`.
  - On error: "Could not open the file".
  - You cannot edit here; edit with commands in the terminal.

---

## 11. Bottom console: Checks tab

- Top line: "Run and Submit check every one of these against your terminal session."
- A numbered list (1 to 6 for problem 1) of the checks, word for word the same as "What gets checked" in the Description.
- For problem 1 these are, in short: `webapp` exists, `webapp/src`, `webapp/tests`, `webapp/docs` exist, `webapp/README.md` exists, and it is a regular file.

---

## 12. Bottom console: Test Result tab

![Accepted after Submit](interface-screenshots/04-submit-accepted.png)

- Before any run: empty hint to press Run.
- While running: a spinner and "Running the checks". Run and Submit switch to this tab on their own.
- After the run:
  - Big verdict, 20px: **Accepted** in green `rgb(42,194,69)` or **Wrong Answer** in red (or Time Limit Exceeded in orange).
  - Score line: e.g. "4 / 6 checks passed" or "6 / 6 checks passed".
  - One row per check: colored dot (green/red), the check text, and "Passed" or "Failed" on the right.
  - On **Accepted**: a button "Next problem: Copy a Config Template" that opens the next problem.

### Run vs Submit

| | Run | Submit |
|---|---|---|
| API | `POST /check` | `POST /submit` |
| Shows Test Result | Yes | Yes |
| Saves a submission | No | Yes |
| Updates Submissions tab | No | Yes (refreshes) |
| Marks problem solved | No | Yes, on Accepted (badge + green circle in the drawer) |
| Shortcut | Ctrl+Enter | Ctrl+Shift+Enter |

Both replay your whole session on a fresh sandbox and then run the checks, so the result is based on your commands, not on files you have open.

---

## 13. Problem list drawer

![Problem drawer](interface-screenshots/07-problem-drawer.png)

- Opens from the **left** when you click "DevOps Lab" in the top bar.
- Width 448px, background `rgb(19,19,22)`. The rest of the page is dimmed and blurred behind it.
- Header: "DevOps Lab" and an X close button.
- Search box: "Search questions". Filters live as you type (tested with "log": only problems with "log" in the title stay).
- Problems are grouped by topic, with uppercase headers like "FILES AND DIRECTORIES".
- Each row:
  - A check circle on the left (green and filled when solved, gray outline when not).
  - "N. Title".
  - Level color on the text/tag: Level 1 teal `rgb(70,198,194)`, Level 2 yellow `rgb(250,195,29)`, Level 3 red `rgb(248,97,92)`.
  - The current problem is highlighted.
- Click a row to open that problem. Esc, the X, or a click outside closes the drawer.
- Data comes from `GET /api/devops-lab` (list + which ones you solved).

---

## 14. Study timer

![Study timer](interface-screenshots/09-study-timer.png)

- Click the clock icon in the top bar. A popover (about 240 × 179px) opens under it.
- Toggle at the top: **Stopwatch** / **Timer** (countdown).
- Big button: "Start Stopwatch" (or "Start Timer").
- Footer line: "Total focused 0m" (your focus time added up).
- The running session is kept in `sessionStorage` under `axlr8-study-session`, so it survives a page reload in the same tab.

---

## 15. Xelgorithm helper (AI panel)

![Xelgorithm panel](interface-screenshots/10-xelgorithm-helper.png)

- Opens as a third column on the right (about 333px on the tested screen). The other two columns shrink to 36% / 44%.
- Header: "Xelgorithm" and a Close (X) button.
- Body:
  - Bird mascot image.
  - "Hi, I am Xelgorithm."
  - "I read your problem and your work, then help you think. I give hints, not full answers."
  - Info box: "You get 5 messages per problem. The limit keeps you thinking on your own, which is how your skill grows."
  - Quick-start chips (click to send):
    - "Give me a small hint"
    - "Which command should I look at?"
    - "Why did the check fail?"
    - "Explain this error"
- Input: "Ask Xelgorithm about this problem" with a round send button.
- Footer: "Hints only · 5 per problem".
- It reads the problem text and your terminal session to give context-aware hints.

---

## 16. Report an issue

![Report popover](interface-screenshots/11-report-issue.png)

- Click "Report an issue with this problem" in the left panel footer.
- A popover opens above it:
  - Title: "Found an error?"
  - Textarea: "Describe the issue or correction..." (orange border when focused).
  - Buttons: **Submit** (white) and **Cancel**.
- Sends the text with the problem slug to the site team.

---

## 17. Themes: Dark, Eye Protection, Light

![Light theme](interface-screenshots/08-light-theme.png)

The theme button cycles through three modes. The choice is saved and applied to the `<html>` tag.

| Mode | `<html>` class | Look |
|---|---|---|
| Dark (default) | `dark` | Page `#0f0f0f`, panels `#262626`, text near white |
| Eye Protection | `dark eye-protection` | Dark, plus CSS filter `sepia(0.2) brightness(0.95) contrast(0.97)` for a warmer, softer screen |
| Light | (none) | Page `#f0f0f0`, panels white, text `#262626` |

Light mode changes:

- Run button: background `rgba(0,10,32,.05)`, text `#262626`.
- Submit button: `#007AFF`.
- Terminal text: `#262626` on white.
- Icons use `#007aff` instead of `#0a84ff`.

---

## 18. Fonts, colors and sizes

### Fonts

| Where | Font |
|---|---|
| UI (buttons, tabs) | -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Hiragino Sans GB", "Microsoft YaHei", "Helvetica Neue" |
| Body text | Nunito |
| Terminal | Menlo, Monaco, Consolas, 'Courier New', monospace, 13px, line height 20px (`leading-5`) |
| Code blocks | ui-monospace, 13px |

### Theme variables (dark)

| Variable | Value |
|---|---|
| `--background` | `oklch(14.5% 0 0)` |
| `--foreground` | `oklch(98.5% 0 0)` |
| `--card` | `oklch(20.5% 0 0)` |
| `--muted` / `--accent` | `oklch(26.9% 0 0)` |
| `--border` | `oklch(100% 0 0 / .1)` |

### Colors used

| Use | Color |
|---|---|
| Page background dark / light | `#0f0f0f` / `#f0f0f0` |
| Panel dark / light | `#262626` / `#ffffff` |
| Active panel border dark / light | `#565656` / `#d4d4d4` |
| Submit button dark / light | `#0A84FF` / `#007AFF` |
| Run button dark | `rgb(34,34,34)` |
| Tab icons dark / light | `#0a84ff` / `#007aff` |
| Terminal header icon | `#02b128` |
| Prompt user, Accepted | `rgb(42,194,69)` |
| Prompt path | `rgb(10,132,255)` |
| Terminal text dark | `rgb(239,241,246)` |
| Drawer background | `rgb(19,19,22)` |
| Level 1 / 2 / 3 | `rgb(70,198,194)` / `rgb(250,195,29)` / `rgb(248,97,92)` |
| Code block background | `rgba(255,255,255,.07)` |

### Sizes

| Item | Size |
|---|---|
| Top bar | 48px high |
| DevOps Lab button | 118 × 32px, radius 8px |
| Run button | 71 × 32px, radius 10px |
| Submit button | 95 × 32px, radius 10px |
| Problem title | 24px, weight 600 |
| Tab labels | 13px |
| Submissions header | 11.5px uppercase |
| Verdict | 20px |
| Drag bars | 8px |
| Drawer | 448px wide |
| File tree indent | 14px per level |
| Timer popover | about 240 × 179px |

---

## 19. Page states: loading, logged out, premium, errors

| State | What you see |
|---|---|
| Loading | Spinner while the problem loads |
| Logged out | Problem text is visible for free problems; terminal shows **Log in to start the terminal**; footer "Log in to run commands"; Run/Submit open the login modal. On a paid problem: "Log in to open this problem" |
| Premium lock (problem 3 and up without the plan) | "This problem is part of DevOps Lab Premium" / "The first 2 problems are free. Every other DevOps Lab problem unlocks with the Full Access plan." Bullets: "Logs, configs, permissions and scripting", "Run the checks and submit like a real hands-on round". Button **Unlock with Full Access** (opens the subscription flow) |
| Wrong slug | "This DevOps Lab problem does not exist." + **Back to DevOps Lab** |
| Network / server error | "We could not load this problem. Please try again." |
| API 401 | "Log in to use the DevOps Lab terminal" |
| API 403 | "This problem needs the Full Access plan" |
| API 404 | "Problem not found" |
| Command timed out | Note "This command was not kept in your session." (limit 30 s on the request) |

---

## 20. What is saved in the browser

| Storage | Key | Content |
|---|---|---|
| localStorage | `devops-lab-session:<slug>` | `{ history: [...commands], entries: [...screen lines], cwd: "/tmp/home/...", tree: [...files] }` |
| sessionStorage | `axlr8-study-session` | Study timer state |
| Server (notes API) | `devops-lab:<slug>` | Your notes |
| Server (submissions) | per user + slug | Each submission with its commands and verdict |

Each `entries` item looks like:

```json
{
  "id": "…",
  "path": "/tmp/home",
  "command": "mkdir -p webapp/{src,tests,docs}",
  "output": "",
  "pending": false,
  "bytes": 0,
  "truncated": false,
  "timedOut": false,
  "note": "optional",
  "error": "optional"
}
```

Because the session lives in localStorage, closing the tab and coming back restores your screen, history and folder. A different browser starts empty, unless you use **Load session** from a submission.

---

## 21. Which button calls which API

All routes start with `/api/devops-lab`.

| UI action | Method + route | Body | Returns |
|---|---|---|---|
| Open drawer / page | `GET /` | – | All problems + solved list |
| Open a problem | `GET /slug/:slug` | – | Title, task, hints, checks, level, topic |
| Press Enter in terminal | `POST /:slug/run` | `{ history, command }` | Output, cwd, tree, timedOut, truncated |
| Click a file in Files | `POST /:slug/file` | `{ history, path }` | File text |
| Run | `POST /:slug/check` | `{ history }` | Per-check pass/fail, verdict |
| Submit | `POST /:slug/submit` | `{ history }` | Same + saved submission |
| Submissions tab | `GET /:slug/submissions` | – | List of submissions |
| Load session | `GET /:slug/submissions/:id` | – | That submission's commands |
| Notes typing | topic notes API | key `devops-lab:<slug>` | Saved text |

---

## 22. Walkthrough: solving problem 1 click by click

1. Open [algorithmxlr8.io/solve-devops/create-project-skeleton](https://algorithmxlr8.io/solve-devops/create-project-skeleton) while logged in.
2. Read the Description. Open **Hint 1** and **Hint 2** if needed.
3. Click the terminal (the cursor goes into the input).
4. Type `mkdir -p webapp/src webapp/tests webapp/docs` and press Enter. The footer changes to "Saved · 1 commands in this session".
5. Type `touch webapp/README.md` and press Enter.
6. Open the **Files** tab: `webapp/` with `docs/`, `src/`, `tests/` (each "empty") and `README.md 0 B`.
7. Type `cd web` and press Tab: it becomes `cd webapp/`. Press Enter; the prompt and footer now show `~/webapp`.
8. Press **Run** (or Ctrl+Enter). The Test Result tab opens, shows "Running the checks", then "Accepted" with "6 / 6 checks passed". (If something is missing: "Wrong Answer" and e.g. "4 / 6 checks passed" with the failed rows in red.)
9. Press **Submit** (or Ctrl+Shift+Enter). Accepted again; the "Solved" badge appears, the Submissions tab gets a new "just now" card, and the drawer shows a green check.
10. Click **Next problem: Copy a Config Template**.

---

## 23. Tech stack behind the page

| Piece | Used for |
|---|---|
| React + Vite | The app and its code split into chunks |
| `react-resizable-panels` | The three draggable columns and the terminal/console split |
| lucide-react | Icons: play, send, shuffle, list, chevron-left/right, maximize-2/minimize-2, rotate-ccw, refresh-cw, folder-tree, list-checks, square-terminal, square-check-big, lightbulb, thumbs-up, bug, notebook-pen, scroll-text, clock, tag |
| Lazy chunks | XelgorithmChat, StudyTimer, ReportIssueModal, AuthModal, CreateSubscription, topic-notes-api, SqlProblemListDrawer (the same drawer as SQL Lab, reused), devops-lab api |
| Browser Fullscreen API | Terminal full screen |
| localStorage / sessionStorage | Session and timer |
| Server sandbox | Real bash 5.2, history replay per command (see BACKEND.md) |

---

## 24. Small details and quirks

- The terminal is a fake terminal in the browser: an `<input>` plus `<pre>` blocks, not xterm.js. No colors from programs (ANSI codes are not drawn), no full-screen programs (`vim`, `nano`, `top`, `less` will not work).
- Every command replays the whole history, so long sessions get slower. **Reset** gives a clean start.
- A command that times out is not saved, so a bad `sleep 100` will not break later commands.
- `history` and `clear` never reach the server, so they do not appear in the "N commands" count.
- Tab completion works only on file names, not on command names.
- The Files tree is refreshed only after a command; it does not watch the disk.
- File preview is read only.
- Run does not save anything on the server; only Submit does.
- The previous button is disabled on problem 1; the next button names the next problem in its tooltip.
- In the drawer the current problem is highlighted and the list scrolls to it.
- A Content Security Policy error in the console blocks the Cloudflare Insights beacon. It is harmless and does not affect the lab.
- The Collapse chevron on the console is animated; automation sometimes reports it as "not stable" for a moment.

---

## 25. Rebuild checklist

To build the same screen yourself (the API side is in [`backend-starter/`](backend-starter/)):

- [ ] Top bar 48px: logo, list button, prev/next/shuffle, centered Run + Submit, AI toggle, timer, theme toggle.
- [ ] Three resizable columns (42/58, or 36/44/20 with AI) with 8px drag bars and min sizes.
- [ ] Right column split 60/40 with a collapsible console.
- [ ] Left tabs: Description (title, solved badge, chips, Markdown, checks list, note, hint accordions, like/dislike/report), Submissions (cards + Load session), Notes (autosave textarea).
- [ ] Terminal: colored prompt, `<input>` + `<pre>` output, history keys, Tab completion from the tree, Ctrl+C, Ctrl+L, multi-line paste, local `clear` and `history`, auto scroll, click-to-focus.
- [ ] Footer with command count and cwd.
- [ ] Clear and Reset (with confirm) buttons; Full screen via the Fullscreen API.
- [ ] Save `{history, entries, cwd, tree}` to localStorage per slug.
- [ ] Files tab: dirs-first tree, 14px indent, sizes, "empty", read-only preview.
- [ ] Checks tab: numbered list.
- [ ] Test Result: spinner, verdict, "x / y checks passed", rows, Next problem button.
- [ ] Global Ctrl+Enter / Ctrl+Shift+Enter.
- [ ] Drawer: 448px, search, topic groups, level colors, solved circles.
- [ ] Login, premium and error states.
- [ ] Dark / Eye Protection / Light themes.

---

## 26. Screenshot index

| File | Shows |
|---|---|
| [`01-start.png`](interface-screenshots/01-start.png) | Page on first load |
| [`02-hints-and-file-preview.png`](interface-screenshots/02-hints-and-file-preview.png) | Hints open, a file opened in Files |
| [`03-run-test-result.png`](interface-screenshots/03-run-test-result.png) | Run result in Test Result |
| [`04-submit-accepted.png`](interface-screenshots/04-submit-accepted.png) | Submit → Accepted with Next problem button |
| [`05-submissions-tab.png`](interface-screenshots/05-submissions-tab.png) | Submissions list |
| [`06-notes-tab.png`](interface-screenshots/06-notes-tab.png) | Notes tab |
| [`07-problem-drawer.png`](interface-screenshots/07-problem-drawer.png) | Problem drawer |
| [`08-light-theme.png`](interface-screenshots/08-light-theme.png) | Light theme |
| [`09-study-timer.png`](interface-screenshots/09-study-timer.png) | Study timer popover |
| [`10-xelgorithm-helper.png`](interface-screenshots/10-xelgorithm-helper.png) | Xelgorithm AI panel |
| [`11-report-issue.png`](interface-screenshots/11-report-issue.png) | Report an issue popover |
| [`12-terminal-full-screen.png`](interface-screenshots/12-terminal-full-screen.png) | Full screen attempt |
