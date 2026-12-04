# iptables

*Linux › 27: Firewall*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/iptables

`iptables` is the traditional interface to the kernel's packet filter. Everything else in this module is a friendlier layer on top of it.

---

## 1. Chains and Rules

![A packet matching the first applicable rule or falling through to the policy](../images/iptables/1785571018857-46119640.png)

```bash
sudo iptables -L -n -v --line-numbers
```

| Chain | Handles |
|---|---|
| INPUT | Packets arriving for this machine |
| OUTPUT | Packets this machine sends |
| FORWARD | Packets being routed through it |

Rules in a chain are checked in order and the first match wins. If nothing matches, the chain's default policy applies.

---

## 2. Order Is Everything

```bash
sudo iptables -A INPUT -j DROP                    # drop everything
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT  # never reached
```

The drop rule matches first, so the accept below it is dead. Rules must go in from most specific to most general.

```bash
sudo iptables -I INPUT 1 -p tcp --dport 22 -j ACCEPT   # insert at the top
```

---

## 3. A Real-Life Analogy

A security guard with a list read from the top.

The first line that describes you decides what happens. A line saying refuse everyone at the top makes the rest of the list irrelevant.

---

## 4. A Minimal Working Set

```bash
sudo iptables -P INPUT DROP
sudo iptables -A INPUT -i lo -j ACCEPT
sudo iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 443 -j ACCEPT
```

The `ESTABLISHED` line is the one people forget. Without it, replies to your own outgoing requests are blocked and the machine cannot browse anything.

---

## 5. Rules Do Not Survive a Reboot

```bash
sudo apt install iptables-persistent
sudo netfilter-persistent save
```

This is a genuine safety feature. A rule set that locks you out is fixed by rebooting, as long as you have not saved it yet.

---

## 6. Testing Without Locking Yourself Out

```bash
sudo iptables-save > /root/rules.backup
echo "iptables-restore < /root/rules.backup" | at now + 10 minutes
```

That schedules a restore in ten minutes. If your new rules lock you out, the machine fixes itself. If they work, cancel the job.

---

## 7. It Is Being Replaced

```bash
sudo nft list ruleset
```

`nftables` is the modern replacement, with one tool instead of four and a cleaner syntax. On most distributions `iptables` is now a compatibility wrapper around it.

Learning `ufw` or `firewalld` for daily work and enough `iptables` to read existing rules is the practical split.

---

