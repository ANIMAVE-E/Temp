# Using sudo and Root Privileges

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Viewing, Elevated Privileges, User Identity, Terminal Sessions, Permission Modes |
| Lab page | [https://labex.io/labs/using-sudo-and-root-privileges-636081](https://labex.io/labs/using-sudo-and-root-privileges-636081) |

> In this lab, you will learn how to perform administrative tasks safely in Linux. You will understand the importance of file permissions and practice using the sudo command to execute privileged operations and manage the root shell.

## Steps

1. Introduction
2. Access Denied (Permission Denied) *(checked)*
3. Use sudo (Superuser Do) *(checked)*
4. Become Root (sudo -i) *(checked)*
5. Return to Safety *(checked)*
6. Summary

---

## 1. Introduction

As a normal user, you can't see other people's private files.

But sometimes, you *need* to do these things.

This is where `sudo` comes in (**SuperUser DO**). It's like a security badge that lets you act as the Manager.

This is a critical safety design. Modern Linux administration usually prefers temporary privilege elevation over staying logged in as root all the time.

## 2. Access Denied (Permission Denied)

Access the secret file `/etc/shadow` (contains encrypted passwords).

Try to read it:

```bash
cat /etc/shadow
```

Output:

```plaintext
cat: /etc/shadow: Permission denied
```

The system blocks you because you are a normal user.

That refusal is a feature, not an annoyance. Linux is enforcing the permission model you have been learning, protecting sensitive files from ordinary access.

*This step is checked by the lab.*

## 3. Use sudo (Superuser Do)

You are in the `sudo` group. You can "borrow" root privileges.

Put `sudo` in front of your command:

```bash
sudo cat /etc/shadow
```

Output:

```plaintext
root:*:19769:0:99999:7:::
...
```

It works! `sudo` temporarily became `root`, ran the command, and stepped back.

This temporary behavior is why `sudo` is often safer than using a long-lived root shell for every task. Privilege is borrowed for a specific command and then released.

*This step is checked by the lab.*

## 4. Become Root (sudo -i)

If you have many tasks, you can "log in" as root.

```bash
sudo -i
```

Your prompt changes from `$` to `#`.
**# means Danger**. You are now the Superuser.

Root shells are powerful, but they remove many guardrails. A command that would normally fail due to permissions may now succeed immediately, including destructive ones.

Verify:

```bash
whoami
```

Output: `root`.

*This step is checked by the lab.*

## 5. Return to Safety

Being `root` is risky. Get out as soon as you are done.

Type `exit`:

```bash
exit
```

Your prompt returns to `$`.

Check ID:

```bash
whoami
```

Output: `labex`. You are safe.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned to wield the power of the Superuser. You learned:

- **Normal users** are blocked from sensitive files (like Password Vaults).
- **sudo** allows you to temporarily execute commands as `root`.
- **sudo -i** switches you into a full root session (Notice the `#` prompt!).
- **exit** brings you back to safety.

Remember: With `sudo`, you can do anything. Always double-check your commands before you hit Enter!

The deeper lesson is that administrative power should be used deliberately. Good Linux habits are not just about knowing privileged commands, but also about minimizing unnecessary privilege.

