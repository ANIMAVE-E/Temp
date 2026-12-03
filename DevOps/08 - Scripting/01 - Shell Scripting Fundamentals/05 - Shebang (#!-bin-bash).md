# Shebang (#!/bin/bash)

*Scripting › Shell Scripting Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-shebang-binbash

Krishna looked after CI for an edtech company in Hyderabad with about 60 developers and 40 pipeline jobs. The build images were based on Ubuntu and weighed around 900 MB each, so every job spent two minutes just pulling the image. Krishna rebuilt them on Alpine Linux, the image size dropped to about 60 MB, and the team celebrated on Slack.

The next morning 14 of the 40 jobs were red. The logs said `sh: ./build.sh: not found`, which made no sense because `ls` showed the file right there. One Python helper failed with *bad interpreter: No such file or directory*, and a script a developer had edited on Windows failed with `/bin/bash^M` in the error. Deployments stayed blocked for three hours while Krishna dug through each one.

All three failures had the same root cause: the very first line of the file. That line is called the shebang, and this lesson explains exactly what it does and how to pick the right one.

![Map of this topic. A black header node reads Shebang (#!/bin/bash) and points to a dashed box with six parts. What it is, #! plus a path, in yellow. bash or env bash, fixed path or PATH search, in yellow. Kernel reads it, execve and one argument. In containers, Alpine and distroless. Debugging it, bad interpreter errors. And interview questions, what they really ask, in grey.](../images/scripting-shebang-binbash/1796027289236-256915576.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Shebang Is

> 💡 **In one line**
> 
> A shebang is the first line of a script, starting with the two characters #! followed by the absolute path of an interpreter, and it tells the Linux kernel which program should run the file when you execute it directly.

The name comes from the two characters: *hash* (or *sharp*) and *bang*, the old programmer word for an exclamation mark. Here is the most common one in DevOps work:

```bash
#!/bin/bash
echo "Building on $(hostname)"
```

*The shebang must be the very first bytes of the file. No blank line, space or comment can come before it.*

Without the shebang, a file is just text and the kernel has no idea what to do with it. With it, `./build.sh` works from any shell, from cron, from systemd and from a CI runner, and always lands in the interpreter you chose.

For bash itself the line is only a comment, because it starts with `#`. It matters to the kernel, not to the interpreter. That is also why `bash build.sh` or `sh build.sh` ignores it completely: you already picked the interpreter yourself.

---

## 2. How the Kernel Uses the First Line

When a program is executed, the kernel looks at the first bytes of the file. A compiled binary starts with the ELF signature. A script starts with `#!`, and the kernel then rewrites the command before running anything.

![Steps from top to bottom. You run ./build.sh 1.4.2 with one argument. The kernel reads the first bytes and sees #! at the start, in yellow. It parses the first line into /usr/bin/env plus bash. It builds a new command, /usr/bin/env bash ./build.sh 1.4.2, in yellow. env searches PATH and finds /usr/bin/bash. Finally bash runs the script, where line 1 is now just a comment, shown in black.](../images/scripting-shebang-binbash/1796027290433-207964408.png)

*The kernel turns ./build.sh into interpreter plus script path plus your arguments.*

Two details from this step cause real bugs:

- **Only one argument:** Linux passes everything after the interpreter path as a single argument. `#!/bin/bash -e` works because bash gets `-e`. But `#!/usr/bin/env bash -e` fails, because env receives the single word `bash -e` and looks for a program with that exact name.
- **Length limit:** the kernel only reads a limited number of bytes of the first line (256 on current kernels), so very long interpreter paths can be cut off.

```bash
printf '#!/usr/bin/env bash -e\necho hi\n' > t.sh
chmod u+x t.sh
./t.sh
```

*Reproducing the single argument problem on Ubuntu 24.04.*

```plaintext
/usr/bin/env: 'bash -e': No such file or directory
/usr/bin/env: use -[v]S to pass options in shebang lines
```

*GNU env even tells you the fix.*

The fix is `env -S`, which splits the string into separate arguments. It is supported by GNU coreutils 8.30 and later, which current Ubuntu, Debian and RHEL releases all ship: `#!/usr/bin/env -S bash -eu`. Most teams skip this and put `set -euo pipefail` on line two instead, which works everywhere.

---

## 3. Shebang Lines You Will Meet

| Shebang | What runs the file | Use it when | Watch out for |
|---|---|---|---|
| #!/bin/bash | bash at a fixed path | Linux servers you control | macOS ships bash 3.2 there, with no associative arrays |
| #!/usr/bin/env bash | The first bash found in PATH | Scripts shared across laptops, CI and servers | Depends on PATH, so a planted bash could run |
| #!/bin/sh | The system POSIX shell | Tiny images and scripts that must run anywhere | dash on Ubuntu, BusyBox ash on Alpine, so no bashisms |
| #!/usr/bin/env python3 | The first python3 in PATH | Python tools and virtualenvs | #!/usr/bin/python fails on Ubuntu 24.04 by default |
| #!/usr/bin/env -S bash -eu | bash with options | You want options in the shebang itself | Needs an env that supports -S |

> **Note**
> 
> On Ubuntu 24.04, Debian 12 and RHEL 9, `/bin` is a symlink to `/usr/bin`, so `/bin/bash` and `/usr/bin/bash` are the same file. Older guides that argue about which one is correct are describing systems you rarely meet now.

---

## 4. #!/bin/bash or #!/usr/bin/env bash?

This is the choice people argue about most. Both are fine; they solve different problems.

![A decision diagram. A black node asks: where will this script run? Three branches. Only your Linux servers such as Ubuntu, RHEL and Amazon Linux leads to #!/bin/bash, fixed and predictable. Laptops and CI too, such as macOS, Homebrew and Nix, leads to #!/usr/bin/env bash, found through PATH. Small images such as Alpine and BusyBox lead to #!/bin/sh, POSIX syntax only. The three answers are yellow.](../images/scripting-shebang-binbash/1796027291740-407365097.png)

*Pick the shebang from where the script runs, not from habit.*

- **#!/bin/bash:** always the system bash. PATH cannot change it, which is a good property for scripts run by root, sudo or systemd. On macOS it gives the old bash 3.2, which breaks `declare -A` and `mapfile`.
- **#!/usr/bin/env bash:** uses the first bash in PATH. On a Mac with Homebrew that is the modern bash in `/opt/homebrew/bin`, and on NixOS or FreeBSD, where bash is not in `/bin`, it still works.

A good team rule: use `#!/usr/bin/env bash` for scripts in application repos that developers run on laptops, and `#!/bin/bash` for scripts installed on servers and run as root. Whatever you choose, be consistent across the repo.

---

## 5. Shebangs in Containers

This is where Krishna's 14 jobs broke. Alpine images do not include bash. Their `/bin/sh` is BusyBox ash. A script that starts with `#!/bin/bash` points at a file that does not exist, and BusyBox reports the *script* as not found, even though the missing file is really the interpreter.

```bash
docker run --rm alpine:3.22 ls -l /bin/bash /bin/sh
```

*Checking which shells an Alpine image has, on any machine with Docker.*

```plaintext
ls: /bin/bash: No such file or directory
lrwxrwxrwx    1 root     root            12 May 30 12:14 /bin/sh -> /bin/busybox
```

*Alpine has sh through BusyBox and no bash. The date on your image will differ.*

You have two clean options. Install bash with `apk add --no-cache bash`, which adds a few MB, or rewrite the script in POSIX sh with `#!/bin/sh`. Krishna rewrote the 11 short scripts in POSIX sh and installed bash only in the one image whose script truly needed arrays.

```dockerfile
FROM alpine:3.22
WORKDIR /app
COPY --chmod=0755 build.sh /app/build.sh
ENTRYPOINT ["/app/build.sh"]
```

*The exec form of ENTRYPOINT runs the file directly, so its shebang decides the interpreter. COPY --chmod needs BuildKit, the default builder in current Docker.*

```bash
#!/bin/sh
set -eu

VERSION="${1:-dev}"

if [ "$VERSION" = "dev" ]; then
  echo "No version given, building a dev image"
fi

echo "Building version ${VERSION} on $(uname -m)"
```

*build.sh rewritten in POSIX sh: single brackets and no arrays, so dash and BusyBox ash both run it.*

Distroless and scratch images have no shell at all. There, any shell script entrypoint fails, and the answer is to ship a compiled binary or use a different base image.

---

## 6. Debugging a Broken Shebang

Every shebang problem shows up as one of a few error messages. Learn to read them and the fix takes seconds.

| Error you see | What it really means | Check with |
|---|---|---|
| bad interpreter: No such file or directory | The path after #! does not exist | ls -l on that path, command -v bash |
| /bin/bash^M: bad interpreter | Windows CRLF line endings | file script.sh, head -1 script.sh \| cat -A |
| sh: ./script.sh: not found (Alpine) | The interpreter is missing, not the script | head -1 script.sh and ls -l on that path |
| Exec format error | No shebang, run by something other than a shell | head -1 script.sh |
| Syntax error: "(" unexpected | A bash script was run by dash or ash | How it was started, and ls -l /bin/sh |

```bash
file deploy.sh
head -1 deploy.sh | cat -A
```

*The Windows edited script from Krishna's repo.*

```plaintext
deploy.sh: Bourne-Again shell script, ASCII text executable, with CRLF line terminators
#!/bin/bash^M$
```

*cat -A shows the hidden carriage return as ^M and the line end as $.*

Fix it with `dos2unix deploy.sh` or `sed -i 's/\r$//' deploy.sh`, then stop it coming back with a `.gitattributes` line such as `*.sh text eol=lf`.

---

## 7. Krishna's Pipelines, Fixed Properly

By lunch all 40 jobs were green, and the image stayed around 60 MB for most of them. These are the steps Krishna followed and later wrote into the team runbook.

1. **List every shebang:** `grep -rn --include='*.sh' '^#!' .` showed which scripts expected bash.
2. **Fix line endings:** ran `dos2unix` on CRLF files and added `*.sh text eol=lf` to `.gitattributes`.
3. **Pick per image:** POSIX scripts got `#!/bin/sh`; the one script that needed arrays kept bash and its image got `apk add --no-cache bash`.
4. **Fix Python helpers:** changed `#!/usr/bin/python` to `#!/usr/bin/env python3`.
5. **Check in CI:** shellcheck reads the shebang and warns about bashisms in `#!/bin/sh` scripts, so it now runs on every pull request.

> 💡 **What changed**
> 
> Krishna stopped treating line one as boilerplate. The shebang is a promise about where the script will run, and once each promise matched its image, the faster builds and the working builds were the same thing.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: the shebang is used only when the file is executed directly, as with ./script.sh.
- Reality: on Alpine, not found often means the interpreter is missing, not the script.
- Reality: both /bin/bash and /usr/bin/env bash are valid; pick by where the script runs.
- Reality: #!/bin/sh is not bash anywhere you can rely on; write POSIX syntax under it.

**❌ Cons**

- Myth: the shebang also applies when you type bash script.sh or sh script.sh.
- Myth: a not found error always means the file path is wrong.
- Myth: #!/usr/bin/env bash is always better and #!/bin/bash is outdated.
- Myth: #!/bin/sh is just a shorter way to write #!/bin/bash.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| A blank line or space before #! | The kernel does not see a shebang at all | Make #! the first two bytes of the file |
| Bash syntax under #!/bin/sh | Fails on Ubuntu, Debian and Alpine | Use #!/bin/bash or write POSIX sh |
| #!/usr/bin/env bash -e | env looks for a program named bash -e | Put set -e on line two, or use env -S |
| Editing scripts on Windows | /bin/bash^M: bad interpreter | Set eol=lf in .gitattributes, run dos2unix |
| #!/usr/bin/python on new servers | No such file, only python3 exists | Use #!/usr/bin/env python3 |
| Relative path like #!bash | The kernel needs an absolute path | Always give a full path after #! |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a shebang and who reads it? | First line, #! plus interpreter path, read by the kernel during execve, a comment to bash |
| #!/bin/bash vs #!/usr/bin/env bash? | Fixed path vs PATH lookup, portability vs predictability, macOS bash 3.2 |
| Is the shebang used with bash script.sh? | No, you chose the interpreter, so the line is just a comment |
| Why can #!/usr/bin/env bash -e fail? | Linux passes one argument, so env gets bash -e; use env -S or set -e |
| A script works on Ubuntu but says not found on Alpine. Why? | No bash on Alpine, BusyBox ash only; install bash or write POSIX sh |

#### A weak answer and a strong one

> The shebang tells the system it is a bash script. You should always write #!/bin/bash at the top.

> The shebang is the first line, #! plus an absolute interpreter path. When the file is executed, the kernel runs that interpreter with the script path as an argument; bash itself treats the line as a comment. I use #!/usr/bin/env bash for repo scripts that run on Macs and CI, and #!/bin/bash for root scripts on servers. When we moved CI to Alpine, bash scripts failed with not found, so we rewrote small ones in POSIX sh and installed bash only where needed.

The strong answer names who reads the line, compares the two common forms honestly and ends with a real migration story.

---

## 11. Try This Today

About 20 minutes on any Linux machine or WSL, plus Docker Desktop or a free tier VM for the Alpine part.

- **Compare:** write `arr.sh` with `#!/bin/bash` and `arr=(a b); echo "${arr[1]}"`. Run `./arr.sh`, then `sh arr.sh`, and explain the difference.
- **Break the argument:** change the first line to `#!/usr/bin/env bash -e`, run it, read the error, then fix it with `-S`.
- **Break line endings:** run `printf '#!/bin/bash\r\necho hi\r\n' > crlf.sh`, make it executable, run it, then inspect it with `cat -A`.
- **Try Alpine:** run `docker run --rm -v "$PWD":/w alpine:3.22 sh -c /w/arr.sh` and see the not found message for yourself.

---

## 12. Key Takeaways

- The shebang is the first line, #! plus an absolute interpreter path, and the kernel reads it when the file is executed.
- bash script.sh and sh script.sh ignore the shebang because you already chose the interpreter.
- Linux passes everything after the interpreter as one argument; use set -e on line two or env -S.
- Use #!/usr/bin/env bash for portable repo scripts, #!/bin/bash for server scripts, #!/bin/sh only with POSIX syntax.
- Alpine has no bash by default, and CRLF line endings break any shebang.
- Next up is **Comments**, which covers how to write # comments and header blocks that explain why a script does what it does without cluttering it.
