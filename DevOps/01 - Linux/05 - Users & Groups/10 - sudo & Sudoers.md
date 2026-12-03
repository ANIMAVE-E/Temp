# sudo & Sudoers

*Linux › Users & Groups*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-sudo-sudoers

Agastya was a platform engineer at an HR software company in Chennai. Payroll for 380 client companies ran on 12 Ubuntu servers, and on salary day the payroll service processed about 2 lakh payslips. A week before the 1st, Agastya needed the Jenkins `deploy` user to restart the payroll service after each release. In a hurry, Agastya opened `/etc/sudoers` with `sudo nano` on the main payroll server and added a line.

The line had a missing bracket. Nano saved it without complaint. The next `sudo` command printed a syntax error pointing at line 31, then `sudo: no valid sudoers sources found, quitting`. Nobody on that server could become root any more, and Ubuntu has no root password by default. Getting back in took 50 minutes through the cloud provider's serial console. The same week a security review flagged the old rule `deploy ALL=(ALL) NOPASSWD: ALL`, which meant a leaked Jenkins key gave full root on every server. Agastya had to fix both problems properly.

![Map of this topic. At the top is sudo and Sudoers. Below it are six parts: what sudo does, root for one command. Reading a rule, who, as whom and what. visudo and sudoers.d, editing without lockouts. Least privilege rules, exact commands and aliases. Logs and auditing with sudo -l and journalctl. And interview questions, what they really ask.](../images/linux-sudo-sudoers/1796021492109-654453337.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What sudo Does

> 💡 **In one line**
> 
> `sudo` lets an allowed user run a single command as root or as another user, checks a policy file called sudoers to decide who may run what, and logs every attempt.

Without sudo you would share the root password, log in as root and lose track of who did what. With sudo, each person uses their own account and their own password, rights can be limited to exact commands, and every action is written to the log with the real username.

| Command | What you get | Typical use |
|---|---|---|
| sudo CMD | One command as root | Daily admin work |
| sudo -u postgres psql | One command as another user | Run a tool as its service account |
| sudo -i | Root login shell with root's environment | A longer root session, use sparingly |
| sudo -s | Root shell keeping much of your environment | Rarely needed |
| sudo -l | Lists what you are allowed to run | First check when something is denied |
| sudo -k | Forgets your cached password now | Before walking away from a terminal |
| su - | Root shell using root's own password | Old style; avoid on servers |

After you type your password, sudo caches it for a few minutes per terminal, so the next commands do not ask again. Upstream sudo uses 5 minutes by default. Running `sudo -V` as root prints the exact value your build uses.

---

## 2. The sudoers File on a Real Server

Here are the active lines of `/etc/sudoers` on a fresh Ubuntu 24.04 server, with comments removed.

```plaintext
Defaults        env_reset
Defaults        mail_badpass
Defaults        secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/snap/bin"
Defaults        use_pty
root    ALL=(ALL:ALL) ALL
%admin  ALL=(ALL) ALL
%sudo   ALL=(ALL:ALL) ALL
@includedir /etc/sudoers.d
```

- **Defaults:** settings for every rule. `env_reset` clears your environment, `secure_path` fixes the PATH so nobody can plant a fake `systemctl`, and `use_pty` runs commands in a new terminal.
- **%sudo:** the percent sign means a group. Members of `sudo` can run anything. On RHEL, Rocky and Amazon Linux the same line uses the group `wheel`.
- **@includedir:** reads every file in `/etc/sudoers.d`. Older files write it as `#includedir`, which looks like a comment but works the same.

> **Note**
> 
> Ubuntu 25.10 and later ship sudo-rs, a Rust rewrite, as the default sudo. It reads the same `/etc/sudoers` and `sudoers.d` files for the common rules in this lesson, but supports fewer options, so test any unusual Defaults line on that release.

---

## 3. Reading a sudoers Rule

Every rule has the same shape: **who where = (as whom) tags: what**.

![Anatomy of a sudoers rule in two rows. Row one: who, a user like deploy or a group like %platform, in yellow. Where, ALL hosts. As whom, (root) or (postgres). Row two: the tag, NOPASSWD:. What, the full command path, in yellow. The result, one exact action, in black.](../images/linux-sudo-sudoers/1796021493410-789388550.png)

*Read any rule left to right: who, on which host, as which user, with which tags, may run what.*

```plaintext
deploy     ALL=(root)     NOPASSWD: /usr/bin/systemctl restart payroll.service
%platform  ALL=(ALL:ALL)  ALL
%dba       ALL=(postgres) NOPASSWD: /usr/bin/psql, /usr/bin/pg_dump
```

| Part | Example | Meaning |
|---|---|---|
| Who | deploy, %platform | A user, or a group when it starts with % |
| Where | ALL | Which hostnames the rule applies to; ALL when one file goes everywhere |
| As whom | (root), (ALL:ALL), (postgres) | Target user, and after the colon the target group |
| Tag | NOPASSWD: | Skip the password; use only for automation with tight commands |
| What | /usr/bin/systemctl restart payroll.service | Full path, plus arguments if you want to pin them |

When several rules match, **the last one wins**. So a broad group rule placed after a narrow user rule can quietly undo it. Keep narrow rules in their own files and know the order they load in.

---

## 4. visudo and sudoers.d: Editing Without Lockouts

Never edit sudoers with a plain editor. `visudo` locks the file, opens a temporary copy, and refuses to save if the syntax is wrong. That one habit would have saved Agastya 50 minutes.

```bash
sudo visudo
sudo visudo -f /etc/sudoers.d/deploy
sudo visudo -c
```

*Edit the main file, edit or create a drop in file, then check every file.*

```plaintext
/etc/sudoers: parsed OK
/etc/sudoers.d/README: parsed OK
/etc/sudoers.d/deploy: parsed OK
```

Here is what visudo says about a broken line in a drop in file. This is the exact mistake Agastya made, a missing closing bracket.

```bash
sudo visudo -cf /etc/sudoers.d/platform
```

```plaintext
/etc/sudoers.d/platform:2:24: syntax error
%platform ALL=(ALL:ALL ALL
                       ^~~
```

Put your own rules in `/etc/sudoers.d/`, one file per team or service account, and leave `/etc/sudoers` as the distro shipped it. Package upgrades will not fight with you, and removing access means deleting one file.

| sudoers.d rule | Why it matters |
|---|---|
| Mode 0440, owner root | sudo ignores or rejects files that others can write |
| No dot in the name | A file called deploy.conf is skipped silently |
| No name ending in ~ | Editor backup files are skipped on purpose |
| Files load in name order | Later files win when rules overlap, so name them carefully |

> 💡 **A safety net worth the habit**
> 
> Before touching sudo rules on a remote server, open a second SSH session and run `sudo -i` in it. If your change breaks sudo, that root shell is still alive to fix it. Close it only after `sudo -l` works in a fresh session.

---

## 5. Writing Least Privilege Rules

The deploy user does not need root. It needs to restart one service. Write exactly that.

```plaintext
Cmnd_Alias PAYROLL_SVC = /usr/bin/systemctl restart payroll.service, /usr/bin/systemctl reload payroll.service
deploy ALL=(root) NOPASSWD: PAYROLL_SVC
```

*/etc/sudoers.d/deploy, checked with `visudo -cf`.*

`Cmnd_Alias` gives a list of commands one name. `User_Alias` and `Host_Alias` do the same for users and hosts. Check the result as the deploy user. On the payroll server the output looks like this.

```bash
sudo -l
sudo systemctl stop payroll.service
```

```plaintext
Matching Defaults entries for deploy on payroll-01:
    env_reset, mail_badpass, secure_path=/usr/local/sbin\:/usr/local/bin\:/usr/sbin\:/usr/bin\:/sbin\:/bin\:/snap/bin, use_pty

User deploy may run the following commands on payroll-01:
    (root) NOPASSWD: /usr/bin/systemctl restart payroll.service, /usr/bin/systemctl reload payroll.service
Sorry, user deploy is not allowed to execute '/usr/bin/systemctl stop payroll.service' as root on payroll-01.
```

#### Commands that quietly give a full root shell

| If you allow | How it escapes | Safer choice |
|---|---|---|
| vim, nano, less | Editors and pagers can start a shell | sudoedit FILE, which edits a copy as you |
| bash, sh, su | Direct root shell | Never allow these to non admins |
| find, awk, python3 | find -exec and scripting run anything | Wrap the task in a root owned script |
| cp, tee, chmod | Overwrite /etc/sudoers or /etc/shadow | Allow the exact file or use config management |
| systemctl * | The wildcard accepts any unit and any option | Pin the verb and the unit name |

```plaintext
%webadmins ALL=(root) sudoedit /etc/nginx/sites-available/*
```

*Web admins edit nginx site files in their own editor without ever holding a root shell.*

---

## 6. How sudo Decides

![How sudo decides, top to bottom. The deploy user types sudo systemctl restart. sudo reads the policy in /etc/sudoers and sudoers.d. Does a rule match, where the last match wins, in yellow. If no, the request is denied with Sorry, user is not allowed, in grey. If yes, sudo authenticates with a password, the cache or NOPASSWD, in yellow. Then it runs the command as root and logs it, the final outcome in black.](../images/linux-sudo-sudoers/1796021492867-443821201.png)

*Policy first, then authentication, then the command, and a log line either way.*

Every attempt, allowed or denied, lands in the logs. On Ubuntu that is `/var/log/auth.log` and the journal; on RHEL family servers it is `/var/log/secure` and the journal.

```bash
journalctl _COMM=sudo --since today --no-pager | tail -3
```

```plaintext
Nov 30 10:42:13 payroll-01 sudo[48122]:   deploy : TTY=pts/0 ; PWD=/home/deploy ; USER=root ; COMMAND=/usr/bin/systemctl restart payroll.service
Nov 30 10:42:13 payroll-01 sudo[48122]: pam_unix(sudo:session): session opened for user root(uid=0) by deploy(uid=1002)
Nov 30 10:42:14 payroll-01 sudo[48122]: pam_unix(sudo:session): session closed for user root
```

---

## 7. Agastya's Fix, Done Properly

1. **Keep a root shell open** in a second SSH session on each server during the change.
2. **Remove the broad rule:** delete `deploy ALL=(ALL) NOPASSWD: ALL` from `/etc/sudoers` with `visudo`.
3. **Add a narrow drop in:** `/etc/sudoers.d/deploy` with only restart and reload for `payroll.service`.
4. **Give humans a group:** `%platform ALL=(ALL:ALL) ALL` with passwords, and a shorter cache with `Defaults:%platform timestamp_timeout=10`.
5. **Check everything:** `sudo visudo -c`, then `sudo -l` as each account in a fresh session.
6. **Roll out with Ansible** so no one edits sudoers by hand on any of the 12 servers again.

```yaml
---
- name: Manage sudo rules
  hosts: app_servers
  become: true
  tasks:
    - name: Allow deploy to restart payroll only
      ansible.builtin.copy:
        dest: /etc/sudoers.d/deploy
        content: |
          Cmnd_Alias PAYROLL_SVC = /usr/bin/systemctl restart payroll.service, /usr/bin/systemctl reload payroll.service
          deploy ALL=(root) NOPASSWD: PAYROLL_SVC
        owner: root
        group: root
        mode: "0440"
        validate: /usr/sbin/visudo -cf %s
```

*sudoers.yml: `validate` runs visudo on the new file before it replaces the old one, so a typo fails the play instead of breaking sudo.*

---

## 8. Common Myths

**✅ Pros**

- Reality: sudo with your own account gives a named audit trail; a shared root password gives none.
- Reality: NOPASSWD is fine for automation when the command list is tight.
- Reality: allowing an editor or find as root is the same as allowing a root shell.
- Reality: visudo checks syntax before saving; a plain editor does not.

**❌ Cons**

- Myth: logging in as root is simpler and just as safe.
- Myth: NOPASSWD is always a security hole.
- Myth: allowing only vim is a safe, limited rule.
- Myth: any editor is fine for sudoers if you are careful.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing /etc/sudoers with nano | One typo locks everyone out of sudo | Use visudo or visudo -f, which check before saving |
| ALL=(ALL) NOPASSWD: ALL for CI users | A leaked CI key becomes root everywhere | Allow exact commands with full paths |
| Naming a drop in file deploy.conf | sudo skips it and the rule never applies | Use names without dots, like deploy |
| Relative paths like systemctl | sudoers rejects them or matches the wrong binary | Always use /usr/bin/systemctl |
| Adding users straight to the file | Rules scatter and offboarding misses some | Use a group such as %platform and manage membership |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| sudo vs su? | sudo uses your password and policy per command with logs; su needs the target's password and opens a shell |
| Explain a sudoers line | Who, host, (runas user:group), tags such as NOPASSWD, full command paths |
| Why visudo? | Locking, syntax check before saving, avoids lockouts; visudo -c for checks |
| How do you let CI restart one service? | Drop in file, NOPASSWD on exact systemctl verb and unit, validated by Ansible |
| Someone broke sudoers. How do you recover? | Open root session, cloud serial console, or mount the disk on a rescue instance |

#### A weak answer and a strong one

> I add the user to the sudo group so they can run commands as root.

> It depends on who needs what. Engineers go into a group like platform with a password rule. Automation users get a file in /etc/sudoers.d with NOPASSWD only for exact commands, like systemctl restart payroll.service, never editors or shells. I edit with visudo or push through Ansible with validate set to visudo -cf, keep a root session open during changes, and check with sudo -l. Every attempt is in the journal with the real username.

The strong answer shows least privilege, safe editing and auditing, which is what an interviewer wants from anyone who will hold production access.

---

## 11. Try This Today

Use a throwaway VM, WSL or a free tier instance.

- **Make a test user:** `sudo useradd -m ops1` and `sudo passwd ops1`.
- **Write a narrow rule:** `sudo visudo -f /etc/sudoers.d/ops1` and add `ops1 ALL=(root) /usr/bin/systemctl restart cron.service`.
- **Test it:** `sudo -iu ops1`, then `sudo -l`, `sudo systemctl restart cron.service` and `sudo systemctl stop cron.service`. Compare the results.
- **Break it safely:** copy the file to your home folder, remove a bracket, and run `visudo -cf` on the copy to read the error.
- **Read the log:** `journalctl _COMM=sudo --since today`, then clean up with `sudo rm /etc/sudoers.d/ops1` and `sudo userdel -r ops1`.

---

## 12. Key Takeaways

Salary day came and went. Jenkins restarted the payroll service 14 times that week using only its two allowed commands, the security review closed the finding, and no sudo change has gone out by hand since.

- sudo runs one command as root or another user, based on the sudoers policy, and logs every attempt.
- A rule reads: who, where, as whom, tags, what. The last matching rule wins.
- Always edit with visudo, keep custom rules in /etc/sudoers.d with mode 0440 and no dots in names.
- Give automation exact commands with full paths; never editors, shells or broad wildcards.
- Check with sudo -l and audit with journalctl _COMM=sudo.
- Next up is **Root User**, which explains UID 0, why it can bypass almost every check, and how teams keep direct root logins switched off.
