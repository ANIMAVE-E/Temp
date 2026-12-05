# Protect Service Files with Least Privilege

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Ownership, User Identity, Permission Modes, Permission Modification, Remediation Validation, Service Control |
| Lab page | [https://labex.io/labs/linux-protect-service-files-with-least-privilege-738016](https://labex.io/labs/linux-protect-service-files-with-least-privilege-738016) |

> Protect a service configuration from unrelated users while keeping its dedicated identity able to run and write logs.

## Steps

1. Introduction
2. Identify the People Behind the Processes *(checked)*
3. Read Ownership and Permission Bits *(checked)*
4. Protect the Configuration *(checked)*
5. Test Access as Different Identities *(checked)*
6. Allow Logging Without Public Write Access *(checked)*
7. Restart and Verify the Working Service *(checked)*
8. Summary

---

## 1. Introduction

A service needs access to some files without giving every local user the same access. DeskLite already has a dedicated identity, but its configuration and log directory have overly broad permissions.

You will read ownership and permission bits, protect the configuration, and keep logging and the running service working. You do not need to create users or know permission numbers yet; each command is introduced before use.

## 2. Identify the People Behind the Processes

In this step, you will distinguish your operator account, the service identity, and an unrelated account.

The prepared service files live under `/srv`, a location for service data. This lets the dedicated identity reach its own files without opening your private home directory.

Linux assigns each process a user ID (**UID**) and group IDs. File access depends on these identities, not on the name of the program. A dedicated service account separates application work from your interactive login.

```bash
cd /srv/service-files
```

`id` prints your current user and groups. `id` followed by a name describes that account instead:

```bash
id
```

```bash
id deskapp
```

Your identity is `labex`. `deskapp` is the prepared service identity; its numeric UID may vary. A **group** lets multiple identities share selected access. This service has a same-named group.

The prepared `nobody` account represents an unrelated local identity in our tests:

```bash
id nobody
```

It should not read or change the service configuration. The administrator `root` can maintain the file. In this teaching environment you are authorized to use `sudo` for the specific ownership and permission changes below. Do not change platform login accounts or their access.

*This step is checked by the lab.*

## 3. Read Ownership and Permission Bits

In this step, you will read the current permissions and connect them to unnecessary access.

`ls -l` uses a long listing format. The owner and group columns follow the permission field:

```bash
ls -l service.conf
```

Expect a permission field like `-rw-rw-rw-`. The first character `-` means a regular file. The next three groups describe **owner**, **group**, and **other users**, in that order. Within each group, `r` allows reading, `w` allows writing, and `-` withholds that permission. All three audiences can currently read and change this configuration.

For a compact view, `stat -c` selects a display format. `%U` is the owner name, `%G` the group, `%a` the numeric mode, and `%n` the filename. Quotes keep the format together as one argument:

```bash
stat -c '%U %G %a %n' service.conf
```

The mode is `666`: each `6` combines read (`4`) and write (`2`). Execute is `1`, so `7` would grant all three. A file does not need execute permission simply because a program reads it.

Our intended policy is administrator ownership, service-group read access, and no access for other users. The service should read its settings but should not rewrite them. We will apply that policy next.

*This step is checked by the lab.*

## 4. Protect the Configuration

In this step, you will change the configuration owner and mode without changing its contents.

`chown` changes ownership. The form `owner:group` sets both. `sudo` runs this authorized maintenance command with administrator rights:

```bash
sudo chown root:deskapp service.conf
```

`chmod` changes access permissions. Mode `640` grants owner read/write (`6`), group read only (`4`), and other users no access (`0`):

```bash
sudo chmod 640 service.conf
```

Inspect the result:

```bash
stat -c '%U %G %a %n' service.conf
```

Expect `root deskapp 640 service.conf`. The service belongs to group `deskapp`, so it can read the file. It is not the owner and receives no write bit. An unrelated user receives no permissions.

The containing directory is intentionally administrator-owned and not writable by the service. Directory permissions matter too: write access to a directory can allow replacing files inside it, even when an existing file is read only. We will examine directory access after testing these identities.

You may now get `Permission denied` from a plain `cat service.conf` as `labex`. That is consistent with the intended restriction: use the explicitly authorized identity tests in the next step, rather than widening access again.

*This step is checked by the lab.*

## 5. Test Access as Different Identities

In this step, you will test what the service and an unrelated account can actually do.

`sudo -u NAME COMMAND` runs one command as the named user. Here `-u` selects an identity rather than giving the application administrator rights:

```bash
sudo -u deskapp cat service.conf
```

The original `[service]` settings and the fictional `practice_key` should be readable. This lab-only value has no effect outside the exercise. It demonstrates why configuration content should have a limited audience.

Now try the same read as the unrelated identity:

```bash
sudo -u nobody cat service.conf
```

Expect `Permission denied`. This failure is intentional evidence that the unwanted read was removed.

`test -w` checks whether the selected identity has write access; it does not modify the file. A command's **exit status** is zero for success and nonzero for failure. `echo $?` displays the previous command's status, so run it immediately after the test:

```bash
sudo -u deskapp test -w service.conf
```

```bash
echo $?
```

Expect `1`: the service cannot write the file. No output from `test` itself is normal. A readable configuration and a non-writable configuration are separate requirements. These tests examine the effective permissions instead of trusting a filename or a comment.

*This step is checked by the lab.*

## 6. Allow Logging Without Public Write Access

In this step, you will preserve the service's log writes while removing unrelated users' write access.

For a directory, read lists names, write changes entries, and execute allows traversal to a known entry. `ls -ld` lists the directory itself instead of its contents; `-d` makes that distinction:

```bash
ls -ld logs
```

The initial directory has mode `777`, allowing everyone to create or remove entries. The service owns it already. Make ownership explicit and grant service ownership full access, its group read/traverse, and others no access:

```bash
sudo chown deskapp:deskapp logs
```

```bash
sudo chmod 750 logs
```

Protect the existing log file too. Directory restrictions control access to it, while its own mode controls direct file reads and writes:

```bash
sudo chown deskapp:deskapp logs/events.log
```

```bash
sudo chmod 640 logs/events.log
```

Inspect the directory again:

```bash
ls -ld logs
```

Its permissions should be `drwxr-x---`. The leading `d` means directory. The service retains write and traversal access; unrelated users have neither. The parent workspace remains traversable but is not service-writable. Restrict only these course paths: recursively changing permissions on your home directory or platform directories is unnecessary.

Removing every permission would block unwanted access but also break logging. Least privilege means enough access for the required work.

*This step is checked by the lab.*

## 7. Restart and Verify the Working Service

In this step, you will confirm that the dedicated service can still start, read its configuration, and append request logs.

The prepared restart helper runs the application under `deskapp`. The helper uses your authorized administrator access to manage that service; the application itself remains non-root:

```bash
bash restart.sh
```

Expect `DeskLite file service restarted.` If startup fails, check configuration group access and log directory write/traversal access before retrying.

Send a real request:

```bash
curl http://127.0.0.1:8080/health
```

Expect `{"status": "ok"}`. The handler appends a request event. Read the log using its service identity:

```bash
sudo -u deskapp cat logs/events.log
```

The log includes `startup mode=normal` and `request path=/health status=200`. There may be several entries because startup readiness also sends a request. The exact count is not the goal.

Check that the unrelated identity still cannot read the configuration:

```bash
sudo -u nobody cat service.conf
```

The expected denial and the working request provide complementary evidence. A mode number alone would not prove that the application can run; a healthy application alone would not prove that its files are protected. No separate investigation document is required.

*This step is checked by the lab.*

## 8. Summary

You used ownership and permission modes to separate administrator maintenance, service access, and unrelated access. Identity-based tests and a real restart confirmed that protecting configuration did not remove the service's ability to run and log requests.

