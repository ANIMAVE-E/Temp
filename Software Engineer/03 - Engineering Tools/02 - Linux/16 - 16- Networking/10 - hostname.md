# hostname

*Linux › 16: Networking*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/hostname

`hostname` reports or sets what a machine calls itself. It matters more than it looks, because logs, prompts and clustering software all use it.

---

## 1. Reading It

![The local hostname against what DNS knows](../images/hostname/1785569602345-700019550.png)

```bash
hostname          # the short name
hostname -f       # the fully qualified name
hostname -I       # every IP address on the machine
```

`hostname -I` is a quick way to get addresses without reading `ip addr` output. Note the capital I.

---

## 2. Setting It

```bash
sudo hostnamectl set-hostname web01     # permanent
sudo hostname web01                     # temporary, lost on reboot
```

`hostnamectl` writes to `/etc/hostname` and applies the change immediately. That is the one to use on any systemd system.

---

## 3. A Real-Life Analogy

The name on your office door against the entry in the company directory.

You can change your door sign. That does not change what the directory says, and visitors are using the directory.

---

## 4. Local Name and DNS Are Separate

Setting the hostname changes what the machine calls itself. It does nothing about what other machines can look up.

For others to reach it by name there must be a DNS record or an entry in their `/etc/hosts`. This is the source of a lot of confusion on new servers.

---

## 5. Update /etc/hosts Too

```bash
cat /etc/hosts
127.0.0.1   localhost
127.0.1.1   web01
```

If the hostname does not appear here, some commands become slow because a lookup has to time out first. `sudo` is the classic case, taking several seconds on every call.

`hostnamectl` usually updates this file. If it did not, edit it by hand.

---

## 6. Naming Conventions

- Lowercase letters, digits and hyphens only.
- No underscores. They are not valid in DNS names and cause obscure failures.
- Descriptive rather than clever, such as `web01` or `db-primary`.
- Consistent across a fleet, because scripts will parse them.

---

## 7. Where It Shows Up

```bash
hostname                    # your prompt usually shows this
grep $(hostname) /var/log/syslog
uname -n                    # the same value
```

Every log line on the machine carries it. In a central logging system it is how you tell one server's messages from another's, which is why a fleet of machines all called `ubuntu` is a genuine operational problem.

---

