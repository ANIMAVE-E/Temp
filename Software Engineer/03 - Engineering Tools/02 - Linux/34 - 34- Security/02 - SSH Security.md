# SSH Security

*Linux › 34: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/ssh-security

SSH is how you reach a server and it is the first thing anyone attacks. A handful of settings remove almost all of that risk.

---

## 1. The Changes That Matter

![The four settings that make SSH substantially harder to attack](../images/ssh-security/1785571019827-778822156.png)

```bash
# /etc/ssh/sshd_config
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
AllowUsers asha deploy
MaxAuthTries 3
```

```bash
sudo sshd -t                    # validate before restarting
sudo systemctl restart sshd
```

> **Keep a session open**
> 
> Restarting sshd with a broken config while connected over SSH locks you out. Keep your current session open and test the new settings from a second terminal before closing it.

---

## 2. Keys Instead of Passwords

This is the single biggest improvement. A password can be guessed and a key cannot in any practical sense.

```bash
ssh-keygen -t ed25519
ssh-copy-id asha@server
ssh asha@server        # confirm it works
# only then disable password authentication
```

Confirm key login works before turning passwords off. Doing it the other way round is how people lock themselves out of a remote machine.

---

## 3. A Real-Life Analogy

Replacing a combination lock with a key.

Someone can stand at a combination lock and try numbers all day. A key has to be stolen, which is a much harder problem for them.

---

## 4. Limit Who Can Connect

```bash
AllowUsers asha deploy
AllowGroups sshusers
DenyUsers guest test
```

Without this, every account on the machine is a potential entry point, including service accounts that should never log in.

---

## 5. Rate Limiting

```bash
sudo ufw limit ssh

# or with fail2ban
sudo apt install fail2ban
sudo systemctl enable --now fail2ban
```

Automated attempts against any internet facing SSH server run into the thousands per day. Rate limiting turns that into a handful and makes the log readable again.

---

## 6. Changing the Port

```bash
Port 2222
```

This is often recommended and it is not real security. It removes the noise from automated scanners and stops nobody who is actually looking at your server.

Do it if you like a quieter log. Do not treat it as a substitute for keys and rate limiting.

---

## 7. Checking What Is Happening

```bash
sudo grep "Failed password" /var/log/auth.log | wc -l
sudo grep "Accepted" /var/log/auth.log | tail
sudo lastb | head
sudo fail2ban-client status sshd
```

After hardening, failed attempts should still appear and none of them should succeed. Successful logins should all be ones you recognise.

---

