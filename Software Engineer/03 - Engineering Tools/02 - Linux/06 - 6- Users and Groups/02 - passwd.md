# passwd

*Linux › 6: Users and Groups*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/passwd

`passwd` changes passwords. It also does a lot more than that, because it is the front end to the whole account status file.

---

## 1. Changing Your Own

```bash
passwd
```

It asks for your current password first and then the new one twice. No output means it worked.

Nothing you type is echoed. The terminal shows no stars and no dots, which makes people think it is frozen. It is not.

---

## 2. Changing Someone Else's

```bash
sudo passwd asha
```

Root does not need to know the old password. That is the point of root and it is also why root access is effectively total access.

---

## 3. Where the Password Goes

![A password hashed and stored in the root-only shadow file](../images/passwd/1785567364965-643019863.png)

The password is never stored. What is stored is a hash, which is a one way transformation.

When you log in, the system hashes what you typed and compares the result. It can confirm you knew the password without ever holding the password itself.

```bash
sudo grep asha /etc/shadow
```

`/etc/shadow` is readable only by root. Before it existed the hashes sat in world readable `/etc/passwd`, and anyone could copy them and attack them offline.

---

## 4. A Real-Life Analogy

A safe that checks your key without keeping a copy.

It can tell whether the key you brought is the right shape. It does not have a spare in a drawer for someone to steal. Losing the key means cutting a new one and not retrieving the old.

---

## 5. Locking and Unlocking

```bash
sudo passwd -l asha     # lock the account
sudo passwd -u asha     # unlock it
sudo passwd -S asha     # show the status
```

Locking is the right move when someone leaves. It stops access immediately while keeping their files and account intact, so you can still work out what they owned before deleting anything.

---

## 6. Password Ageing

```bash
sudo passwd -e asha              # expire it, forcing a change at next login
sudo chage -M 90 asha            # must change every 90 days
sudo chage -l asha               # show the current settings
```

`-e` is useful when you set a temporary password for someone. They are forced to choose their own the first time they log in, so the one you handed over stops working.

---

## 7. Locked Is Not the Same as Disabled

Locking prevents password login. It does not stop an SSH key from working.

If someone must be fully cut off, lock the password and also remove their `~/.ssh/authorized_keys`. People miss the second step and the account remains reachable.

---

