# wget

*Linux › Networking Basics on Linux*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-wget

Rekha was a platform engineer at an insurance tech company in Pune. Every Monday the analytics team needed a fresh orders database dump, a 6 GB file on an internal artifact server in AWS Mumbai. Rekha's routine was slow: download it in a browser over VPN, about 40 minutes, then `scp` it to the reporting server, another 35.

One Monday the VPN dropped at 91%. The browser threw away 5.4 GB and Rekha started again. Dashboards for 1,200 field agents showed stale numbers until lunch. A senior engineer asked a quiet question: why is the file travelling to your laptop at all? Both machines sit in the same AWS region, and the server can fetch it in about two minutes with a tool already installed. That tool is `wget`.

![Map of this topic. A black header node labelled wget points to six parts in a dashed box. What wget does, non interactive downloads. Many files at once, with the flags -i, -r, -np and -A. Your first downloads, with -O, -P, -q and -qO-. wget in scripts, exit codes and checksums. Resume and retry, with -c, --tries and -b. And wget vs curl plus interview questions.](../images/linux-wget/1796021913099-76799976.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What wget Is

> 💡 **In one line**
> 
> wget is a non interactive command line downloader that fetches files over HTTP, HTTPS and FTP, keeps going without a browser or a logged in user, and can resume, retry and download whole directory trees.

The name comes from *World Wide Web get*. Non interactive is the important word. wget needs no screen, no mouse and not even your SSH session. You give it a URL, it saves the file, and its exit code says whether that worked. That is why it shows up in scripts, cron jobs and Dockerfiles everywhere.

| Distribution | Installed by default? | How to install |
|---|---|---|
| Ubuntu 24.04 server | Yes, GNU Wget 1.21.x | sudo apt install wget |
| RHEL 9, Rocky, Alma | Often not on minimal installs | sudo dnf install wget |
| Alpine containers | A small BusyBox wget with fewer flags | apk add wget for the full GNU version |
| ubuntu and debian Docker images | No, neither wget nor curl | apt-get install wget ca-certificates |

---

## 2. Your First Downloads

The simplest form is just the URL. wget saves the file in the current folder using the last part of the URL as its name. The output below is from an Ubuntu 24.04 server in AWS Mumbai; your sizes and speeds will differ.

```bash
wget https://artifacts.internal.example.com/dumps/orders-2026-11-29.sql.gz
```

```plaintext
--2026-11-30 10:42:17--  https://artifacts.internal.example.com/dumps/orders-2026-11-29.sql.gz
Resolving artifacts.internal.example.com (artifacts.internal.example.com)... 10.20.4.15
Connecting to artifacts.internal.example.com (artifacts.internal.example.com)|10.20.4.15|:443... connected.
HTTP request sent, awaiting response... 200 OK
Length: 6442450944 (6.0G) [application/gzip]
Saving to: ‘orders-2026-11-29.sql.gz’

orders-2026-11-29.s 100%[===================>]   6.00G  48.2MB/s    in 2m 8s

2026-11-30 10:44:25 (48.0 MB/s) - ‘orders-2026-11-29.sql.gz’ saved [6442450944/6442450944]
```

The output tells the whole story: name resolved, connected on port 443, `200 OK`, 6 GB saved in 2 minutes 8 seconds. Rekha's old routine took 75 minutes.

#### Choosing the name and the folder

```bash
wget -O orders-latest.sql.gz https://artifacts.internal.example.com/dumps/orders-2026-11-29.sql.gz
wget -P /data/dumps https://artifacts.internal.example.com/dumps/orders-2026-11-29.sql.gz
```

*`-O` sets the output file name. `-P` sets the folder and keeps the original name.*

#### Printing to the screen instead of a file

```bash
wget -qO- https://checkip.amazonaws.com
```

*`-q` hides the progress output and `-O-` writes the body to standard output, so you can read it or pipe it.*

```plaintext
13.233.45.120
```

If the file already exists, wget saves the new one as `file.1`, then `file.2`. Cron jobs quietly fill disks this way. Use `-O` for a fixed name, or `-nc` to skip existing files.

| Flag | Long form | What it does |
|---|---|---|
| -O file | --output-document | Save under this name; -O- means standard output |
| -P dir | --directory-prefix | Save into this folder |
| -q | --quiet | No progress output |
| -c | --continue | Resume a partial download |
| -t N | --tries | Retry up to N times (default 20) |
| -T S | --timeout | Give up on a stalled read after S seconds |
| -b | --background | Run in the background, log to wget-log |
| -i file | --input-file | Download every URL listed in a file |
| -nc | --no-clobber | Do not download if the file already exists |

---

## 3. How a Download Works Under the Hood

Every line of wget output maps to a network step, which tells you where to look when a download fails.

![How one wget download works, in two rows. Top row from left to right: you run wget with an HTTPS URL. wget resolves the name, so the host becomes 10.20.4.15. It connects with TCP and TLS on port 443. Bottom row: wget sends an HTTP GET, adding a Range header when -c is used, highlighted in yellow. The server answers with 200, 206, 301 or 404. Finally the file is on disk along with an exit code, shown as the black outcome node.](../images/linux-wget/1796021914023-990429193.png)

*Name, connection, request, answer, file. When a download fails, the last line printed tells you which step broke.*

- **Resolving:** *unable to resolve host address* means DNS, not the server.
- **Connecting:** *Connection refused* or a hang points to a firewall, security group or a stopped service.
- **HTTP request sent:** the server is reachable; 403 is permissions, 404 is a wrong path.
- **Redirects:** wget follows `301` and `302` on its own, up to 20 hops; curl needs `-L`.

`-S` prints response headers and `--spider` checks a file exists without downloading it.

```bash
wget --spider -S https://artifacts.internal.example.com/dumps/orders-2026-11-30.sql.gz
echo $?
```

```plaintext
Spider mode enabled. Check if remote file exists.
--2026-11-30 10:50:02--  https://artifacts.internal.example.com/dumps/orders-2026-11-30.sql.gz
Resolving artifacts.internal.example.com (artifacts.internal.example.com)... 10.20.4.15
Connecting to artifacts.internal.example.com (artifacts.internal.example.com)|10.20.4.15|:443... connected.
HTTP request sent, awaiting response... 
  HTTP/1.1 404 Not Found
  Content-Type: text/html
  Content-Length: 153
Remote file does not exist -- broken link!!!
8
```

The exit code is `8`, which wget uses when the server sends an error response. Scripts can act on that number, as section 6 shows.

---

## 4. Resume, Retry and Run in the Background

Big downloads fail halfway for boring reasons: a VPN drop, a network blip, a closed SSH session. Three habits fix almost all of them.

#### Resume with -c

```bash
wget -c https://artifacts.internal.example.com/dumps/orders-2026-11-29.sql.gz
```

*Run the same command in the same folder. wget sees the partial file and asks the server only for the bytes that are missing.*

```plaintext
HTTP request sent, awaiting response... 206 Partial Content
Length: 6442450944 (6.0G), 644245094 (614M) remaining [application/gzip]
Saving to: ‘orders-2026-11-29.sql.gz’

orders-2026-11-29.s 100%[++++++++++++++++++=>]   6.00G  47.9MB/s    in 13s
```

The plus signs show the part that was already on disk. Only 614 MB travelled over the network this time.

![What happens when you resume. A download dies at 91 percent with 5.4 GB of 6 GB on disk. You run wget -c with the same URL in the same folder, highlighted in yellow. A yellow decision asks whether the server supports byte ranges. If yes, the server replies 206 Partial Content and only the last 600 MB comes, shown in black. If no, the server replies 200 OK and wget starts again from zero.](../images/linux-wget/1796021914959-531647252.png)

*Resume only works when the server honours the HTTP Range header. Most file servers, S3 and CDNs do.*

#### Retry with --tries and friends

```bash
wget --tries=5 --waitretry=10 --timeout=30 --retry-connrefused \
  https://artifacts.internal.example.com/dumps/orders-2026-11-29.sql.gz
```

*Try up to 5 times, wait up to 10 seconds between tries, give up on a stalled read after 30 seconds, and treat connection refused as worth retrying.*

wget already retries 20 times by default, but it treats a refused connection as fatal and waits a long time on a stalled read. Scripts want fewer, faster retries.

#### Keep going after you log out

```bash
wget -b -c https://artifacts.internal.example.com/dumps/orders-2026-11-29.sql.gz
tail -f wget-log
```

*`-b` sends wget to the background straight away and writes its progress to `wget-log`.*

```plaintext
Continuing in background, pid 48213.
Output will be written to ‘wget-log’.
```

Close the SSH session and the download carries on. `--limit-rate=20m` caps speed at 20 MB per second so a busy server is not starved.

---

## 5. Downloading Many Files at Once

Sometimes you need twenty files, not one.

#### A list of URLs

```bash
cat urls.txt
wget -nv -c -P /data/dumps -i urls.txt
```

```plaintext
https://artifacts.internal.example.com/dumps/orders-2026-11-29.sql.gz
https://artifacts.internal.example.com/dumps/claims-2026-11-29.sql.gz
https://artifacts.internal.example.com/dumps/agents-2026-11-29.sql.gz
2026-11-30 11:02:11 URL:https://artifacts.internal.example.com/dumps/orders-2026-11-29.sql.gz [6442450944/6442450944] -> "/data/dumps/orders-2026-11-29.sql.gz" [1]
2026-11-30 11:02:40 URL:https://artifacts.internal.example.com/dumps/claims-2026-11-29.sql.gz [1288490188/1288490188] -> "/data/dumps/claims-2026-11-29.sql.gz" [1]
2026-11-30 11:02:43 URL:https://artifacts.internal.example.com/dumps/agents-2026-11-29.sql.gz [94371840/94371840] -> "/data/dumps/agents-2026-11-29.sql.gz" [1]
```

#### A whole directory, recursively

```bash
wget -r -np -nH --cut-dirs=2 -A '*.rpm' https://mirror.example.com/repo/el9/x86_64/
```

*Download every .rpm under that folder without climbing to parent folders.*

- **-r:** recursive, following links five levels deep by default (change with `-l`).
- **-np:** no parent. Never climb above the starting folder.
- **-nH and --cut-dirs=2:** drop the host name and two path parts for a clean local folder.
- **-A and -R:** accept or reject patterns such as `'*.rpm'`.
- **-m:** mirror, short for `-r -N -l inf --no-remove-listing`.

> **Note**
> 
> Recursive wget respects `robots.txt` and can load a server heavily. Mirror only what you are allowed to, and add `--wait=1`.

---

## 6. wget in Scripts

Rekha's final fix was a small script run by cron every Monday at 6 AM. It downloads on the reporting server, resumes a dead run and checks the file.

```bash
#!/usr/bin/env bash
set -euo pipefail

BASE="https://artifacts.internal.example.com/dumps"
FILE="orders-$(date -d yesterday +%F).sql.gz"
DEST="/data/dumps"

mkdir -p "$DEST"
cd "$DEST"

wget --quiet --continue --tries=5 --waitretry=10 --timeout=30 \
  --retry-connrefused "$BASE/$FILE"

wget --quiet -O "$FILE.sha256" "$BASE/$FILE.sha256"
sha256sum -c "$FILE.sha256"

echo "dump ready: $DEST/$FILE"
```

*fetch-dump.sh. `set -e` stops the script the moment wget or the checksum fails.*

```plaintext
orders-2026-11-29.sql.gz: OK
dump ready: /data/dumps/orders-2026-11-29.sql.gz
```

The script relies on wget's exit codes, which name the kind of failure without any log reading.

| Exit code | Meaning | Typical cause |
|---|---|---|
| 0 | Success | File saved |
| 1 | Generic error | Something not covered below |
| 3 | File I/O error | Disk full or no write permission |
| 4 | Network failure | DNS failed, connection refused, timeout |
| 5 | SSL verification failure | Expired or self signed certificate |
| 6 | Authentication failure | Wrong user or password |
| 8 | Server error response | 404, 403, 500 from the server |

#### Headers and secrets

```bash
wget --header="Authorization: Bearer $ARTIFACT_TOKEN" -O app-2.4.1.tar.gz \
  https://artifacts.internal.example.com/releases/app-2.4.1.tar.gz
```

*Send a custom header. Keep the token in an environment variable, never typed into the script itself.*

For basic auth, prefer `--ask-password` or a `~/.netrc` file with `chmod 600`. A `--password=` flag shows up in `ps` and shell history.

> 💡 **Why this matters**
> 
> A download is not done when wget exits. It is done when the exit code is 0 and the checksum matches. Two lines in a script, set -e and sha256sum -c, turn a hopeful download into a verified one.

---

## 7. wget vs curl

You met curl in the previous topic. Both talk HTTP, but their strengths differ.

|  | wget | curl |
|---|---|---|
| Main job | Download files to disk | Transfer data, talk to APIs |
| Default output | Saves to a file | Prints to standard output |
| Redirects | Followed by default | Needs -L |
| Resume | -c | -C - |
| Recursive download | Yes, -r and -m | No |
| Retries | On by default (20 tries) | Off unless you add --retry |
| HTTP methods and APIs | Basic support | Full support, JSON, forms, uploads |

Rule of thumb: wget when the goal is a file on disk, especially big ones or many. curl when you test an endpoint, send JSON or read headers.

---

## 8. Rekha's Download, Done Properly

Here is the Monday job once Rekha moved it to the server.

1. **Check before fetching:** `wget --spider` confirms yesterday's dump exists, so a missing file fails fast with exit code 8.
2. **Fetch on the server:** the file comes straight from the artifact server at about 48 MB per second.
3. **Survive failures:** `-c`, `--tries=5` and `--timeout=30` mean a blip costs seconds, not a morning.
4. **Verify:** `sha256sum -c` proves the 6 GB file is complete and unchanged.
5. **Automate:** a cron entry runs `fetch-dump.sh` every Monday at 6 AM and logs to `/var/log/fetch-dump.log`.
6. **Alert:** a non zero exit posts the code to the team Slack channel.

The 75 minute ritual became a 2 minute job. The 1,200 field agents have fresh dashboards by 7 AM, every week.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: wget can resume a partial file with -c, as long as the server supports byte ranges.
- Reality: wget and curl overlap, but wget is better at big files, retries and recursive downloads.
- Reality: a finished download still needs a checksum before you trust it.
- Reality: wget keeps working after logout when you use -b or run it from cron or systemd.

**❌ Cons**

- Myth: a failed download always has to start again from zero.
- Myth: curl has replaced wget, so wget is not worth learning.
- Myth: if wget printed saved, the file is correct.
- Myth: closing the terminal always kills the download.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using --no-check-certificate to silence errors | You accept any certificate, including an attacker's | Fix the CA bundle or pass --ca-certificate |
| Running the same cron download daily without -O | Disk fills with file.1, file.2, file.3 | Use -O with a fixed name, or -nc |
| Recursive download without -np | wget climbs up and downloads the whole site | Always add -np and an -A pattern |
| Putting passwords in the command line | They appear in ps and shell history | Use --ask-password, .netrc or an env variable |
| Ignoring the exit code | Broken files flow into the next step | Use set -e and check $? in scripts |

---

## 10. Interview Questions on This Topic

wget comes up in Linux rounds and in scenario questions about scripts and flaky networks.

| Question | What a strong answer includes |
|---|---|
| How do you resume a broken download? | wget -c, the Range header, 206 Partial Content, and the server needing range support |
| wget or curl, which and why? | wget for files, retries and recursion; curl for APIs, methods and headers |
| How do you check a URL without downloading? | wget --spider, plus -S for headers and the exit code |
| How do you make a download safe in a script? | set -e, --tries, --timeout, exit codes, sha256sum -c |
| Why avoid --no-check-certificate? | It disables TLS verification and opens the door to tampering |

#### A weak answer and a strong one

> wget is used to download files from the internet. You just give it the link.

> wget is a non interactive downloader, so it works in scripts, cron and Dockerfiles without a user. For big files I use -c to resume through the HTTP Range header, --tries and --timeout for flaky networks, and -b when the SSH session might drop. I check the exit code and a sha256 checksum before using the file. At my last job I moved a 6 GB weekly dump from a laptop and scp routine to a wget script on the server and cut it from 75 minutes to about 2.

The strong answer explains how resume works, mentions verification and ends with a real number.

---

## 11. Try This Today

Free, about 15 minutes, on any Linux machine, WSL or a free tier instance.

- **Download and verify:** fetch `https://nodejs.org/dist/v22.11.0/node-v22.11.0-linux-x64.tar.xz` and `SHASUMS256.txt` from the same folder, then run `sha256sum -c --ignore-missing SHASUMS256.txt`.
- **Break and resume:** start the download again into a new folder, press Ctrl+C halfway, then run the same command with `-c` and look for *206 Partial Content*.
- **Read exit codes:** run `wget --spider https://nodejs.org/dist/not-a-file` and then `echo $?`. You should see 8.
- **Go background:** use `-b`, log out, log in and read `wget-log`.

---

## 12. Key Takeaways

- wget is a non interactive downloader, ideal for servers, scripts, cron and Dockerfiles.
- -O names the file, -P picks the folder, and -qO- prints the body to the screen.
- -c resumes using byte ranges; --tries, --timeout and --retry-connrefused make scripts survive flaky networks.
- -i downloads a list of URLs, and -r with -np downloads a folder without wandering off.
- Trust a download only when the exit code is 0 and the checksum matches.
- Next up is **/etc/hosts**, which shows how Linux maps names to IP addresses before it ever asks DNS, and why that file can quietly break production.
