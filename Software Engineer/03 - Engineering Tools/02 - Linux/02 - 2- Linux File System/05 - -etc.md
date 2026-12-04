# /etc

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/etc

If you ever have to change how something on a Linux machine behaves, you will almost certainly end up in `/etc`.

This one directory holds the configuration for the entire system.

---

## 1. Configuration in One Place

Network settings, user accounts, which services start at boot, how SSH behaves. All of it is here.

![Common configuration files inside /etc](../images/etc/1785520099429-377394610.png)

The critical detail is that these are plain text files. No registry and no binary database. You read them with `cat` and change them with any editor.

```bash
cat /etc/hostname    # what this machine calls itself
cat /etc/passwd     # every user account on the system
```

---

## 2. A Real-Life Analogy

Think of the fuse box and thermostat panel in a building.

It is one small cupboard. Everything about how the building runs is set from there. Nobody keeps their coat in it. Change a switch and the whole building behaves differently.

`/etc` is that cupboard. Small, boring and completely in charge.

---

## 3. Why Plain Text Wins

- You can read the settings without a special tool.
- You can copy a working config from one machine to another.
- You can put the files in version control and see what changed.
- You can fix a broken system from a rescue prompt with only an editor.

That last one is not theoretical. A misconfigured server is often recoverable precisely because the config is a text file you can still open.

---

## 4. Files Worth Knowing

| File | Controls |
|---|---|
| /etc/passwd | User accounts and their shells |
| /etc/shadow | Password hashes readable only by root |
| /etc/hosts | Local name to address mappings |
| /etc/fstab | Which disks get mounted at boot |
| /etc/ssh/sshd_config | How the SSH server behaves |
| /etc/crontab | Scheduled system jobs |

Each of these gets its own treatment later. Recognising the names now is enough.

---

## 5. Editing Safely

Most files here need root to change. That is your first hint to slow down.

![Copy the file edit it restart the service restore if it broke](../images/etc/1785520099972-725365073.png)

```bash
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
sudo nano /etc/ssh/sshd_config
sudo systemctl restart ssh
```

Take the copy first. It costs one command and turns a bad edit into a two second fix.

> **The classic mistake**
> 
> Editing the SSH config on a remote server and restarting the service while connected over SSH. If the new config is broken you are locked out with no way back in. Keep a second session open until you have confirmed the change works.

---

## 6. Changes Are Not Live

Saving a file in `/etc` rarely changes anything by itself.

Most services read their configuration once at startup. Until you restart the service it keeps running with the old settings. People lose a lot of time to this.

---

