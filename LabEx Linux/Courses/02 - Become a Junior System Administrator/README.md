# Become a Junior System Administrator

*Linux · Shell*

Simulate the initial days of tasks a junior engineer might encounter in their role. This hands-on experience covers essential system administration tasks from system navigation to user management, which might typically be completed in just one day of intensive training.

**10 labs** · 5 free · 5 Pro

Course page: [https://labex.io/courses/become-a-junior-system-administrator](https://labex.io/courses/become-a-junior-system-administrator)

## About this course

Junior Linux administration is less about memorizing commands than gathering evidence, making controlled changes, and leaving a verifiable result for the next person. This project course places those habits inside ten scenario-based challenges: you survey a new host, organize project data, investigate logs, secure access, manage accounts and processes, diagnose networking, maintain packages, recover backups, and automate a file workflow.

Each “day” contains a set of concrete tasks with automated checks, using prepared Project Phoenix resources rather than an unrestricted production server. The scenarios give you a broad first pass across common junior responsibilities while keeping every change local, observable, and safe to repeat.

#### What You Will Learn

- Survey a Linux environment with `whoami`, `uname`, uptime, user and group information, and `top`, then assemble a system status report
- Build and reorganize project directory trees, preserve configuration copies, archive retired logs, and remove only obsolete files
- Filter application and boot messages, append findings without overwriting earlier evidence, and compare configurations and directory listings with `diff`
- Protect project resources with file modes, ownership, group ownership, directory permissions, and the setgid bit for collaborative files
- Create a user with a home directory and password, add it to an existing group, and lock a departing user’s account
- Inspect processes with `ps`, `top`, and `pgrep`, terminate a prepared misbehaving process, and keep background work running with `nohup`
- Examine interfaces, addresses, reachability, and listening ports, then enable scoped UFW rules for SSH and the prepared application port
- Update, install, inspect, remove, and clean packages; create, inspect, restore, and schedule `tar` backups; and write a shell script with variables, input, conditions, loops, and error handling

#### Who This Course Is For

This course is for aspiring junior system administrators, IT support learners, students, and developers who want a compact, scenario-driven review of Linux operations.

**Prerequisites:** Basic Linux terminal navigation and familiarity with files, paths, and simple commands are recommended; the course asks you to apply fundamentals rather than teaching the shell from zero.

**Learning environment:** Browser-accessible Ubuntu 22.04 environments with prepared users, processes, logs, project files, packages, network services, firewall state, and backup assets; most challenges use a container, while log and network scenarios use a fuller host instance, and every challenge starts independently.

#### Frequently Asked Questions

**Does completing this course qualify me to administer production systems on my own?**

No. The ten challenges provide entry-level practice across several responsibilities, but they do not replace supervised experience or cover production change control, monitoring platforms, enterprise identity, cloud infrastructure, advanced networking, or disaster-recovery planning.

**Do I need to complete the ten “days” on consecutive days or in a fixed order?**

No. The day labels frame ten workplace scenarios, and each lab has its own prepared state. The displayed order gives a natural progression from observation to automation, but no filesystem or system state is carried from one challenge to another.

**Are the security exercises a complete Linux hardening course?**

No. They focus on local modes, ownership, group inheritance, account creation and locking, and two prepared UFW allowances. They do not cover SSH hardening, SELinux or AppArmor, vulnerability management, centralized authentication, audit policy, or comprehensive firewall design.

**Will the course change real users, packages, processes, or firewall rules on my computer?**

No. Administrative work happens inside isolated LabEx Ubuntu environments using challenge-specific resources. Automated checks evaluate the required final state, and resetting or leaving a lab does not modify your own machine.

## Part 1: Week 1: Linux Foundations and Access

| # | Lab | Type | Level | Time | Access |
|---|---|---|---|---|---|
| 1 | [The Lay of the Land](<../../Labs/02 - Challenges/01 - Beginner/The Lay of the Land - 596200.md>) | Challenge | Beginner | 25m | Free |
| 2 | [The Digital Architect](<../../Labs/02 - Challenges/01 - Beginner/The Digital Architect - 596201.md>) | Challenge | Beginner | 25m | Free |
| 3 | [The Log Investigator](<../../Labs/02 - Challenges/01 - Beginner/The Log Investigator - 596202.md>) | Challenge | Beginner | 25m | Free |
| 4 | [The Fortress Guardian](<../../Labs/02 - Challenges/01 - Beginner/The Fortress Guardian - 596203.md>) | Challenge | Beginner | 25m | Free |
| 5 | [The Keeper of the Keys](<../../Labs/02 - Challenges/01 - Beginner/The Keeper of the Keys - 596204.md>) | Challenge | Beginner | 25m | Free |

## Part 2: Week 2: System Operations and Automation

| # | Lab | Type | Level | Time | Access |
|---|---|---|---|---|---|
| 1 | [The Process Overseer](<../../Labs/02 - Challenges/01 - Beginner/The Process Overseer - 596618.md>) | Challenge | Beginner | 25m | Pro |
| 2 | [The Network Navigator](<../../Labs/02 - Challenges/01 - Beginner/The Network Navigator - 596619.md>) | Challenge | Beginner | 25m | Pro |
| 3 | [The Software Steward](<../../Labs/02 - Challenges/01 - Beginner/The Software Steward - 596620.md>) | Challenge | Beginner | 25m | Pro |
| 4 | [The Backup Sentinel](<../../Labs/02 - Challenges/01 - Beginner/The Backup Sentinel - 596621.md>) | Challenge | Beginner | 25m | Pro |
| 5 | [The Script Artisan](<../../Labs/02 - Challenges/01 - Beginner/The Script Artisan - 596613.md>) | Challenge | Beginner | 25m | Pro |
