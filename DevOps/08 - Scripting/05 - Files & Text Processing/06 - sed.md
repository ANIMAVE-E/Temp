# sed

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-sed

Meher was a DevOps engineer at an edtech company in Pune. The team was moving the orders database off a self managed MySQL box called `db1.internal` and onto Amazon RDS. The application side was ready. What remained was boring: 38 servers, each with three config files under `/etc/orders`, 114 files in total, all pointing at the old host. The cutover window was 30 minutes on a Sunday night.

Editing 114 files by hand in vim was out of the question, so Meher wrote one quick command, `sed -i 's/db1/orders-prod.c9xk2ab1cd3e.ap-south-1.rds.amazonaws.com/g'`, and pushed it to every server. The main app came back fine. Twenty five minutes later the reports team called. Their service read from a replica called `db10.internal`, and sed had happily turned it into `orders-prod.c9xk2ab1cd3e.ap-south-1.rds.amazonaws.com0.internal`. There was no backup of the old files either. That Monday, Meher sat down to learn sed properly.

![Map of this topic. At the top is a black header node, sed. Below it, inside a dashed box, are six parts in two columns. The s command, find and replace. How sed works, the pattern space. Addresses, which lines change. Editing files safely, minus i, backup, diff. Meher's migration, 114 files, one fix. Interview questions, what they really ask.](../images/scripting-sed/1796026147390-924558041.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What sed Actually Is

> 💡 **In one line**
> 
> sed is a stream editor: it reads text one line at a time, applies editing commands such as find and replace or delete, and writes the result out, all without opening an editor.

Lee McMahon wrote sed at Bell Labs in the early 1970s, and it has been part of every Unix since. Linux servers run **GNU sed**. macOS ships the BSD version, which handles a few options differently. All the commands in this lesson are for GNU sed on a Linux server.

By default sed never touches your file. It prints the edited text to the terminal, which makes it safe to experiment. Only the `-i` option writes changes back, and that is where most accidents happen.

> awk is for reading columns and computing answers. sed is for changing text.

---

## 2. How sed Works

sed keeps one line at a time in a buffer called the **pattern space**. For each line it runs your commands in order, then prints whatever is left in the pattern space and moves on.

![The sed cycle from top to bottom. Read the next line into the pattern space. Check each address, does this command apply here. Run the commands in order, s, d, p, a, i and c, highlighted in yellow. Print the pattern space to stdout, unless minus n is set. A black box at the bottom, repeat until the last line, the input file is never changed.](../images/scripting-sed/1796026148604-633573398.png)

*Because only one line sits in memory, sed works the same on a 10 line config and a 10 GB log.*

- **-n:** turns off the automatic print, so only lines you print with `p` appear.
- **-e:** adds another command. `sed -e 'cmd1' -e 'cmd2'` runs both on every line.
- **-E:** uses extended regular expressions, so `+`, `?`, `|` and `( )` work without backslashes.
- **-i:** edits the file in place instead of printing to the terminal.

---

## 3. The s Command: Find and Replace

Nine out of ten sed commands you will write are substitutions. The shape is `s/pattern/replacement/flags`.

```bash
sed 's/http:/https:/' urls.txt
sed 's/http:/https:/g' urls.txt
sed 's/error/ERROR/2' app.log
sed 's/timeout/TIMEOUT/I' app.log
```

*First match on each line, every match on each line, only the second match, and a case insensitive match (I is a GNU flag).*

#### Pick a different delimiter for paths

Paths are full of slashes, and escaping each one gets ugly. sed accepts any character after `s` as the delimiter, so use `|` or `#`.

```bash
sed 's|/var/www/html|/srv/shop/public|g' /etc/nginx/sites-available/shop
```

#### Reuse what you matched

`&` in the replacement means the whole match. With `-E`, parentheses capture groups that you reuse as `\1`, `\2` and so on.

```bash
echo 'image: shop/api:2.4.1' | sed -E 's|(shop/api:).*|\1__TAG__|'
echo 'port=8080' | sed 's/[0-9]*$/[&]/'
```

```plaintext
image: shop/api:__TAG__
port=[8080]
```

> **Note**
> 
> Dots in a pattern match any character. `s/db1.internal/x/` also matches `db1xinternal`. Escape them as `db1\.internal` when you mean a real dot.

---

## 4. Addresses: Choosing Which Lines to Touch

Put an **address** before a command and it runs only on matching lines. This is what stops a substitution from hitting the wrong line, which was exactly Meher's problem.

| Address | Meaning | Example |
|---|---|---|
| 5 | Line 5 only | `sed -n '5p' file` |
| 10,20 | Lines 10 to 20 | `sed -n '10,20p' app.log` |
| $ | The last line | `sed -n '$p' file` |
| /regex/ | Lines that match | `sed '/^#/d' nginx.conf` |
| /start/,/end/ | From the first match to the next end match | `sed -n '/19:40/,/19:50/p' app.log` |
| addr! | Every line except these | `sed '/^DB_/!d' app.conf` |

The commands you will use with addresses most often are `p` (print), `d` (delete), `a` (append a line after), `i` (insert a line before) and `c` (change the whole line).

```bash
sed -e '/^#/d' -e '/^$/d' /etc/orders/app.conf
sed '/^DB_HOST=/s/=.*/=localhost/' /etc/orders/app.conf
sed -E 's/^#?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
```

*Show a config without comments and blank lines, change a value only on the DB_HOST line, and set PermitRootLogin whether or not it was commented out.*

---

## 5. Editing Files In Place, Safely

`-i` writes the result back to the file. Give it a suffix, as in `-i.bak`, and GNU sed keeps a copy of the original first. There must be no space between `-i` and the suffix.

```bash
sudo sed -n -E 's/^#?PermitRootLogin.*/PermitRootLogin no/p' /etc/ssh/sshd_config
sudo sed -i.bak -E 's/^#?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
diff /etc/ssh/sshd_config.bak /etc/ssh/sshd_config
sudo sshd -t && sudo systemctl reload ssh
```

*Preview the change, apply it with a backup, compare, validate and reload. On Ubuntu the service is called ssh; on RHEL it is sshd.*

```plaintext
PermitRootLogin no
33c33
< #PermitRootLogin prohibit-password
---
> PermitRootLogin no
```

The first line is the preview: `-n` with the `p` flag prints only lines the substitution changed. The rest is the diff on an Ubuntu 24.04 server; your line number may differ. `sshd -t` prints nothing when the config is valid.

![Two rows of boxes. Top row, left to right: find the files, grep minus rl the exact pattern. Preview in yellow, sed minus n with the p flag. Edit with a backup in yellow, sed minus i dot bak. An arrow drops to the second row, left to right: check the diff, diff file dot bak against file. Validate the config, sshd minus t or nginx minus t. And a black box, reload the service and watch the logs.](../images/scripting-sed/1796026149370-839938950.png)

*The safe way to change config with sed on any server you care about.*

> **Note**
> 
> On a Mac, BSD sed needs `sed -i ''` for no backup, and GNU style `sed -i 's/a/b/'` fails with a confusing error. Test scripts on Linux, or install GNU sed with Homebrew as `gsed`.

---

## 6. Where DevOps Engineers Use sed

| Task | Command | Watch out for |
|---|---|---|
| Change a config value | `sed -i.bak '/^DB_PORT=/s/=.*/=5432/' app.conf` | Anchor with ^ so comments are not changed |
| Set an image tag in CI | `sed -i "s\|__TAG__\|$GIT_SHA\|" deploy.yaml` | Double quotes so the shell expands the variable |
| Strip comments for review | `sed -e '/^#/d' -e '/^$/d' nginx.conf` | Indented comments need `/^[[:space:]]*#/` |
| Cut a time window from a log | `sed -n '/19:40:/,/19:50:/p' app.log` | If the end never matches, it prints to the end of the file |
| Print one line of a big file | `sed -n '1200p;1200q' huge.log` | `q` stops reading early, which is much faster |

For templates with many variables, `envsubst` or a proper tool such as Helm or Kustomize is cleaner than a long chain of sed substitutions. sed stays perfect for one or two quick changes.

---

## 7. Meher's Migration, Replayed Properly

Here is how the cutover goes once Meher knows sed. Same 114 files, same 30 minute window.

1. **Find exactly what will change:** `grep -rnE '^DB_HOST=db1\.internal$' /etc/orders` lists only the main host lines, not the replica.
2. **Preview:** run the substitution with `-n` and `p` on one server and read every line it prints.
3. **Anchor the pattern:** `^DB_HOST=` at the start, an escaped dot, and `$` at the end, so `db10.internal` can never match.
4. **Edit with a dated backup:** `-i.bak.202611291930` keeps every original next to the new file.
5. **Diff and verify:** check the diff, restart the orders service and watch its logs for a successful database connection.
6. **Roll out:** run the same script on the other 37 servers through the team's Ansible job.

```bash
#!/usr/bin/env bash
set -euo pipefail

conf_dir="${1:-/etc/orders}"
old='db1\.internal'
new='orders-prod.c9xk2ab1cd3e.ap-south-1.rds.amazonaws.com'
stamp="$(date +%Y%m%d%H%M)"

grep -rlE "^DB_HOST=${old}$" "$conf_dir" | while read -r file; do
  sed -i."bak.${stamp}" -E "s/^DB_HOST=${old}$/DB_HOST=${new}/" "$file"
  echo "== ${file}"
  diff "${file}.bak.${stamp}" "$file" || true
done
```

*migrate-db-host.sh: changes only the exact DB_HOST line, keeps a dated backup and shows the diff. It passes shellcheck.*

```plaintext
== /etc/orders/app.conf
1c1
< DB_HOST=db1.internal
---
> DB_HOST=orders-prod.c9xk2ab1cd3e.ap-south-1.rds.amazonaws.com
```

*Output for one file on one server. The DB_REPLICA line and the comment that mention db1 are untouched.*

> 💡 **What changed**
> 
> The tool was the same. Meher's first command said "replace db1 anywhere". The second said "replace this exact value on this exact line, keep a copy, and show me". With sed, the address and the anchors matter more than the replacement.

---

## 8. Common Myths

**✅ Pros**

- Reality: sed only prints the edited text unless you pass -i.
- Reality: one well anchored sed line is often safer than manual edits in vim on 30 servers.
- Reality: sed has addresses, delete, insert, append and change, not just find and replace.
- Reality: GNU sed and BSD sed differ, so a script tested on a Mac can fail on a server.

**❌ Cons**

- Myth: running sed on a file always changes the file.
- Myth: sed is too risky to use on production config.
- Myth: sed can only do find and replace.
- Myth: sed works the same everywhere.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unanchored patterns like s/db1/new/ | db10 and comments change too | Anchor with ^ and $ and match the whole value |
| Using -i with no backup | No way back after a bad edit | Use -i.bak and check with diff |
| Forgetting the g flag | Only the first match on each line changes | Add g when every match should change |
| Leaving dots unescaped | A dot matches any character | Write \. for a real dot |
| Single quotes around $VAR | The literal text $VAR goes into the file | Use double quotes when a shell variable is needed |
| Running sed -i on a symlinked file | The link is replaced by a regular file | Use --follow-symlinks or edit the real path |

---

## 10. Interview Questions on This Topic

sed shows up as quick terminal tasks in DevOps interviews, often paired with grep and awk.

| Question | What a strong answer includes |
|---|---|
| Replace every foo with bar in a file | s/foo/bar/g, and -i.bak if the file itself must change |
| Print only lines 20 to 30 | sed -n '20,30p', and why -n is needed |
| Delete blank lines and comments | Two d commands with /^$/ and /^#/ addresses |
| What does -n do? | Turns off auto print so only p output appears |
| How do you change config safely? | Preview with -n and p, anchor the pattern, keep a backup, diff, validate, reload |
| sed versus awk? | sed edits text; awk reads columns and computes |

#### A weak answer and a strong one

> I use sed -i 's/old/new/g' to replace text in files.

> sed is a stream editor that applies commands line by line and prints to stdout unless you use -i. For a config change I first preview with sed -n and the p flag, anchor the pattern with ^ and $, edit with -i.bak, diff, then run the service's own validator such as nginx -t before reloading. I learned the anchoring part the hard way when an unanchored pattern turned db10 into a broken hostname.

The strong answer shows the candidate understands the default behaviour, has a safe process and has made a real mistake and learned from it.

---

## 11. Try This Today

About 20 minutes on WSL, a Linux VM or a free tier cloud instance.

- **Make a test config:** `printf 'DB_HOST=db1.internal\nDB_REPLICA=db10.internal\n# old db1 notes\n' > app.conf`
- **See the bad version:** run `sed 's/db1/new-db/g' app.conf` and notice all three lines change.
- **Do it properly:** write a substitution that changes only the DB_HOST line, preview it with `-n` and `p`, then apply it with `-i.bak` and `diff`.
- **Read a log window:** print the lines between two timestamps of `/var/log/syslog` with a `/start/,/end/` address.

---

## 12. Key Takeaways

- sed edits a stream of text line by line and prints to stdout unless you pass -i.
- s/pattern/replacement/flags covers most daily use; g, I and a number change which matches are replaced.
- Addresses such as line numbers, ranges and /regex/ decide which lines a command touches.
- Anchor patterns with ^ and $, escape dots, and keep a backup with -i.bak before editing real config.
- GNU sed on Linux and BSD sed on macOS differ, especially for -i.
- Next up is **cut**, which pulls out exact columns by character position or a single delimiter, the quickest tool when you need one field and nothing more.
