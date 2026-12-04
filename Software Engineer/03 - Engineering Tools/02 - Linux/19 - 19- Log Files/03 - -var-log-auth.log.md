# /var/log/auth.log

*Linux › 19: Log Files*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/var-log-auth-log

`/var/log/auth.log` records authentication. Logins, `sudo` use, SSH connections and every failed attempt. It is the first file to read after any security question.

---

## 1. What Is Recorded

```bash
sudo tail -50 /var/log/auth.log        # Debian and Ubuntu
sudo tail -50 /var/log/secure          # Red Hat and Fedora
```

Successful logins, failed passwords, key based authentication, `sudo` commands and account changes.

---

## 2. Spotting an Attack

![Repeated failures from one source in the authentication log](../images/var-log-auth-log/1785570109823-908582676.png)

```bash
sudo grep "Failed password" /var/log/auth.log | tail -20
sudo grep "Failed password" /var/log/auth.log | \
  awk '{print $(NF-3)}' | sort | uniq -c | sort -rn | head
```

The second command counts failures per source address. Any internet facing SSH server shows thousands, which is background noise rather than a targeted attack.

What matters is a single address with a very high count, or failures for usernames that actually exist on the machine.

---

## 3. A Real-Life Analogy

The door entry log.

Every card swipe, successful or not. Someone trying forty cards at three in the morning is visible in it and invisible everywhere else.

---

## 4. Checking sudo Use

```bash
sudo grep sudo /var/log/auth.log | tail -20
sudo grep "COMMAND=" /var/log/auth.log | tail
```

Every `sudo` invocation is logged with the user, the directory and the exact command. On a shared server this is the record of who changed what.

---

## 5. Successful Logins

```bash
sudo grep "Accepted" /var/log/auth.log | tail
last -20
lastb -20        # failed attempts
```

`Accepted publickey` against `Accepted password` tells you which method was used, which matters if you believe password login is disabled.

---

## 6. Reducing the Noise

```bash
sudo apt install fail2ban
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd
```

`fail2ban` reads this log and blocks addresses that fail repeatedly. It turns thousands of daily attempts into a handful, which makes the log readable again.

> **The change that removes most of it**
> 
> Disabling password authentication in sshd_config and using keys only stops brute force attempts succeeding at all. The attempts continue and none of them can work.

---

## 7. It Is a Target

Anyone who gains root can edit this file. A local log alone is not evidence of anything on a machine that may have been compromised.

Shipping authentication logs to a separate server is the standard answer, because an attacker on one machine cannot edit what has already left it.

---

