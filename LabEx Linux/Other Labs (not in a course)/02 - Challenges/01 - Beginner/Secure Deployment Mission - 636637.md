# Secure Deployment Mission

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | SSH Remote Access, Permission Modes, Configuration Files, Terminal File Editing, Remote File Transfer |
| Lab page | [https://labex.io/labs/secure-deployment-mission-636637](https://labex.io/labs/secure-deployment-mission-636637) |

> In this challenge, you will secure a deployment pipeline by setting up SSH keys and transferring data with integrity checks.

## Steps

1. Introduction
2. Identity Generation (ssh-keygen) *(checked)*
3. Access Installation (ssh-copy-id) *(checked)*
4. Connection Shortcut (SSH Config) *(checked)*
5. Code Deployment (rsync) *(checked)*
6. Summary

---

## 1. Introduction

**Scenario:** Automate secure deployment for a new web app.
**Goal:** Replace manual password entry with automatable SSH keys and aliases.

**Your Mission:**

1. **Secure Access**: Generate keys (`ssh-keygen`).
2. **Authorize**: Install keys on simulated server (`ssh-copy-id`).
3. **Shortcut**: Create SSH alias (`~/.ssh/config`).
4. **Deploy**: Sync code (`rsync`).

## 2. Identity Generation (ssh-keygen)

Create your secure identity (Private/Public Key Pair).

### Tasks

1. **Create the Key Pair**: Generate a 2048-bit RSA SSH key pair.
2. **Use Default Answers**: Accept the default file location and leave the passphrase empty.

### Requirements

- Generate both `~/.ssh/id_rsa` and `~/.ssh/id_rsa.pub`.
- Use RSA with a 2048-bit key size.
- Store the key pair in the default `~/.ssh/` location.

### Examples

```bash
ssh-keygen -t rsa -b 2048
```

### Hints

<details>
<summary>Hint: Keep the default destination</summary>

Generate an RSA key pair, accept the default `~/.ssh/id_rsa` path, and leave the passphrase empty when prompted.

</details>

*This step is checked by the lab.*

## 3. Access Installation (ssh-copy-id)

Install your "Lock" (Public Key) on the server.

Target User: `deployer`. Password: `deploypass`.

### Tasks

1. **Install the Public Key**: Copy your public key to `deployer@localhost`.
2. **Test the Login**: Open an SSH session to `deployer@localhost` and then exit.

### Requirements

- Install the key for user `deployer` on `localhost`.
- Use the password `deploypass` when `ssh-copy-id` asks for it.
- Confirm that you can log in as `deployer` after installing the key.

### Examples

```bash
ssh-copy-id deployer@localhost
## Login test
ssh deployer@localhost
exit
```

### Hints

<details>
<summary>Hint: Install the public key remotely</summary>

Use the SSH helper that copies your public key into the remote user's `authorized_keys`, then test a normal SSH login to confirm it worked.

</details>

*This step is checked by the lab.*

## 4. Connection Shortcut (SSH Config)

Create an alias `production` to simplify connections.

### Tasks

1. **Edit Config**: Open `~/.ssh/config`.
2. **Define Alias**: Add a host entry named `production`.
3. **Set Connection Details**: Configure `HostName localhost` and `User deployer` for that alias.

### Requirements

- Create or edit `~/.ssh/config`.
- Add a `Host production` block.
- Inside that block, set `HostName` to `localhost` and `User` to `deployer`.

### Examples

```plaintext
Host myserver
    HostName 1.2.3.4
    User admin
```

### Hints

<details>
<summary>Hint: SSH config block</summary>

Add one host block in `~/.ssh/config` where the alias is `production` and the real destination is `localhost` as user `deployer`.

</details>

*This step is checked by the lab.*

## 5. Code Deployment (rsync)

Deploy the `webapp` folder to `production`.

### Tasks

1. **Deploy**: Sync `~/project/webapp` to `production:~/`.
2. **Flags**: Archive (`-a`) and Verbose (`-v`).

### Requirements

- Copy the local directory `~/project/webapp` to the remote destination `production:~/`.
- Use `rsync` with both archive and verbose flags.
- The remote copy must preserve the `webapp` directory name.

### Examples

```bash
rsync -av ~/project/webapp production:~/
```

### Hints

<details>
<summary>Hint: Use the SSH alias you created</summary>

Run `rsync` against the host alias `production` instead of typing `deployer@localhost` again, and use the archive plus verbose flags in the same command.

</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully built a secure, professional deployment pipeline.

1. **Identity**: You generated RSA keys to secure your connection.
2. **Access**: You installed your public key on the server (`deployer`) to enable passwordless login.
3. **Efficiency**: You configured `~/.ssh/config` to create a `production` alias.
4. **Deployment**: You used `rsync` with your alias to securely deploy the web application.

You are now ready to manage servers like a pro!

