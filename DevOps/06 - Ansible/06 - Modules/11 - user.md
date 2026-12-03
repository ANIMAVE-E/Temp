# user

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-user

Esha was the only platform engineer at a lending startup in Gurugram. The company ran 60 Ubuntu 24.04 servers, and every Linux account on them had been created by hand. When a new engineer joined, Esha ran `adduser` on each server they needed. When someone left, the plan was to delete them everywhere. In practice that took about two hours per person, and it often slipped.

Then the yearly security audit arrived. The auditors found 7 accounts belonging to people who had left months earlier. One former contractor still had a working SSH key on 18 servers. There was a second, quieter problem too. Rohan's UID was 1003 on some servers and 1007 on others, so files on the shared NFS volume showed the wrong owner, and one new joiner had silently inherited a leaver's old files. The audit report gave the team 30 days to fix access control. Esha decided that no human would type `adduser` on a server again. Every account would live in one file, and Ansible's `user` module would make every server match it.

![Map of this topic. A black header node says The user module and points to six parts. What it is, accounts as code. Your first user, uid, shell and groups. groups and append, the classic trap. Passwords and keys, hashes and authorized_key. Offboarding, lock, expire and remove. And interview questions, what they really ask.](../images/ansible-user/1796032041002-942364688.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the user Module Is

> 💡 **In one line**
> 
> `ansible.builtin.user` creates, changes, locks and removes local Linux accounts by describing how each account should look, and it calls `useradd`, `usermod` or `userdel` only when the server does not already match.

A Linux account is a line in `/etc/passwd` (name, UID, primary GID, comment, home, shell), a matching line in `/etc/shadow` for the password and expiry, and memberships in `/etc/group`. You could edit those with shell commands, but you would have to check every field yourself to stay idempotent. The user module does that checking for you.

It is one of the most used modules in real playbooks. Onboarding, offboarding, service accounts for apps and CI, and audit fixes all go through it.

---

## 2. Creating Your First User

```yaml
- name: Create one engineer account
  hosts: app
  become: true
  tasks:
    - name: Make sure the devops group exists
      ansible.builtin.group:
        name: devops
        gid: 2001
        state: present

    - name: Create the account for Rohan
      ansible.builtin.user:
        name: rohan
        uid: 1105
        comment: "Rohan Mehta, SRE"
        shell: /bin/bash
        groups:
          - devops
          - sudo
        append: true
        state: present
```

*first.yml. The group task runs first because the user module fails if a listed group does not exist.*

- **uid:** pin it. The same person gets the same number on every server, which keeps file ownership on shared storage correct.
- **groups with append: true:** adds supplementary groups and leaves existing ones alone. Section 5 explains why this pair matters.
- **shell:** `/bin/bash` for people, `/usr/sbin/nologin` for accounts that should never log in.

The same change ad hoc, useful for a quick check on one host:

```bash
ansible app-01 -i inventory.ini -m ansible.builtin.user -a "name=rohan uid=1105 shell=/bin/bash groups=devops,sudo append=true" --become
```

On a fresh Ubuntu 24.04 server the output looks like this. Ubuntu creates a personal primary group with the same number as the UID when it is free.

```plaintext
app-01 | CHANGED => {
    "changed": true,
    "comment": "",
    "create_home": true,
    "group": 1105,
    "groups": "devops,sudo",
    "home": "/home/rohan",
    "name": "rohan",
    "shell": "/bin/bash",
    "state": "present",
    "system": false,
    "uid": 1105
}
```

Run it again and you get `SUCCESS` with `"changed": false`, because every field already matches.

---

## 3. The Options You Will Actually Use

| Option | What it controls | Watch out for |
|---|---|---|
| name | The login name | Required on every task |
| state | present (default) or absent | Default present means a typo creates an account |
| uid and group | UID and primary group | Pin UIDs across the fleet |
| groups and append | Supplementary groups | append defaults to false |
| shell, home, create_home | Login shell and home directory | move_home: true to move an existing home |
| system | Creates a system account with a low UID | Use for service accounts |
| password, update_password | A crypt hash, set always or only on_create | Plain text never works |
| password_lock, expires | Lock the password, set an expiry in epoch seconds | Locking alone may not stop SSH keys |
| remove, force | With absent: delete home, or delete while logged in | Without remove, the home stays behind |
| generate_ssh_key | Creates a key pair for the account | ssh_key_file defaults to .ssh/id_rsa |

---

## 4. How the Module Decides What to Do

![How a user task runs, top to bottom. The user task gives name, uid, groups and shell. The module looks up the account in the local passwd database. A yellow decision asks whether the account exists. If no, useradd runs with every option given. If yes, a second yellow decision asks whether any field is different. If no, the result is ok with changed false. If yes, usermod runs with only the fields that differ. Both useradd and usermod lead to a black result, changed true, with uid, home and groups returned.](../images/ansible-user/1796032041899-255551262.png)

*The module compares first and runs only the command that closes the gap.*

This is why the module is safe to run every hour. If Meera's shell was changed by hand to zsh, the next run puts it back to bash with one `usermod` call and reports changed for that one account. Everything else reports ok.

> **Note**
> 
> Check mode works for the user module. `--check` tells you which accounts would be created or changed without touching `/etc/passwd`.

---

## 5. groups and append: The Classic Trap

`append` defaults to `false`. With `append: false`, the `groups` list is the complete list. Any supplementary group not in it is removed.

Here is how that bites. A teammate added Rohan to the `docker` group by hand so Rohan could run containers. Then a task with `groups: [devops]` and no append ran. Rohan lost `docker` and `sudo` on 60 servers in one run, and the on call engineer could no longer use sudo during an incident.

| Task says | Rohan was in | Rohan ends up in |
|---|---|---|
| groups: [devops], append: false | devops, sudo, docker | devops only |
| groups: [devops], append: true | devops, sudo, docker | devops, sudo, docker |
| groups: [devops, sudo], append: false | devops, docker | devops, sudo |

Pick one model and be consistent. Either the playbook owns the complete list and you use `append: false` on purpose, or people can be added elsewhere and you use `append: true`. Also remember the group must exist first; otherwise the task fails with `Group devops does not exist`.

---

## 6. Passwords, SSH Keys and Service Accounts

Engineers should log in with SSH keys, not passwords. Esha kept every engineer in one vars file and installed keys with `ansible.posix.authorized_key`, which lives in the `ansible.posix` collection.

```yaml
engineers:
  - name: rohan
    uid: 1105
    comment: "Rohan Mehta, SRE"
    groups: [devops, sudo]
    key: "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM4v2kQp7Xr9TzL0bW3nYc8sHfGd1aJe6uKiPo5qRt2V rohan@laptop"
  - name: meera
    uid: 1106
    comment: "Meera Pillai, backend"
    groups: [devops]
    key: "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHb7Wq3eLc9Np2xVd6Rk0sFt8Gy1Mz4Ua5Ji7Oh3Kl9P meera@laptop"

leavers:
  - vikram
  - ext_ankit

removed:
  - old_contractor
```

*group_vars/all/users.yml. One file is now the source of truth for who can log in.*

For accounts that do need a password, the `password` option takes a crypt hash, never plain text. Build it with the `password_hash` filter and keep the secret in Ansible Vault.

```yaml
- name: Create the deploy service account
  hosts: ci
  become: true
  tasks:
    - name: Create deploy with its own ed25519 key
      ansible.builtin.user:
        name: deploy
        system: true
        shell: /bin/bash
        home: /var/lib/deploy
        password: "{{ vault_deploy_password | password_hash('sha512', vault_deploy_salt) }}"
        update_password: on_create
        generate_ssh_key: true
        ssh_key_type: ed25519
        ssh_key_file: .ssh/id_ed25519
        ssh_key_comment: deploy@ci
```

*deploy.yml. A fixed salt and update_password: on_create keep reruns from reporting changed.*

- **Fixed salt:** without a salt, `password_hash` makes a new random salt each run, the hash string changes and the task reports changed forever.
- **update_password: on_create:** sets the password only when the account is first created, so a password the user changed later is left alone.
- **ssh_key_file:** defaults to `.ssh/id_rsa` even when the type is ed25519, so set the file name to match.

---

## 7. Offboarding: Lock First, Remove Later

Deleting an account the minute someone leaves sounds tidy, but it destroys files you may need for a handover or an investigation. Esha's process locks access on day zero and deletes after 30 days.

```yaml
- name: Manage engineer accounts on every server
  hosts: all
  become: true
  tasks:
    - name: Create or update engineer accounts
      ansible.builtin.user:
        name: "{{ item.name }}"
        uid: "{{ item.uid }}"
        comment: "{{ item.comment }}"
        shell: /bin/bash
        groups: "{{ item.groups }}"
        append: true
        state: present
      loop: "{{ engineers }}"
      loop_control:
        label: "{{ item.name }}"

    - name: Install each engineer's key and drop any other keys
      ansible.posix.authorized_key:
        user: "{{ item.name }}"
        key: "{{ item.key }}"
        exclusive: true
        state: present
      loop: "{{ engineers }}"
      loop_control:
        label: "{{ item.name }}"

    - name: Read the local passwd database
      ansible.builtin.getent:
        database: passwd

    - name: Lock, expire and disable the shell of leavers
      ansible.builtin.user:
        name: "{{ item }}"
        password_lock: true
        expires: 1735689600
        shell: /usr/sbin/nologin
      loop: "{{ leavers }}"
      when: item in ansible_facts.getent_passwd

    - name: Remove the SSH keys of leavers
      ansible.builtin.file:
        path: "{{ ansible_facts.getent_passwd[item][4] }}/.ssh/authorized_keys"
        state: absent
      loop: "{{ leavers }}"
      when: item in ansible_facts.getent_passwd

    - name: Delete accounts past the 30 day retention period
      ansible.builtin.user:
        name: "{{ item }}"
        state: absent
        remove: true
      loop: "{{ removed }}"
```

*accounts.yml. Leavers are locked straight away; accounts in removed are deleted along with their home directory.*

- **The getent guard:** the user module defaults to `state: present`, so locking a leaver on a host where the account never existed would *create* it. The `when` skips those hosts.
- **expires:** takes epoch seconds. 1735689600 is 1 January 2025, a date in the past, so the account is expired at once.
- **Keys removed:** locking the password is not enough. On most servers key based SSH can still work, so the leaver's `authorized_keys` file goes too.
- **remove: true:** runs `userdel -r` and deletes the home directory. Without it, files stay behind owned by a bare UID that a future account may reuse.

![Offboarding flow in two rows. First row, left to right: an exit ticket moves the name to leavers. A getent check skips hosts where the account is missing. A day 0 lock sets the password lock, an expiry and the nologin shell, shown in yellow. Second row: keys removed, the authorized_keys file is gone, shown in yellow. A day 30 delete uses state absent with remove true. Final black node: audit clean, no orphans left.](../images/ansible-user/1796032042865-880097546.png)

*Access goes away on day 0. Data goes away on day 30, on purpose.*

---

## 8. Esha's Audit Fix, Step by Step

1. **Inventory the mess:** an ad hoc `getent passwd` run listed every human account on all 60 servers, including the 7 leftovers.
2. **One source of truth:** 23 current engineers went into `users.yml` with pinned UIDs from 1100 upward.
3. **Fix UID drift:** where a UID differed, the module ran `usermod -u`, and Esha then fixed file ownership on the NFS share in a planned window.
4. **Lock the leavers:** the 7 old accounts went into `leavers`. One run with `serial: 10` locked them and removed their keys everywhere.
5. **Prove it:** a second run with `--check` showed zero changes, which went into the audit evidence.
6. **Day 30:** the names moved to `removed` and the accounts and home directories were deleted.

> 💡 **What changed**
> 
> Offboarding used to be two hours of typing per person and a hope that nothing was missed. Now it is a one line change in a reviewed pull request, and the next scheduled run applies it to all 60 servers in about four minutes.

---

## 9. Myths and Beginner Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: the module compares every field and only runs usermod for what differs.
- Reality: append defaults to false, so a groups list can remove memberships.
- Reality: password only accepts a hash; build it with password_hash and Vault.
- Reality: a locked password does not always block key based SSH; remove keys and expire the account.

**❌ Cons**

- Myth: running user tasks every hour keeps changing accounts.
- Myth: listing groups always adds to what the user already has.
- Myth: you can pass a plain text password and Ansible hashes it.
- Myth: password_lock fully disables a leaver's access.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Not pinning uid | Different UIDs per server break shared file ownership | Set uid for every human account |
| groups without append: true | Hand added groups like docker or sudo vanish | Decide the model; use append: true by default |
| password_hash with no salt | Task reports changed on every run | Use a fixed salt or update_password: on_create |
| state: absent without remove: true | Home directory left owned by a bare UID | Add remove: true after retention |
| Locking leavers with no existence check | Default state present creates the account | Guard with getent and when |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does the user module stay idempotent? | Reads the passwd entry, compares fields, runs useradd or usermod only for differences |
| What does append do? | Defaults to false; without it the groups list replaces supplementary groups |
| How do you set a password safely? | password_hash with a fixed salt, secret in Vault, update_password on_create |
| Why pin UIDs? | Consistent ownership on NFS, backups and containers across servers |
| How do you offboard someone from 200 servers? | Lock, expire, nologin and remove keys now; delete with remove: true after retention |

#### A weak answer and a strong one

> I would run the user module with state absent on all servers for that person.

> I keep accounts in a vars file. On the leaving day I move the name to a leavers list; the playbook checks getent so it never creates the account by mistake, then locks the password, sets expires to a past date, sets the shell to nologin and deletes authorized_keys. After 30 days the name moves to removed and the user module deletes it with remove true. A check mode run with zero changes is my audit proof.

The strong answer handles access and data separately and knows the default state trap. That is what interviewers listen for.

---

## 11. Try This Today

About 25 minutes on a free tier Ubuntu instance or a local VM.

- **Set up:** launch an Ubuntu 24.04 instance on the AWS free tier, or run `multipass launch --name lab`, and add it to an inventory.
- **Create:** run first.yml, then run it again and confirm everything reports ok.
- **Break it:** on the server run `sudo usermod -s /bin/sh rohan`, rerun the playbook and watch one change restore bash.
- **Trap:** add Rohan to `adm` by hand, run a task with `groups: [devops]` and no append, then check `id rohan`.
- **Offboard:** put rohan in leavers, run accounts.yml, try to SSH in as rohan, then delete the instance.

---

## 12. Key Takeaways

- `ansible.builtin.user` makes local accounts match a description and changes only what differs.
- Pin `uid` for every human account so ownership is the same on every server.
- `append` defaults to false; know which model you are using before listing `groups`.
- Passwords must be hashes; use a fixed salt or `update_password: on_create`.
- Offboard by locking, expiring and removing keys first, then delete with `remove: true`.
- Next up is **group**, which shows how to create and manage the groups these accounts belong to, with fixed GIDs.
