# sestatus

*Linux › 28: SELinux and AppArmor*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/sestatus

`sestatus` gives the full SELinux picture where `getenforce` gives one word.

---

## 1. The Full Report

![The three things sestatus reports](../images/sestatus/1785571019569-360299720.png)

```bash
sestatus
SELinux status:                 enabled
SELinuxfs mount:                /sys/fs/selinux
Current mode:                   enforcing
Mode from config file:          enforcing
Policy from config file:        targeted
```

The two mode lines are the useful part. They can disagree.

---

## 2. When the Two Modes Differ

```bash
Current mode:            permissive
Mode from config file:   enforcing
```

Somebody ran `setenforce 0` and did not switch back. The machine is unprotected now and will protect itself again after a reboot.

That combination on a production server is worth investigating, because it means a debugging session was never finished.

---

## 3. A Real-Life Analogy

An alarm panel showing both the current state and what it is set to.

Armed and set to arm is fine. Disarmed and set to arm means somebody turned it off and the next reset will turn it back on.

---

## 4. Policy Types

| Policy | Covers |
|---|---|
| targeted | Confines specific services leaves user processes alone |
| mls | Multi level security for classified environments |
| minimum | Almost nothing a starting point |

`targeted` is what virtually every system uses. It protects the services that face the network and leaves ordinary user processes unconfined.

---

## 5. Booleans

```bash
getsebool -a | head
getsebool httpd_can_network_connect
sudo setsebool -P httpd_can_network_connect on
```

Booleans are prepared switches for common needs. Letting a web server make outbound connections is a one line change rather than a custom policy.

`-P` makes it permanent. Without it the setting reverts on reboot, which produces a service that works until the machine restarts.

---

## 6. Contexts

```bash
ls -Z /var/www/html
ps -Z | grep httpd
id -Z
```

Everything has a context. A process context and a file context are compared against the policy on every access, and a mismatch is the usual cause of a denial.

---

## 7. A Quick Check

```bash
sestatus && sudo ausearch -m avc -ts today | wc -l
```

Status plus a count of today's denials. Zero denials on an enforcing system means nothing is being blocked, which is what you want to see.

---

