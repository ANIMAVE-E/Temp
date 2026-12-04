# setenforce

*Linux › 28: SELinux and AppArmor*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/setenforce

`setenforce` switches SELinux between enforcing and permissive without a reboot. It is a diagnostic tool rather than a fix.

---

## 1. Switching

```bash
sudo setenforce 0        # permissive
sudo setenforce 1        # enforcing
getenforce               # confirm
```

It cannot enable SELinux if it is disabled. Going from disabled to enforcing needs a config change and a reboot that relabels the file system.

---

## 2. The Right Way to Use It

![A policy check comparing process and file contexts](../images/setenforce/1785571019568-804620628.png)

```bash
getenforce                    # Enforcing
sudo setenforce 0             # switch to permissive
# retry the failing operation
sudo setenforce 1             # switch back regardless of the result
```

The point is to answer one question. If it now works, SELinux was blocking it and you know where to look.

Switch back immediately. Leaving a server permissive because you were debugging is how systems end up unprotected for months.

---

## 3. A Real-Life Analogy

Propping a fire door open to carry something through.

Reasonable for two minutes with someone watching. The problem is that props have a way of becoming permanent.

---

## 4. Fixing Properly

```bash
# find what was denied
sudo ausearch -m avc -ts recent | audit2allow -w

# common fixes
sudo restorecon -Rv /var/www/html
sudo semanage fcontext -a -t httpd_sys_content_t "/srv/web(/.*)?"
sudo setsebool -P httpd_can_network_connect on
```

`restorecon` resets files to their expected context and fixes most cases. Booleans like the third line toggle common permissions the policy already knows about.

---

## 5. Making Permissive Permanent

```bash
sudo nano /etc/selinux/config
SELINUX=permissive
# takes effect at the next reboot
```

Permissive is a genuine choice for a machine where you want the audit log without the enforcement. It still tells you what would have been blocked, which disabled does not.

---

## 6. Per Service Permissive

```bash
sudo semanage permissive -a httpd_t
sudo semanage permissive -d httpd_t     # remove it
```

This puts one service in permissive mode and leaves everything else enforcing. It is far better than a system wide switch when you are troubleshooting a single application.

---

## 7. The Relabel

```bash
sudo touch /.autorelabel
sudo reboot
```

Re-enabling SELinux after it has been disabled requires relabelling every file, because contexts were not maintained while it was off.

On a large file system this takes a long time and cannot be interrupted. That is the real cost of disabling it, and the reason not to.

---

