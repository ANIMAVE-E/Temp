# ssh-keygen

*Linux › 17: SSH*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/ssh-keygen

`ssh-keygen` creates the key pair that lets you log in without a password. It is the first thing to do on any machine you will connect from.

---

## 1. Generating a Pair

```bash
ssh-keygen -t ed25519 -C "asha@laptop"
```

This creates two files. `~/.ssh/id_ed25519` is the private key and never leaves your machine. `~/.ssh/id_ed25519.pub` is the public key and is meant to be shared.

Use `ed25519`. It is shorter, faster and at least as secure as the older RSA keys, and every current server supports it.

---

## 2. The Passphrase

It asks for one and you should give it one.

Without a passphrase, anyone who copies the private key file has your access. With one, the file is useless to them on its own.

```bash
ssh-add ~/.ssh/id_ed25519      # unlock it once per session
```

The agent holds the unlocked key, so the passphrase is typed once rather than on every connection. That removes the usual reason people skip it.

---

## 3. A Real-Life Analogy

A key and a lock you hand out.

You keep the key. You give copies of the lock to every building you want to enter. Anyone can see the lock and only your key opens it.

---

## 4. Installing the Public Key

![The public key installed on the server while the private key stays with you](../images/ssh-keygen/1785570108432-153803843.png)

```bash
ssh-copy-id asha@server

# or by hand
cat ~/.ssh/id_ed25519.pub | ssh asha@server \
  'mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys'
```

`ssh-copy-id` appends the key and sets the permissions correctly. Doing it by hand is fine as long as you use `>>` and not `>`, which would remove everyone else's access.

---

## 5. Permissions Must Be Strict

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/authorized_keys
```

SSH refuses to use a private key that other users can read, and refuses to honour an `authorized_keys` file in a group writable directory.

Those refusals are correct and they are the most common reason key login silently falls back to asking for a password.

---

## 6. Different Keys for Different Places

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_prod -C "production"

# ~/.ssh/config
Host prod
    IdentityFile ~/.ssh/id_prod
```

Separate keys mean you can revoke access to one system without changing every other. Worth doing for anything production.

---

## 7. Inspecting and Changing

```bash
ssh-keygen -lf ~/.ssh/id_ed25519.pub    # show the fingerprint
ssh-keygen -p -f ~/.ssh/id_ed25519      # change the passphrase
ssh-keygen -y -f ~/.ssh/id_ed25519      # regenerate the public key
```

That last one is useful when you still have the private key and lost the `.pub` file. The public key can always be derived again.

---

