# userdel

*Linux › 6: Users and Groups*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/userdel

`userdel` removes a user account. The decision it forces on you is what happens to their files.

---

## 1. The Account or Everything

![userdel removing the account while -r also removes the home directory](../images/userdel/1785567364965-646234463.png)

```bash
sudo userdel asha       # account gone, /home/asha stays
sudo userdel -r asha    # account and home directory both gone
```

Without `-r` the home directory remains but now belongs to a user id with no name. `ls -l` shows a bare number where the owner used to be.

---

## 2. Do Not Rush the -r

Deleting a home directory is not recoverable and people keep more in there than they remember. Scripts other things depend on. Keys. Configuration for services.

A safer sequence is to lock first, archive, then delete.

```bash
sudo passwd -l asha                          # stop access now
sudo tar czf /backup/asha.tar.gz /home/asha  # keep a copy
sudo userdel -r asha                         # then remove
```

---

## 3. A Real-Life Analogy

Someone leaves a company.

You disable the keycard on the day they go. You do not empty their desk that afternoon. The desk gets cleared once someone has checked whether anything in it still matters.

---

## 4. Files Elsewhere Are Not Touched

`-r` removes the home directory and mail spool. It does not go looking for files the user owned in other parts of the system.

```bash
sudo find / -user asha 2>/dev/null       # before deleting
sudo find / -nouser 2>/dev/null          # after, orphaned files
```

That second command finds files whose owner no longer exists. Run it occasionally on a long lived server, because these accumulate.

---

## 5. It Refuses While They Are Logged In

```bash
userdel: user asha is currently used by process 4821
```

Deleting an account underneath a running session leaves the system in a strange state, so `userdel` checks first.

```bash
who                  # is the user logged in
sudo pkill -u asha   # end their processes
sudo userdel -r asha
```

---

## 6. The Id Gets Reused

Delete user 1001 and the next account created may well get 1001 again.

Any files left behind with that numeric owner now belong to the new person. This is the concrete reason to either use `-r` or deliberately change ownership of what remains.

```bash
sudo chown -R ravi /home/asha    # hand the files to someone
```

---

