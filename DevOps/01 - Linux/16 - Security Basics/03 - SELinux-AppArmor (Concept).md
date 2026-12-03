# SELinux/AppArmor (Concept)

*Linux › Security Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-selinuxapparmor-concept

Navya was a Linux administrator at an IT services company in Chennai, looking after forty RHEL 9 servers that ran a private bank's customer portal. One Thursday the team moved the portal's static files from `/usr/share/nginx/html` to a new 200 GB volume mounted at `/data/www`. The copy finished at 10:40 PM. At 10:41 every page on all three web servers returned 403 Forbidden.

The permissions looked perfect. The files were owned by nginx, folders were 755, and `sudo -u nginx cat` worked from the shell. After twenty minutes of panic, a senior colleague said, "Just run `setenforce 0`, SELinux always does this." The site came back instantly. Six weeks later the bank's quarterly security audit found SELinux permissive or disabled on 14 of the 40 servers, every one of them "fixed" the same way. The audit report gave the team 30 days to turn it back on without breaking anything.

![Map of this topic. A black header node reads SELinux/AppArmor (Concept) and points to six parts in two rows. First row: Mandatory access control, rules even root obeys. SELinux labels, types, modes and booleans. AppArmor profiles, rules by file path. Second row: Reading denials, AVC and DENIED logs. Containers, Docker, Podman and Kubernetes. Interview questions, what they really ask.](../images/linux-selinuxapparmor-concept/1796022728279-316168716.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Mandatory Access Control Means

> 💡 **In one line**
> 
> SELinux and AppArmor are Linux Security Modules that add mandatory access control: a system wide policy, set by the administrator, that decides what each program may touch, and that a program cannot override even when it runs as root.

Normal Linux permissions are **discretionary access control** (DAC). The owner of a file decides who can read it, and root can do anything. That is fine until a process is hijacked. If an attacker takes over nginx through a bug, they get every file nginx's user can read, and if the process runs as root, they get the whole machine.

**Mandatory access control** (MAC) adds a second, independent check. The policy says, for example, "the web server may read web content and connect to web ports, nothing else". A hijacked nginx still cannot read `/etc/shadow` or start a shell that reads home folders, because the policy was never written to allow it.

---

## 2. Where the Check Happens

Both tools plug into the same place in the kernel, called the Linux Security Module (LSM) framework. The normal permission check runs first. Only if it passes does the kernel ask the security module.

![Flow of one file access in two rows. First row: nginx reads a web file. The normal DAC check looks at the rwx bits. Then the LSM hook in the kernel asks the security module, SELinux or AppArmor, highlighted in yellow. Second row: the policy decides whether this access is allowed, also yellow. Finally the kernel allows it, or denies it and logs, returning EACCES plus an audit record, shown in black.](../images/linux-selinuxapparmor-concept/1796022729002-557056476.png)

*A file can pass the rwx check and still be refused by the security module.*

That is exactly what hit Navya. DAC said yes. SELinux said no, and the kernel returned the same "permission denied" error to nginx, which turned it into a 403. The only difference was one line in the audit log that nobody read.

|  | SELinux | AppArmor |
|---|---|---|
| Default on | RHEL, Rocky, AlmaLinux, Fedora, Amazon Linux 2023 (permissive) | Ubuntu, Debian, SUSE |
| How rules identify things | Labels stored on every file and process | File paths written in each profile |
| Default policy | targeted: confines key services, users mostly unconfined | Per program profiles shipped by packages |
| Learning mode | permissive (logs, does not block) | complain (logs, does not block) |
| Main tools | getenforce, ls -Z, semanage, restorecon, setsebool | aa-status, aa-complain, aa-enforce, apparmor_parser |
| Feel | Very fine grained, steeper to learn | Simpler to read and write |

---

## 3. SELinux: Labels and Modes

SELinux gives every file, process and port a **context** label in the form `user:role:type:level`. In daily work only the **type** matters. The policy is a long list of rules like "processes of type `httpd_t` may read files of type `httpd_sys_content_t`". The nginx process on RHEL runs as `httpd_t`, shared with Apache.

```bash
getenforce
sestatus | head -5
ls -Zd /usr/share/nginx/html /data/www
ps -eZ | grep nginx | head -2
```

*`-Z` adds the SELinux context to ls and ps output.*

On Navya's RHEL 9 server after the move, the output looked like this:

```plaintext
Enforcing
SELinux status:                 enabled
SELinuxfs mount:                /sys/fs/selinux
SELinux root directory:         /etc/selinux
Loaded policy name:             targeted
Current mode:                   enforcing
system_u:object_r:httpd_sys_content_t:s0 /usr/share/nginx/html
unconfined_u:object_r:default_t:s0 /data/www
system_u:system_r:httpd_t:s0       1187 ?        00:00:00 nginx
system_u:system_r:httpd_t:s0       1188 ?        00:00:00 nginx
```

There is the whole story in two lines. The old folder is `httpd_sys_content_t`, which nginx may read. The new volume is `default_t`, which nginx may not.

- **Enforcing:** the policy is applied and violations are blocked and logged.
- **Permissive:** nothing is blocked, but every violation is logged. Good for testing a new app.
- **Disabled:** no checks and no labels written. Turning it back on later needs a full relabel and a reboot.

> **Note**
> 
> `setenforce 0` switches to permissive only until the next reboot. The permanent mode lives in `/etc/selinux/config`. On RHEL 9, setting SELINUX=disabled there no longer fully disables it; the supported way is the selinux=0 kernel option, which is one more reason to leave it on.

---

## 4. Reading a Denial and Fixing It Properly

Every SELinux refusal writes an AVC (access vector cache) record to `/var/log/audit/audit.log`. Read it with `ausearch`.

```bash
sudo ausearch -m AVC -ts recent
```

```plaintext
type=AVC msg=audit(1764263461.402:812): avc:  denied  { read } for  pid=1188 comm="nginx" name="index.html" dev="nvme1n1" ino=131 scontext=system_u:system_r:httpd_t:s0 tcontext=unconfined_u:object_r:default_t:s0 tclass=file permissive=0
```

*Trimmed to the AVC line. Read it as: nginx, running as httpd_t, was denied read on a file labelled default_t.*

The fix is never to switch SELinux off. It is to tell the policy that this new path holds web content, then apply the label.

```bash
sudo semanage fcontext -a -t httpd_sys_content_t "/data/www(/.*)?"
sudo restorecon -Rv /data/www
```

*`semanage fcontext -a` adds a permanent rule for the path and everything under it. `restorecon` applies the rule to existing files. On RHEL 9, semanage comes from the policycoreutils-python-utils package.*

```plaintext
Relabeled /data/www from unconfined_u:object_r:default_t:s0 to unconfined_u:object_r:httpd_sys_content_t:s0
Relabeled /data/www/index.html from unconfined_u:object_r:default_t:s0 to unconfined_u:object_r:httpd_sys_content_t:s0
```

*First lines of the output; one line appears per relabelled file.*

`chcon` also changes a label, but it is temporary. The next full relabel or `restorecon` wipes it. Always prefer `semanage fcontext` plus `restorecon`.

#### Booleans and ports

Some denials are not about labels but about actions the policy switches off by default. These are **booleans**. A common one: nginx as a reverse proxy to an app on port 8080 fails until you allow web servers to make network connections.

```bash
getsebool httpd_can_network_connect
sudo setsebool -P httpd_can_network_connect on
sudo semanage port -a -t http_port_t -p tcp 8081
```

*`-P` makes the boolean survive reboots. The last line lets the web server listen on port 8081, which is not in the default web port list.*

```plaintext
httpd_can_network_connect --> off
```

---

## 5. AppArmor: Profiles by Path

AppArmor takes a different route. Instead of labels, each confined program gets a **profile**, a text file in `/etc/apparmor.d/` listing the paths it may read, write or run, and the network access it may use. Anything not listed is denied.

```bash
sudo aa-status | head -4
```

```plaintext
apparmor module is loaded.
118 profiles are loaded.
41 profiles are in enforce mode.
   /usr/bin/man
```

*On an Ubuntu 24.04 server; counts differ with installed packages.*

Here is a small profile for an in house report generator that should read its own files, write to one folder and never touch secrets.

```plaintext
abi <abi/4.0>,
include <tunables/global>

profile reportgen /opt/reportgen/bin/reportgen {
  include <abstractions/base>
  include <abstractions/nameservice>

  /opt/reportgen/** r,
  /var/lib/reportgen/** rw,
  deny /etc/shadow r,
  network inet stream,
}
```

*/etc/apparmor.d/opt.reportgen.bin.reportgen. r is read, rw is read and write, and ** matches everything below a folder.*

```bash
sudo apparmor_parser -r /etc/apparmor.d/opt.reportgen.bin.reportgen
sudo aa-complain /opt/reportgen/bin/reportgen
sudo journalctl -k | grep 'apparmor="DENIED"' | tail -3
sudo aa-enforce /opt/reportgen/bin/reportgen
```

*Load the profile, run it in complain mode for a few days, check what would have been denied, then enforce. aa-complain and aa-enforce come from the apparmor-utils package.*

---

## 6. Containers and Kubernetes

Containers share the host kernel, so MAC is one of the main walls between a container and the host. Docker on Ubuntu applies an AppArmor profile called `docker-default` to every container unless told otherwise. On RHEL, Podman and CRI-O run containers as the SELinux type `container_t`, and each one gets unique categories so two containers cannot read each other's files.

That is why a bind mount on RHEL often fails with permission denied until you add `:Z`, as in `podman run -v /data/app:/app:Z`, which relabels the folder for that one container. Use lower case `:z` when several containers must share it.

Kubernetes exposes both through the pod's security context. Since Kubernetes 1.30 AppArmor has its own field, replacing the old annotation.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: reportgen
spec:
  securityContext:
    appArmorProfile:
      type: RuntimeDefault
  containers:
    - name: app
      image: nginx:1.27
      securityContext:
        allowPrivilegeEscalation: false
```

*RuntimeDefault applies the container runtime's default profile. Localhost with localhostProfile points to a custom profile loaded on the node. SELinux nodes use seLinuxOptions in the same securityContext.*

---

## 7. Navya's Fix, Done Properly

With the audit deadline running, Navya stopped treating SELinux as an enemy and followed one repeatable flow on all 14 servers.

![Troubleshooting flow. The start, shown in black: 403 or Permission denied but rwx looks fine. Next, read the denial with ausearch -m AVC -ts recent, highlighted in yellow. From there three branches: wrong file label, fixed with semanage fcontext and restorecon; action switched off, fixed with setsebool -P on a boolean; unusual port, fixed with semanage port -a.](../images/linux-selinuxapparmor-concept/1796022729615-470823127.png)

*Almost every SELinux denial in practice is one of these three.*

1. **Set permissive, not disabled:** on servers that were fully disabled, set SELINUX=permissive and reboot with `touch /.autorelabel` so every file got its label back.
2. **Collect denials:** run the portal normally for three days and gather every AVC with `ausearch -m AVC`.
3. **Fix labels:** add `semanage fcontext` rules for `/data/www` and the log volume, then `restorecon -Rv`.
4. **Fix behaviour:** turn on `httpd_can_network_connect` for the proxy to the Java backend.
5. **Enforce:** `setenforce 1`, set enforcing in `/etc/selinux/config`, and confirm no new AVC records for a day.
6. **Automate:** put the fcontext rules in the team's Ansible role so the next new volume is labelled on creation.

All 14 servers were back in enforcing mode in 11 days, with zero portal downtime. The audit closed early, and the team's runbook line "run setenforce 0" was replaced with "run ausearch".

> 💡 **What changed**
> 
> SELinux was never the bug. The new folder simply had no label that said what it was. Once Navya read the AVC line instead of switching the guard off, every fix became one specific command that kept the protection in place.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: most denials are a wrong label or a boolean, fixed in one command.
- Reality: MAC still limits a process running as root.
- Reality: permissive mode lets you test safely while logging every problem.

**❌ Cons**

- Myth: SELinux is broken by design, so everyone disables it.
- Myth: if an app runs as root, SELinux cannot stop it.
- Myth: the only way to debug SELinux is to turn it off.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running setenforce 0 as the fix | Protection silently stays off and fails the audit | Read the AVC and fix the label or boolean |
| Using chcon for a permanent path | The label vanishes on the next relabel | semanage fcontext plus restorecon |
| Feeding every denial to audit2allow | You write policy that allows real attacks | Understand the denial first; prefer labels and booleans |
| Copying files with cp into a new folder | Files can carry the wrong label | Run restorecon on the target after moving data |
| Disabling AppArmor for one noisy app | Every other confined program loses protection | Put only that profile in complain mode |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| DAC versus MAC? | Owner decided rwx versus a system policy that even root follows |
| SELinux versus AppArmor? | Labels versus paths, RHEL versus Ubuntu defaults, permissive versus complain |
| A 403 appears after moving web files. Why? | Wrong SELinux type; ls -Z, ausearch, semanage fcontext, restorecon |
| Why not just disable SELinux? | Loses containment of hijacked services, fails compliance, relabel needed later |
| How do containers use MAC? | docker-default AppArmor profile, container_t on RHEL, :Z mounts, pod securityContext |

#### A weak answer and a strong one

> SELinux is a security feature on Red Hat that often blocks things, so we usually set it to permissive.

> SELinux adds mandatory access control through labels, so a hijacked nginx running as httpd_t can only touch files labelled for the web. When a 403 appeared after we moved content to a new volume, I found the AVC with ausearch, added a semanage fcontext rule and ran restorecon, and the server stayed in enforcing mode.

---

## 10. Try This Today

Use a free Rocky Linux or AlmaLinux VM, or a free tier RHEL or Amazon Linux instance. About 30 minutes.

- **See labels:** install nginx, run `ls -Z /usr/share/nginx/html` and `ps -eZ | grep nginx`.
- **Break it:** create `/srv/site/index.html`, point nginx's root there and watch the 403.
- **Read it:** run `sudo ausearch -m AVC -ts recent` and find scontext and tcontext.
- **Fix it:** add a `semanage fcontext` rule, run `restorecon -Rv /srv/site` and reload the page.
- **On Ubuntu:** run `sudo aa-status` and open one profile in `/etc/apparmor.d/` to read its rules.

---

## 11. Key Takeaways

- SELinux and AppArmor add mandatory access control that even root processes must follow.
- The kernel checks normal rwx first, then asks the security module through an LSM hook.
- SELinux uses labels; most fixes are semanage fcontext with restorecon, setsebool -P or semanage port.
- AppArmor uses per program path profiles; test in complain mode, then enforce.
- Read the AVC or DENIED log line before changing anything, and never disable the guard as a fix.
- Next up is **File Integrity**, which shows how to detect when files that should never change suddenly do.
