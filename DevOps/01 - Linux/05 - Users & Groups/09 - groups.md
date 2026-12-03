# groups

*Linux › Users & Groups*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-groups

Meher was a DevOps engineer at a food delivery startup in Hyderabad. All builds ran on one Jenkins server on an Ubuntu EC2 instance. One Monday the team moved the order service to Docker, and the pipeline needed to run `docker build`. Meher ran `sudo usermod -aG docker jenkins`, checked `groups jenkins`, saw `docker` in the list and told everyone to push.

For the next two hours every build failed with *permission denied while trying to connect to the Docker daemon socket*. 45 builds went red and 12 developers were stuck waiting for a release that had to go out before the dinner rush. Meher ran `groups jenkins` again. Docker was right there. Then Meher tried `docker ps` in their own terminal after adding themself too, and that also failed. The group database said yes. Linux said no. The gap between those two answers is what this lesson is about.

![Map of this topic. At the top is groups. Below it are six parts: what groups shows, primary and supplementary groups. groups, id and getent, three ways to ask. Why changes lag, because groups live in processes. Applying a change with newgrp, sg and restart. Groups that matter, sudo, adm and docker. And interview questions, what they really ask.](../images/linux-groups/1796021332868-883385234.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the groups Command Shows

> 💡 **In one line**
> 
> `groups` prints the groups a user belongs to: with no argument it shows the groups of your current shell process, and with a username it looks the user up in the group database.

Every Linux user has one **primary group**, stored as a GID in `/etc/passwd`, and any number of **supplementary groups**, listed in `/etc/group`. New files you create get your primary group. Supplementary groups give you extra access, like reading logs or talking to Docker.

`groups` comes from GNU coreutils, so it is on every distribution. It does not need root. It is the quickest answer to the question "why can this user not open that file".

---

## 2. Reading the Output

```bash
groups
groups meher
groups meher jenkins
```

*No argument, one user, then two users at once.*

On an Ubuntu 24.04 server with Docker installed the output looks like this; your group names and order may differ.

```plaintext
meher adm sudo
meher : meher adm sudo docker
meher : meher adm sudo docker
jenkins : jenkins docker
```

Look closely at the first two lines. With no argument there is no `meher :` prefix, and `docker` is missing. With the username, `docker` is there. Both are correct. The first line describes the shell Meher is typing in, which started before the change. The second line describes what the group database says now.

- **First name in the list:** usually the primary group, often a private group with the same name as the user.
- **The rest:** supplementary groups, in the order the system returns them.
- **Unknown user:** `groups xyz` prints `groups: 'xyz': no such user` and exits with 1.

---

## 3. groups, id and getent Compared

Three commands answer group questions. Use the one that matches what you need.

```bash
id meher
id -Gn meher
getent group docker
getent group meher
```

```plaintext
uid=1001(meher) gid=1001(meher) groups=1001(meher),4(adm),27(sudo),988(docker)
meher adm sudo docker
docker:x:988:meher,jenkins
meher:x:1001:
```

The last line surprises people. The group `meher` shows no members, yet `meher` is clearly in it. That is because the member list in `/etc/group` only holds supplementary members. Primary membership comes from the GID field in `/etc/passwd`. So `getent group` alone can mislead you about who is in a group.

| Command | Shows | Best for |
|---|---|---|
| groups | Group names for you or a user | A quick human check |
| id USER | UID, primary GID and all groups with numbers | Debugging permissions, matching GIDs on files |
| id -Gn USER | Same names as groups, no prefix | Scripts that need a clean list |
| id -gn USER | Only the primary group name | Knowing which group new files will get |
| getent group NAME | One group and its supplementary members | Who is in docker or sudo, including LDAP and SSSD |
| ps -o user,supgrp -p PID | Groups of a running process | Checking what a service really has right now |

> **Note**
> 
> Prefer `getent` over `cat /etc/group`. On servers joined to LDAP, FreeIPA or Active Directory through SSSD, most groups never appear in the local file, but `getent` asks every configured source.

---

## 4. Why a New Group Does Not Show Up Yet

Group membership is not looked up on every file access. It is copied into a process once, when that process starts, and children inherit it.

![How group membership reaches a permission check, in two rows. Row one: usermod -aG edits the file, in grey. The group database, /etc/group or SSSD. Login or service start, where initgroups reads it, in yellow. Row two: the process holds a group list, in yellow. Children inherit the list. The kernel check uses that list, the final step in black.](../images/linux-groups/1796021333568-418018072.png)

*usermod edits the database. Running processes keep the list they started with.*

When you log in, `sshd` or `login` calls `initgroups()`, which reads the database and stores your group list inside your shell process. Every command you run inherits that list. When the kernel checks whether you can open `/var/run/docker.sock`, it looks at the list in your process, not at `/etc/group`.

```bash
ls -l /var/run/docker.sock
grep Groups /proc/$$/status
```

```plaintext
srw-rw---- 1 root docker 0 Nov 30 09:12 /var/run/docker.sock
Groups:	4 27 1001 
```

The socket allows only the owner `root` and the group `docker`. Meher's shell, process `$$`, carries groups 4, 27 and 1001. GID 988 is missing, so the kernel says no, no matter what the database says.

---

## 5. Making a Group Change Take Effect

| Method | What it does | When to use it |
|---|---|---|
| Log out and log in again | New login, new group list | Your own interactive shell |
| newgrp docker | Starts a new shell with docker as the primary group | Quick test without logging out |
| sg docker -c "docker ps" | Runs one command with that group | A single command in a script |
| su - meher | Fresh login shell for that user | Testing as another user |
| systemctl restart SERVICE | Service starts again and rereads groups | Jenkins, runners, agents, any daemon |

```bash
newgrp docker
id -gn
docker ps --format '{{.Names}}'
exit
```

```plaintext
docker
order-service
redis
```

Watch out for long lived sessions. A `tmux` or `screen` session, an SSH connection reused through `ControlMaster`, or a VS Code remote server all keep the old list until you close them completely.

---

## 6. Groups Worth Knowing on Real Servers

| Group | Where | What membership gives |
|---|---|---|
| sudo | Ubuntu, Debian | Can run any command as root through sudo |
| wheel | RHEL, Rocky, Amazon Linux, Fedora | Same role as sudo on the Red Hat family |
| adm | Ubuntu, Debian | Read many log files under /var/log |
| systemd-journal | Most systemd distros | Read the full system journal with journalctl |
| docker | Any host running Docker Engine | Full control of Docker, which means root on the host |
| www-data | Ubuntu, Debian | Group used by nginx and Apache for web files |

> 💡 **Treat docker like sudo**
> 
> Anyone in the `docker` group can run `docker run -v /:/host` and edit any file on the server. Adding a user to `docker` is the same as giving root without a password. Audit it with `getent group docker` as carefully as `getent group sudo`.

---

## 7. Meher's Fix, Replayed

![Meher's fix in two rows. Row one: usermod -aG docker adds jenkins. groups jenkins shows docker. Builds still fail because the old process has the old list, in grey. Row two: ps -o supgrp shows docker missing, in yellow. systemctl restart jenkins makes Jenkins reread its groups, in yellow. Builds pass because socket access now works, the final outcome in black.](../images/linux-groups/1796021334217-981462293.png)

*The database was right from the start. The running process was the one that was out of date.*

1. **Confirm the database:** `groups jenkins` shows `docker`, so `usermod` worked.
2. **Check the real process:** find the Jenkins PID and read its supplementary groups.
3. **Restart the service:** systemd starts Jenkins again and loads the current group list for the `jenkins` user.
4. **Verify:** the process now shows `docker`, and the next build passes.

```bash
pid=$(pgrep -u jenkins -f jenkins.war)
ps -o pid,user,supgrp -p "$pid"
sudo systemctl restart jenkins
pid=$(pgrep -u jenkins -f jenkins.war)
ps -o pid,user,supgrp -p "$pid"
```

```plaintext
    PID USER     SUPGRP
   1187 jenkins  jenkins
    PID USER     SUPGRP
  48210 jenkins  jenkins,docker
```

Meher then wrote a small check that the team now runs after any group change. It confirms the database and lists every process of that user still running with the old list. It passes `shellcheck`.

```bash
#!/usr/bin/env bash
set -euo pipefail

user="${1:?usage: check-groups.sh <user> <group>}"
group="${2:?usage: check-groups.sh <user> <group>}"

if id -nG "$user" | tr ' ' '\n' | grep -qx "$group"; then
  echo "$user is in $group in the group database"
else
  echo "$user is NOT in $group"
  exit 1
fi

for pid in $(pgrep -u "$user"); do
  if ! ps -o supgrp= -p "$pid" | tr -d " " | tr ',' '\n' | grep -qx "$group"; then
    echo "pid $pid ($(ps -o comm= -p "$pid")) started before the change, restart it"
  fi
done
```

*check-groups.sh: run it as `./check-groups.sh jenkins docker`.*

```plaintext
jenkins is in docker in the group database
pid 1187 (java) started before the change, restart it
```

---

## 8. Common Myths

**✅ Pros**

- Reality: usermod changes the database; running processes keep their old list.
- Reality: groups with a username reads the database, groups alone reads your shell.
- Reality: primary members are not listed in /etc/group; check id or /etc/passwd.
- Reality: docker group membership is effectively root on that host.

**❌ Cons**

- Myth: adding a user to a group works instantly everywhere.
- Myth: groups and groups USERNAME always print the same thing.
- Myth: getent group NAME lists every member of that group.
- Myth: the docker group is a safe way to avoid giving sudo.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| usermod -G docker jenkins without -a | Replaces every supplementary group with just docker | Always use usermod -aG |
| Trusting groups USER after a change | Database says yes, the service still fails | Check the process with ps -o supgrp and restart it |
| Reading only /etc/group | LDAP and SSSD groups are invisible | Use getent group and id |
| Adding developers to docker casually | Everyone gets root on the build host | Use rootless Docker or sudo rules for specific commands |
| Testing in an old tmux session | The test still fails and looks like a bug | Open a new login or use newgrp |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Primary vs supplementary group? | One primary GID in /etc/passwd, extra groups in /etc/group, new files get the primary |
| I added a user to a group. Why no access? | Group list is set at login or process start; log in again, newgrp, or restart the service |
| groups vs id? | id shows numbers and the primary GID separately; groups shows names only |
| How do you list members of a group? | getent group NAME, plus users whose primary GID matches |
| Why is the docker group sensitive? | Docker daemon runs as root, so socket access equals root |

#### A weak answer and a strong one

> I would run groups to check, and if the group is not there I add it with usermod.

> I check two things. groups USER tells me what the database says. Then I check the actual process, with id in the user's shell or ps -o supgrp for a service, because the group list is copied in at login and does not change while the process runs. Last month Jenkins could not reach the Docker socket after usermod -aG, and a restart of the jenkins service fixed it. I would also point out that docker group membership is root equivalent.

The strong answer separates the database from the running process, which is exactly the trap interviewers are checking for.

---

## 11. Try This Today

Use a free tier VM, WSL or Multipass. It takes about 10 minutes.

- **Create a group:** `sudo groupadd testers` and add yourself with `sudo usermod -aG testers $USER`.
- **Compare:** run `groups` and then `groups $USER`. Note which one shows `testers`.
- **Look inside your shell:** `grep Groups /proc/$$/status` and match the numbers with `getent group testers`.
- **Apply it:** run `newgrp testers`, then `groups` again, then `exit`.
- **Clean up:** `sudo gpasswd -d $USER testers` and `sudo groupdel testers`.

---

## 12. Key Takeaways

After the restart, Meher's Jenkins builds went green in four minutes, and the release reached production before the dinner rush. The team also moved the build user to rootless Docker the next sprint, so the `docker` group on that server now has no members at all.

- groups shows primary and supplementary groups; with no argument it describes your current shell.
- id gives numbers and the primary GID; getent group shows supplementary members from every source.
- Group lists are copied into a process at login or start and inherited by children.
- After usermod -aG, log in again, use newgrp or sg, or restart the service.
- The docker group is as powerful as root; audit it like sudo.
- Next up is **sudo & Sudoers**, which shows how to give exactly the root powers a user needs, and nothing more, using sudo rules.
