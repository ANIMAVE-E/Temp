# htop

*Linux › Process Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-htop

Samar was a platform engineer at a logistics company in Chennai. Sixty developers shared four Jenkins build agents, each an 8 vCPU Ubuntu machine with 16 GB of RAM. A normal build with browser tests took 12 minutes. Over one week that crept up to 41 minutes, and by Friday developers were posting screenshots of the build queue in the team channel.

Samar ran `top` on one agent. Load was 21 and the list was a wall of lines that said `chrome`, all owned by the `jenkins` user. But no build was running browser tests at that moment. Where had they come from, and which ones were safe to kill? A colleague said, "Open htop and press F5." This lesson explains why that was such good advice.

![Map of this topic. A black header node labelled htop points to a dashed box with six parts. Top row: what htop is, top with colour and a mouse. Reading the meters, CPU bars, memory and load. Keys and actions, tag, kill and renice. Bottom row: tree, search and filter, F5, F3 and F4. Samar's build agent, 46 orphaned Chrome tasks. And interview questions, what they really ask.](../images/linux-htop/1796021548805-504277173.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What htop Actually Is

> 💡 **In one line**
> 
> `htop` is an interactive, colourful process viewer for Linux that shows per CPU usage bars, memory and load at the top and a scrollable, sortable process list below, with a tree view, search, filter and mouse support built in.

htop is a separate open source project, not part of procps-ng, but it reads the same `/proc` data as `ps` and `top`. Ubuntu Server usually ships it. Elsewhere, install it from the package manager. On RHEL and Rocky Linux it comes from the EPEL repository.

```bash
sudo apt install htop
sudo dnf install htop
htop --version
```

*Debian and Ubuntu, then the dnf family, then a version check.*

```plaintext
htop 3.3.0
```

|  | top | htop |
|---|---|---|
| Installed everywhere | Yes, part of procps-ng | Often, but not always |
| Default refresh | 3 seconds | 1.5 seconds |
| Scroll the full list | No, only what fits | Yes, up, down, left and right |
| Tree view | V key, basic | F5, with collapse and expand |
| Act on many processes | One PID at a time | Tag with Space, then act on all |
| Save output to a file | Yes, batch mode -b | No batch mode |

htop is for a human at a keyboard. For scripts and evidence, you still use `ps` and `top -b`.

---

## 2. Reading the htop Screen

The screen has three parts: meters at the top, the process list in the middle and a function key bar at the bottom.

![Layout of the htop screen from top to bottom. Header meters, one bar per CPU plus Mem and Swp, highlighted in yellow. Text meters, tasks, load average and uptime. The process list, with sortable columns and threads too, also yellow. The function key bar, F1 help to F10 quit. At the bottom in black: your action, such as sort, tree, filter or signal.](../images/linux-htop/1796021549650-968836224.png)

*Read the meters first, then the list, then act from the key bar.*

This is roughly what Samar saw, with colours removed. It is from htop 3.3.0 on an 8 vCPU Ubuntu 24.04 agent; your layout and numbers will differ.

```plaintext
    0[|||||||||||||||||||||||||||97.4%]   4[|||||||||||||||||||||||||||96.8%]
    1[|||||||||||||||||||||||||||98.1%]   5[|||||||||||||||||||||||||||95.9%]
    2[|||||||||||||||||||||||||||97.0%]   6[|||||||||||||||||||||||||||98.3%]
    3[|||||||||||||||||||||||||||96.2%]   7[|||||||||||||||||||||||||||97.7%]
  Mem[|||||||||||||||||||||||13.1G/15.5G]   Tasks: 214, 1288 thr, 152 kthr; 19 running
  Swp[                            0K/0K]   Load average: 21.43 18.90 12.07
                                          Uptime: 9 days, 04:16:51
```

| Meter | What the colours mean (default scheme) | What to look for |
|---|---|---|
| CPU bars | Blue low priority, green normal user, red kernel, cyan virtualisation (steal) | Lots of red means kernel work; cyan means the hypervisor |
| Mem | Green used by apps, blue buffers, yellow or orange cache | Only the green part is memory apps really hold |
| Swp | Swap in use | Steady growth means RAM pressure |
| Tasks | Processes, user threads, kernel threads, running | A large running count with full CPU bars means a queue |
| Load average | 1, 5 and 15 minute values | Compare with the number of CPU bars |

---

## 3. The Process List and Its Columns

The columns mostly match `top`: PID, USER, PRI, NI, VIRT, RES, SHR, S (state), CPU%, MEM%, TIME+ and Command. A few differences catch people out.

- **Threads are shown:** by default htop lists user threads as separate rows, often in a different colour. A Java app with 60 threads can fill the screen. Press `H` to hide user threads and `K` to hide kernel threads.
- **Full command lines:** htop shows the whole command with arguments, and you can scroll right with the arrow keys to read long ones.
- **Mouse:** click a column header to sort by it, click a row to select it. In many terminals this works over SSH too.

> **Note**
> 
> CPU% for a process is a share of one core, as in top, so a busy multithreaded process can show 300% or more. The bars at the top show each core separately, which makes one hot core easy to spot.

---

## 4. Keys You Use Every Day

| Key | What it does |
|---|---|
| F1 or h | Help, including the colour legend |
| F2 or S | Setup: meters, columns, colours, options |
| F3 or / | Search for a process by text, F3 again for the next match |
| F4 or \ | Filter, show only matching processes |
| F5 or t | Toggle tree view |
| F6 | Choose the sort column, or use P, M and T |
| F7 / F8 | Raise or lower priority (nice minus or plus) |
| F9 or k | Send a signal, SIGTERM selected by default |
| Space / U | Tag a process / untag all |
| u | Show one user's processes |
| p | Toggle the program path in the command |
| F10 or q | Quit |

Two more are handy on servers that have the tools installed: `l` opens the list of open files for the selected process using `lsof`, and `s` attaches `strace` to show its system calls live.

---

## 5. Tree View, Search, Filter and Acting on Processes

Tree view (`F5`) is where htop pays for itself. Each process sits under its parent, so you can see which service, cron job or shell started it. Use `-` and `+` to collapse or expand a branch.

```plaintext
    PID USER       PRI  NI  VIRT   RES   SHR S  CPU% MEM%   TIME+  Command
      1 root        20   0 22508 13304  9208 S   0.0  0.1  0:31.07 /sbin/init
  48211 jenkins     20   0 34.1G  512M  138M R  41.2  3.2  3h12:07 ├─ /opt/google/chrome/chrome --headless=new
  48230 jenkins     20   0 33.0G  148M  101M S  12.6  0.9 58:44.10 │  ├─ /opt/google/chrome/chrome --type=renderer
  48231 jenkins     20   0 33.0G  151M  102M R  12.1  0.9 57:19.32 │  └─ /opt/google/chrome/chrome --type=renderer
  51907 jenkins     20   0 34.1G  498M  137M R  39.8  3.1  2h41:55 ├─ /opt/google/chrome/chrome --headless=new
```

*A slice of Samar's tree view. The Chrome processes sit directly under PID 1, not under any build, which means their parent test runner had already exited.*

When a process's parent exits, Linux hands it to PID 1 (or to a subreaper). Seeing busy processes hanging off `init` with hours of CPU time is a classic sign of **orphans** left behind by something that crashed or was killed.

#### Search versus filter

- **F3 search:** jumps to the next match but keeps every other process on screen. Good for finding one thing.
- **F4 filter:** hides everything that does not match. Type `headless` and only those Chrome processes remain. Press `Esc` to clear it.

#### Tag, then act

Press `Space` on each row to tag it, or `c` to tag a process with all its children. Then `F9` opens the signal menu with **15 SIGTERM** selected. Press Enter and every tagged process gets the signal. Use **9 SIGKILL** only for processes that ignore SIGTERM, because SIGKILL gives them no chance to clean up.

You can also start htop already narrowed down.

```bash
htop -u jenkins
htop -t -F chrome
htop -p 48211,51907
htop -s PERCENT_MEM
htop -d 30
htop --readonly
```

*One user. Tree view filtered to chrome. Two PIDs. Sorted by memory. Refresh every 3 seconds (the delay is in tenths of a second). A mode that disables kill, renice and other changes, which is safer when you only want to look.*

---

## 6. Setup and Saving Your Layout

Press `F2` to open Setup. From there you can add meters such as Disk IO, Network IO or a per core CPU temperature where supported, change columns, pick a colour scheme, and switch options like *Hide userland process threads* or *Show program path*.

htop saves your choices to `~/.config/htop/htoprc` when you quit. Each user has their own file, so a layout you build as `ubuntu` does not change the view for `root` when you run `sudo htop`.

```bash
grep -E '^(hide_userland_threads|tree_view|delay|sort_key)=' ~/.config/htop/htoprc
```

*Check a few saved settings.*

```plaintext
hide_userland_threads=1
tree_view=1
delay=15
sort_key=46
```

---

## 7. Samar's Build Agent, Replayed Properly

Here is the same Friday, handled with htop. The cleanup takes about four minutes.

![Samar's cleanup in two rows. First row, left to right: meters all red, 8 cores near 100%. F5 tree view shows Chrome under init, highlighted in yellow. F4 filter to headless only. Second row, left to right: Space to tag all 46 orphans. F9 SIGTERM, and the tagged processes end, also yellow. Fix the pipeline by running tests in a container, shown in black.](../images/linux-htop/1796021550378-297868991.png)

*Find the orphans by their parent, act on all of them at once, then remove the cause.*

1. **Read the meters:** eight CPU bars near 100%, load 21.43 on 8 CPUs, 13.1 GB of RAM used, and no browser test running.
2. **Press F5:** the tree shows 46 Chrome processes owned by `jenkins` sitting directly under PID 1, some with over 3 hours of CPU time.
3. **Press F4 and type headless:** only the orphaned browser processes remain on screen.
4. **Tag and signal:** `Space` tags each of the 46 rows, then `F9` and Enter sends SIGTERM to all of them.
5. **Verify:** the CPU bars drop to around 5%, memory falls to 2.4 GB, and `pgrep -c -f 'chrome --headless'` prints 0.
6. **Fix the cause:** when a test job timed out, the runner killed the test command but not the browsers it had started. The browser stage now runs inside a container, so anything it leaves behind dies with the container.

```bash
#!/usr/bin/env bash
set -eu

docker run --rm --init --ipc=host \
  -v "$PWD":/work -w /work \
  mcr.microsoft.com/playwright:v1.48.0-noble \
  npx playwright test --reporter=line
```

*e2e.sh, the new test stage. `--rm` removes the container afterwards, `--init` adds a tiny init process that forwards signals and reaps children, and when the container stops every process inside it stops too. Passed shellcheck with no warnings.*

> 💡 **What changed**
> 
> top showed Samar that the machine was full. htop showed where the load came from, because the tree made the orphans obvious and tagging made the cleanup one action instead of 46. The container then made sure the pipeline could not leave orphans again. Build time went back to 12 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: htop reads the same /proc data as top; it is a better interface, not more accurate numbers.
- Reality: viewing processes changes nothing, but F7, F8 and F9 act on real processes.
- Reality: htop has no batch mode, so scripts and evidence still use ps and top -b.
- Reality: rows in a different colour are often threads of one process, not separate programs.

**❌ Cons**

- Myth: htop measures CPU more precisely than top.
- Myth: htop is a read only viewer, so nothing in it can hurt production.
- Myth: htop can replace top in monitoring scripts.
- Myth: a Java app with 60 rows in htop is running 60 copies.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Killing the highest CPU row | You kill one thread view or the wrong process | Press F5 and check the parent first |
| Picking SIGKILL by habit | Processes cannot flush data or remove lock files | Send SIGTERM first, SIGKILL only if needed |
| Forgetting a filter is on | Processes seem to be missing | Press Esc on F4 or check the filter line |
| Reading every coloured row as a process | Thread counts look like runaway copies | Press H to hide user threads |
| Running htop as root to look around | One stray key can signal system processes | Use your own user, or htop --readonly |
| Expecting htop on every server | It is missing on minimal images | Know ps and top just as well |

---

## 10. Interview Questions on This Topic

These questions test whether you can move from seeing a problem to acting on it safely.

| Question | What a strong answer includes |
|---|---|
| htop vs top? | Same /proc data; htop adds scrolling, colour bars, tree, tagging and mouse; top has batch mode |
| What do the CPU bar colours mean? | Blue low priority, green user, red kernel, cyan steal in the default scheme |
| How do you find orphaned processes? | Tree view, busy processes directly under PID 1 with high TIME+ |
| How do you kill many processes safely? | Filter, tag with Space or c, F9 with SIGTERM, then verify |
| Why so many rows for one app? | htop shows user threads; H hides them |

#### A weak answer and a strong one

> htop is like top but it looks nicer, and I use it to kill processes.

> htop reads the same /proc data as top but adds per core bars, scrolling, tree view and tagging. On a slow build agent I used F5 to see 46 headless Chrome processes orphaned under PID 1, filtered with F4, tagged them and sent SIGTERM with F9. Then I fixed the cause by running browser tests in a container with --rm and --init.

The second answer uses the safe signal and ends by fixing the cause, not just the symptom.

---

## 11. Try This Today

About 20 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Install and open:** `sudo apt install htop`, then `htop`, and press `F1` to read the colour legend.
- **Make a tree:** in another terminal run `bash -c 'for i in 1 2 3; do sleep 900 & done; wait' &`. In htop press `F5` and find the bash parent with three sleep children.
- **Filter and tag:** press `F4`, type `sleep`, tag all three with `Space`, press `F9` and send SIGTERM.
- **Change the layout:** press `F2`, add the Disk IO meter, hide userland threads, quit, and look at `~/.config/htop/htoprc`.
- **Try read only mode:** run `htop --readonly` and confirm that F9 no longer offers to kill.

---

## 12. Key Takeaways

- htop is an interactive view of the same /proc data as top, with per core bars, scrolling, colour and mouse support.
- Read the meters first: CPU bar colours, the green part of Mem, and load against the number of CPUs.
- F5 tree view shows who started what, and busy processes under PID 1 often mean orphans.
- F4 filter, Space or c to tag, then F9 with SIGTERM lets you act on many processes safely.
- htop has no batch mode, so ps and top -b remain the tools for scripts and evidence.
- Next up is **Foreground vs Background Jobs**, which shows how your shell runs commands in the foreground or background and how to move them with Ctrl+Z, bg, fg and jobs.
