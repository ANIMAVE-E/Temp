# useradd

*Linux › 6: Users and Groups*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/useradd

Linux was built for many people sharing one machine. Every process runs as some user and every file belongs to one. `useradd` is how a new user comes into existence.

---

## 1. What Creating a User Involves

![The four things that make up a new user account](../images/useradd/1785567364962-631173022.png)

An account is not one thing. It is a record in `/etc/passwd`, a password entry in `/etc/shadow`, a group of the same name and usually a home directory.

```bash
sudo useradd -m -s /bin/bash asha
```

`-m` creates the home directory. `-s` sets the login shell. Without `-m` the account exists and has nowhere to live, which causes confusing errors at first login.

---

## 2. useradd or adduser

![useradd as the low level tool and adduser as the friendly wrapper](../images/useradd/1785567364965-580895071.png)

On Debian and Ubuntu there are two commands and they are not the same.

`useradd` is the low level tool. It does exactly what you ask and nothing more, which is why the flags above are needed.

`adduser` is a script wrapped around it. It asks for a password, creates the home directory, copies in the default files and generally does the sensible thing.

```bash
sudo adduser asha    # interactive and does the setup for you
```

Use `adduser` by hand and `useradd` in scripts, because a script cannot answer questions.

---

## 3. A Real-Life Analogy

Onboarding someone at a company.

Adding their name to the staff list is one step. They also need a desk, a keycard and a team. `useradd` without flags is only the staff list entry.

---

## 4. Reading /etc/passwd

```bash
grep asha /etc/passwd
asha:x:1001:1001:Asha:/home/asha:/bin/bash
```

| Field | Means |
|---|---|
| asha | Username |
| x | Password is in /etc/shadow not here |
| 1001 | User id |
| 1001 | Primary group id |
| Asha | A comment field usually the real name |
| /home/asha | Home directory |
| /bin/bash | Login shell |

The file is world readable, which is why the password moved out of it long ago.

---

## 5. Useful Flags

```bash
sudo useradd -m -s /bin/bash -G devs,docker ravi
sudo useradd -r -s /usr/sbin/nologin appsvc
```

`-G` adds secondary groups at creation. `-r` makes a system account for a service, and `nologin` as the shell means nobody can log in with it.

That second line is the standard shape for a service account. It owns files and runs a daemon and is not a person.

---

## 6. User Ids Matter More Than Names

The kernel does not know about names. It works with numbers, and the name is a lookup for humans.

This becomes visible when you copy files between machines. A file owned by uid 1001 arrives on a system where 1001 is someone else, and now that person owns your files. Backups and container volumes both hit this.

---

## 7. The Account Is Locked Until You Set a Password

```bash
sudo useradd -m asha
sudo passwd asha        # now they can actually log in
```

`useradd` does not prompt for one. The account exists with no usable password, which means no password login is possible until you set it.

---

