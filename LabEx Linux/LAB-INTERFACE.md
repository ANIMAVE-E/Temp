# LabEx Lab Interface: Full Report

This report covers the course **[Quick Start with Linux](https://labex.io/courses/quick-start-with-linux?skilltree=linux)** and its first lab, **[Your First Linux Lab](https://labex.io/labs/linux-your-first-linux-lab-270253?course=quick-start-with-linux&skilltree=linux)**. It was written on 2026-12-05 while doing the whole lab live on a free LabEx account.

It explains:
- how the instructions show up on screen,
- how **Labby** (the guide bot) leads you through the lab and checks your work,
- the 4 tabs **Desktop · WebIDE · Terminal · Web 8080** and the **+** menu,
- what really runs inside the lab machine.

Screenshots are in [`interface-screenshots/`](interface-screenshots/).

---

## Contents

1. [The course page](#1-the-course-page)
2. [Opening the lab: what loads](#2-opening-the-lab-what-loads)
3. [Screen map of a running lab](#3-screen-map-of-a-running-lab)
4. [The top bar, item by item](#4-the-top-bar-item-by-item)
5. [The welcome text in the terminal](#5-the-welcome-text-in-the-terminal)
6. [Labby: the guide bot](#6-labby-the-guide-bot)
7. [How checking works (Continue, Inspect Result, Deep Inspection)](#7-how-checking-works)
8. [Walkthrough: every step of "Your First Linux Lab"](#8-walkthrough-every-step-of-your-first-linux-lab)
9. [Finishing the lab](#9-finishing-the-lab)
10. [The Desktop tab](#10-the-desktop-tab)
11. [The WebIDE tab](#11-the-webide-tab)
12. [The Terminal tab](#12-the-terminal-tab)
13. [The Web 8080 tab](#13-the-web-8080-tab)
14. [The + menu: new Terminal and Web Service](#14-the--menu-new-terminal-and-web-service)
15. [Inside the lab machine](#15-inside-the-lab-machine)
16. [Which tab to use when](#16-which-tab-to-use-when)
17. [API calls the page makes](#17-api-calls-the-page-makes)
18. [Free vs Pro limits seen in the lab](#18-free-vs-pro-limits-seen-in-the-lab)
19. [Small details](#19-small-details)
20. [Screenshot index](#20-screenshot-index)

---

## 1. The course page

URL: `/courses/quick-start-with-linux?skilltree=linux` · Page title: "Linux for Beginners: Basics in 10 Quick Labs | LabEx".

![Course page](interface-screenshots/01-course-page.png)

| Part | What it shows |
|---|---|
| Top menu | LabEx logo · Learn · Challenges · Reviews · Pricing · Teams · search · **Upgrade** |
| Breadcrumb | Learn › Linux › Quick Start with Linux |
| Header | "Course in Linux Skill Tree", title **Quick Start with Linux**, one-line description, tag "Linux", **Next Course** link (Become a Junior System Administrator) |
| **Syllabus** | The 10 labs in order. Only the first one shows a **Start Lab** button. |
| **Introduction** | What you will learn, who it is for, prerequisites, learning environment, FAQ |
| **Teacher** | Labby ("Labby is the LabEx teacher.") |
| Right card | Course cover, **5 Labs · 5 Challenges**, **Continue Learning** button |
| Right extras | "Upgrade to Get Certificate", Share to Google Classroom, Join Discord, Subscribe on YouTube |
| Bottom | "Recommended For You" (3 more Linux courses), then the site footer |

### The 10 labs, in order

| # | Lab | Kind |
|---|---|---|
| 1 | Your First Linux Lab | Guided Lab |
| 2 | Display User and Group Information | Challenge |
| 3 | Basic Files Operations | Guided Lab |
| 4 | Files and Directories | Challenge |
| 5 | File Contents and Comparing | Guided Lab |
| 6 | The Manuscript Mystery | Challenge |
| 7 | Permissions of Files | Guided Lab |
| 8 | Change File Ownership | Challenge |
| 9 | User Account Management | Guided Lab |
| 10 | The Joker's Trick | Challenge |

The course text says it "pairs five guided labs with five beginner challenges". Each pair covers one topic: identity, file operations, file contents, permissions, user accounts.

**Learning environment (from the page):** "All activities run in a provided Ubuntu 22.04 VNC desktop environment, where you work directly in a Linux terminal without installing Linux locally."

---

## 2. Opening the lab: what loads

Clicking **Start Lab** opens `/labs/linux-your-first-linux-lab-270253?course=quick-start-with-linux&skilltree=linux`.

![VM loading](interface-screenshots/02-lab-intro.png)

The page starts a small cloud computer (the "VM") just for you. A loading screen shows "LabEx | 9 YEARS TRUSTED", a blue progress bar and 3 lines:

1. Setting up Virtual Machine… DONE
2. Initializing Virtual Machine… DONE
3. Starting Desktop Services… (spinner)

At the same time the **Labby** panel opens on the right and shows "•••" while it loads the first step.

---

## 3. Screen map of a running lab

![Desktop with Labby](interface-screenshots/03-desktop-labby.png)

```
┌───────────────────────────────────────────────────────────────────────────────────────────────┐
│ [Desktop][<> WebIDE][>_ Terminal][Web 8080][+]   🐧 Linux / ⚗ Your First Linux Lab ˅   [====🛡1] 🌐 💬 🌙 ? ⟳ | 31:14 │
├───────────────────────────────────────────────────────────────┬───────────────────────────────┤
│                                                               │ Labby  ≡                  ✕   │
│                                                               │ ▬▬ ▬▬ ▬▬ ▬▬ ▬▬ ▬▬ ▬▬  (7 steps) │
│         the VM screen (Desktop / WebIDE / Terminal / Web)     │                               │
│                                                               │  🤖 Labby                     │
│                                                               │  ┌──────────────────────────┐ │
│                                                               │  │ step text, code blocks,  │ │
│                                                               │  │ pictures, tips           │ │
│                                                               │  └──────────────────────────┘ │
│                                                               │               [ Continue ]    │
│                                                               │  ❓ ask   💬 feedback          │
└───────────────────────────────────────────────────────────────┴───────────────────────────────┘
                                                                         🤖 (Labby button, bottom right)
```

- The **left part** is the lab machine. Which view you see depends on the tab you pick.
- The **right part** is Labby, a floating chat panel. You can drag its 8 edges and corners to resize it (`resize-labby-n`, `-ne`, `-e` … `-nw`).
- When Labby is closed, a round **robot button** stays in the bottom-right corner. The tip says: "Remember, click me to bring back Labby anytime!"

---

## 4. The top bar, item by item

| Item | What it is | What it does |
|---|---|---|
| **Desktop** | Tab | The Linux desktop through VNC (see [10](#10-the-desktop-tab)) |
| **<> WebIDE** | Tab | VS Code in the browser (see [11](#11-the-webide-tab)) |
| **>_ Terminal** | Tab | A full-screen web terminal (see [12](#12-the-terminal-tab)) |
| **Web 8080** | Tab | A browser inside the page that shows port 8080 of the VM (see [13](#13-the-web-8080-tab)) |
| **+** | Menu | "Terminal" (one more terminal tab) or "Web Service" (open any port) (see [14](#14-the--menu-new-terminal-and-web-service)) |
| 🐧 **Linux** | Link | Goes to `/learn/linux` |
| ⚗ **Your First Linux Lab ˅** | Dropdown | Shows the Linux skill tree (86 Skills, 16 Courses, a progress bar with a 🏆) and the labs of this course. A green tick marks done labs. ⚗ = guided lab icon, a chart icon = challenge. |
| Progress bar + 🛡 "1" badge | Status | Your lab/skill progress. Hover says "The First Lab Conqueror has been unlocked" after you finish. |
| 🌐 | Button | **Switch Language** |
| Discord icon | Link | `discord.gg/J6k3u69nU6` |
| 🌙 | Button | **Dark Mode** |
| ? | Link | **Help Center** (`support.labex.io`) |
| ⟳ | Button | **Restart with default VM** (throws away your machine and starts a clean one) |
| **31 : 14** | Timer | Time left in this VM session. It counts **down**. Hover says: "Pro user can extend the session by one hour with 5 minutes remaining ✨Upgrade to Pro". |

![Lab dropdown](interface-screenshots/30-lab-dropdown.png)

---

## 5. The welcome text in the terminal

On first open, the Desktop shows an **Xfce Terminal** window already running, with this text:

```
Ready to start your first linux lab?                         ← bold yellow

Let's begin! Type this and press Enter below and see what happens:   ← bold green

echo "Hello LabEx"                                           ← white

labex:project/ $ █
```

![Your screenshot](interface-screenshots/00-user-desktop-terminal.png)

### Where this text comes from

It is printed by the shell startup file **`~/.zshrc`** inside the VM. The end of that file has this block (read live from the VM):

```bash
if [ ! -f ~/.labex_welcome_shown ]; then
    # Colors
    CYAN="\033[1;36m"
    YELLOW="\033[1;33m"
    GREEN="\033[1;32m"
    RESET="\033[0m"

    echo ""
    echo -e "${YELLOW}Ready to start your first linux lab?${RESET}"
    echo ""
    echo -e "${GREEN}Let's begin! Type this and press Enter below and see what happens:${RESET}"
    echo ""
    echo -e 'echo "Hello LabEx"'
    echo ""

    # Create marker file
    touch ~/.labex_welcome_shown
fi
```

![zshrc welcome block](interface-screenshots/21b-zshrc-top.png)

| Detail | Meaning |
|---|---|
| `\033[1;33m` | Bold yellow |
| `\033[1;32m` | Bold green |
| `\033[0m` | Back to normal |
| `~/.labex_welcome_shown` | A marker file. Once it exists, the message never shows again. That is why the WebIDE and Terminal tabs (opened later) show only the prompt. |

### The prompt

`labex:project/ $` comes from **zsh** with **oh-my-zsh** (`~/.oh-my-zsh` exists). "labex" is green, "project/" is blue, the command you type is coloured (green command, orange string), output is white.

---

## 6. Labby: the guide bot

Labby is a chat-style panel. The lab steps come as Labby's messages, one after another, like a chat.

![Labby step](interface-screenshots/04-step2-hello.png)

### Parts of the Labby panel

| Part | What it does |
|---|---|
| Title "Labby" + **≡** ("View lab steps") | Shows the list of all steps: Introduction · Hello LabEx · Displaying the Current User · Displaying User and Group Information · Extracting Your Username · Learn By Doing · Summary. Click one to jump to it. |
| 7 thin bars under the title | One bar per step. Done steps turn blue; the current one is light blue. |
| ✕ | Close Labby (the robot button stays bottom right) |
| Labby message | Avatar + "Labby", then the step text in a light blue bubble |
| Your message | Right side, blue bubble (e.g. "Continue") |
| **Continue** button | Under each step. It sends you to checking, then to the next step. |
| **❓ ask** | Opens a text box to ask Labby anything about the lab |
| **💬 feedback** | Opens "Share Your Feedback": "What do you think of this Lab?" with 😞 😐 😃 and **Submit** |

### How a step message looks

- Big heading (the step title).
- Normal text, **bold**, *italic*, `inline code` in small blue chips.
- Numbered and bullet lists.
- Grey quote boxes with a green bar for tips (e.g. "Tips: This Lab is part of the Linux Skill Tree…").
- Pictures (e.g. "Terminal displaying Hello LabEx").
- A hand-drawn blue arrow picture pointing down to **Continue**.
- **Code blocks** in a dark box with the language name ("bash") and 3 icons on the right:

| Icon | Tooltip | What it does |
|---|---|---|
| ✨ | **Explain Code** | Asks Labby AI to explain this code (see below) |
| ⇥ | **Code Wrapping** | Wraps long lines |
| ⧉ | **Copy** | Copies the code |

### Explain Code

Clicking ✨ sends `/explain` plus the code as your message. Labby then answers right in the chat. For `echo "Hello LabEx"` it said:

> - `echo` is a Linux command that prints text in the terminal.
> - The space separates the command from the text you want it to print.
> - `"Hello LabEx"` is the text to print. The quotation marks group the words together as one string; they are not included in the output.
>
> When you run the command and press Enter, the terminal displays: `Hello LabEx`

An input box also opens: "Describe the concept you need clarity on, like 'recursion'". Clicking **Continue** after that shows the same step again, so you go back to the lab.

![Explain Code](interface-screenshots/05-explain-code.png)

### Ask

Clicking **❓ ask** opens a text box: "Enter any tech question, e.g., 'what is iterator?'", a counter "0/2000" and "Ctrl/Cmd + Enter to send". Labby knows your lab and the commands you ran.

Test question: "Grade my performance in this lab and tell me how to improve." Labby's answer (short):

> **Lab performance: Excellent.** You ran `echo "Hello LabEx"` and the terminal displayed Hello LabEx. Your session also shows you explored `whoami` and `id`… **How to improve:** try commands first; mind spelling, case, spaces and quotes; use `man command` or `command --help`.

![Ask Labby](interface-screenshots/14-ask-labby.png)

Between steps Labby says short cheers like "Fantastic! It's time for the next step.", "You're doing exceptionally well! Let's shift to the next step.", "Wonderful work! Let's carry on with the following step."

---

## 7. How checking works

Every step after the intro has a **Continue** button. Clicking it makes the page ask the server to check the VM: `POST /api/v2/lab/270253/check` with `{"step": N}`.

```
You click Continue
      │
      ▼
POST /check {step}
      │
 ┌────┴─────┐
pass       fail
 │           │
 ▼           ▼
"Inspect Result"           "Inspect Result"
✓ green checker names      ✗ red checker name + hint
[Continue] → next step     ✨ Deep Inspection · [Skip] [Re-inspect]
```

### Pass

A box "Inspect Result" lists each checker with a green tick, e.g.
- Verify if xfce4-terminal is opened
- Verify if echo Hello LabEx is correct

Then a **Continue** button moves on.

### Fail

![Check failed](interface-screenshots/08-check-failed.png)

The box shows the checker in red with a hint. Real example (Continue clicked before typing `whoami`):

```json
{"pass": false,
 "checkers": [{"name": "Verify whether to execute the whoami command",
               "pass": false,
               "hint": "Make sure you've typed the whoami command in the terminal. If you're not seeing the expected result, try running the command again."}],
 "acquired_skills": [], "acquired_xp": 0, "acquired_badges": []}
```

You get 3 choices:

| Button | What it does |
|---|---|
| **Re-inspect** | Runs the same check again (after you fix the work) |
| **Skip** | Moves on without passing |
| ✨ **Deep Inspection** | AI reads your terminal history and decides |

### Deep Inspection (AI check)

If the normal check still fails, **Re-inspect** calls `POST /api/v2/lab/270253/ai-check`. Labby's AI looks at your operation logs. In step 5 the normal check fails **on purpose** to teach this. The real answer was:

```json
{"pass": true,
 "reason": "Labby confirmed that you ran `id -un` and it displayed `labex`, fulfilling this step's requirement. The built-in check is intentionally designed to fail here, so you can continue."}
```

The box then says "Testcase Inspection Failed" → "Labby AI Deep Inspection" with that reason, and a **Continue** button.

![Deep Inspection](interface-screenshots/12-deep-inspection.png)

### How the check "sees" your work

The checkers look inside the VM. They know which programs are open (xfce4-terminal) and which commands you ran. The page also sends `POST /api/v2/lab/record` with an operation count (`{"op_count":"2"}`), so the server keeps a log of your actions. Deep Inspection and Ask both use that log.

---

## 8. Walkthrough: every step of "Your First Linux Lab"

The lab has 7 steps. It is a **Guided Lab**, Beginner, 35 minutes, free.

| # | Step | You do | Check (checker name) | Result seen |
|---|---|---|---|---|
| 1 | Introduction | Read. Click **Continue**. | none | "Fantastic! It's time for the next step." |
| 2 | Hello LabEx | Open the Xfce Terminal (it is already open) and type `echo "Hello LabEx"` | "Verify if xfce4-terminal is opened", "Verify if echo Hello LabEx is correct" | Pass |
| 3 | Displaying the Current User | `whoami` → `labex` | "Verify whether to execute the whoami command" | Failed first (not typed yet), then passed on **Re-inspect** |
| 4 | Displaying User and Group Information | `id` → `uid=5000(labex) gid=5000(labex) groups=5000(labex),27(sudo),121(ssl-cert),5002(public)`, then `id root` → `uid=0(root) gid=0(root) groups=0(root)` | "Verify whether to execute the id command" | Pass |
| 5 | Extracting Your Username | `id -un` → `labex` | "Verify identity commands were executed". Fails **on purpose**. Hint: "This verification failure is intentional. Click Re-Inspect again to trigger Deep Inspection." | Deep Inspection passed |
| 6 | Learn By Doing | Read about Guided Labs vs Challenges and the **Ask** button. Click **Continue**. | "Verify completion of the learning philosophy section" (hint: "Just click Continue…") | Pass |
| 7 | Summary | Read. Click **Continue**. | none | Lab finished |

### Text of the key steps (as Labby shows it)

**Step 2 · Hello LabEx.** "Let's get your computer to say hello! 😄 First up, the terminal… To open the terminal: Look on the left side of your desktop. Find the **Xfce Terminal** icon. Click it! … Type this command into your terminal *exactly* as shown: `echo "Hello LabEx"`. Press Enter. … Key things to remember: Linux is case-sensitive: `echo`, `Echo`, and `ECHO` are all *different*. Spaces matter. The quotes tell `echo` precisely what string of text to repeat. … Click **Continue** below to keep going. Labby will automatically verify your work."

**Step 3 · Displaying the Current User.** "Type this command and press Enter: `whoami`. Tips: Click "Explain Code" at the bottom right of the code block to chat with Labby AI for code clarification. After chatting with Labby, click "Continue" to return to the lab. … You should see: `labex`."

**Step 4 · Displaying User and Group Information.** Explains `uid`, `gid`, `groups`, and that `root` is the superuser.

**Step 5 · Extracting Your Username.** "…After you click Continue, the script verification in this step is designed to fail on purpose… When the error appears, click Re-Inspect. This triggers Deep Inspection, which uses AI to review your operation logs."

**Step 6 · Learn By Doing.** Suggests asking Labby: "Where did I make a mistake, and how do I fix it?", "Based on what I did in this lab, generate a learning report.", "Grade my performance in this lab and tell me how to improve."

**Step 7 · Summary.** Lists what you learned, then an advert for LabEx Pro ("less than $0.30 a day": 6000+ Hands-On Labs, 2000+ Challenge Solutions, 400+ Real-World Projects, Certificates, Unlimited virtual machines, Full Access to Labby AI Assistant, Unrestricted Internet Access).

The full step text of every free lab is already saved in this folder, e.g. [`Courses/01 - Quick Start with Linux/01 - Your First Linux Lab.md`](<Courses/01 - Quick Start with Linux/01 - Your First Linux Lab.md>).

---

## 9. Finishing the lab

After the last **Continue**:

- Labby shows **🔥 Congrats! You've achieved today's streak and unlocked 1 Badge!** with the badge **First Lab Conqueror** (a shield with "1").
- Buttons: **Start Over** and **Next Lab**. Below: "Suggested Next Lab: Display User and Group Information".
- A pop-up asks "Stay on target with daily reminders" (browser notifications) with **Maybe later** / **Turn on reminders**.
- The lab dropdown now shows a green tick next to "Your First Linux Lab".
- The server records it: `POST /api/v2/lab/270253/view {"step":6,"course_id":1427}` returns the badge, and `GET /api/v2/lab/current/achievement` returns `valid_learning_minutes` (38 here) and the skills earned (e.g. Command Execution).

![Finished](interface-screenshots/16-finished.png)

---

## 10. The Desktop tab

- A full **Xfce** Linux desktop, shown through **VNC** (a remote-screen system) in an iframe.
- Bottom panel: **Applications** menu, the open windows (e.g. "Terminal - labex@6b13…"), and the clock ("Sat 5 Dec, 11:07").
- An **Xfce Terminal** window opens by itself. Its title is `Terminal - labex@<machine-id>: ~/project`, with menus File · Edit · View · Terminal · Tabs · Help.
- You click inside the picture and type as on a real computer. Keys go through a hidden text box that the VNC page uses to catch the keyboard.
- Some checks need this tab: step 2 checks that **xfce4-terminal** is open.

---

## 11. The WebIDE tab

![WebIDE](interface-screenshots/17-webide.png)

- It is **code-server**, which is VS Code running in the browser. Started as:
  `code-server /home/labex/project --auth none --ignore-last-opened --disable-update-check --disable-telemetry --host=0.0.0.0`
- It opens the folder `/home/labex/project` (`?folder=/home/labex/project`). In this lab the folder is empty.
- Menus: File · Edit · Selection · View · Go · Run · Terminal · Help, a search bar ("labex.io"), and layout buttons.
- Left bar: Explorer, Search, Source Control, Run & Debug, Extensions, Account, Settings.
- Side panels already there: **OUTLINE**, **TIMELINE**, **MAVEN PROJECTS**, **SPRING-BOOT DASHBOARD** (Java extensions are installed).
- Bottom panel: PROBLEMS · OUTPUT · DEBUG CONSOLE · **TERMINAL** · PORTS. The terminal uses the same zsh and prompt `labex:project/ $`.
- Status bar: errors/warnings count, **Go Live** (Live Server extension, to preview web pages).
- Good for: writing scripts and config files with a real editor, then running them in the built-in terminal.

---

## 12. The Terminal tab

![Terminal tab](interface-screenshots/22-terminal-tab.png)

- A full-window terminal in the browser. No desktop, no menus. Fast and simple.
- It is **ttyd** (a program that shares a terminal over the web) on port **3002**, started as:
  `ttyd -p 3002 -t fontSize=15 -t disableLeaveAlert=true -t titleFixed=labex tmux new -As ttyd -c /home/labex/project`
- So it always joins one **tmux** session called **`ttyd`**, starting in `~/project`. Font size 15. No "leave page?" warning.
- Because of tmux, your work stays when you switch tabs or reload the page.
- Commands typed here count for checks the same way (same user `labex`, same machine).

---

## 13. The Web 8080 tab

![Web 8080 empty](interface-screenshots/23-web8080.png)

- A small browser inside the lab: ‹ › back/forward, ⟳ reload, a "port: 8080" label, the public address (`https://<id>.r.us-west-2.labex.io`), a path box (`/`), **copy link** and **open in new tab** buttons.
- If nothing listens on port 8080 you see **"Service Unavailable default page"**: "Welcome to the LabEx Web default page! If you see this page, it means the web service is not running on the specified port in your VM. LabEx typically uses port 8080 by default. Once the service is running, you can access your website directly from this page."

Test done:

```bash
echo "<h1>Hello from my LabEx VM</h1>" > index.html
python3 -m http.server 8080 &
```

After ⟳ the tab showed **Hello from my LabEx VM**.

![Web 8080 running](interface-screenshots/24-web8080-running.png)

Use it for any lab that runs a web app (nginx, Flask, Node…). The "open in new tab" button gives a real public link to your VM's port.

---

## 14. The + menu: new Terminal and Web Service

![+ menu](interface-screenshots/25-plus-menu.png)

| Choice | What happens |
|---|---|
| **Terminal** | Adds a new tab "Terminal ✕" (closable). It is a **new tmux session** with a random name (e.g. `TTYD-WmMWla`), so it is a second, separate shell. The first Terminal tab keeps the shared `ttyd` session. |
| **Web Service** | Opens "Access Web Service in Your VM": "Enter the port number for the web service running in your VM:" + **Enter port** box + **Cancel** / **Access**. It adds a tab like "Web 8080" for the port you type (e.g. 3000, 5000). |

`tmux ls` inside the new tab showed 3 sessions: `0` (the Desktop terminal), `TTYD-WmMWla` (the new tab), `ttyd` (the main Terminal tab).

![Second terminal](interface-screenshots/28-second-terminal.png)
![tmux sessions](interface-screenshots/29-tmux-check.png)

---

## 15. Inside the lab machine

Read live with commands in the WebIDE terminal.

| Thing | Value |
|---|---|
| OS | Ubuntu 22.04.4 LTS |
| User | `labex` (uid 5000), in groups labex, **sudo**, ssl-cert, public |
| Shell | `/usr/bin/zsh` + oh-my-zsh |
| Home | `/home/labex`, work folder `/home/labex/project` |
| CPU | 4 cores |
| Memory | 14 GiB total |
| Disk | 20 GB overlay (a container-style file system) |
| Host name | a long id, e.g. `6b13793a44628d370327e93f` |
| Start script | PID 1 = `/bin/bash /etc/shiyanlou/sbin/init.sh` ("shiyanlou" is LabEx's sister site) |
| Service manager | **supervisord**, with `sshd.conf`, `ttyd.conf`, `vnc.conf`, `webide.conf` |
| Open ports | 22 (SSH), 3000, 3001, 3002 (ttyd), and the VNC display `:1` |
| Desktop | `vncserver` → `Xvnc :1 -disableBasicAuth -publicIp 0.0.0.0`, Xfce4 (panel, xfdesktop, xfwm4, xfce4-terminal) |
| Home files | `.zshrc`, `.oh-my-zsh`, `.vimrc`, `.tmux.conf`, `.vnc`, `Desktop`, `Code`, `.codeblocks`, `golang`, `.npm`, `.pip`, `.labex_welcome_shown` |

```
Your browser (labex.io page)
 ├── Desktop tab  ──► VNC  ──► Xvnc :1 + Xfce ──┐
 ├── WebIDE tab   ──► code-server (VS Code)  ───┤
 ├── Terminal tab ──► ttyd :3002 ──► tmux "ttyd"┼──► same Ubuntu VM, user labex, ~/project
 ├── + Terminal   ──► ttyd ──► new tmux session ┤
 └── Web 8080     ──► https://<id>.labex.io ──► port 8080 in the VM
Labby ──► /api/v2/lab/<id>/check  and  /ai-check ──► looks at the VM and your command log
```

All 4 tabs reach **one machine**. A file made in one tab is there in all others.

---

## 16. Which tab to use when

| Task | Best tab |
|---|---|
| Following the lab text exactly (it says "open Xfce Terminal") | Desktop |
| Typing many commands fast | Terminal |
| Editing files, scripts, code | WebIDE |
| Two shells at once (e.g. a server + a client) | + → Terminal |
| Seeing a web app on port 8080 | Web 8080 |
| Seeing a web app on another port | + → Web Service |
| Starting over with a clean machine | ⟳ Restart with default VM (deletes your work) |

---

## 17. API calls the page makes

| Call | When | Body / answer |
|---|---|---|
| `GET /api/v2/lab/270253/steps?lang=en` | Lab opens | All steps: position, title, layout, text (Markdown), `need_verify`, `has_solution` |
| `GET /api/v2/paths/linux?…` | Lab opens | The skill tree for the dropdown |
| `GET /api/v2/lab/270253/step-data` | Lab opens | Extra step data (empty here) |
| `GET /api/v2/vm/saved`, `/api/v2/vm` | Lab opens / during | VM state |
| `GET /api/v2/labby/learning` | Lab opens | Labby state |
| `POST /api/v2/lab/270253/check?lang=en` | Continue / Re-inspect | `{"step":N}` → `pass`, `checkers[]` (name, pass, hint, stderr), skills, xp, badges |
| `POST /api/v2/lab/270253/ai-check?lang=en` | Re-inspect after a fail | `{"step":N}` → `pass`, `reason` |
| `POST /api/v2/labby/chat/streaming` | Ask / Explain Code | AI answer, streamed |
| `POST /api/v2/lab/record` | While you work | `{"op_count":"2"}` |
| `POST /api/v2/lab/270253/view` | Step change / finish | `{"step":6,"course_id":1427}` → badges |
| `GET /api/v2/lab/current/achievement` | Finish | learning minutes, skills, badges |
| `GET /api/v2/courses/quick-start-with-linux/labs` | After checks | Course list with your new status |

---

## 18. Free vs Pro limits seen in the lab

| Thing | Free account |
|---|---|
| This lab | Free, fully usable |
| Session time | About 50 minutes, counting down. Pro can add one hour when 5 minutes are left. |
| Certificate | "Upgrade to Get Certificate" |
| Pro labs | Only intro and step titles are sent (see the main [README](README.md)) |
| Labby AI | Works (Ask, Explain Code, Deep Inspection). Pro gets "Full Access". |
| Internet in VM | Pro gets "Unrestricted Internet Access" |

---

## 19. Small details

- The step text is **Markdown** from the server and is drawn as chat bubbles.
- Each code block has a `data-line` number (its line in the Markdown).
- The `/explain` message is shown as your own chat bubble with the code.
- After Explain Code or Ask, **Continue** first repeats the current step, then a second Continue runs the check.
- The welcome text in the Desktop terminal shows **once**, because of the marker file `~/.labex_welcome_shown`.
- The Desktop terminal and the Terminal tab are different shells (tmux `0` vs `ttyd`), but the same machine.
- The VM address has the form `https://<random>.r.us-west-2.labex.io` (AWS us-west-2). Each service (VNC, WebIDE, ttyd, port 8080) gets its own address.
- Closing Labby leaves the robot button; clicking it reopens Labby at the same place.

---

## 20. Screenshot index

| File | Shows |
|---|---|
| `00-user-desktop-terminal.png` | Your screenshot: Desktop terminal with the welcome text |
| `01-course-page.png` | Course page (full) |
| `02-lab-intro.png` | VM loading screen + Labby loading |
| `03-desktop-labby.png` | Desktop + Labby intro |
| `04-step2-hello.png` | Continue clicked, "Fantastic!" message |
| `05-explain-code.png` | Explain Code answer |
| `07-step3.png` | Step 2 passed, step 3 shown |
| `08-check-failed.png` | Inspect Result failed (whoami) |
| `10-typed-whoami.png` | whoami typed in the Desktop terminal |
| `12-deep-inspection.png` | Deep Inspection |
| `13-learn-by-doing.png` | Step 6 |
| `14-ask-labby.png` | Ask Labby answer |
| `15-lab-complete.png` | Summary step |
| `16-finished.png` | Congrats, badge, reminder pop-up |
| `17-webide.png` | WebIDE |
| `18-…21b-….png` | VM checks: OS, processes, ports, `.zshrc` |
| `22-terminal-tab.png` | Terminal tab |
| `23-web8080.png` | Web 8080 with nothing running |
| `24-web8080-running.png` | Web 8080 showing a test page |
| `25-plus-menu.png` | + menu |
| `26-web-service-dialog.png` | Web Service dialog |
| `28-second-terminal.png` | Second Terminal tab |
| `29-tmux-check.png` | tmux sessions |
| `30-lab-dropdown.png` | Lab dropdown |
| `31-feedback.png` | Feedback dialog |
