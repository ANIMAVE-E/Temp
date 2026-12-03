# grep

*Linux › Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-grep

Nikhil was the only DevOps engineer at an edtech company in Pune that served live classes to about 60,000 students. On a Tuesday afternoon, two hours after a release, the support inbox started filling up: videos stopped loading halfway, and the app showed "Something went wrong". The Grafana dashboard agreed. About 3% of all requests through nginx were coming back as 502 Bad Gateway.

Six backend servers sat behind nginx. Nikhil opened the 900 MB access log in `less` and started scrolling, hoping a pattern would jump out. Thirty five minutes later there was still no answer, the 502 count had passed 5,000, and a class of 1,200 students preparing for a placement test had been dropped twice. The answer was in that file the whole time. It needed one pipeline built around a single command.

![Map of this topic. A black header node reads grep and points into a dashed box of six parts. Search basics, with -i, -n, -v, -w and -c. Patterns, with BRE, -E, -F and -P. Many files, with -r, -l, --include and zgrep. Context and extraction, with -C, -o and -m. Nikhil's 502 hunt, one bad backend. Interview questions, what they really ask.](../images/linux-grep/1796021963749-775900690.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What grep Actually Is

> 💡 **In one line**
> 
> grep reads text line by line, from files or from a pipe, and prints only the lines that match a pattern, which can be a plain string or a regular expression.

The name comes from an old editor command, `g/re/p`: globally search for a regular expression and print. Every Linux server ships GNU grep; Ubuntu 24.04 has version 3.11. You will use grep more than almost any other command, on logs, config files, command output and whole code repositories.

grep never changes a file. It only reads and prints, so it is always safe to run on production.

---

## 2. Search Basics

The outputs below are from an Ubuntu 24.04 server running nginx in front of the course backends; your lines will differ.

#### Find lines containing a string

```bash
grep 'upstream' /var/log/nginx/error.log | head -n 2
```

*The pattern goes first, then the file. Single quotes stop the shell from touching special characters.*

```plaintext
2026/11/24 14:02:11 [error] 2231#2231: *48113 connect() failed (111: Connection refused) while connecting to upstream, client: 10.0.1.25, server: api.example.in, request: "GET /api/courses/412 HTTP/1.1", upstream: "http://10.0.2.14:8080/api/courses/412", host: "api.example.in"
2026/11/24 14:02:13 [error] 2231#2231: *48120 connect() failed (111: Connection refused) while connecting to upstream, client: 10.0.1.31, server: api.example.in, request: "GET /api/live/9921/chat HTTP/1.1", upstream: "http://10.0.2.14:8080/api/live/9921/chat", host: "api.example.in"
```

#### The options you will type every day

| Option | Meaning | Example |
|---|---|---|
| -i | Ignore case | grep -i 'error' app.log matches ERROR and Error |
| -n | Show line numbers | grep -n 'Listen' /etc/ssh/sshd_config |
| -v | Invert, show lines that do not match | grep -v '^#' nginx.conf hides comments |
| -w | Match whole words only | grep -w 'cat' skips concatenate |
| -x | Match the whole line exactly | grep -x 'PermitRootLogin no' sshd_config |
| -c | Count matching lines | grep -c 'ERROR' app.log |
| -q | Print nothing, only set the exit code | if grep -q 'ready' status.txt; then ... |

```bash
grep -c '" 502 ' /var/log/nginx/access.log
```

*In the nginx combined format the status code comes right after the closing quote of the request, so `" 502 ` cannot match a byte count or a URL by accident.*

```plaintext
5412
```

---

## 3. How grep Decides, and Its Exit Codes

![How grep handles input, from top to bottom. Input comes from files, folders or a pipe. grep reads one line, then the next, to the end. For each line it asks whether the pattern matches, highlighted in yellow, and -v flips the answer. If yes, it prints the line, and options like -n, -o and -c change how. If no, it skips the line and nothing is printed. Both paths end at the exit code, shown in black: 0 for a match, 1 for none and 2 for an error.](../images/linux-grep/1796021964379-435770226.png)

*grep is a simple loop over lines. Its exit code is what makes it so useful in scripts.*

The exit code matters as much as the output. Scripts, CI jobs and health checks read it with `if` or `&&`.

```bash
grep -q 'PermitRootLogin no' /etc/ssh/sshd_config; echo $?
grep -q 'NoSuchSetting' /etc/ssh/sshd_config; echo $?
grep -q 'x' /etc/no-such-file; echo $?
```

*`$?` holds the exit code of the last command.*

```plaintext
0
1
grep: /etc/no-such-file: No such file or directory
2
```

> **Note**
> 
> Exit code 1 is not an error, it just means no line matched. In a script with set -e, a grep that finds nothing stops the script, so add || true when no match is acceptable.

---

## 4. Patterns: Plain, Basic, Extended and Perl

By default grep uses **basic regular expressions** (BRE). `-E` switches to **extended** (ERE), where `+ ? | ( ) { }` work without backslashes. `-F` turns regex off and matches fixed strings, which is faster and safer when the text has dots or brackets. `-P` enables Perl style patterns such as `\d`.

| Pattern | Matches | Example |
|---|---|---|
| ^text | Line starts with text | grep '^ERROR' app.log |
| text$ | Line ends with text | grep 'timeout=30$' app.conf |
| . and .* | Any one character, any run of characters | grep 'user=.*role=admin' audit.log |
| [0-9] | One character from a set | grep '" 5[0-9][0-9] ' access.log |
| a\|b with -E | Either alternative | grep -E 'ERROR\|FATAL' app.log |
| {n} with -E | Exactly n repeats | grep -E 'AKIA[0-9A-Z]{16}' -r . |
| -F with dots | The literal string | grep -F '10.0.2.14' access.log |

`egrep` and `fgrep` still exist, but since grep 3.8 they print a warning that they are obsolescent. Write `grep -E` and `grep -F` in anything new.

---

## 5. Searching Many Files

```bash
grep -rn 'Xmx' /etc/systemd/system/courses.service.d/
grep -rl --include='*.yaml' 'image: nginx:1.25' k8s/
grep -rn --exclude-dir=node_modules --exclude-dir=.git 'API_BASE_URL' .
```

*`-r` searches a folder recursively, `-l` prints only file names, and `--include` and `--exclude-dir` narrow the search.*

```plaintext
/etc/systemd/system/courses.service.d/override.conf:3:Environment="JAVA_OPTS=-Xms2g -Xmx2g -XX:+ExitOnOutOfMemoryError"
k8s/base/gateway.yaml
k8s/overlays/prod/gateway.yaml
./src/config.ts:4:export const API_BASE_URL = process.env.API_BASE_URL ?? "http://localhost:8080";
```

- **-r versus -R:** `-r` does not follow symbolic links it finds inside folders; `-R` follows all of them.
- **-L:** the opposite of `-l`: files that do *not* contain the pattern, handy for finding configs missing a setting.
- **-h and -H:** hide or force the file name prefix on each line.
- **zgrep:** searches gzip compressed rotated logs such as `access.log.2.gz` without unpacking them, with the same options.

#### grep as a cheap guard in CI

A common DevOps use is failing a pull request if something dangerous appears in the code. This GitHub Actions job blocks anything that looks like an AWS access key ID. A dedicated scanner such as gitleaks does this better, but the grep version costs nothing.

```yaml
name: secret-scan
on:
  pull_request:
jobs:
  scan:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: Block AWS access keys
        run: |
          if grep -rnE --exclude-dir=.git 'AKIA[0-9A-Z]{16}' .; then
            echo "::error::Possible AWS access key found"
            exit 1
          fi
          echo "No access keys found"
```

*.github/workflows/secret-scan.yml: grep's exit code drives the `if`, so a match fails the job.*

---

## 6. Context, Extraction and Stopping Early

A matching line alone often hides the cause. `-A` adds lines after, `-B` lines before and `-C` both. With `-n`, matching lines use a colon and context lines use a dash.

```bash
grep -n -C 2 'OutOfMemoryError' /var/log/courses/app.log | head -n 5
```

*Run on 10.0.2.14, the backend that kept failing.*

```plaintext
1441-2026-11-24 13:58:02.114 INFO  CourseService loaded course=412 lessons=38
1442-2026-11-24 13:58:02.530 WARN  GcMonitor heap used 1990MB of 2048MB
1443:2026-11-24 13:58:03.002 ERROR http-nio-8080-exec-14 java.lang.OutOfMemoryError: Java heap space
1444-2026-11-24 13:58:03.010 ERROR CourseController request failed path=/api/courses/412
1445-2026-11-24 13:58:03.552 INFO  Terminating due to java.lang.OutOfMemoryError
```

- **-o:** prints only the part that matched, one match per line. This turns grep into an extractor.
- **-m N:** stops after N matching lines, useful on huge files when you only need the first hit.
- **--color=auto:** highlights the match. Ubuntu's default .bashrc already aliases grep to use it.
- **--line-buffered:** flushes each line at once, needed when grep sits in the middle of a live `tail -F` pipe.

---

## 7. Nikhil's 502 Hunt, Replayed Properly

The team's nginx log format adds `upstream=$upstream_addr` to the end of every access line. That one field plus grep finds the bad backend in under a minute.

![The pipeline Nikhil used, in two rows. First row: access.log with 1.8 lakh lines, then keep only 502s, where grep -c finds 5,412, highlighted in yellow, then pull the backend address with grep -o upstream=. Second row: count per backend with sort, uniq -c and sort -rn, highlighted in yellow, and finally the answer in black: 10.0.2.14 has 5,197 of the failures.](../images/linux-grep/1796021964940-518729350.png)

*Each step shrinks the data until only the answer is left.*

```bash
grep '" 502 ' /var/log/nginx/access.log \
  | grep -o 'upstream=[0-9.:]*' \
  | sort | uniq -c | sort -rn
```

*First grep filters lines, the second extracts one field, and the sort and uniq stage counts them.*

```plaintext
   5197 upstream=10.0.2.14:8080
     61 upstream=10.0.2.11:8080
     54 upstream=10.0.2.12:8080
     52 upstream=10.0.2.15:8080
     48 upstream=10.0.2.13:8080
```

1. **Count the damage:** `grep -c '" 502 '` on the access log shows 5,412.
2. **Find the pattern:** the pipeline above shows 96% of the 502s come from one backend, 10.0.2.14.
3. **Go to that box:** `grep -n -C 2 'OutOfMemoryError'` on its app log shows the JVM dying from heap exhaustion.
4. **Find why only that box:** `grep -rn 'Xmx'` in the systemd drop in folder shows `-Xmx2g`; the other five have `-Xmx4g`.
5. **Fix and verify:** correct the override, run `systemctl daemon-reload` and restart the service, then rerun the count and watch it stop growing.

> 💡 **What changed**
> 
> Nikhil did not read faster. Nikhil stopped reading and started asking questions of the file: how many, which one, why there. Each question was one grep, and the whole hunt took six minutes instead of thirty five.

---

## 8. Common Myths

**✅ Pros**

- Reality: exit code 1 just means no match, which scripts must handle on purpose.
- Reality: plain grep uses basic regex, so + and | need -E or a backslash.
- Reality: grep -F is the right tool for IPs and file names with dots.
- Reality: grep -c counts matching lines, not total matches on a line.

**❌ Cons**

- Myth: if grep returns a non zero code, something broke.
- Myth: grep 'ERROR|FATAL' finds either word.
- Myth: a dot in a pattern always means a literal dot.
- Myth: grep -c counts every occurrence of the word.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing grep 'a\|b' without -E | Nothing matches, the pipe is taken literally | Use grep -E 'a\|b' |
| Unquoted patterns like grep *.log | The shell expands the glob before grep runs | Always single quote the pattern |
| grep 10.0.2.1 for an IP | Also matches 10.0.2.14 and 10.0.211.5 | Use grep -Fw '10.0.2.1' |
| cat file \| grep | An extra process for nothing | grep pattern file |
| Searching .gz logs with grep | Prints binary file matches or nothing useful | Use zgrep on rotated logs |
| grep in set -e scripts | Script exits when nothing matches | Add \|\| true or test with if |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you search a folder for a string? | grep -rn, with --include or --exclude-dir to narrow it |
| How do you show lines around a match? | -A, -B and -C, plus -n for line numbers |
| What are grep's exit codes? | 0 match, 1 no match, 2 error, and how -q uses them in scripts |
| Difference between -E, -F and -P? | Extended regex, fixed strings, Perl compatible regex |
| Count 5xx errors by backend from nginx logs? | grep the status, grep -o the field, sort, uniq -c, sort -rn |
| How do you search rotated logs? | zgrep on .gz files, or zcat piped into grep |

#### A weak answer and a strong one

> grep is used to search for text in files. I use grep -r to search folders.

> grep prints lines that match a pattern and sets an exit code, 0 for a match, 1 for none and 2 for an error, which is how I use it with -q in scripts. For logs I combine -n with -C for context, -o to extract a field and -E or -F depending on whether I need regex. In one incident I piped grep for 502s into grep -o on the upstream field, then sort and uniq -c, and found that one backend out of six caused 96% of the errors.

The strong answer mentions exit codes, which shows scripting experience, and proves the skill with a real pipeline and a real number.

---

## 11. Try This Today

Everything here is free on WSL, a free tier Ubuntu instance or any Linux VM.

- **Install nginx:** `sudo apt install -y nginx`, then run `for i in $(seq 1 50); do curl -s -o /dev/null localhost/missing$i; done` to create some 404s.
- **Count them:** `sudo grep -c '" 404 ' /var/log/nginx/access.log`.
- **Extract a field:** `sudo grep -o '"GET [^ ]*' /var/log/nginx/access.log | sort | uniq -c | sort -rn | head`.
- **Read config without comments:** `grep -Ev '^\s*(#|$)' /etc/ssh/sshd_config`.
- **Practise exit codes:** run `grep -q root /etc/passwd; echo $?` and then try a name that does not exist.

---

## 12. Key Takeaways

- grep prints the lines that match a pattern and never changes the file.
- -i, -n, -v, -w, -c and -r cover most daily searches; -C adds context and -o extracts fields.
- Plain grep uses basic regex; use -E for alternation and repeats, -F for literal strings.
- Exit codes 0, 1 and 2 make grep a building block for scripts and CI checks.
- grep, sort and uniq -c together turn a huge log into a clear answer.
- Next up is **sed**, which goes one step further and edits the matching lines, in a stream or in place.
