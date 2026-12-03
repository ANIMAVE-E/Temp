# sed

*Linux › Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-sed

Kavya worked on the infrastructure team of a logistics company in Chennai. Its shipment tracking service ran on 28 Linux servers spread across three warehouses, and each server had a config file at `/etc/tracker/app.conf` pointing to a database host called `db-old.internal`. That database was moving to Amazon RDS on Saturday night, and every config had to change.

The last time the team did something like this, two engineers edited the files by hand in vim. It took two and a half hours. On server 17 someone typed `tracker-db.prod.intenal`, the app could not reach the database, and the Ambattur warehouse could not scan parcels for 40 minutes while 1,600 shipments piled up at the dock. Kavya had one rule for Saturday: no human types a hostname 28 times.

![Map of this topic. A black header node reads sed and points into a dashed box of six parts. Substitution, with s/old/new/g. Addresses, with line numbers, ranges and regex. Insert, append and change, with the i, a, c and d commands. Editing in place, with -i.bak and preview first. sed in pipelines, such as image tags in YAML. Kavya's migration, 28 servers with no typos.](../images/linux-sed/1796022135809-625635604.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What sed Actually Is

> 💡 **In one line**
> 
> sed is a stream editor: it reads text line by line, applies editing commands such as find and replace or delete to each line, and writes the result out, either to the screen or back into the file when you use -i.

sed has been part of Unix since the 1970s, and every Linux server ships GNU sed; Ubuntu 24.04 has version 4.9. Where `grep` finds lines, sed changes them. You will use it to edit config files over SSH, inside Dockerfiles and shell scripts, and in CI pipelines that patch a value before a deploy.

By default sed never touches the original file. It prints the edited text and leaves the file alone. That makes it safe to experiment until the output is exactly right.

sed sits between two tools you will use next to it every day. Picking the right one saves time and avoids fragile one liners.

| Tool | Best at | Typical DevOps job |
|---|---|---|
| grep | Finding lines that match | Count 502s in an nginx log |
| sed | Changing text line by line | Swap a hostname in 28 config files |
| awk | Working with columns and doing maths | Sum response times per endpoint |
| yq or jq | Editing YAML or JSON by key | Change a nested Helm value safely |

A useful rule: if you can describe the change as "on these lines, replace this with that", sed is the right tool. If the change depends on columns or totals, reach for awk. If it depends on the structure of a document, use a structure aware tool.

---

## 2. Substitution, the Command You Will Use Most

Most real sed use is one command: `s/pattern/replacement/flags`. These examples use Kavya's config file.

```bash
cat /etc/tracker/app.conf
```

*The file on one of the tracking servers before the migration.*

```plaintext
[database]
host = db-old.internal
port = 3306
name = tracker
replica_host = db-old-replica.internal
```

```bash
sed 's/3306/3307/' /etc/tracker/app.conf
```

*Replace the first 3306 on each line. The output goes to the screen; the file is unchanged.*

```plaintext
[database]
host = db-old.internal
port = 3307
name = tracker
replica_host = db-old-replica.internal
```

| Form | What it does | Example |
|---|---|---|
| s/a/b/ | Replace the first match on each line | sed 's/http:/https:/' urls.txt |
| s/a/b/g | Replace every match on each line | sed 's/ /_/g' names.txt |
| s/a/b/2 | Replace only the second match | sed 's/,/;/2' data.csv |
| s/a/b/I | Ignore case (GNU sed) | sed 's/error/ERROR/I' app.log |
| s\|a\|b\| | Any delimiter, handy for paths | sed 's\|/usr/local\|/opt\|g' paths.txt |
| & in the replacement | The whole matched text | sed 's/[0-9]\+/[&]/' ids.txt |
| \1 with -E and ( ) | A captured group | sed -E 's/^([a-z_]+) = /\1=/' app.conf |

Remember that the pattern side is a regular expression. A dot means any character, so escape it with `\.` when you mean a real dot. That detail mattered on Saturday.

---

## 3. How sed Processes Text, and Addresses

![How sed works on each line, from top to bottom. sed reads one line into the pattern space. It asks whether the address matches, highlighted in yellow; no address means every line. If yes, it runs the commands, such as s, d, a, i and c. If no, it leaves the line alone and no command runs. Both paths end at print the pattern space, shown in black, unless -n was given or the line was deleted.](../images/linux-sed/1796022136722-670064756.png)

*sed never holds the whole file. It works one line at a time, which is why it is fast on huge files.*

An **address** in front of a command limits which lines it touches. Without one, the command runs on every line.

| Address | Selects | Example |
|---|---|---|
| 5 | Line 5 only | sed '5d' file |
| $ | The last line | sed -n '$p' file |
| 100,120 | Lines 100 to 120 | sed -n '100,120p' app.log |
| /regex/ | Lines that match | sed '/^#/d' nginx.conf |
| /start/,/end/ | From a matching line to the next match | sed -n '/BEGIN CERT/,/END CERT/p' bundle.pem |
| /regex/! | Lines that do not match | sed '/^port/!d' app.conf |

- **-n with p:** `-n` turns off automatic printing, and `p` prints only the selected lines. `sed -n '/ERROR/p'` behaves like grep.
- **d:** deletes the line from the output. `sed '/^#/d; /^$/d' nginx.conf` shows a config without comments and blank lines.
- **Several commands:** separate them with a semicolon, or use `-e` more than once.

---

## 4. Insert, Append and Change Lines

GNU sed accepts short one line forms of three more commands. Each one takes an address.

```bash
sed '/^port/i timeout = 30' /etc/tracker/app.conf
sed '/^\[database\]/a pool_size = 20' /etc/tracker/app.conf
sed '/^name/c name = tracker_prod' /etc/tracker/app.conf
```

*`i` inserts before the matching line, `a` appends after it and `c` replaces the whole line.*

A classic hardening step uses `s` with an anchored pattern to fix a setting whether or not it is commented out:

```bash
sudo sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
sudo sshd -t && sudo systemctl reload ssh
```

*`#\?` means an optional hash. `sshd -t` checks the config before the reload, so a mistake cannot lock you out.*

---

## 5. Editing Files In Place, Safely

`-i` writes the result back into the file. `-i.bak` does the same but first keeps the original as `app.conf.bak`. Kavya's first attempt was naive, so Kavya previewed it with `-n` and the `p` flag, which prints only the lines that changed.

```bash
sed -n 's/db-old/tracker-db.prod/p' /etc/tracker/app.conf
```

```plaintext
host = tracker-db.prod.internal
replica_host = tracker-db.prod-replica.internal
```

The replica line would have been broken. The pattern `db-old` also matched inside `db-old-replica`. A precise pattern, with the dot escaped, changes only the line it should:

```bash
sed -n 's/db-old\.internal/tracker-db.prod.internal/p' /etc/tracker/app.conf
sudo sed -i.bak 's/db-old\.internal/tracker-db.prod.internal/' /etc/tracker/app.conf
diff /etc/tracker/app.conf.bak /etc/tracker/app.conf
```

```plaintext
host = tracker-db.prod.internal
2c2
< host = db-old.internal
---
> host = tracker-db.prod.internal
```

> **Note**
> 
> On a Mac, sed is the BSD version, and -i requires a backup suffix argument. sed -i 's/a/b/' app.conf fails there with an error like "command a expects \ followed by text", because BSD sed takes the script as the suffix. Use sed -i '' on macOS, or test on a Linux box or container.

---

## 6. sed in CI/CD Pipelines

Pipelines often need to patch one value before a deploy, such as the image tag in a Kubernetes manifest. Here is the manifest Kavya's team keeps in Git:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracker-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: tracker-api
  template:
    metadata:
      labels:
        app: tracker-api
    spec:
      containers:
        - name: tracker-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/tracker-api:1.8.2
          ports:
            - containerPort: 8080
```

*k8s/deployment.yaml*

```bash
TAG=1.8.3
sed -i "s|\(image: .*/tracker-api:\).*|\1${TAG}|" k8s/deployment.yaml
grep 'image:' k8s/deployment.yaml
```

*The `|` delimiter avoids escaping every slash, `\1` keeps the registry path, and double quotes let the shell expand `${TAG}`.*

```plaintext
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/tracker-api:1.8.3
```

sed is fine for one well known line. For bigger changes to YAML or JSON, structure aware tools such as `yq`, `kustomize edit set image` or Helm values are safer, because sed knows nothing about indentation or keys.

---

## 7. Kavya's Migration, Replayed Properly

![Kavya's migration flow in two rows. First row: preview on a copy with sed -n and the p flag, highlighted in yellow, then apply with a backup using sed -i.bak, then verify the change with diff and grep -c. Second row: restart and check with systemctl is-active, highlighted in yellow, and finally 28 servers done in about 6 minutes, shown in black.](../images/linux-sed/1796022137358-627316912.png)

*Preview, apply with a backup, verify, then restart. The same four steps on every server.*

1. **Preview** the exact expression on one server with `sed -n '...p'` and confirm only the host line changes.
2. **List the servers** in `servers.txt`, one hostname per line.
3. **Run the script below,** which applies the same command everywhere with a backup.
4. **Stop on the first surprise:** `set -e` ends the run if any server shows zero matches after the edit.
5. **Keep the .bak files** until the new database has run cleanly for a week, so rollback is one `mv`.

```bash
#!/usr/bin/env bash
set -euo pipefail

while read -r host; do
  echo "== ${host}"
  ssh -n "$host" 'sudo sed -i.bak "s/db-old\.internal/tracker-db.prod.internal/" /etc/tracker/app.conf'
  ssh -n "$host" 'grep -c "tracker-db.prod.internal" /etc/tracker/app.conf'
  ssh -n "$host" 'sudo systemctl restart tracker && systemctl is-active tracker'
done < servers.txt
```

*migrate-db-host.sh: `ssh -n` stops ssh from eating the rest of servers.txt as its own input.*

```plaintext
== trk-amb-01
1
active
== trk-amb-02
1
active
== trk-svp-01
1
active
```

> 💡 **What changed**
> 
> The same edit, on the same 28 servers. But the hostname was typed once, checked once and applied by a machine. The whole migration took about six minutes, and the preview step caught the replica bug before it ever reached a server.

---

## 8. Common Myths

**✅ Pros**

- Reality: without -i, sed only prints; the file is untouched.
- Reality: s replaces only the first match on each line unless you add g.
- Reality: sed is a precise tool for one known line, and a poor one for structured YAML.
- Reality: GNU sed and macOS sed differ, especially -i.

**❌ Cons**

- Myth: running sed on a file always changes it.
- Myth: s/old/new/ replaces every match in the file.
- Myth: sed is the best way to edit any config format.
- Myth: a sed command that works on a Mac works the same on a server.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running -i without a preview | A wrong pattern silently edits many lines | Preview with -n and p, then -i.bak |
| Not escaping dots | db.old also matches dbXold | Write db\.old |
| Short, loose patterns | db-old also changed db-old-replica | Match the full value |
| Single quotes around ${VAR} | The literal text ${VAR} lands in the file | Use double quotes when you need expansion |
| Slashes in paths with s/// | Unreadable escaping or broken commands | Use another delimiter such as \| |
| Copying macOS sed -i '' | Fails or misbehaves on GNU sed | Write for GNU sed on servers |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Replace a word in a file in place? | sed -i 's/old/new/g' file, and -i.bak for a backup |
| Print lines 10 to 20 of a file? | sed -n '10,20p' file, and why -n is needed |
| Delete comments and blank lines? | sed '/^#/d; /^$/d' file |
| Replace text that contains slashes? | Use another delimiter, s\|/a\|/b\| |
| Why does sed -i fail on a Mac? | BSD sed needs a suffix argument, sed -i '' |
| When would you not use sed? | Structured YAML or JSON, where yq or kustomize is safer |

#### A weak answer and a strong one

> sed is used to replace text in files, like sed s/a/b/.

> sed is a stream editor that reads line by line, applies commands like s, d, a and c to the lines an address selects, and prints the result. It changes the file only with -i, so I preview with -n and the p flag first, then use -i.bak. I escape dots and match full values, because a loose pattern once would have broken our replica host. In pipelines I use it with a | delimiter to set an image tag, but for larger YAML changes I prefer yq or kustomize.

The strong answer explains how sed works, shows a safe habit and knows where sed stops being the right tool.

---

## 11. Try This Today

Free on WSL, a free tier Ubuntu instance or any Linux VM, in about 15 minutes.

- **Make a test file:** `cp /etc/ssh/sshd_config ~/sshd_test`.
- **Strip the noise:** `sed '/^#/d; /^$/d' ~/sshd_test` and compare with `wc -l ~/sshd_test`.
- **Preview a change:** `sed -n 's/^#\?PermitRootLogin.*/PermitRootLogin no/p' ~/sshd_test`.
- **Apply with a backup:** add `-i.bak`, then `diff ~/sshd_test.bak ~/sshd_test`.
- **Practise ranges:** `sed -n '1,5p' /etc/passwd` and `sed -n '$p' /etc/passwd`.

---

## 12. Key Takeaways

- sed reads text line by line and applies commands; it changes a file only with -i.
- s/old/new/g is the workhorse; add I for case, use | as the delimiter for paths and \1 for captured groups.
- Addresses such as 10,20 or /regex/ limit which lines a command touches; -n with p prints only what you select.
- Always preview, then use -i.bak, then verify with diff or grep.
- Escape dots, match full values and remember macOS sed behaves differently.
- Next up is **awk**, which treats each line as fields and columns, so you can filter, sum and reshape logs and reports.
