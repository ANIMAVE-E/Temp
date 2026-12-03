# Linux vs Unix

*Linux › Linux Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-linux-vs-unix

Vihaan moved from a cloud startup to the IT team of a general insurance company in Mumbai. The company's policy renewal batch ran every night on four IBM Power servers running AIX, a commercial Unix. The hardware support and licences cost about ₹1.2 crore a year, and management wanted everything on Red Hat Enterprise Linux on ordinary x86 servers within one quarter. There were 140 Korn shell scripts, some of them older than Vihaan's career.

The first weekend after the switch, the disk monitoring script fired 312 alerts between midnight and 6 AM, all saying a disk was more than 85% full. None of them were. The same script had run quietly on AIX for 15 years. Then the renewal batch failed at step 9 of 14 because one script started with `#!/usr/bin/ksh` and the new servers had no Korn shell installed, and 38,000 renewal notices went out three hours late.

The team kept asking the same question: if Linux is Unix, why does everything break? The answer is that Linux is *like* Unix, not Unix itself. Knowing exactly where they match and where they differ is what this topic is about.

![Map of this topic. At the top is Linux vs Unix. Below it are six parts: where Unix came from, Bell Labs in 1969. How Linux was born, GNU plus a new kernel. Unix family today, AIX, Solaris, BSD and macOS. Real differences, licence, hardware and tools. Porting scripts, POSIX and df -P. And interview questions, what they really ask.](../images/linux-linux-vs-unix/1796021050063-364489951.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Linux and Unix in One Line Each

> 💡 **In one line**
> 
> Unix is the operating system family that began at AT&T Bell Labs in 1969 and whose name is now a trademark for certified systems, while Linux is a free, Unix like kernel written from scratch in 1991 that copies Unix ideas and interfaces but contains no original Unix code.

This difference matters more than it sounds. Because Linux follows the same design, most commands, the file layout and the shell feel the same. Because it was built separately, the details differ: command flags, output formats, default shells and system tools. Scripts break in those details.

> Linux behaves like Unix. It does not descend from Unix code.

---

## 2. Where Unix Came From

Ken Thompson and Dennis Ritchie built Unix at Bell Labs starting in 1969. In 1973 they rewrote it in C, the language Ritchie created, which made Unix portable to new hardware. That was rare at the time and is a big reason Unix spread to universities and companies.

- **BSD:** the University of California, Berkeley added networking and many tools. FreeBSD, OpenBSD and NetBSD continue that line, and macOS uses BSD parts in its Darwin core.
- **System V:** AT&T's commercial version, licensed to vendors who built their own Unix: IBM AIX, Sun (now Oracle) Solaris and HP-UX.
- **The Unix philosophy:** small tools that do one job well, text as the common format, and pipes to join tools together. Linux kept all of this.

Today **UNIX** is a trademark owned by The Open Group. A system can be sold as UNIX only if it passes certification against the Single UNIX Specification. AIX and macOS have been certified. Most Linux distributions have never gone through certification, even though they follow the standards closely.

---

## 3. How Linux Was Born

In 1983 Richard Stallman started the **GNU project** to build a free Unix compatible system. By the early 1990s GNU had a compiler (GCC), a shell (bash), and the core tools, but its own kernel was not ready. In 1991 Linus Torvalds, a student in Helsinki, released a new kernel. GNU tools plus the Linux kernel made a complete free system.

That is why the tools you use on Linux are mostly **GNU** versions: GNU grep, GNU sed, GNU coreutils. They support everything POSIX requires and add many extra flags. Those extras are exactly what made Vihaan's scripts fragile in the other direction too: a script written on Linux with GNU only flags will fail on AIX or a Mac.

![Family tree from top to bottom. Unix, from AT&T Bell Labs in 1969, is at the top in black. It leads to BSD from UC Berkeley and to System V, AT&T's commercial Unix. A dashed arrow labelled ideas only, no code, goes from Unix to the Linux kernel of 1991 plus GNU tools, in yellow. BSD leads to FreeBSD and macOS, the BSD descendants. System V leads to AIX, Solaris and HP-UX, vendor Unix. The Linux kernel leads to Ubuntu, RHEL and Amazon Linux, the Linux distributions, in yellow.](../images/linux-linux-vs-unix/1796021050750-673937603.png)

*BSD and System V descend from Unix code. Linux copies the design, not the code.*

---

## 4. The Real Differences

|  | Linux | Vendor Unix (AIX, Solaris) | BSD and macOS |
|---|---|---|---|
| Origin | New kernel, 1991, plus GNU tools | Descends from AT&T System V code | Descends from Berkeley Unix code |
| Licence | GPLv2 kernel, free to use | Proprietary, paid licence and support | BSD licence for FreeBSD; macOS is proprietary |
| Hardware | Almost anything: x86, ARM, IBM Power, mainframes | Mostly the vendor's own servers, such as IBM Power for AIX | x86 and ARM; macOS only on Apple hardware |
| Default shell | bash | ksh on AIX | sh on FreeBSD, zsh on macOS |
| Core tools | GNU versions with many extra flags | Vendor versions, closer to plain POSIX | BSD versions with their own flags |
| Packages | apt, dnf, apk | installp on AIX, pkg on Solaris 11 | pkg on FreeBSD, Homebrew on macOS |
| Where you meet it | Cloud, containers, Kubernetes, most new servers | Banks, insurers, telecom, old core systems | Developer laptops, some network appliances |

> 💡 **Why companies leave vendor Unix**
> 
> Linux runs on cheap commodity hardware in every cloud, has a huge pool of engineers who know it, and gets the newest tools first. Vendor Unix is often still very stable, but the cost of hardware, licences and scarce skills keeps rising.

---

## 5. Where Scripts Break: Commands That Differ

The shared standard is **POSIX** (IEEE Std 1003.1). It defines the shell language and the basic options of common tools. A script that sticks to POSIX runs on Linux, AIX, Solaris, BSD and macOS. A script that uses extras from one side breaks on the other.

| Task | GNU on Linux | AIX, BSD or macOS | Portable choice |
|---|---|---|---|
| Disk usage | df -h, columns Used and Available | AIX df -k shows Free and %Used | df -P, fixed POSIX columns |
| Edit a file in place | sed -i 's/a/b/' file | macOS needs sed -i '' and AIX sed has no -i | Write to a temp file, then mv |
| Date arithmetic | date -d yesterday | BSD uses date -v-1d, AIX has neither | Do it in Python or install GNU date |
| Extended regex | grep -P for Perl style | No -P outside GNU grep | grep -E |
| List processes | ps aux or ps -ef | ps -ef everywhere | ps -ef |
| Script shebang | #!/bin/bash is usual | bash may be missing or elsewhere | #!/bin/sh with POSIX syntax, or install bash |

#### Vihaan's 312 alerts, explained

The old monitoring script read the fourth column of `df -k`. On AIX the output looked like this:

```plaintext
Filesystem    1024-blocks      Free %Used    Iused %Iused Mounted on
/dev/fslv00     104857600  12582912   88%   210331     7% /batch
```

On the new RHEL 9 server, the same command printed different columns. Your numbers will differ:

```plaintext
Filesystem             1K-blocks     Used Available Use% Mounted on
/dev/mapper/vg01-batch 104806400 92233728  12572672  89% /batch
```

On AIX, column 4 was `88%`. On Linux, column 4 is `12572672`, the free kilobytes. The script stripped the percent sign and compared the number with 85. Twelve million is bigger than 85, so every check raised an alert. Nothing was wrong with the disk; the script assumed one vendor's output format.

---

## 6. Writing Scripts That Run on Both

Here is the portable version Vihaan wrote. It uses `#!/bin/sh`, POSIX shell syntax and `df -P`, which every certified Unix and GNU df support with the same columns.

```bash
#!/bin/sh
set -eu

threshold="${THRESHOLD:-85}"

for mount in "$@"; do
  used=$(df -P "$mount" | awk 'NR==2 {sub("%", "", $5); print $5}')
  if [ "$used" -ge "$threshold" ]; then
    echo "ALERT: $mount is ${used}% full on $(hostname)"
  fi
done
```

*disk-check.sh: with `-P`, column 5 is always Capacity, the percentage used, and each file system stays on one line.*

```bash
df -P /batch
chmod +x disk-check.sh
./disk-check.sh / /batch
```

On the RHEL 9 batch server the output looks like this:

```plaintext
Filesystem             1024-blocks     Used Available Capacity Mounted on
/dev/mapper/vg01-batch   104806400 92233728  12572672      89% /batch
ALERT: /batch is 89% full on rhel-batch-01
```

One real alert instead of 312 false ones. Before running any old script on Linux, check it with `shellcheck`. With `--shell=sh` it also warns about syntax that is not POSIX.

```bash
shellcheck --shell=sh renew-batch.sh
uname -s
```

*`uname -s` prints the system name: Linux, AIX, SunOS, FreeBSD or Darwin for macOS. Scripts that must handle more than one system can branch on it.*

---

## 7. Vihaan's Migration, Done Properly

After the bad first weekend, the team rolled back to AIX and planned the move again. This time it took six weeks and nobody was paged at night.

![Script porting flow in two rows. First row: the old AIX script written in ksh with df -k and awk, then shellcheck with --shell=sh flags the issues, in yellow, then the script is changed to POSIX options such as df -P, grep -E and ps -ef. Second row: test on a RHEL staging server with the same data, then run both systems side by side and compare for one week, in yellow, then retire AIX so the batch runs on Linux only, in black.](../images/linux-linux-vs-unix/1796021051387-76323376.png)

*Each of the 140 scripts went through the same six steps.*

1. **Inventory:** listed all 140 scripts and grepped them for risky commands like `df -k`, `sed -i`, `date` and `awk '{print $4}'`.
2. **Lint:** ran `shellcheck --shell=sh` on every script to flag syntax that is not POSIX.
3. **Port:** replaced vendor specific output parsing with POSIX options and installed `ksh` on RHEL for the few scripts that truly needed it.
4. **Test:** ran the full renewal batch on a RHEL staging server with a copy of last week's data and compared the output files with `diff`.
5. **Run in parallel:** for one week both systems ran the batch, and only AIX output was sent to customers.
6. **Cut over and retire:** RHEL became primary, and the four AIX servers were switched off a month later.

The renewal batch now finishes 40 minutes earlier on faster hardware, and the ₹1.2 crore yearly bill for AIX hardware support and licences is gone.

---

## 8. Common Myths

**✅ Pros**

- Reality: Linux is Unix like and follows POSIX, but it is a separate codebase and mostly not certified UNIX.
- Reality: AIX and Solaris still run critical systems in banks, insurers and telecom companies.
- Reality: macOS is certified UNIX, but its BSD tools differ from the GNU tools on Linux servers.
- Reality: Unix skills transfer well to Linux; the core ideas are the same.

**❌ Cons**

- Myth: Linux is just a newer version of Unix.
- Myth: Unix is dead and nobody runs it any more.
- Myth: because a script works on a Mac, it will work on a Linux server.
- Myth: a Unix admin has to start from zero to learn Linux.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Parsing df, ps or ls output by column number | Columns differ between systems | Use df -P, ps -o, or stat with explicit fields |
| Using #!/bin/sh with bash only syntax | Breaks where sh is dash or a strict POSIX shell | Use #!/bin/bash, or keep to POSIX and lint with shellcheck |
| Testing scripts only on a Mac | BSD sed, date and grep flags differ from GNU | Test in a Linux container or VM |
| Porting scripts without running old and new side by side | Silent output differences reach customers | Compare outputs with diff before cutting over |
| Calling Linux Unix in an interview without nuance | Sounds like you do not know the history | Say Unix like, POSIX compliant, separate code |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Is Linux Unix? | Unix like, follows POSIX, no Unix code, UNIX is a certified trademark |
| Name some Unix systems still in use. | AIX, Solaris, HP-UX, FreeBSD as a BSD, macOS as certified UNIX |
| What is POSIX and why care? | IEEE standard for shell and tools; portable scripts stick to it |
| Why do companies move from Unix to Linux? | Hardware and licence cost, cloud support, skills, newer tooling |
| How would you port a shell script from AIX to Linux? | shellcheck, remove output parsing by column, POSIX flags, side by side testing |

#### A weak answer and a strong one

> Linux and Unix are basically the same thing. Linux is the free version of Unix.

> Unix started at Bell Labs in 1969, and today UNIX is a trademark for certified systems like AIX and macOS. Linux is a separate kernel from 1991 that follows the Unix design and POSIX, combined with GNU tools, but shares no Unix code. The practical difference shows in tool flags and output formats. When we moved a batch system from AIX to RHEL, a df column change caused 312 false alerts, so we switched to df -P and tested every script side by side.

The strong answer gives the history in two sentences, makes the certification point and proves it with a real porting problem.

---

## 11. Try This Today

You can compare GNU and BSD tools for free on any Mac, or with two containers on any machine with Docker.

- **System name:** run `uname -s` on your laptop and inside `docker run --rm ubuntu:24.04 uname -s`.
- **df formats:** compare `df -k /` and `df -P /` on both. Note which columns move.
- **sed in place:** on a Mac try `sed -i 's/a/b/' test.txt` and read the error, then try `sed -i '' 's/a/b/' test.txt`.
- **Lint:** install shellcheck and run `shellcheck --shell=sh` on any script you have written.

---

## 12. Key Takeaways

- Unix began at Bell Labs in 1969; UNIX is now a trademark for certified systems such as AIX and macOS.
- Linux is a Unix like kernel from 1991, written from scratch and paired with GNU tools.
- BSD and System V descend from Unix code; Linux copies the design, not the code.
- Scripts break on flags and output formats, so stick to POSIX options like df -P and lint with shellcheck.
- Companies move from vendor Unix to Linux for cost, cloud support and skills, and test side by side when they do.
- Next up is **Open Source Philosophy**, which explains the free software ideas behind GNU and Linux and why licences matter at work.
