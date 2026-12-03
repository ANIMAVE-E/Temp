# Copy Files

*Ansible › Ad-Hoc Commands*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-copy-files

Saanvi was a DevOps engineer at a travel booking company in Chennai. The company was about to launch a 48 hour holiday sale at 10 AM on a Friday, with flights starting at 999 rupees. Bots had wrecked the last sale by scraping fares thousands of times a second, so the plan was simple: add a rate limit to the nginx config on all 24 web servers the night before.

Saanvi did it the way it had always been done. A small bash loop read IP addresses from `web-ips.txt`, used `scp` to copy the new `nginx.conf` to `/tmp`, then ran `sudo mv` and a reload. It finished in four minutes. At 10:06 AM the next day, four servers hit 100% CPU. They had been added three weeks earlier and were not in the text file, so they still had no rate limit, and the load balancer kept sending them a quarter of the traffic. In 25 minutes about 1,800 bookings failed with timeouts. There was no backup of the old config on the other 20 servers either, so nobody could quickly compare what had changed. That afternoon Saanvi rebuilt the whole process with one Ansible module.

![Map of this topic. At the top is a black header node, Copy Files, pointing to a dashed box with six parts in two rows. The copy module, from control node to hosts. Your first copy, with src, dest, owner and mode. Checksum decision, CHANGED only when different. Safety options, backup, validate and --diff. Folders and slashes, contents or the folder. And Saanvi's holiday sale, 24 servers with none missed.](../images/ansible-copy-files/1796032309611-731815499.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Copy Module Does

> 💡 **In one line**
> 
> The `ansible.builtin.copy` module pushes a file or folder from the Ansible control node to every matching host, sets its owner, group and mode, and only replaces it when the content is actually different.

The control node is the machine where you run `ansible`, usually your laptop, a bastion host or a CI runner. The managed hosts are the servers in your inventory. `copy` moves files in one direction: from the control node *to* the hosts. The opposite direction is a different module, `fetch`.

Unlike an `scp` loop, the host list comes from your inventory, so a server added last week is included automatically. And unlike the shell commands from the last topic, `copy` knows the current state of each host and reports CHANGED only when it really changed something.

---

## 2. Your First Copy, Step by Step

Saanvi keeps the new config in a `files` folder next to the inventory. Here is the file being pushed.

```plaintext
user www-data;
worker_processes auto;
pid /run/nginx.pid;
include /etc/nginx/modules-enabled/*.conf;

events {
    worker_connections 2048;
}

http {
    limit_req_zone $binary_remote_addr zone=booking:20m rate=10r/s;
    limit_req zone=booking burst=20 nodelay;
    limit_req_status 429;

    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    sendfile on;
    keepalive_timeout 65;

    access_log /var/log/nginx/access.log;
    error_log /var/log/nginx/error.log;

    include /etc/nginx/conf.d/*.conf;
    include /etc/nginx/sites-enabled/*;
}
```

*files/nginx.conf: the rate limit allows 10 requests a second per client IP, with a burst of 20, and returns 429 to anyone above it.*

First, a dry run. `--check` changes nothing, and `--diff` prints exactly what would change in each file.

```bash
ansible web -i inventory.ini -b -m copy \
  -a "src=files/nginx.conf dest=/etc/nginx/nginx.conf owner=root group=root mode=0644 backup=yes" \
  --check --diff
```

*-b because /etc/nginx belongs to root. Nothing is written in check mode.*

For one host the output looks like this. The *after* path is the file on the control node.

```plaintext
--- before: /etc/nginx/nginx.conf
+++ after: /home/saanvi/infra/files/nginx.conf
@@ -4,10 +4,13 @@
 include /etc/nginx/modules-enabled/*.conf;
 
 events {
-    worker_connections 768;
+    worker_connections 2048;
 }
 
 http {
+    limit_req_zone $binary_remote_addr zone=booking:20m rate=10r/s;
+    limit_req zone=booking burst=20 nodelay;
+    limit_req_status 429;
 
     include /etc/nginx/mime.types;
     default_type application/octet-stream;

web01 | CHANGED => {
    "changed": true
}
```

The diff looks right, so Saanvi runs the same command without `--check --diff`. On an Ubuntu 24.04 host the result looks like this, trimmed a little; your temp paths and timestamps will differ.

```plaintext
web01 | CHANGED => {
    "backup_file": "/etc/nginx/nginx.conf.48213.2026-11-28@21:41:07~",
    "changed": true,
    "checksum": "0e0a2af87641fb28378be1e731587894689f495b",
    "dest": "/etc/nginx/nginx.conf",
    "gid": 0,
    "group": "root",
    "md5sum": "04842dd2c2e0ae94d4a5bd270c6fe056",
    "mode": "0644",
    "owner": "root",
    "size": 575,
    "state": "file",
    "uid": 0
}
```

- **backup_file:** where the old config was saved, with a process ID and timestamp in the name.
- **checksum:** the SHA1 of the new file. It is identical on every host that got the same file.
- **owner, group, mode:** the final permissions, exactly as you asked.
- **size:** 575 bytes, the size of the local file.

---

## 3. How Copy Decides Whether to Change a File

Run the same command again and every host reports SUCCESS with `"changed": false`. Ansible did not blindly copy the file a second time.

![How the copy module decides, from top to bottom. The black start node computes the SHA1 of files/nginx.conf on the control node. Then on each host Ansible gets the SHA1 of the destination file. A yellow question asks: same checksum? If yes, it only fixes owner and mode, and the black result is SUCCESS with changed false. If no, it sends the file to a temp file, runs validate if set, shown in yellow as nginx -t -c tempfile, then backs up the old file and moves the new one in, ending in the black result CHANGED with changed true.](../images/ansible-copy-files/1796032310376-210907257.png)

*Copy compares content by checksum, not by name or timestamp.*

Two details matter here. The new file is first written to a temporary file and then moved into place, so nginx never reads a half written config. And if you set `validate`, the check runs against that temporary file; if it fails, the real file is never touched and the host shows FAILED.

```plaintext
web01 | SUCCESS => {
    "changed": false,
    "checksum": "0e0a2af87641fb28378be1e731587894689f495b",
    "dest": "/etc/nginx/nginx.conf",
    "gid": 0,
    "group": "root",
    "mode": "0644",
    "owner": "root",
    "path": "/etc/nginx/nginx.conf",
    "size": 575,
    "state": "file",
    "uid": 0
}
```

> **Note**
> 
> If only the permissions differ, copy fixes the owner, group or mode without sending the file again and reports CHANGED. So someone who ran `chmod 777` by hand gets corrected on the next run.

---

## 4. Options You Will Use Every Day

| Option | Example | What it does |
|---|---|---|
| src | src=files/nginx.conf | Local file or folder on the control node |
| dest | dest=/etc/nginx/nginx.conf | Full path on the host |
| owner, group | owner=root group=root | Who owns the file on the host |
| mode | mode=0644 or mode=u=rw,g=r,o=r | Permissions, always with a leading 0 or in symbolic form |
| backup | backup=yes | Keeps a timestamped copy of the old file |
| validate | validate='nginx -t -c %s' | Checks the new file before it replaces the old one |
| content | content='ok' | Writes this text instead of copying a file |
| remote_src | remote_src=yes | src is a path on the host, not on the control node |
| force | force=no | Only copies if dest does not exist yet |

#### Writing small files from a string

```bash
ansible web -i inventory.ini -b -m copy -a "content='sale-ready' dest=/var/www/html/health.txt mode=0644"
```

*Good for one line files like health checks or flags. Use files or templates for anything longer.*

#### Copying on the host itself

```bash
ansible web -i inventory.ini -b -m copy -a "src=/etc/nginx/nginx.conf dest=/root/nginx.conf.before-sale remote_src=yes"
```

*remote_src=yes makes a copy inside each server, nothing travels from the control node.*

---

## 5. Copying Folders: The Trailing Slash

For TLS certificates Saanvi copies a whole folder. One character decides where the files land.

![Effect of a trailing slash on src. The black start node is the local folder files/certs, which holds fullchain.pem. The yellow branch, src=files/certs/ with a trailing slash, copies the contents, so the file lands at /etc/ssl/booking/fullchain.pem. The grey branch, src=files/certs with no trailing slash, copies the folder itself, so the file lands at /etc/ssl/booking/certs/fullchain.pem.](../images/ansible-copy-files/1796032311181-848382275.png)

*Same rule as rsync: a trailing slash means the contents, no slash means the folder.*

```bash
ansible web -i inventory.ini -b -m copy -a "src=files/certs/ dest=/etc/ssl/booking/ owner=root group=root mode=0600"
```

*Contents of files/certs go straight into /etc/ssl/booking, and mode applies to every copied file.*

For a few small files copy is fine. For folders with thousands of files or many gigabytes, copy gets slow because it checks files one by one. That is the job of `ansible.posix.synchronize`, which uses rsync.

---

## 6. copy Compared With Similar Modules

| Module | Direction | Use it for |
|---|---|---|
| ansible.builtin.copy | Control node to host | Static files, small folders, one line content |
| ansible.builtin.template | Control node to host | Files that need variables, like a per host IP |
| ansible.builtin.fetch | Host to control node | Pulling logs or configs back for review |
| ansible.posix.synchronize | Either way, through rsync | Large folders and many files |
| ansible.builtin.get_url | Internet to host | Downloading a release or package onto the host |

> 💡 **Copy the file, not the commands**
> 
> An scp loop describes steps: send, move, reload. The copy module describes a result: this file, at this path, with these permissions, on every server in the group. Ansible works out the steps for each host and skips hosts that are already right.

---

## 7. Saanvi's Sale, Replayed Properly

For the next sale, Saanvi turned the ad hoc command into a short playbook and followed six steps.

1. **Trust the inventory:** `ansible web -i inventory.ini --list-hosts` shows all 24 servers, including the four new ones.
2. **Dry run:** run the playbook with `--check --diff` and read the diff for one host.
3. **Canary first:** run it with `--limit web01` and watch error rates for five minutes.
4. **Roll out:** run it on the whole group. `validate` blocks any broken config.
5. **Reload only where needed:** a handler reloads nginx only on hosts where the file changed.
6. **Prove it:** run again and confirm every host shows `changed=0`.

```yaml
- name: Push nginx config to booking web servers
  hosts: web
  become: true
  tasks:
    - name: Copy nginx.conf with a backup and a syntax check
      ansible.builtin.copy:
        src: files/nginx.conf
        dest: /etc/nginx/nginx.conf
        owner: root
        group: root
        mode: "0644"
        backup: true
        validate: nginx -t -c %s
      notify: Reload nginx

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*nginx.yml: mode is quoted so YAML keeps it as the string 0644.*

```bash
ansible-playbook -i inventory.ini nginx.yml --check --diff
ansible-playbook -i inventory.ini nginx.yml --limit web01
ansible-playbook -i inventory.ini nginx.yml
```

The last lines of the final run look like this; only the 23 hosts that still had the old file changed, because web01 was done in the canary step.

```plaintext
PLAY RECAP *********************************************************************
web01                      : ok=2    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
web02                      : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
...
web24                      : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

At 10 AM the sale opened. Bots started getting HTTP 429 within seconds, CPU stayed under 45% on all 24 servers, and not one booking failed because of load.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: copy compares checksums and leaves identical files alone.
- Reality: with validate, a broken config never replaces the working one.
- Reality: the inventory decides the hosts, so new servers are never forgotten.
- Reality: copy only goes from control node to host; fetch goes the other way.

**❌ Cons**

- Myth: copy sends the file again on every run, so it is slow and noisy.
- Myth: pushing a config always risks breaking the service.
- Myth: an scp loop over a list of IPs is just as good.
- Myth: copy can also pull files back from the servers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| mode: 644 without quotes in YAML | YAML reads a decimal number and the permissions come out wrong | Write mode: "0644" or u=rw,g=r,o=r |
| Forgetting -b for system paths | Permission denied writing to /etc | Add -b or become: true |
| Skipping --check --diff | You find out what changed after the outage | Dry run and read the diff first |
| No validate on service configs | A typo stops nginx on every server at once | Use validate='nginx -t -c %s' or similar |
| Wrong trailing slash on folders | Files land one level deeper than expected | Slash for contents, no slash for the folder |
| Using copy for files that differ per host | Same IP or hostname on every server | Use the template module |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does copy know whether to change a file? | Compares SHA1 checksums, fixes owner and mode separately, reports CHANGED only on a real change |
| copy vs template? | copy pushes static files; template renders Jinja2 variables per host |
| How do you push a config safely? | --check --diff, backup, validate, canary with --limit, handler to reload |
| What does remote_src do? | Treats src as a path on the host and copies within it |
| How do you get a file back from servers? | The fetch module, which saves it per host on the control node |

#### A weak answer and a strong one

> The copy module copies files to servers, like scp.

> copy pushes a file from the control node to every host in the group and compares SHA1 checksums, so it only reports CHANGED when the content or permissions differ. For configs I use backup=yes and validate, for example nginx -t -c %s, so a broken file never replaces a working one, then a handler reloads nginx only on hosts that changed. I dry run with --check --diff and do one canary host first.

The strong answer covers the checksum behaviour, the safety options and a real rollout pattern, which shows the candidate has used it on production.

---

## 11. Try This Today

Use your two lab VMs or free tier Ubuntu instances, with nginx installed through `sudo apt install -y nginx`. It takes about 25 minutes.

- **First copy:** push a small `motd` file to `/etc/motd` with `-b`, then log in and see it.
- **Run it twice:** the second run should say SUCCESS with `"changed": false`.
- **See a diff:** edit one line locally and run with `--check --diff`.
- **Break it safely:** add a typo to an nginx.conf copy, push it with `validate='nginx -t -c %s'` and confirm nginx is still running.
- **Folders:** copy a folder with and without a trailing slash and compare where the files land.

---

## 12. Key Takeaways

- copy pushes files from the control node to every host in the inventory group, so no server is forgotten.
- It compares SHA1 checksums and reports CHANGED only when content or permissions really differ.
- backup, validate and --check --diff make config pushes safe enough for a sale day.
- A trailing slash on src copies a folder's contents; without it the folder itself is copied.
- Use template for per host values, fetch to pull files back and synchronize for large folders.
- Next up is **Create Directories**, which shows how the file module creates folders with the right owner and permissions on many servers in one step.
