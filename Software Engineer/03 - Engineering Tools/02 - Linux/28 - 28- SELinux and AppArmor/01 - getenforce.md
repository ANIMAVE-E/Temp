# getenforce

*Linux › 28: SELinux and AppArmor*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/getenforce

`getenforce` prints one word telling you what SELinux is currently doing. It is the first command to run when something is denied for no visible reason.

---

## 1. Three Possible Answers

![The three SELinux modes and what each does](../images/getenforce/1785571019567-552357294.png)

```bash
getenforce
Enforcing
```

- **Enforcing** means policy violations are blocked and logged.
- **Permissive** means they are logged and allowed.
- **Disabled** means SELinux is not running at all.

---

## 2. Why It Matters

SELinux denials do not look like SELinux denials. A web server reports permission denied on a file whose Unix permissions are clearly correct.

```bash
ls -l /var/www/html/index.html    # permissions look fine
ls -Z /var/www/html/index.html    # the SELinux context may not be
```

The `-Z` flag shows the security context. That is the thing being checked and it is invisible in a normal listing.

---

## 3. A Real-Life Analogy

A second lock nobody mentioned.

Your key fits the first one. The door still will not open and the handle gives you no hint that there is another lock at all.

---

## 4. Diagnosing a Denial

```bash
sudo ausearch -m avc -ts recent
sudo grep denied /var/log/audit/audit.log | tail
sudo sealert -a /var/log/audit/audit.log
```

`sealert` is the friendly one. It reads the denials and prints an explanation with a suggested command, which is usually correct.

---

## 5. Testing Whether SELinux Is the Cause

```bash
sudo setenforce 0        # permissive, temporarily
# retry the thing that failed
sudo setenforce 1        # back to enforcing
```

If it works in permissive mode, SELinux was the cause. That confirms the diagnosis without leaving the system unprotected.

---

## 6. Do Not Disable It

The usual advice on forums is to turn SELinux off. It makes the symptom go away and removes a real layer of protection.

Fixing the context is normally one command. Disabling is a decision you cannot easily reverse later, because relabelling a whole file system takes a long reboot.

```bash
sudo restorecon -Rv /var/www/html      # restore the default contexts
```

---

## 7. On Ubuntu It Is AppArmor

```bash
sudo aa-status
sudo apparmor_status
```

Debian and Ubuntu use AppArmor instead, which does a similar job with a simpler path based policy. The commands differ and the class of problem is the same.

---

