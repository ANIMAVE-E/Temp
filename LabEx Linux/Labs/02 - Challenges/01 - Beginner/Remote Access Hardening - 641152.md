# Remote Access Hardening

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | SSH Remote Access, File Creation, Output Redirection, Permission Modification, Secure Remote Access, Network Connection Inspection, Connectivity Testing, Attack Surface |
| Lab page | [https://labex.io/labs/remote-access-hardening-641152](https://labex.io/labs/remote-access-hardening-641152) |

> In this challenge, you will secure the remote management interface of your server. You will configure SSH key authentication and verify the connectivity using port analysis tools.

## Steps

1. Introduction
2. Generate and Install SSH Key *(checked)*
3. Audit Network Ports *(checked)*
4. Summary

---

## 1. Introduction

In **Phase 2: Remote Access Hardening**, you focus on securing the server's entry points. Managing servers via passwords is a security risk. You need to transition the authentication method to use **SSH Keys**.

**Goals:**

1. **Generate** a new SSH key pair.
2. **Configure** the server to accept this key for the `labex` user.
3. **Audit** listening network ports to ensure only expected services are exposed.

## 2. Generate and Install SSH Key

To improve the server's security posture, you must transition away from password-based logins. You will generate a unique cryptographic identity and configure the server to recognize it for secure management.

### Tasks

Generate a new SSH key pair for the `labex` user, add the public key to `~/.ssh/authorized_keys`, and set the required SSH file permissions.

### Requirements

- `/home/labex/.ssh/id_rsa` and `id_rsa.pub` must exist.
- `id_rsa.pub` content must be in `authorized_keys`.
- Correct permissions must be applied.

### Examples

After this step, the `.ssh` directory should have mode `700`, and `authorized_keys` should have mode `600`.

### Hints

<details>
<summary>Hint: SSH Commands</summary>

Generate the key pair in the default `~/.ssh/id_rsa` location with an empty passphrase. Then append the public key to `authorized_keys` and fix the permissions on both the directory and file.

</details>

*This step is checked by the lab.*

## 3. Audit Network Ports

A critical part of hardening is knowing your attack surface. You will perform a live audit of the server's networking stack to review which services are currently exposed.

### Tasks

Run a command that lists listening TCP ports in numeric form, then confirm that SSH on port `22` appears in the output.

### Requirements

- Run the command that lists listening TCP ports.

### Examples

The output should include an entry for SSH on port `22`. Other ports may vary depending on which services are running in your environment.

### Hints

<details>
<summary>Hint: Port Analysis</summary>

Use a networking command that lists only listening TCP sockets and shows numeric port numbers directly.

</details>

*This step is checked by the lab.*

## 4. Summary

Phase 2 complete! You have:

1. Eliminated reliance on passwords by setting up SSH Key authentication.
2. Enforced strict filesystem permissions for sensitive security assets.
3. Audited the server's network surface to review exposed services.

