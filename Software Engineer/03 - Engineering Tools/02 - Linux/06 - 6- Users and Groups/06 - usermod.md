# usermod

*Linux › 6: Users and Groups*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/usermod

`usermod` changes an existing account. It is the command you will use most in this module and it contains the single most damaging flag mistake in Linux administration.

---

## 1. The Flag That Matters

![usermod -G replacing every secondary group while -aG appends](../images/usermod/1785567364966-170969564.png)

```bash
sudo usermod -aG devs asha     # add asha to devs, keep her other groups
sudo usermod -G devs asha      # asha is now ONLY in devs
```

Those two lines look almost identical and do very different things.

`-G` on its own sets the complete list of secondary groups. Anything not named is removed. Run it on your own account and you can drop yourself out of `sudo`, which locks you out of fixing it.

> **Always -aG**
> 
> The a stands for append. There is essentially no situation where you want -G without it. Type them together as one habit and the problem never arises.

---

## 2. Other Common Changes

```bash
sudo usermod -s /bin/zsh asha        # change the login shell
sudo usermod -l anita asha           # rename the account
sudo usermod -d /data/asha -m asha   # move the home directory
sudo usermod -L asha                 # lock
sudo usermod -U asha                 # unlock
```

`-m` alongside `-d` actually moves the files. Without it the account points at a new location that does not exist yet.

---

## 3. A Real-Life Analogy

Updating someone's building access.

Adding a door is a small change. Handing over a completely new list of doors is a different action entirely, and it silently removes every door not on the new list. Same form and one checkbox apart.

---

## 4. Group Changes Need a New Login

This confuses everyone the first time.

```bash
sudo usermod -aG docker asha
docker ps    # still permission denied
```

Group membership is attached to your session when you log in. An existing session keeps the groups it started with.

```bash
id            # what the system says
groups        # what your current session actually has
```

If those two disagree, log out and back in. On a server that means a fresh SSH session and not just a new terminal tab.

---

## 5. Renaming Is Incomplete

`usermod -l` changes the login name and nothing else.

The home directory keeps the old name. The primary group keeps the old name. Anything referencing the old name in a config file keeps referencing it.

```bash
sudo usermod -l anita -d /home/anita -m asha
sudo groupmod -n anita asha
```

Renaming properly takes both commands, and it is often less work to create a new account and move the files.

---

## 6. Expiring an Account

```bash
sudo usermod -e 2026-12-31 contractor   # disable after this date
sudo usermod -e "" contractor           # remove the expiry
```

Genuinely useful for temporary access. The account switches off on its own and nobody has to remember to do it.

---

