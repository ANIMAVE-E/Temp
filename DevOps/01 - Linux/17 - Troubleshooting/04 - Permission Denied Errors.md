# Permission Denied Errors

*Linux › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-permission-denied-errors

Ira ran the platform team at a logistics company in Hyderabad. Every delivery partner app uploaded a proof of delivery photo when a parcel was handed over, about 9,000 photos an hour at peak. One Tuesday morning the team moved those photos to a new 500 GB EBS volume mounted at `/data` on the two RHEL 9 app servers. At 10:05 AM uploads started failing. The partner app showed a spinner, and support got 140 calls in twenty minutes from riders who could not close orders.

A teammate found `Permission denied` in the logs and ran `sudo chmod -R 777 /data/uploads`. Uploads started working again. Then the operations dashboard, which shows the photos through nginx, started returning 403 for every image, even though every file was now open to everyone. About 9,000 orders sat without visible proof for 50 minutes. Ira had to work out why a world writable folder was still denied, and undo the 777 before the security team noticed.

![Map of this topic. A black header node reads Permission Denied Errors and points to six parts. Who is asking, user, group and service. SELinux and AppArmor, when bits look fine. Walk the path, namei -l on every folder. Fix it properly, least access, not 777. Read the message, EACCES, EPERM and EROFS. Interview questions, what they really ask.](../images/linux-permission-denied-errors/1796022686071-417201279.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Permission Denied Really Means

> 💡 **In one line**
> 
> Permission denied means the kernel refused one specific action, such as open, write or execute, by one specific user on one specific path, and your job is to find which of its checks said no.

Behind the message is the error code **EACCES**, number 13. Python prints it as `[Errno 13] Permission denied`, nginx prints `(13: Permission denied)`, and bash prints `Permission denied`. They are all the same kernel answer.

The key word is *specific*. A file can be readable by you and not by the nginx user. A folder can allow reading but not creating files. The same path can pass the classic permission bits and still be blocked by SELinux. Good troubleshooting means answering three questions in order: who is asking, what are they trying to do, and which check failed.

![The checks Linux runs for one file access, in two rows read left to right. A black node, process asks to open, write or execute. Then every parent folder needs the x bit to pass through. Then owner, group or other, where the first match decides, in yellow. Then ACL entries, if the file has any. Then SELinux or AppArmor, checked even for root, in yellow. Then mount options, read only or noexec. At the bottom a black node, allowed, with the note that any failure means denied.](../images/linux-permission-denied-errors/1796022686859-786096192.png)

*Every check must pass. Root skips the permission bits, but not SELinux, read only mounts or noexec.*

---

## 2. Step 1: Find Out Who Is Asking

Most wasted time in a permission incident comes from testing as the wrong user. You run `cat` as root, it works, and you decide the file is fine. But the app does not run as root. Find the real user first.

```bash
ps -o user,group,pid,cmd -C gunicorn | head -3
systemctl show podapi -p User -p Group -p UMask
id app
```

*Find the user a process runs as, what its systemd unit sets, and which groups that user belongs to.*

```plaintext
USER     GROUP        PID CMD
app      app         1874 /opt/podapi/venv/bin/python3 /opt/podapi/venv/bin/gunicorn podapi.wsgi
app      app         1879 /opt/podapi/venv/bin/python3 /opt/podapi/venv/bin/gunicorn podapi.wsgi
User=app
Group=app
UMask=0022
uid=1001(app) gid=1001(app) groups=1001(app)
```

Then repeat the failing action as that exact user with `sudo -u`. If the error appears, you have reproduced it and can test every fix in seconds.

```bash
sudo -u app touch /data/uploads/pod/test.jpg
sudo -u nginx head -c 1 /data/uploads/pod/AWB1187342.jpg
```

*The first output is from before any fix. The second is from after the teammate's 777, when uploads worked again but the dashboard did not.*

```plaintext
touch: cannot touch '/data/uploads/pod/test.jpg': Permission denied
head: cannot open '/data/uploads/pod/AWB1187342.jpg' for reading: Permission denied
```

> **Note**
> 
> Group changes apply only to new logins and newly started processes. If you add a user to a group, restart the service or the old process keeps its old group list.

---

## 3. Step 2: Walk the Whole Path With namei

`ls -l` on the file alone is the classic trap. To reach `/data/uploads/pod/x.jpg`, a process needs the **x** bit on `/`, `/data`, `/data/uploads` and `/data/uploads/pod`. To create a file it needs **w** and **x** on the folder that will hold it. `namei -l` prints every step at once.

```bash
namei -l /data/uploads/pod
```

```plaintext
f: /data/uploads/pod
dr-xr-xr-x root root /
drwxr-xr-x root root data
drwxr-xr-x root root uploads
drwxr-xr-x root root pod
```

There is the first problem. Someone created the folders with `sudo mkdir -p`, so they belong to root with mode 755. The `app` user falls into *other*, which has `r-x` and no `w`. Uploads cannot be created. The mount point of a freshly formatted volume is always owned by root, so this happens on almost every disk migration.

A small helper script saves time on every incident like this. It walks the path, tries a real read as the given user and shows the SELinux mode:

```bash
#!/usr/bin/env bash
set -euo pipefail

user="${1:?usage: perm-check.sh USER PATH}"
target="${2:?usage: perm-check.sh USER PATH}"

namei -l "$target"
id "$user"

if sudo -u "$user" head -c 1 -- "$target" >/dev/null 2>&1; then
  echo "OK: $user can read $target"
else
  echo "DENIED: $user cannot read $target"
fi

if command -v getenforce >/dev/null 2>&1; then
  echo "SELinux mode: $(getenforce)"
fi
```

*perm-check.sh. Run it as `sudo ./perm-check.sh nginx /data/uploads/pod/AWB1187342.jpg`.*

---

## 4. Step 3: Read the Error Message Carefully

Not every refusal is EACCES. The exact wording tells you which check failed, and each one has a different first command.

| Message | What it usually means | First thing to check |
|---|---|---|
| Permission denied (EACCES) | Missing r, w or x on the file or a parent folder, or a SELinux denial | namei -l, then ls -Z |
| Operation not permitted (EPERM) | Action needs ownership or a capability, or the file is immutable | ls -l owner, lsattr for the i flag |
| Read-only file system (EROFS) | Mount is ro, or the kernel remounted it after disk errors | findmnt /data, dmesg |
| ./deploy.sh: Permission denied | Script has no x bit, or the mount has noexec | ls -l, findmnt -o OPTIONS |
| Permission denied (publickey) | SSH server did not accept any of your keys | ssh -v, ~/.ssh is 700, authorized_keys is 600 |
| permission denied while trying to connect to the Docker daemon socket | User cannot open /var/run/docker.sock | id, then ls -l /var/run/docker.sock |

Two cases surprise people. Root gets *Operation not permitted* when deleting a file marked immutable with `chattr +i`, and root gets *Permission denied* when running a script from a partition mounted with `noexec`. Root skips the permission bits, not every check.

---

## 5. Step 4: When the Bits Look Right

After the teammate's `chmod -R 777`, the bits were wide open and nginx still failed. When classic permissions look fine, check ACLs and the mandatory access control layer: **SELinux** on RHEL, Rocky, Alma and Fedora, or **AppArmor** on Ubuntu and Debian.

```bash
getenforce
ls -Zd /data/uploads /usr/share/nginx/html
sudo ausearch -m avc -ts recent | tail -1
```

*`ls -Z` shows the SELinux label. `ausearch -m avc` shows recent denials from the audit log.*

```plaintext
Enforcing
      unconfined_u:object_r:default_t:s0 /data/uploads
system_u:object_r:httpd_sys_content_t:s0 /usr/share/nginx/html
type=AVC msg=audit(1795841062.412:1893): avc:  denied  { read } for  pid=2231 comm="nginx" name="AWB1187342.jpg" dev="nvme1n1" ino=1311 scontext=system_u:system_r:httpd_t:s0 tcontext=unconfined_u:object_r:default_t:s0 tclass=file permissive=0
```

Read the AVC line like a sentence: the process `nginx`, running in the domain `httpd_t`, was denied `read` on a file labelled `default_t`. Web servers may read `httpd_sys_content_t` files, and new folders created outside the standard paths get `default_t`. No chmod can fix a label.

```bash
sudo semanage fcontext -a -t httpd_sys_content_t "/data/uploads(/.*)?"
sudo restorecon -Rv /data/uploads
```

*Add a permanent labelling rule, then apply it. `chcon` would also work but is lost on the next relabel.*

```plaintext
Relabeled /data/uploads from unconfined_u:object_r:default_t:s0 to unconfined_u:object_r:httpd_sys_content_t:s0
Relabeled /data/uploads/pod from unconfined_u:object_r:default_t:s0 to unconfined_u:object_r:httpd_sys_content_t:s0
```

On Ubuntu, AppArmor denials appear in the kernel log as lines containing `apparmor="DENIED"`, which you can find with `journalctl -k | grep DENIED`, and `sudo aa-status` lists the confined programs. For ACLs on any distribution, `getfacl` shows extra entries and the mask; a plus sign at the end of the mode in `ls -l` tells you an ACL exists.

> 💡 **Never switch SELinux off to fix this**
> 
> Running setenforce 0 makes the error vanish and hides the real cause. The fix is almost always one correct label or one boolean, and the AVC line tells you exactly which.

---

## 6. Fixing It Properly

![Triage flow for a permission denied error from top to bottom. A black node, permission denied in a log or terminal. Then who is asking, using id, ps and User= in the unit. Then namei -l the path, every folder and the file, in yellow. From there two branches side by side. Bits or owner wrong, fix with chown, chmod or setfacl. Bits look right, check ls -Z and the AVC log, in yellow. Both lead to a black node: smallest change, then test as that user.](../images/linux-permission-denied-errors/1796022687500-503508107.png)

*Find the failing check first, then make the smallest change that satisfies it.*

The right fix gives the writer write access, the reader read access, and nobody else anything. Here the app writes photos and nginx reads them. A shared group with the setgid bit on folders does exactly that.

```bash
sudo chown -R app:nginx /data/uploads
sudo find /data/uploads -type d -exec chmod 2750 {} +
sudo find /data/uploads -type f -exec chmod 0640 {} +
namei -l /data/uploads/pod/AWB1187342.jpg
```

*Owner app can write, group nginx can read, others get nothing. The 2 in 2750 is setgid, so new files inherit the nginx group.*

```plaintext
f: /data/uploads/pod/AWB1187342.jpg
dr-xr-xr-x root  root  /
drwxr-xr-x root  root  data
drwxr-s--- app   nginx uploads
drwxr-s--- app   nginx pod
-rw-r----- app   nginx AWB1187342.jpg
```

New files must keep that shape too. With the default umask of 0022, new photos would be created as 644, readable by every user. Setting `UMask=0027` in the unit makes them 640.

```plaintext
[Service]
UMask=0027
```

*Added with `sudo systemctl edit podapi`, followed by `sudo systemctl restart podapi`.*

| Fix | Use it when | Avoid it when |
|---|---|---|
| chown | The wrong user or group owns the path | Several unrelated services need access |
| chmod with a shared group | One writer and one reader | You are tempted to use 777 |
| setfacl | Several users need different access | Plain owner and group already fit |
| semanage fcontext and restorecon | SELinux label is wrong | You have not read the AVC line yet |
| Adding a user to a group | A person or service needs a shared resource | The group grants far more than needed, like docker |

---

## 7. Ira's Incident, Replayed Properly

1. **Who is asking:** `ps` shows uploads come from gunicorn as `app`, and the dashboard reads through nginx as `nginx`.
2. **Reproduce:** `sudo -u app touch` and `sudo -u nginx head` both fail.
3. **Walk the path:** `namei -l` shows root owned folders with mode 755, so `app` cannot write.
4. **Explain the 403:** after the 777, `ausearch -m avc` shows nginx denied by SELinux on `default_t` files.
5. **Fix the bits:** owner `app`, group `nginx`, folders 2750, files 640, `UMask=0027`.
6. **Fix the label:** `semanage fcontext` plus `restorecon -Rv` gives the folder `httpd_sys_content_t`.
7. **Verify and prevent:** `perm-check.sh` passes for both users, and the steps go into the Ansible role for new volumes.

Photos showed up on the dashboard within a minute of the relabel. The 777 was gone, and the next disk migration a month later took ten minutes with no incident.

---

## 8. Common Myths

**✅ Pros**

- Reality: 777 removes the owner and group checks but leaves SELinux, mounts and parent folders untouched.
- Reality: root bypasses permission bits, but not SELinux, noexec, read only mounts or immutable files.
- Reality: a readable file is useless if any parent folder lacks the x bit.
- Reality: SELinux denials are logged with the exact process, label and action to fix.

**❌ Cons**

- Myth: chmod 777 fixes every permission denied error.
- Myth: if root can do it, permissions are not the problem.
- Myth: checking the file with ls -l is enough.
- Myth: SELinux is random, so the safe move is to disable it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Testing as root | Everything works for you and fails for the app | Reproduce with sudo -u as the service user |
| Running chmod -R 777 | Any user can change or plant files, and SELinux still blocks | Grant one writer and one reader through a group |
| Checking only the file | A parent folder without x blocks the whole path | Use namei -l on the full path |
| Using chcon for a permanent fix | The label resets on the next relabel | Use semanage fcontext, then restorecon |
| Not restarting after a group change | The running process keeps its old groups | Restart the service, or log in again |

---

## 10. Interview Questions on This Topic

Interviewers love this topic because a good answer shows a method instead of a list of commands.

| Question | What a strong answer includes |
|---|---|
| A service gets Permission denied on a file. How do you debug it? | Find the service user, reproduce with sudo -u, namei -l, then SELinux or AppArmor |
| Why can a 777 file still be unreadable? | Parent folder x bits, SELinux labels, AppArmor profiles, mount options |
| EACCES vs EPERM? | Missing permission versus an action that needs ownership or a capability |
| Can root be denied? | Yes, by SELinux, noexec, read only mounts and the immutable flag |
| How do you fix a SELinux denial properly? | Read the AVC line, semanage fcontext and restorecon, or a boolean, never setenforce 0 |

#### A weak answer and a strong one

> I would check the file permissions with ls -l and give it 777 or run the service as root so it has access.

> First I find which user the process runs as and reproduce the error with sudo -u. Then namei -l shows every folder on the path, because a missing x on any parent blocks access. If the bits are fine I check ls -Z and ausearch -m avc on RHEL, or the AppArmor log on Ubuntu. I fix it with the smallest change, usually a shared group with setgid folders or a semanage fcontext rule, and never 777.

The strong answer has an order, names the hidden checks and ends with least privilege. That is what separates someone who has fixed this at 10 AM in production from someone who has only read about it.

---

## 11. Try This Today

Recreate both of Ira's problems on a free Rocky Linux or Alma Linux VM, or a free tier RHEL compatible instance, where SELinux is enforcing by default. Allow about 30 minutes.

- **Set up:** `sudo dnf install -y nginx`, then `sudo mkdir -p /data/site` and put an `index.html` in it.
- **Point nginx at it:** set `root /data/site;` in the server block, then `sudo systemctl restart nginx` and run `curl -I localhost`. Expect a 403.
- **Investigate:** run `namei -l /data/site/index.html`, `ls -Zd /data/site` and `sudo ausearch -m avc -ts recent`.
- **Fix it properly:** apply `semanage fcontext` and `restorecon -Rv`, then check that `curl -I localhost` returns 200.
- **Bonus:** remove the x bit from `/data` for others and watch which check fails now.

---

## 12. Key Takeaways

- Permission denied is one action by one user on one path; find all three before changing anything.
- Reproduce as the real service user with sudo -u, never only as root.
- namei -l checks every folder on the path, where most hidden x bit problems live.
- The exact message, EACCES, EPERM or EROFS, points to a different check.
- When the bits look right, read ls -Z and the AVC log, or the AppArmor log on Ubuntu.
- Fix with least access: a shared group, setgid folders, a umask and correct labels, never 777.
- Next up is **Service Won't Start**, which walks through reading systemctl status and the journal to find why a unit fails the moment it starts.
