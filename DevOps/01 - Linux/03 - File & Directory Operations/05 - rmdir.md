# rmdir

*Linux › File & Directory Operations*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-rmdir

Arnav was six months into a DevOps role at an edtech company in Pune that ran live coding classes for about 18,000 students a day. At 7:40 PM on a Tuesday, right in the middle of the evening batch, assignment uploads started failing with `No space left on device`. Arnav opened the upload server and ran `df -h`. The 50 GB data volume was only 38% full. That made no sense.

Twenty minutes earlier a teammate had tried a quick fix: `rm -rf /srv/uploads/tmp/*`. It worked for a moment, but it also wiped 312 uploads that were still in progress, so 312 students had to submit again and the support inbox filled up. The real cause, found later with `df -i`, was inodes. The upload service created one temporary folder per upload and never removed it. About 3.1 million empty folders had used every inode on the volume. Arnav needed a way to delete only the empty folders and never touch a folder that held real data. That tool already existed, and it is the smallest delete command in Linux.

![Map of this topic. At the top is rmdir. Below it are six parts: what it does, removes empty directories only. Options that matter, -p, -v and ignore fail on non empty. Parent chains, how -p walks upward. Reading the errors, not empty, busy and denied. rmdir at work, Arnav's inode cleanup. And interview questions, what they really ask.](../images/linux-rmdir/1796020721209-430019559.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What rmdir Actually Does

> 💡 **In one line**
> 
> rmdir removes a directory only if it is completely empty, and refuses with an error if anything at all is inside, which makes it the safest way to delete folders on Linux.

`rmdir` stands for *remove directory*. It is part of GNU coreutils on Ubuntu, Debian, RHEL and Amazon Linux, and BusyBox provides it on Alpine, so every Linux server has it. Under the hood it calls the `rmdir()` system call, and the kernel itself enforces the rule: a directory that still has entries cannot be removed this way.

That refusal is the whole point. `rm -r` deletes a folder and everything inside it without asking. `rmdir` can never delete a file, so the worst case of a typo is an error message, not lost data. When you clean up after deployments, builds or upload jobs, that guarantee is worth a lot.

> rmdir is the delete command that cannot hurt your data. If it succeeds, there was nothing inside.

---

## 2. Syntax and the Options That Matter

```bash
rmdir [OPTION]... DIRECTORY...
```

*You can pass one directory or many. Each is handled on its own, so one failure does not stop the rest.*

| Option | What it does | When you use it |
|---|---|---|
| `-p`, `--parents` | Removes the directory, then each parent in the path, while they are empty | Cleaning a nested path like `releases/2026/11/30` |
| `-v`, `--verbose` | Prints a line for every directory it processes | Scripts and runbooks where you want a log |
| `--ignore-fail-on-non-empty` | Stays quiet and returns success when a directory is not empty | Cleanup jobs that run while other processes may write |
| `--` | Marks the end of options | Folder names that start with a dash, such as `-old` |
| `--help`, `--version` | Shows usage or the coreutils version | Checking what the server supports |

That is the full list. There is no force flag and no recursive flag, by design. If you find yourself wishing rmdir had `-r`, you actually want `rm -r`, and you should slow down before running it.

---

## 3. rmdir in Action

Set up a small practice tree first. The outputs below are from an Ubuntu 24.04 server with GNU coreutils 9.4.

```bash
mkdir -p ~/lab/project/{src,docs,build}
touch ~/lab/project/src/main.py ~/lab/project/docs/.gitkeep
cd ~/lab/project
rmdir build
ls
```

*`build` is empty, so `rmdir` removes it silently. Silence means success.*

```plaintext
docs  src
```

#### A folder with a file inside

```bash
rmdir src
echo "exit status: $?"
```

```plaintext
rmdir: failed to remove 'src': Directory not empty
exit status: 1
```

#### A folder that looks empty but is not

```bash
ls docs
rmdir docs
ls -A docs
```

```plaintext
rmdir: failed to remove 'docs': Directory not empty
.gitkeep
```

Plain `ls` printed nothing, yet rmdir refused. Hidden files whose names start with a dot do not show in `ls` but still count as contents. Always check with `ls -A`, which shows hidden entries except `.` and `..`.

#### Several folders at once, with a log

```bash
mkdir jan feb mar
rmdir -v jan feb mar
```

```plaintext
rmdir: removing directory, 'jan'
rmdir: removing directory, 'feb'
rmdir: removing directory, 'mar'
```

---

## 4. Removing Parent Chains With -p

Deployment tools often create date based paths such as `releases/2026/11/30`. Removing them one level at a time is tedious. The `-p` flag removes the last directory and then walks up the path, removing each parent that has become empty.

```bash
mkdir -p releases/2026/11/30
rmdir -pv releases/2026/11/30
```

```plaintext
rmdir: removing directory, 'releases/2026/11/30'
rmdir: removing directory, 'releases/2026/11'
rmdir: removing directory, 'releases/2026'
rmdir: removing directory, 'releases'
```

It is the mirror image of `mkdir -p`. If a parent still holds something, rmdir stops there and reports it. Everything below that point has already been removed.

```bash
mkdir -p releases/2026/11/30 releases/2026/12
rmdir -pv releases/2026/11/30
```

```plaintext
rmdir: removing directory, 'releases/2026/11/30'
rmdir: removing directory, 'releases/2026/11'
rmdir: removing directory, 'releases/2026'
rmdir: failed to remove directory 'releases/2026': Directory not empty
```

Add `--ignore-fail-on-non-empty` and the same run stops quietly with exit status 0. One more catch: `-p` walks the path exactly as you typed it. With an absolute path like `/srv/app/releases/old` it keeps walking up toward `/srv/app` and `/srv`. Those are not empty, so nothing breaks, but you get noisy errors. Use `cd` to the right place and pass a relative path.

---

## 5. Why rmdir Refuses: Reading the Errors

Before removing anything, the kernel runs a few checks. Every refusal maps to one clear message.

![Decision flow when you run rmdir docs, shown as a black start box. First check: do you have write access on the parent? If no, the grey error box says Permission denied. If yes, the next check asks: is it a directory? If no, the error is Not a directory. If yes, the yellow check asks: is it empty, where hidden files count. If no, the error is Directory not empty. If yes, the black final box says directory removed with exit status 0.](../images/linux-rmdir/1796020721878-300461668.png)

*Each refusal comes from a specific check. The message tells you which one failed.*

| Message | What it means | What to do |
|---|---|---|
| `Directory not empty` | Files, folders or hidden entries are inside | Run `ls -A` and decide what to keep |
| `Not a directory` | The path is a file or a symbolic link | Use `rm` for files and for symlinks |
| `Permission denied` | No write permission on the parent directory | Check `ls -ld` on the parent, use sudo only if it is right |
| `Device or resource busy` | Something is mounted on that directory | Run `findmnt` and `umount` first |
| `No such file or directory` | The path does not exist, often a typo or wrong case | Check with `ls` and tab completion |

> **Note**
> 
> Permission to delete a directory comes from the parent, not from the directory itself. Removing `/opt/tools/cache` needs write and execute permission on `/opt/tools`.

---

## 6. rmdir Compared With Other Ways to Delete Folders

| Command | Removes | Risk if you get the path wrong | Typical use |
|---|---|---|---|
| `rmdir dir` | Only an empty directory | None, it just errors | Safe cleanup of leftover folders |
| `rm -d dir` | Only an empty directory (or a file) | Low, but it also deletes files | Same job when you are already using rm |
| `rm -r dir` | The directory and everything inside | High, data is gone with no trash | Deliberate removal of a whole tree |
| `find path -type d -empty -delete` | Every empty directory under a path, deepest first | Low, empty only, but can reach far | Bulk cleanup of nested empty folders |

`find -delete` processes children before parents, so nested empty folders disappear in one pass. Pairing `find` with `-exec rmdir` gives the same safety plus rmdir's clear errors, and that is what Arnav used.

---

## 7. Arnav's Cleanup, Done Properly

First Arnav confirmed the diagnosis. The volume had space but no inodes left. Every file and every directory needs one inode, even an empty one.

```bash
df -h /srv
df -i /srv
find /srv/uploads/tmp -mindepth 1 -maxdepth 1 -type d -empty | wc -l
```

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme1n1     49G   19G   30G  38% /srv
Filesystem      Inodes   IUsed IFree IUse% Mounted on
/dev/nvme1n1   3276800 3276800     0  100% /srv
3104512
```

*Output from the Ubuntu 24.04 upload server. Your numbers will differ.*

The plan was to remove only folders that were empty and older than 60 minutes, because an upload in progress always has chunk files inside or was touched recently.

![Cleanup pipeline in two rows. Top row: find lists folders one level under tmp, then a yellow filter keeps only folders that are empty and older than 60 minutes, then a yellow rmdir step removes them and skips any folder that is not empty. Bottom row: inodes are freed and df -i drops to 6%, then a black final box says a timer repeats it every hour, safely.](../images/linux-rmdir/1796020722502-886965722.png)

*Only empty, old folders reach rmdir, and rmdir itself refuses anything with content.*

```bash
#!/usr/bin/env bash
set -euo pipefail

TMP_ROOT="/srv/uploads/tmp"
AGE_MINUTES=60

if [[ ! -d "$TMP_ROOT" ]]; then
  echo "missing $TMP_ROOT" >&2
  exit 1
fi

before=$(df --output=iused "$TMP_ROOT" | tail -1)

find "$TMP_ROOT" -mindepth 1 -maxdepth 1 -type d -empty -mmin +"$AGE_MINUTES" \
  -exec rmdir --ignore-fail-on-non-empty -- {} +

after=$(df --output=iused "$TMP_ROOT" | tail -1)
echo "inodes used before: $before after: $after"
```

*clean-upload-tmp.sh. `-mindepth 1` protects the tmp folder itself, and `{} +` passes thousands of paths per rmdir call.*

Why `--ignore-fail-on-non-empty`? Between `find` seeing a folder as empty and `rmdir` running, a new upload could start writing into it. rmdir would then refuse, which is exactly right, and the flag keeps that expected case from failing the whole job.

```plaintext
inodes used before: 3276800 after: 174228
```

> 💡 **What changed**
> 
> Nothing was deleted that held data. The rm -rf shortcut cost 312 students their uploads. The rmdir approach could not have done that even with a wrong path, because the kernel refuses to remove a directory with anything in it.

The upload team also fixed the service to remove its temp folder after each upload. Until that release shipped, a systemd timer ran Arnav's script every hour, and `df -i` stayed under 10%.

---

## 8. Common Myths

**✅ Pros**

- Reality: rmdir only removes empty directories, and it can never delete a file.
- Reality: hidden files like .gitkeep make a folder non empty even when ls shows nothing.
- Reality: empty directories still use an inode each, and millions of them can fill a disk.
- Reality: rmdir is ideal in scripts because a wrong path fails loudly instead of deleting data.

**❌ Cons**

- Myth: rmdir is just an older, weaker version of rm -r.
- Myth: if ls prints nothing, the folder is empty.
- Myth: empty folders take no space, so they never matter.
- Myth: scripts should use rm -rf because rmdir errors are annoying.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Switching to `rm -rf` when rmdir refuses | Real files inside get deleted for good | Run `ls -A` and find out what is inside first |
| Trusting plain `ls` | Hidden files make rmdir fail and confuse you | Use `ls -A` or `ls -la` |
| Using `-p` with absolute paths | Noisy errors on `/srv` and other parents | `cd` to the base and pass a relative path |
| Running rmdir on a symlink to a folder | It fails with Not a directory | Remove the link with `rm linkname` |
| Removing a mount point while mounted | Device or resource busy | Check `findmnt`, unmount, then remove |
| Ignoring the exit status in scripts | Later steps run as if the folder was removed | Check `$?` or use `set -e` |

---

## 10. Interview Questions on This Topic

rmdir rarely gets its own interview question, but it appears inside questions about safe deletion, disk incidents and scripting.

| Question | What a strong answer includes |
|---|---|
| Difference between rmdir and rm -r? | rmdir removes only empty directories; rm -r removes the whole tree with no undo |
| rmdir says not empty but ls shows nothing. Why? | Hidden dot files; check with ls -A |
| How do you remove all empty folders under a path? | find path -type d -empty -delete, or find with -exec rmdir |
| Disk shows free space but writes fail. What do you check? | df -i for inode exhaustion, often from many small files or empty folders |
| What does rmdir -p do? | Removes the directory and then each empty parent, the reverse of mkdir -p |

#### A weak answer and a strong one

> rmdir deletes a folder. I usually use rm -rf because it always works.

> rmdir removes a directory only if it is empty, so it can never destroy data. I reach for it in cleanup scripts. On one upload server, empty temp folders had used every inode while df -h showed 38% used. I confirmed it with df -i and cleared them with find plus rmdir, limited to folders older than an hour.

The strong answer explains the safety guarantee, connects it to a real incident and shows the candidate knows about inodes, which is a common follow up.

---

## 11. Try This Today

Use WSL, a Multipass VM or a free tier Ubuntu instance. It takes about 15 minutes.

1. Create a tree with `mkdir -p ~/rmlab/a/b/c ~/rmlab/keep` and add `touch ~/rmlab/keep/.hidden`.
2. Run `rmdir ~/rmlab/keep` and read the error, then confirm the cause with `ls -A ~/rmlab/keep`.
3. From `~/rmlab`, run `rmdir -pv a/b/c` and watch it walk up the chain.
4. Create 500 empty folders with `mkdir ~/rmlab/tmp{1..500}` and note the IUsed value from `df -i ~`.
5. Remove them with `find ~/rmlab -mindepth 1 -maxdepth 1 -type d -empty -exec rmdir -- {} +` and run `df -i ~` again.
6. Copy Arnav's script, point `TMP_ROOT` at `~/rmlab`, set `AGE_MINUTES` to 0 and run it.

---

## 12. Key Takeaways

- rmdir removes only empty directories and can never delete a file.
- Hidden files count as contents, so use `ls -A` when rmdir says not empty.
- `-p` removes a path and its empty parents, `-v` logs each step, and `--ignore-fail-on-non-empty` keeps cleanup jobs quiet.
- Every directory uses an inode, so millions of empty folders can cause No space left on device; check with `df -i`.
- find with `-type d -empty` plus rmdir is a safe pattern for bulk cleanup.
- Next up is **cp**, which copies files and whole directory trees while keeping permissions and timestamps when you ask it to.
