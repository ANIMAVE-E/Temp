# /etc/shadow

*Linux › Users & Groups*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-etcshadow

Ved worked on the platform team of an edtech company in Noida that ran 12 bastion servers for its support and operations staff. All of them shared one Linux account called `support` with a password everyone knew. Fourteen people used it, including two who had left the company months earlier. Nobody remembered when the password was last changed.

In October a penetration testing firm found a nightly backup of `/etc` sitting in a shared folder with mode 644. Inside it was a copy of `/etc/shadow`. The `support` account still had an old MD5 hash, carried over from a CentOS 7 image, and the testers cracked it on one GPU in under three hours. The password was `Support@123`. The report gave Ved two weeks to fix password storage and ageing on all 12 servers. To do that, Ved first had to really understand the file that held those hashes.

![Map of this topic. At the top is /etc/shadow. Below it are six parts: what the file is, the root only password store. The nine fields, the hash plus ageing rules. Reading the hash, yescrypt, SHA-512 and MD5. Ageing with chage, max days, warnings and expiry. Locking accounts, lock versus expire versus nologin. And interview questions, what they really ask.](../images/linux-etcshadow/1796021068850-142255961.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What /etc/shadow Is

> 💡 **In one line**
> 
> /etc/shadow is the root only file that stores each local account's password hash together with its ageing rules, such as when the password was last changed, when it must change and when the account expires.

You saw in the last topic that `/etc/passwd` must be readable by everyone, so it only holds an `x` where the password used to be. The real hash lives here, in a file normal users cannot read. Each line belongs to the account with the same name in `/etc/passwd`.

The protection is in the permissions. The outputs below are from an Ubuntu 24.04 server and a RHEL 9 server; dates and sizes will differ.

```bash
ls -l /etc/shadow
```

*Run it on both distributions and compare.*

```plaintext
-rw-r----- 1 root shadow 1102 Nov 30 09:41 /etc/shadow
----------. 1 root root 1084 Nov 30 09:44 /etc/shadow
```

Ubuntu uses mode 640 with group `shadow`, so a few trusted helper programs can read it. RHEL uses mode 000, which looks scary but works because root ignores normal permission bits. On both systems an ordinary user running `cat /etc/shadow` gets "Permission denied". Copying this file anywhere readable, as Ved's backup job did, undoes all of that protection.

---

## 2. The Nine Fields

Each line has nine colon separated fields. Dates are stored as a count of days since 1 January 1970, so 20787 means 30 November 2026.

![Anatomy of one /etc/shadow line. The black header shows ved:$y$j9T$...:20787:1:90:7:::. Below it are nine fields in three dashed rows. Row one: field 1, username, ved. Field 2, password hash, where $y$ means yescrypt, in yellow. Field 3, last change, 20787 days since 1970. Row two: field 4, min days, 1 before the next change. Field 5, max days, 90 then must change, in yellow. Field 6, warn days, 7 days of warnings. Row three: field 7, inactive, the grace after expiry. Field 8, expire date, when the whole account ends, in yellow. Field 9, reserved, unused and kept empty, in grey.](../images/linux-etcshadow/1796021069569-26175756.png)

*Two fields hold the password, six hold the rules around it, and one is spare.*

| Field | Example | Meaning |
|---|---|---|
| 1. Username | ved | Matches the name in /etc/passwd |
| 2. Password | $y$j9T$... | The hash, or a marker like ! or * that blocks password login |
| 3. Last change | 20787 | Day the password was last set; 0 forces a change at next login |
| 4. Minimum age | 1 | Days before the user may change it again |
| 5. Maximum age | 90 | Days the password stays valid; 99999 effectively means never |
| 6. Warning | 7 | Days of warning before the password expires |
| 7. Inactive | (empty) | Days after expiry the old password still allows a forced change |
| 8. Expire | (empty) | Day the whole account is disabled, password or not |
| 9. Reserved | (empty) | Unused |

Notice the difference between field 5 and field 8. An expired *password* makes the user choose a new one. An expired *account* cannot log in at all.

---

## 3. Reading the Hash

Field 2 is not just random text. It has the form `$id$settings$salt$hash`, and the id tells you which algorithm made it.

```bash
sudo grep -E '^(ved|support|qa):' /etc/shadow
```

*Show three lines from one of Ved's bastion servers before the fix.*

```plaintext
ved:$y$j9T$dHm47Ai5P29rp6S9q5DQ5m$4Q3FZpGDbLBMjA65OzqcvuiaTLT8azftY7DpJfHyp37:20787:0:99999:7:::
support:$1$cfgzu69W$w65btYlg0vhJCz5PYETmmz:19857:0:99999:7:::
qa::19857:0:99999:7:::
```

| Field 2 starts with | What it means | Verdict |
|---|---|---|
| $y$ | yescrypt, default on Ubuntu 22.04 and later, Debian 11 and later, Fedora | Strong, deliberately slow |
| $6$ | SHA-512 crypt, the default on RHEL 9 and many older systems | Acceptable |
| $5$ | SHA-256 crypt | Acceptable but rare |
| $1$ | MD5 crypt from very old systems | Weak, cracks fast on a GPU, replace now |
| ! or !! | Password locked or never set | No password login |
| * | No valid password, normal for system accounts | No password login |
| (empty) | No password at all | Dangerous, fix immediately |

The **salt** is random text stored next to the hash. Two users with the same password still get different hashes, so an attacker cannot crack everyone at once with a precomputed table. That is why Ved's line and the support line look nothing alike even before you compare algorithms.

---

## 4. How a Password Check Works

Linux never decrypts the stored hash, because hashes cannot be decrypted. It hashes what you typed and compares the result.

![Password check flow, left to right then down. Ved types a password at sudo. pam_unix reads the shadow hash. Hash it, with the same method and salt, in yellow. Compare, where equal means correct, in yellow. Check ageing, max days and expiry. Finally access granted or a forced password change, shown in black.](../images/linux-etcshadow/1796021070269-797782413.png)

*The stored hash is only ever compared, never reversed.*

The work is done by the PAM module `pam_unix`. On Ubuntu the method used for new passwords is set in `/etc/pam.d/common-password`:

```bash
grep pam_unix /etc/pam.d/common-password
```

```plaintext
password	[success=1 default=ignore]	pam_unix.so obscure yescrypt
```

Changing this line does not rehash existing passwords. Old hashes stay as they are until each user sets a new password. That is exactly how an MD5 hash can survive several OS upgrades.

---

## 5. Password Ageing with chage

You almost never edit fields 3 to 8 by hand. The `chage` command, short for change age, does it safely.

```bash
sudo chage -M 90 -m 1 -W 7 ved
sudo chage -l ved
```

*`-M` max days, `-m` min days, `-W` warning days. `-l` lists the result.*

```plaintext
Last password change					: Nov 30, 2026
Password expires					: Feb 28, 2027
Password inactive					: never
Account expires						: never
Minimum number of days between password change		: 1
Maximum number of days between password change		: 90
Number of days of warning before password expires	: 7
```

| Command | Effect |
|---|---|
| chage -d 0 USER | Forces a new password at next login |
| chage -E 2027-03-31 USER | Account stops working after that date, good for contractors |
| chage -E -1 USER | Removes the account expiry |
| chage -I 14 USER | Gives 14 days after password expiry before the account is disabled |
| passwd -S USER | One line status: P usable, L locked, NP no password |

```bash
sudo passwd -S ved
```

```plaintext
ved P 2026-11-30 1 90 7 -1
```

`chage` changes existing accounts only. Defaults for *new* accounts come from `PASS_MAX_DAYS`, `PASS_MIN_DAYS` and `PASS_WARN_AGE` in `/etc/login.defs`.

---

## 6. Locking and Expiring Accounts

There are three different ways to stop an account, and they block different things.

| Action | Command | What it blocks |
|---|---|---|
| Lock the password | usermod -L or passwd -l | Password logins only; puts ! in front of the hash |
| Expire the account | usermod --expiredate 1 | Every login through PAM, including SSH keys |
| Remove the shell | usermod -s /usr/sbin/nologin | Interactive shells, but not every service |

> **Note**
> 
> Locking the password does not stop someone who has an SSH key in that account's authorized_keys file. On a default Ubuntu server with UsePAM on, key logins still work for a locked account. To shut an account fully, lock it, expire it and remove its keys.

`--expiredate 1` sets field 8 to day 1, which is 2 January 1970, so the account is already in the past. Many teams use 1 instead of 0 because some tools treat 0 as "not set".

---

## 7. Ved's Fix, Step by Step

Ved started by measuring the problem on every server with a small read only script:

```bash
#!/usr/bin/env bash
set -euo pipefail

file="${1:-/etc/shadow}"
today=$(( $(date +%s) / 86400 ))

echo "Empty password field:"
awk -F: '$2 == "" {print "  " $1}' "$file"

echo "Weak MD5 hashes:"
awk -F: '$2 ~ /^\$1\$/ {print "  " $1}' "$file"

echo "Usable passwords with no max age:"
awk -F: '$2 ~ /^\$/ && ($5 == "" || $5 == 99999) {print "  " $1}' "$file"

echo "Password age in days:"
awk -F: -v t="$today" '$2 ~ /^\$/ {print "  " $1, t - $3}' "$file"
```

*shadow-audit.sh: run with sudo. It only reads the file and prints names, never hashes.*

```plaintext
Empty password field:
  qa
Weak MD5 hashes:
  support
Usable passwords with no max age:
  ved
  support
Password age in days:
  ved 0
  support 930
```

Nine hundred and thirty days. Then Ved fixed it in this order:

1. **Stop the leak:** change the backup job to exclude `/etc/shadow` and `/etc/gshadow`, and delete the old tarballs.
2. **Give everyone their own account:** one login per person, so access can be removed per person.
3. **Shut the shared account:** lock it, expire it with `--expiredate 1`, set its shell to nologin and empty its authorized_keys.
4. **Fix the empty password:** `sudo passwd -l qa` until its owner sets a real one.
5. **Apply ageing:** `chage -M 90 -m 1 -W 7` for every human user and `PASS_MAX_DAYS 90` in login.defs.
6. **Run the audit again** and attach the clean output to the report.

With 12 servers, the same steps went into an Ansible playbook:

```yaml
---
- name: Password ageing on the bastion servers
  hosts: bastions
  become: true
  vars:
    team:
      - ved
      - neha
      - farhan
  tasks:
    - name: Set the default max age for new accounts
      ansible.builtin.lineinfile:
        path: /etc/login.defs
        regexp: "^PASS_MAX_DAYS"
        line: "PASS_MAX_DAYS   90"

    - name: Apply ageing rules to existing users
      ansible.builtin.command: chage -M 90 -m 1 -W 7 {{ item }}
      loop: "{{ team }}"
      changed_when: true

    - name: Lock and expire the shared support account
      ansible.builtin.user:
        name: support
        password_lock: true
        expires: 86400
        shell: /usr/sbin/nologin
```

*`expires` takes seconds since 1970, so 86400 is 2 January 1970, the same as --expiredate 1.*

> 💡 **What changed**
> 
> When the testers came back two weeks later, the backup had no shadow file, the shared account could not log in even with its old SSH key, and every human account had its own yescrypt hash with a 90 day limit. The MD5 hash simply did not exist any more, because nobody could use that account to set a password again.

---

## 8. Common Myths

**✅ Pros**

- Reality: hashes cannot be decrypted; Linux hashes the typed password and compares.
- Reality: a locked password still allows SSH key logins unless the account is expired too.
- Reality: changing the hash method only affects passwords set after the change.
- Reality: a leaked copy of shadow is a real risk, because weak hashes crack offline.

**❌ Cons**

- Myth: root can decrypt any user's password from /etc/shadow.
- Myth: passwd -l blocks every way into the account.
- Myth: upgrading the OS upgrades every old hash automatically.
- Myth: hashes are safe to share, so backups of /etc do not matter.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Backing up /etc with open permissions | Anyone can copy the hashes and crack them | Exclude shadow or keep backups root only and encrypted |
| Editing shadow with a normal editor | A broken line can lock every user out | Use chage, passwd, usermod, or vipw -s |
| Leaving field 2 empty | Some services accept a login with no password | Lock with passwd -l or set a real password |
| Only locking a leaver's account | Their SSH key still works | Lock, expire, and remove authorized_keys |
| Setting max days on shared accounts | Fourteen people still share one secret | Give each person an account, then age it |
| Assuming a new hash method fixed old hashes | MD5 hashes stay for years | Force a change with chage -d 0 |

---

## 10. Interview Questions on This Topic

Security minded interviewers love this file because it mixes Linux basics with real incident thinking.

| Question | What a strong answer includes |
|---|---|
| Why does /etc/shadow exist? | passwd must be world readable, so hashes moved to a root only file |
| What do $y$, $6$ and $1$ mean? | yescrypt, SHA-512 and MD5; MD5 is weak and should be replaced |
| How do you force a password change? | chage -d 0 USER, and how ageing fields work |
| passwd -l vs account expiry? | Lock adds ! to the hash; expiry in field 8 blocks every PAM login, including keys |
| Why use a salt? | Same password gives different hashes, so precomputed tables do not work |

#### A weak answer and a strong one

> /etc/shadow stores encrypted passwords and only root can see it, so it is secure.

> It stores a salted hash for each local account plus ageing fields such as last change, max days and account expiry. The $ prefix shows the algorithm, for example $y$ for yescrypt. Hashes are compared, not decrypted, so the risk is offline cracking if the file leaks. When we found an MD5 hash in a leaked backup, I locked and expired the shared account, applied chage rules and fixed the backup job.

The weak answer says "encrypted", which is wrong. The strong one uses the right words, explains the real risk and ends with a fix the candidate made.

---

## 11. Try This Today

Use a throwaway Linux VM or a free tier instance, not a shared server. About 20 minutes.

- **Look at your own line:** `sudo grep "^$USER:" /etc/shadow` and name the algorithm from the prefix.
- **Create a test user:** `sudo useradd -m lab1` then `sudo passwd lab1`, and compare its field 2 with yours.
- **Play with ageing:** `sudo chage -M 30 -W 5 lab1`, then `sudo chage -l lab1` and `sudo passwd -S lab1`.
- **Force a change:** `sudo chage -d 0 lab1`, then `su - lab1` and watch it ask for a new password.
- **Lock vs expire:** run `sudo usermod -L lab1`, check field 2, then `sudo usermod --expiredate 1 lab1` and check `chage -l`. Remove it with `sudo userdel -r lab1`.

---

## 12. Key Takeaways

- /etc/shadow holds salted password hashes and ageing rules, readable only by root.
- The prefix of the hash shows the algorithm: $y$ yescrypt, $6$ SHA-512, $1$ weak MD5.
- Linux hashes what you type and compares it; nothing is ever decrypted.
- Use chage for ageing, and remember that password expiry and account expiry are different.
- Locking a password does not block SSH keys; expire the account and remove keys too.
- Next up is **/etc/group**, which shows how group names, GIDs and member lists are stored, line by line.
