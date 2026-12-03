# SSH Key-Based Auth

*Linux › Security Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-ssh-key-based-auth

Shaurya was the only platform engineer at a 140 person SaaS company in Hyderabad that sold billing software to clinics. Sixty Ubuntu servers ran on AWS, and twenty two engineers could reach them. Most of them logged in as a shared user called `deploy`, and over three years that user's `authorized_keys` file had grown to 41 lines. Nobody knew who owned half of them.

Then a contractor's engagement ended badly, and the CTO asked a simple question on a Monday morning: "Can that person still get into production?" Shaurya could not answer. Finding the right lines and removing them from sixty servers by hand took two full days. During the cleanup Shaurya also found a private key with no passphrase sitting in an old Jenkins backup on S3, a key that opened every server.

![Map of this topic. A black header node reads SSH Key-Based Auth and points to six parts in two rows. First row: Key pairs, private stays and public travels. Strong keys, Ed25519, passphrase and agent. authorized_keys, options that limit a key. Second row: Debugging logins, ssh -v and server logs. Certificates, keys that expire on time. Interview questions, what they really ask.](../images/linux-ssh-key-based-auth/1796022560032-37151653.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Key-Based Auth Really Means

> 💡 **In one line**
> 
> SSH key based authentication proves who you are by showing that you hold a private key matching a public key the server already trusts, so no password ever crosses the network and nothing reusable is stored on the server.

With a password, the secret itself travels to the server, and anyone who guesses or phishes it can log in from anywhere. With a key pair, the secret never leaves your machine. Your client signs data unique to this one connection with the private key, and the server checks that signature with the public key on file.

A bot can try thousands of passwords an hour against port 22. It cannot guess an Ed25519 private key. The real risks move elsewhere: keys without a passphrase, keys nobody removes, and keys that can do far more than they need to.

---

## 2. Which File Lives Where

Most key problems are really file problems. Here is every file involved in one login and the machine it belongs on.

![Two rows showing one key login. First row on the laptop: the private key id_ed25519 with mode 600, highlighted in yellow, feeds ssh-agent, which holds the unlocked key, which feeds the ssh client, which signs session data. An arrow goes down to the second row on the server: sshd reads sshd_config, then checks the user's .ssh authorized_keys file of public keys with mode 600, highlighted in yellow, and finally a shell is opened for that one user, shown in black.](../images/linux-ssh-key-based-auth/1796022560813-579044931.png)

*The private key never leaves the laptop. The server only ever stores public keys.*

| File | Machine | What it holds | Safe permissions |
|---|---|---|---|
| ~/.ssh/id_ed25519 | Your laptop | The private key, ideally encrypted with a passphrase | 600 |
| ~/.ssh/id_ed25519.pub | Your laptop, copied anywhere | The public key, one line of text | 644 |
| ~/.ssh/authorized_keys | Server, per user | Public keys allowed to log in as that user | 600, inside a 700 folder |
| /etc/ssh/sshd_config and sshd_config.d/ | Server | Daemon settings such as PasswordAuthentication | 644, owned by root |
| ~/.ssh/known_hosts | Your laptop | Host keys of servers you trust | 644 |

`authorized_keys` is per user. A shared user with 41 anonymous keys means every one of those people looks identical in the logs.

---

## 3. Making a Strong Key

Create one key per person per device, so one lost laptop can be revoked alone.

```bash
ssh-keygen -t ed25519 -a 100 -C "shaurya@acme-laptop-2026"
```

*`-t ed25519` picks the modern key type. `-a 100` runs 100 rounds of key derivation on the passphrase, so a stolen key file is much slower to brute force. `-C` sets a comment that names the person and the device.*

Output on a laptop with OpenSSH 9; your fingerprint will differ.

```plaintext
Generating public/private ed25519 key pair.
Enter passphrase (empty for no passphrase):
Enter same passphrase again:
Your identification has been saved in /home/shaurya/.ssh/id_ed25519
Your public key has been saved in /home/shaurya/.ssh/id_ed25519.pub
The key fingerprint is:
SHA256:4TTypqd+AgHLrUNQuJO4QvkcqUZAH/DjtoPByDiw0UU shaurya@acme-laptop-2026
```

`ssh-keygen -lf` prints a fingerprint, and on a whole `authorized_keys` file it prints one line per key.

```bash
ssh-keygen -lf ~/.ssh/id_ed25519.pub
```

```plaintext
256 SHA256:4TTypqd+AgHLrUNQuJO4QvkcqUZAH/DjtoPByDiw0UU shaurya@acme-laptop-2026 (ED25519)
```

| Key type | How to create it | Where it fits |
|---|---|---|
| Ed25519 | ssh-keygen -t ed25519 | Default for every new key; small, fast and strong |
| Ed25519 on a hardware key | ssh-keygen -t ed25519-sk | Private key lives on a FIDO2 security key; needs a touch to log in |
| RSA 3072 or 4096 | ssh-keygen -t rsa -b 4096 | Older appliances or systems that cannot accept Ed25519 |
| DSA | not available | Removed from OpenSSH 10.0; replace any you find |

> **Note**
> 
> RSA keys still work. What current OpenSSH refuses by default is the old SHA1 based ssh-rsa signature, so that error usually means a very old client or server, not a bad key.

---

## 4. Passphrases and ssh-agent

A private key without a passphrase works instantly for whoever copies it, like the one Shaurya found in S3. A passphrase encrypts the file. `ssh-agent` removes the pain of typing it: you unlock the key once, the agent holds it in memory, and every ssh command asks the agent to sign.

```bash
eval "$(ssh-agent -s)"
ssh-add -t 8h ~/.ssh/id_ed25519
ssh-add -l
```

*`ssh-agent -s` starts an agent and prints the variables your shell needs. `ssh-add -t 8h` loads the key for 8 hours only, so it locks itself at the end of the work day. `ssh-add -l` lists loaded keys.*

```plaintext
Agent pid 48213
Enter passphrase for /home/shaurya/.ssh/id_ed25519:
Identity added: /home/shaurya/.ssh/id_ed25519 (shaurya@acme-laptop-2026)
Lifetime set to 28800 seconds
256 SHA256:4TTypqd+AgHLrUNQuJO4QvkcqUZAH/DjtoPByDiw0UU shaurya@acme-laptop-2026 (ED25519)
```

Most desktops already run an agent. `AddKeysToAgent yes` in `~/.ssh/config` loads a key the first time you use it.

#### Agent forwarding is a trap

`ssh -A` forwards your agent, and anyone with root on that server can then sign logins as you while you stay connected. Use ProxyJump, `ssh -J bastion app-01`, so your keys are never usable on the bastion.

---

## 5. authorized_keys and the Server Side

Each line of `authorized_keys` is one public key, optionally preceded by options that limit what the key may do. Options are the best defence for automation keys.

```plaintext
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOBl5q3Yk7cXr2Vh0mJmQ3S8rL0aW9v2b1n3c4d5e6f7 shaurya@acme-laptop-2026
restrict,from="10.20.0.0/16",command="/usr/local/bin/deploy.sh" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ9kq2Wm4tB8xY1zA3cD5eF7gH9iJ0kL2mN4oP6qR8sT ci-github-actions
```

*/home/deploy/.ssh/authorized_keys. The second line is a CI key that can run only one script, only from inside the VPC.*

- **restrict:** turns off port, agent and X11 forwarding and the PTY in one word. Add back only what is needed, such as `restrict,pty`.
- **from=:** the key works only from these addresses or CIDR ranges. A leaked CI key is useless from a home network.
- **command=:** the server always runs this command instead; the requested one is in `SSH_ORIGINAL_COMMAND`.
- **expiry-time=:** the key stops working after this time, handy for a one week vendor visit.

On Ubuntu 24.04, files in `/etc/ssh/sshd_config.d/` are read before the rest of the main file and the first value read wins, so give your drop in file a name that sorts early.

```plaintext
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
AuthenticationMethods publickey
PermitRootLogin no
MaxAuthTries 3
```

*/etc/ssh/sshd_config.d/01-keys-only.conf*

```bash
sudo sshd -t && sudo sshd -T | grep -E '^(passwordauthentication|authenticationmethods) '
sudo systemctl reload ssh
```

*Test the syntax, print the effective values, then reload. The unit is `ssh` on Ubuntu and `sshd` on RHEL, Rocky and Amazon Linux. Keep your current session open until a new login works.*

```plaintext
passwordauthentication no
authenticationmethods publickey
```

---

## 6. Debugging a Key That Will Not Work

"Permission denied (publickey)" rarely explains itself. Look from both sides.

```bash
ssh -v -i ~/.ssh/id_ed25519 deploy@10.20.4.11 2>&1 | grep -E 'Offering|Server accepts|Authenticated|denied'
```

*`-v` prints each step of the handshake. Use `-vvv` when you need everything.*

A healthy login on a recent OpenSSH client looks like this:

```plaintext
debug1: Offering public key: /home/shaurya/.ssh/id_ed25519 ED25519 SHA256:4TTypqd+AgHLrUNQuJO4QvkcqUZAH/DjtoPByDiw0UU explicit
debug1: Server accepts key: /home/shaurya/.ssh/id_ed25519 ED25519 SHA256:4TTypqd+AgHLrUNQuJO4QvkcqUZAH/DjtoPByDiw0UU explicit
Authenticated to 10.20.4.11 ([10.20.4.11]:22) using "publickey".
```

If the key is offered but never accepted, the server logs say why: `sudo journalctl -u ssh -n 20` on Ubuntu, `-u sshd` on RHEL.

```plaintext
sshd[2214]: Authentication refused: bad ownership or modes for directory /home/deploy/.ssh
sshd[2214]: Connection closed by authenticating user deploy 10.20.1.7 port 51834 [preauth]
```

1. **Right user and key:** confirm the user in the command and the key shown on the Offering line.
2. **Key really on the server:** compare `ssh-keygen -lf ~/.ssh/authorized_keys` on the server with your fingerprint.
3. **Permissions:** home not group or world writable, `~/.ssh` at 700, `authorized_keys` at 600, all owned by the user. sshd checks this because StrictModes is on by default.
4. **SELinux labels on RHEL:** if the file was copied in by hand, run `restorecon -Rv ~/.ssh` as that user.
5. **One key per line:** a key broken across two lines is silently skipped. With many keys in the agent, pass `-i` and `-o IdentitiesOnly=yes` so MaxAuthTries is not used up.

---

## 7. Rotation, Offboarding and SSH Certificates

Plain keys never expire, so every key added is a promise to remember it forever. There are two honest fixes. The first is central management: Ansible pushes a reviewed key list from Git, so removing a person is one commit. The second is **SSH certificates**. Every server trusts one certificate authority key, and people get short lived certificates instead of permanent entries.

![SSH certificate flow in two rows. First row: the user CA key, kept offline or in a vault and shown in black, is used by ssh-keygen -s, highlighted in yellow, to sign a public key and produce id_ed25519-cert.pub, valid for 8 hours. An arrow goes down to the second row: the server trusts the CA through TrustedUserCAKeys, checks the principal and expiry time, highlighted in yellow, and allows the login without any authorized_keys edit, shown in black.](../images/linux-ssh-key-based-auth/1796022561491-568609600.png)

*Servers trust one CA key. People get certificates that expire by themselves.*

```bash
ssh-keygen -t ed25519 -f ~/ca/user_ca -C "acme user CA"
ssh-keygen -s ~/ca/user_ca -I shaurya@acme -n deploy,shaurya -V +8h ~/.ssh/id_ed25519.pub
ssh-keygen -L -f ~/.ssh/id_ed25519-cert.pub
```

*Create the CA once and guard it. `-s` signs, `-I` sets the key ID that appears in server logs, `-n` lists the usernames (principals) allowed, and `-V +8h` makes it expire in 8 hours.*

```plaintext
Signed user key /home/shaurya/.ssh/id_ed25519-cert.pub: id "shaurya@acme" serial 0 for deploy,shaurya valid from 2026-11-30T09:41:00 to 2026-11-30T17:42:19
/home/shaurya/.ssh/id_ed25519-cert.pub:
        Type: ssh-ed25519-cert-v01@openssh.com user certificate
        Key ID: "shaurya@acme"
        Valid: from 2026-11-30T09:41:00 to 2026-11-30T17:42:19
        Principals:
                deploy
                shaurya
        Critical Options: (none)
```

*Trimmed output of the last two commands. The client picks up the -cert.pub file next to the key automatically.*

On every server you add `TrustedUserCAKeys /etc/ssh/user_ca.pub` and reload sshd. In larger teams signing sits behind single sign on, through tools such as HashiCorp Vault's SSH secrets engine or Teleport, so a certificate is issued only after an SSO and MFA login.

---

## 8. Shaurya's Fix, Done Properly

Shaurya rolled the change out over two weeks, one environment at a time.

1. **Inventory:** a loop ran `ssh-keygen -lf ~/.ssh/authorized_keys` on all sixty servers and collected every fingerprint into one sheet.
2. **Revoke the leak:** the passphrase free Jenkins key was removed everywhere on day one and the S3 backup deleted.
3. **Personal keys:** each engineer created an Ed25519 key with a passphrase, one per laptop, named in the comment.
4. **Certificate authority:** the CA key went into Vault, and every server got `TrustedUserCAKeys`. Certificates last 8 hours.
5. **Automation keys:** the CI key got `restrict`, `from=` for the runner subnet, and a forced `command=`.
6. **Keys only:** the drop in file switched passwords off, tested with `sshd -t` and `sshd -T` before each reload.

```bash
#!/usr/bin/env bash
set -euo pipefail

while read -r host; do
  printf '== %s\n' "$host"
  ssh -n -o BatchMode=yes -o ConnectTimeout=5 "deploy@${host}" \
    'ssh-keygen -lf ~/.ssh/authorized_keys' || printf 'FAILED %s\n' "$host"
done < hosts.txt
```

*key-inventory.sh. `-n` stops ssh from eating the host list on stdin, and `BatchMode=yes` fails instead of prompting.*

Six weeks later a QA engineer left. Shaurya disabled the SSO account at 11:05 AM, the last certificate expired by 7 PM, and no file on any server changed. The CTO's Monday question now took ten seconds to answer.

> 💡 **What changed**
> 
> Access stopped being a pile of permanent files and became something issued, limited and expiring. Revoking it became a property of the system, not a two day chore.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a key without a passphrase is only as safe as every backup and laptop it lands on.
- Reality: plain keys never expire, so removal must be planned, automated or replaced by certificates.
- Reality: options like restrict and from= make a stolen automation key nearly useless.

**❌ Cons**

- Myth: keys are always safer than passwords, whatever you do with them.
- Myth: once a key is set up you never have to think about it again.
- Myth: a key in authorized_keys can only log in, so it cannot do much harm.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One shared key for the whole team | No way to remove one person; logs show no names | One key per person per device, with a clear comment |
| No passphrase on a personal key | A leaked file works instantly anywhere | Use a passphrase plus ssh-agent with a time limit |
| Using ssh -A to reach inner servers | Root on the bastion can use your agent | Use ProxyJump with ssh -J |
| Turning off passwords without testing | Everyone is locked out, including you | Run sshd -t, keep a session open, test a new login |

---

## 10. Interview Questions on This Topic

Expect a follow up of "how would you do it at scale?"

| Question | What a strong answer includes |
|---|---|
| How does SSH key login work? | Client signs session data with the private key; server verifies with the stored public key; no secret sent |
| Why use a passphrase if keys are already secure? | The file can leak; passphrase encrypts it; ssh-agent removes the typing pain |
| Permission denied (publickey). What do you check? | ssh -v, server logs, permissions, right user, SELinux labels, MaxAuthTries |
| How do you remove a leaver's access on 200 servers? | Central key management from Git, or SSH certificates that expire |

#### A weak answer and a strong one

> I generate a key with ssh-keygen, copy it to the server with ssh-copy-id and then log in without a password.

> The private key stays on my laptop with a passphrase, and only the public key goes into authorized_keys. The client signs data unique to the session and sshd verifies it, so nothing reusable crosses the wire. In my last team plain keys became unmanageable, so we moved to an SSH CA with 8 hour certificates, and offboarding became disabling one SSO account.

---

## 11. Try This Today

Use WSL, a Multipass VM or a free tier EC2 instance. It takes about 30 minutes.

- **Make a key:** run `ssh-keygen -t ed25519 -a 100 -C "you@laptop"` with a passphrase, then load it with `ssh-add -t 1h`.
- **Install it:** use `ssh-copy-id` to put it on the machine and log in. Check `ssh-keygen -lf ~/.ssh/authorized_keys` on the server.
- **Break it:** run `chmod 777 ~/.ssh` on the server, try again, and find the refusal in `journalctl -u ssh`. Then set it back to 700.
- **Restrict it:** add `restrict,command="uptime"` before a second key and see that any command you send only prints uptime.
- **Sign it:** create a test CA, sign your key with `-V +1h`, set TrustedUserCAKeys and log in with the certificate.

---

## 12. Key Takeaways

- Key based auth proves you hold a private key; the server stores only public keys, and no secret crosses the network.
- Use Ed25519, one key per person per device, a clear comment and a passphrase unlocked through ssh-agent.
- authorized_keys options such as restrict, from= and command= shrink what an automation key can do.
- For Permission denied (publickey), read ssh -v and the sshd logs, then check permissions and the user.
- Plain keys never expire; manage them from Git or move to SSH certificates with short lifetimes.
- Next up is **SELinux/AppArmor (Concept)**, which shows how Linux can stop even a logged in process from touching files it has no business with.
