# Login

*Linux › 25: Linux Boot Process*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/login

The last stage of boot is offering a way in. What happens between typing a password and getting a prompt is worth understanding.

---

## 1. Getting a Prompt

![Credentials being checked before a shell is started](../images/login/1785570537899-14438060.png)

On a text console, `systemd` starts `getty`, which prints the login prompt. On a desktop it starts a display manager instead.

Over the network, `sshd` does the same job for a remote connection.

---

## 2. How Credentials Are Checked

```bash
ls /etc/pam.d/
cat /etc/pam.d/sshd
```

Authentication goes through PAM, which is a stack of pluggable modules. That is how one system supports passwords, keys, two factor tokens and LDAP without every program knowing about each.

It is also why a failed login can be caused by an account restriction rather than a wrong password, and the message rarely distinguishes them.

---

## 3. A Real-Life Analogy

Reception checking you against a list before issuing a badge.

The check and what you can do afterwards are separate. Being recognised does not automatically mean every door opens.

---

## 4. What Runs at Login

```bash
# login shells, in order
/etc/profile
~/.bash_profile  or  ~/.bash_login  or  ~/.profile

# interactive non-login shells
/etc/bash.bashrc
~/.bashrc
```

This distinction explains a common confusion. An SSH login reads `.bash_profile` and a new terminal tab on a desktop reads `.bashrc`.

```bash
# in ~/.bash_profile
[ -f ~/.bashrc ] && . ~/.bashrc
```

Most people put everything in `.bashrc` and source it from `.bash_profile`, so both paths end up the same.

---

## 5. Who Is Logged In

```bash
who
w
last -10
lastlog
```

`w` is the more useful one, because it shows what each person is running as well as that they are there.

---

## 6. When Login Fails

```bash
sudo tail -50 /var/log/auth.log
sudo journalctl -u sshd -n 50
sudo passwd -S asha            # is the account locked
sudo chage -l asha             # has the password expired
```

A locked account, an expired password and a wrong shell all produce a login that fails without explaining itself. Those two commands check the first two.

---

## 7. A Shell That Does Not Exist

```bash
grep asha /etc/passwd
asha:x:1001:1001::/home/asha:/bin/zsh

which zsh || echo "not installed"
sudo usermod -s /bin/bash asha
```

If a user's login shell is not installed, authentication succeeds and the session ends immediately. It looks exactly like a rejected password and it is not.

---

