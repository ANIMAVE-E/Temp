# LabEx Linux

Source: [labex.io/learn/linux](https://labex.io/learn/linux)

Every Linux course and lab on LabEx: **16 courses** and **1862 labs**.

| What | Count |
|---|---|
| Courses | 16 |
| Labs (all) | 1862 |
| Guided Labs | 1146 |
| Challenges | 716 |
| Free labs (full text here) | 678 |
| Pro labs (intro + step titles here) | 1184 |
| Skills | 86 |
| Hours (site estimate) | 65 |

Pro labs need a paid LabEx plan. Your account is free, so the site sends only their intro and step names. Those parts are saved, and each locked step says *Locked*.

**How a lab works on screen** (Labby guide bot, checks, Desktop / WebIDE / Terminal / Web 8080 tabs): [LAB-INTERFACE.md](LAB-INTERFACE.md)

## Contents

1. [How the site arranges Linux](#1-how-the-site-arranges-linux)
2. [The 16 courses, in site order](#2-the-16-courses-in-site-order)
   - [2a. How labex.io/learn/linux groups them](#2a-how-labexiolearnlinux-groups-them)
   - [2b. Study order: beginner to advanced](#2b-study-order-beginner-to-advanced)
   - [2c. Other Labs, beginner to advanced](#2c-other-labs-beginner-to-advanced)
3. [How the folders here are arranged](#3-how-the-folders-here-are-arranged)
4. [What a lab file looks like](#4-what-a-lab-file-looks-like)
5. [How to find a lab](#5-how-to-find-a-lab)

## 1. How the site arranges Linux

```
labex.io/learn/linux  (the "Linux" path)
â”œâ”€â”€ 16 courses        â† each course = parts ("stages") = labs in order
â”œâ”€â”€ 86 skills         â† the Linux skill tree; each lab trains some skills
â””â”€â”€ all path labs     â† every Linux lab, also ones in no course
```

| Site part | What it is | Here |
|---|---|---|
| Course | A set of labs in order, sometimes split into parts | `Courses/NN - Name/` (labs numbered in site order) |
| Guided Lab | Step-by-step lesson with commands to run | inside its course; others in `Other Labs (not in a course)/01 - Guided Labs/` |
| Challenge | A task with a goal; the lab checks your result | inside its course; others in `Other Labs (not in a course)/02 - Challenges/` |
| Project course | A small real task in 2 or 3 labs (names start with "Project") | a course folder |
| Skill | One Linux ability (e.g. "File Permissions") | [SKILLS.md](SKILLS.md) |
| Level | Beginner, Intermediate, Advanced | sub-folders `01 - Beginner`, `02 - â€¦`, `03 - â€¦` |
| Free / Pro | Free labs are open; Pro labs need a plan | each file's "Access" row |

A lab page on the site has the steps on the left and a live Linux terminal (a "VM", a small cloud computer) on the right. Steps marked *checked* are tested by the site when you click Check.

## 2. The 16 courses, in site order

| # | Course | Tags | Parts | Labs | Free |
|---|---|---|---|---|---|
| 1 | [01 - Quick Start with Linux](<Courses/01 - Quick Start with Linux/README.md>) | Linux | 1 | 10 | 10 |
| 2 | [02 - Become a Junior System Administrator](<Courses/02 - Become a Junior System Administrator/README.md>) | Linux, Shell | 2 | 10 | 5 |
| 3 | [03 - Linux for Noobs](<Courses/03 - Linux for Noobs/README.md>) | Linux, Shell | 5 | 37 | 10 |
| 4 | [04 - Linux Commands Practice Online](<Courses/04 - Linux Commands Practice Online/README.md>) | Linux | 5 | 41 | 40 |
| 5 | [05 - Shell for Beginners](<Courses/05 - Shell for Beginners/README.md>) | Shell, Linux | 1 | 18 | 7 |
| 6 | [06 - Build a Linux System Monitor Using Bash](<Courses/06 - Build a Linux System Monitor Using Bash/README.md>) | Linux, Shell | 1 | 3 | 0 |
| 7 | [07 - CompTIA Linux+ Certification Training Labs](<Courses/07 - CompTIA Linux+ Certification Training Labs/README.md>) | CompTIA, Linux | 1 | 33 | 7 |
| 8 | [08 - Linux Security for DevSecOps](<Courses/08 - Linux Security for DevSecOps/README.md>) | Linux, DevSecOps, Cybersecurity | 1 | 20 | 7 |
| 9 | [09 - Linux Practice Challenges](<Courses/09 - Linux Practice Challenges/README.md>) | Linux, Shell | 1 | 156 | 13 |
| 10 | [10 - Preparing a Photo Collection for Print](<Courses/10 - Preparing a Photo Collection for Print/README.md>) | Linux, Shell | 1 | 2 | 0 |
| 11 | [11 - Getting an Event Toolkit Ready for Linux](<Courses/11 - Getting an Event Toolkit Ready for Linux/README.md>) | Linux | 1 | 2 | 0 |
| 12 | [12 - Turning Orders into a Pickup List](<Courses/12 - Turning Orders into a Pickup List/README.md>) | Linux, Shell | 1 | 3 | 0 |
| 13 | [13 - Taking a Field Guide Offline](<Courses/13 - Taking a Field Guide Offline/README.md>) | Linux, Shell | 1 | 2 | 0 |
| 14 | [14 - Moving a Working Folder without Losing Local Notes](<Courses/14 - Moving a Working Folder without Losing Local Notes/README.md>) | Linux | 1 | 3 | 0 |
| 15 | [15 - Continuing a Mapping Job from Another Terminal](<Courses/15 - Continuing a Mapping Job from Another Terminal/README.md>) | Linux | 1 | 2 | 0 |
| 16 | [16 - Making Room for the Next Recording](<Courses/16 - Making Room for the Next Recording/README.md>) | Linux | 1 | 2 | 0 |

Folder numbers match the site order. Inside each course, labs are numbered in site order too. A lab in two courses has a full copy in each.

### 2a. How labex.io/learn/linux groups them

The page [labex.io/learn/linux](https://labex.io/learn/linux) (title "Learn Linux", 86 Skills, 16 Courses) shows **one list**, top to bottom:

```
Learn Linux
├── ★ Quick Start with Linux      ← big card at the top, its 10 labs shown, "Start Learning"
├── Core courses                  ← 8 cards
│   Become a Junior System Administrator · Linux for Noobs · Linux Commands Practice Online
│   Shell for Beginners · Build a Linux System Monitor Using Bash (Project)
│   CompTIA Linux+ Certification Training Labs · Linux Security for DevSecOps
│   Linux Practice Challenges
└── Project courses               ← 7 small cards, tag "Project", 2–3 labs each
    Preparing a Photo Collection for Print · Getting an Event Toolkit Ready for Linux
    Turning Orders into a Pickup List · Taking a Field Guide Offline
    Moving a Working Folder without Losing Local Notes
    Continuing a Mapping Job from Another Terminal · Making Room for the Next Recording
```

Each card shows: cover, name, tags (Linux, Shell, Project, CompTIA, DevSecOps, Cybersecurity), a short text and "Completed 0 of N Labs". The site gives every course the same level (1), so it does not sort them by difficulty. The Linux path also sits inside the bigger **DevOps** path on LabEx.

| Site group | Courses | Folder numbers here |
|---|---|---|
| Quick start | 1 | 01 |
| Core courses | 8 | 02 – 09 |
| Project courses | 7 | 10 – 16 |

### 2b. Study order: beginner to advanced

This order is **added by this repo**. It sorts the 16 courses by how hard their labs are (from the labs' own Beginner / Intermediate / Advanced tags). Folder numbers stay as on the site.

| Order | Stage | Course | Folder | Labs | Beginner | Intermediate | Advanced |
|---|---|---|---|---|---|---|---|
| 1 | 🟢 Start | Quick Start with Linux | [01](<Courses/01 - Quick Start with Linux/README.md>) | 10 | 10 | 0 | 0 |
| 2 | 🟢 Basics | Linux for Noobs | [03](<Courses/03 - Linux for Noobs/README.md>) | 37 | 37 | 0 | 0 |
| 3 | 🟢 Basics | Linux Commands Practice Online | [04](<Courses/04 - Linux Commands Practice Online/README.md>) | 41 | 40 | 1 | 0 |
| 4 | 🟢 Basics | Become a Junior System Administrator | [02](<Courses/02 - Become a Junior System Administrator/README.md>) | 10 | 10 | 0 | 0 |
| 5 | 🟡 Shell | Shell for Beginners | [05](<Courses/05 - Shell for Beginners/README.md>) | 18 | 15 | 3 | 0 |
| 6 | 🟡 Project | Build a Linux System Monitor Using Bash | [06](<Courses/06 - Build a Linux System Monitor Using Bash/README.md>) | 3 | 3 | 0 | 0 |
| 7 | 🟡 Project | Preparing a Photo Collection for Print | [10](<Courses/10 - Preparing a Photo Collection for Print/README.md>) | 2 | 2 | 0 | 0 |
| 8 | 🟡 Project | Getting an Event Toolkit Ready for Linux | [11](<Courses/11 - Getting an Event Toolkit Ready for Linux/README.md>) | 2 | 2 | 0 | 0 |
| 9 | 🟡 Project | Turning Orders into a Pickup List | [12](<Courses/12 - Turning Orders into a Pickup List/README.md>) | 3 | 3 | 0 | 0 |
| 10 | 🟡 Project | Taking a Field Guide Offline | [13](<Courses/13 - Taking a Field Guide Offline/README.md>) | 2 | 2 | 0 | 0 |
| 11 | 🟡 Project | Moving a Working Folder without Losing Local Notes | [14](<Courses/14 - Moving a Working Folder without Losing Local Notes/README.md>) | 3 | 3 | 0 | 0 |
| 12 | 🟡 Project | Continuing a Mapping Job from Another Terminal | [15](<Courses/15 - Continuing a Mapping Job from Another Terminal/README.md>) | 2 | 2 | 0 | 0 |
| 13 | 🟡 Project | Making Room for the Next Recording | [16](<Courses/16 - Making Room for the Next Recording/README.md>) | 2 | 2 | 0 | 0 |
| 14 | 🟠 Exam | CompTIA Linux+ Certification Training Labs | [07](<Courses/07 - CompTIA Linux+ Certification Training Labs/README.md>) | 33 | 33 | 0 | 0 |
| 15 | 🔴 Practice | Linux Practice Challenges | [09](<Courses/09 - Linux Practice Challenges/README.md>) | 156 | 37 | 118 | 1 |
| 16 | 🔴 Advanced | Linux Security for DevSecOps | [08](<Courses/08 - Linux Security for DevSecOps/README.md>) | 20 | 7 | 12 | 1 |

```
🟢 Start → 🟢 Basics → 🟡 Shell → 🟡 Projects → 🟠 Exam → 🔴 Challenges → 🔴 Security
   01        03 04 02      05     06 10–16        07         09            08
```

- CompTIA labs are all tagged Beginner, but they cover the whole Linux+ exam, so they come after the basics and projects.
- Linux Practice Challenges has 118 Intermediate labs. Do it after you know the commands.
- Linux Security for DevSecOps has the highest share of hard labs (13 of 20), so it is last.

### 2c. Other Labs, beginner to advanced

The 1,524 labs that are in no course, easiest first:

| Order | Folder | Labs |
|---|---|---|
| 1 | [Other Labs (not in a course)/01 - Guided Labs/01 - Beginner](<Other Labs (not in a course)/01 - Guided Labs/01 - Beginner>) | 1,034 |
| 2 | [Other Labs (not in a course)/02 - Challenges/01 - Beginner](<Other Labs (not in a course)/02 - Challenges/01 - Beginner>) | 166 |
| 3 | [Other Labs (not in a course)/02 - Challenges/02 - Intermediate](<Other Labs (not in a course)/02 - Challenges/02 - Intermediate>) | 288 |
| 4 | [Other Labs (not in a course)/02 - Challenges/03 - Advanced](<Other Labs (not in a course)/02 - Challenges/03 - Advanced>) | 36 |

All guided labs are Beginner. Challenges go from Beginner to Advanced.

## 3. How the folders here are arranged

```
LabEx Linux/
â”œâ”€â”€ README.md        â† this page
â”œâ”€â”€ ALL-LABS.md      â† every lab in one table
â”œâ”€â”€ SKILLS.md        â† 86 skills, each with its labs
â”œâ”€â”€ Courses/
â”‚   â””â”€â”€ NN - <Course>/README.md   â† labs of the course, in site order, with links
â””â”€â”€ Labs/
    â”œâ”€â”€ 01 - Guided Labs/01 - Beginner/<Lab name> - <id>.md
    â”œâ”€â”€ 02 - Challenges/01 - Beginner/ â€¦ 02 - Intermediate/ â€¦ 03 - Advanced/
    â””â”€â”€ images/<lab id>/â€¦
```

| Other Labs folder | Labs |
|---|---|
| Guided Labs · Beginner | 1034 |
| Challenges · Beginner | 166 |
| Challenges · Intermediate | 288 |
| Challenges · Advanced | 36 |

In Other Labs, the number at the end of each file name is the LabEx lab id. It is also at the end of the lab's web address.

## 4. What a lab file looks like

1. Title.
2. A table: type, level, time, Free or Pro, courses, skills, link to the lab page.
3. The short description.
4. The list of steps.
5. Every step's full text with commands (free labs), or *Locked* (Pro labs).

## 5. How to find a lab

| You know... | Do this |
|---|---|
| The course | Open `Courses/` and the course README |
| The skill (e.g. "cron") | Open [SKILLS.md](SKILLS.md) |
| The lab name | Open [ALL-LABS.md](ALL-LABS.md), or press `t` on GitHub |
| The lab web address | Its last number is the id; search for `- <id>.md` |
