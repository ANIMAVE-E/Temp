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

## Contents

1. [How the site arranges Linux](#1-how-the-site-arranges-linux)
2. [The 16 courses, in site order](#2-the-16-courses-in-site-order)
3. [How the folders here are arranged](#3-how-the-folders-here-are-arranged)
4. [What a lab file looks like](#4-what-a-lab-file-looks-like)
5. [How to find a lab](#5-how-to-find-a-lab)

## 1. How the site arranges Linux

```
labex.io/learn/linux  (the "Linux" path)
├── 16 courses        ← each course = parts ("stages") = labs in order
├── 86 skills         ← the Linux skill tree; each lab trains some skills
└── all path labs     ← every Linux lab, also ones in no course
```

| Site part | What it is | Here |
|---|---|---|
| Course | A set of labs in order, sometimes split into parts | `Courses/NN - Name/README.md` |
| Guided Lab | Step-by-step lesson with commands to run | `Labs/01 - Guided Labs/` |
| Challenge | A task with a goal; the lab checks your result | `Labs/02 - Challenges/` |
| Project course | A small real task in 2 or 3 labs (names start with "Project") | a course folder |
| Skill | One Linux ability (e.g. "File Permissions") | [SKILLS.md](SKILLS.md) |
| Level | Beginner, Intermediate, Advanced | sub-folders `01 - Beginner`, `02 - …`, `03 - …` |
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

Some labs sit in more than one course. Each lab is saved once, and every course links to it.

## 3. How the folders here are arranged

```
LabEx Linux/
├── README.md        ← this page
├── ALL-LABS.md      ← every lab in one table
├── SKILLS.md        ← 86 skills, each with its labs
├── Courses/
│   └── NN - <Course>/README.md   ← labs of the course, in site order, with links
└── Labs/
    ├── 01 - Guided Labs/01 - Beginner/<Lab name> - <id>.md
    ├── 02 - Challenges/01 - Beginner/ … 02 - Intermediate/ … 03 - Advanced/
    └── images/<lab id>/…
```

| Folder | Labs |
|---|---|
| Guided Lab Beginner | 1146 |
| Challenge Beginner | 256 |
| Challenge Intermediate | 422 |
| Challenge Advanced | 38 |

The number at the end of each lab file name is the LabEx lab id. It is also at the end of the lab's web address.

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
