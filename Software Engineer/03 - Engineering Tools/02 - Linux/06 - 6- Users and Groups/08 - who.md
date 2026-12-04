# who

*Linux › 6: Users and Groups*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/who

`who` lists everyone currently logged in. On a shared machine that is genuinely useful to know before you restart anything.

---

## 1. Current Sessions

![who listing every session while whoami reports only yours](../images/who/1785567364966-492931867.png)

```bash
who
asha  pts/0   2026-08-01 09:15 (10.0.0.42)
ravi  pts/1   2026-08-01 10:02 (10.0.0.17)
```

Username, terminal, when they connected and where from. `pts` means a remote or terminal session and `tty` means a physical console.

---

## 2. Why It Matters

Rebooting a server with three people working on it makes you unpopular quickly.

```bash
who                              # anyone here
sudo wall "Rebooting in 5 minutes"   # warn them
sudo shutdown -r +5
```

`wall` writes a message to every logged in terminal. It costs nothing and it is the difference between a planned restart and an outage from someone's point of view.

---

## 3. A Real-Life Analogy

Checking the office before locking up.

You walk the floor to see if anyone is still working. Turning the lights off on someone at their desk is avoidable with one look.

---

## 4. Related Commands

| Command | Shows |
|---|---|
| who | Who is logged in now |
| w | The same plus what each person is running |
| last | Login history including past sessions |
| lastlog | The last login time for every account |

```bash
w         # who is here and what they are doing
last -10  # the ten most recent logins
```

`w` is usually the better one. Knowing that someone is running a database migration changes your reboot plan.

---

## 5. Reading the History

```bash
last asha              # every session for one user
last reboot            # when the machine restarted
last -f /var/log/btmp  # failed login attempts
```

That last one is a security check. A long run of failed attempts for accounts that do not exist is someone scanning you.

---

## 6. What It Does Not Show

`who` reports interactive login sessions. It does not list background processes, service accounts or connections that are not shell logins.

A quiet `who` does not mean an idle machine. For that you want `ps` or `top`, which come in a later module.

---

