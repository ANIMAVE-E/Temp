# chown

*Linux › 5: File Permissions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/chown

`chmod` decides what the owner may do. `chown` decides who the owner is.

---

## 1. Changing the Owner

![chown transferring ownership of a file to another user](../images/chown/1785567216065-247810151.png)

```bash
sudo chown ravi report.txt          # change the user
sudo chown ravi:devs report.txt     # change user and group together
sudo chown :devs report.txt         # change only the group
```

The colon separates user from group. Leaving one side blank leaves that side alone.

---

## 2. It Almost Always Needs root

![A normal user unable to give a file away while root can](../images/chown/1785567216065-843712095.png)

You cannot give your own file to somebody else. That sounds unhelpful until you see why.

If users could hand files over, anyone could dodge a disk quota by creating huge files and assigning them to a colleague. Ownership changes are therefore reserved for root.

---

## 3. A Real-Life Analogy

Transferring the deed to a house.

You cannot simply write a new name on it. It goes through an authority who records the change. Otherwise property could be pushed onto people who never agreed to it.

---

## 4. Where You Will Actually Use It

The common case is a web server or database that cannot read its own files.

```bash
sudo chown -R www-data:www-data /var/www/site
sudo chown -R postgres:postgres /var/lib/postgresql
```

Services run as their own user. Files copied in as root belong to root, and the service then gets permission denied on data that is sitting right there.

> **The pattern to recognise**
> 
> A service starts and immediately fails with a permission error on a file that clearly exists. Run ls -l on the file and compare the owner against the user the service runs as. They will not match.

---

## 5. Recursive Ownership

```bash
sudo chown -R asha:asha /home/asha
```

`-R` walks the whole tree. This is the standard repair after restoring a backup or copying a home directory, because the files arrive owned by whoever did the copying.

---

## 6. Copying Ownership From Another File

```bash
sudo chown --reference=good.txt broken.txt
```

Useful when one file in a directory works and another does not. Instead of reading the owner and typing it back, point `chown` at the file that is already correct.

---

## 7. Symbolic Links

By default `chown` follows a link and changes the target rather than the link itself.

```bash
sudo chown -h ravi link.txt    # change the link and not its target
```

This matters in a recursive change. Without care you can end up altering ownership of files far outside the directory you meant to touch.

---

