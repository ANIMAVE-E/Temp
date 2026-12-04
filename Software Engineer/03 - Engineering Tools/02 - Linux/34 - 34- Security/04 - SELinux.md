# SELinux

*Linux › 34: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/selinux

Unix permissions decide what a user may do. SELinux decides what a program may do, which is a different and complementary question.

---

## 1. A Second Layer

![Both Unix permissions and SELinux policy having to allow an access](../images/selinux/1785571500386-3652184.png)

Both checks must pass. A file the web server can read according to its Unix permissions is still refused if the SELinux context does not match.

That is why a permission error can appear on a file whose `ls -l` output looks perfectly correct.

---

## 2. Why It Exists

Unix permissions trust the user. If a web server runs as `www-data`, anything that compromises it can do everything `www-data` can, which includes reading every file that user can reach.

SELinux confines the process regardless of its user. A compromised web server cannot read `/etc/shadow` even if it somehow becomes root, because the policy does not permit that transition.

---

## 3. A Real-Life Analogy

A staff pass that only opens the rooms your role needs.

Being an employee is one check. Being an employee whose job involves that room is another, and someone who steals your pass still cannot open every door.

---

## 4. Working With It Rather Than Against It

```bash
getenforce
sudo ausearch -m avc -ts recent
sudo sealert -a /var/log/audit/audit.log
```

`sealert` reads the denials and prints a plain explanation with a suggested fix. It is usually correct and it turns SELinux from mysterious into ordinary.

---

## 5. The Two Common Fixes

```bash
sudo restorecon -Rv /var/www/html
sudo setsebool -P httpd_can_network_connect on
```

Most problems are a wrong file context or a boolean that needs turning on. Both are one command.

```bash
sudo semanage fcontext -a -t httpd_sys_content_t "/srv/web(/.*)?"
sudo restorecon -Rv /srv/web
```

Serving content from a non standard directory needs the context rule added first, then applied.

---

## 6. Do Not Disable It

Turning SELinux off is the most common advice online and it removes a genuine protection layer permanently.

Re-enabling later requires relabelling the whole file system and a long reboot, which is why disabled systems tend to stay disabled.

```bash
# if you must reduce it, use permissive rather than disabled
sudo setenforce 0
```

Permissive still logs what would have been blocked. Disabled tells you nothing.

---

## 7. AppArmor on Ubuntu

```bash
sudo aa-status
sudo aa-complain /usr/sbin/nginx      # like permissive, for one profile
sudo aa-enforce /usr/sbin/nginx
```

Debian and Ubuntu use AppArmor, which confines programs by path rather than by label. It is simpler to understand and covers less by default.

Both solve the same problem. Whichever your distribution ships is the one to learn.

---

