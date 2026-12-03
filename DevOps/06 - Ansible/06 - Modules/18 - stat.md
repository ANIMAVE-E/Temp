# stat

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-stat

Saanvi was an SRE at a digital lending startup in Gurugram, responsible for 14 PostgreSQL servers that held loan applications, repayments and KYC records. Every night a cron job ran `pg_dump`, piped it through `gzip` and wrote `/backups/pg/latest.sql.gz`. An Ansible play checked every morning that the file existed, and for months it was green.

Then came the quarterly restore drill. On the server holding the 38 GB loans database, the backup file was 20 bytes. Eleven days earlier the dump user's password had been rotated, `pg_dump` had failed every night, and `gzip` had happily compressed empty input into a tiny but perfectly valid file. The morning check only asked "does the file exist?", so for 11 days nobody knew there was no usable backup.

The file was there. It was just useless. What Saanvi needed was a check that looked at the size, the age and the checksum of the file, not only its name. Ansible's `stat` module returns exactly those facts.

![Map of this topic. A black header node named stat points to a dashed box with six parts. What it returns, exists, size, mtime and mode, in yellow. Checksums, prove two copies match, in yellow. Your first task, register and read. Saanvi's backup check, fresh, big enough and present. Decisions with when, using exists, isdir and islnk. And interview questions, what they really ask, in grey.](../images/ansible-stat/1796032188188-823837873.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What stat Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.stat` reads facts about a file, directory or link on the target host, such as whether it exists, its type, size, owner, mode, timestamps and checksum, and never changes anything.

It works like the Linux `stat` command, but returns structured data you can `register` and use in later tasks. It is read only, so it always reports `ok`, never `changed`, and it is safe in `--check` mode.

For Windows hosts the equivalent is `ansible.windows.win_stat`. On Linux and other POSIX systems, `stat` ships with ansible-core.

> stat does not do anything to your servers. It lets the rest of your playbook stop guessing.

---

## 2. How stat Gets Its Answers

![How the stat module works, from top to bottom. The stat task is sent to the target host. It runs lstat on the path, or stat instead when follow is true, in yellow. Then optional extras: checksum, mime type and lsattr attributes. The result becomes a registered variable such as backup.stat.exists, size and mtime, in yellow. In black at the bottom, your next tasks use it with when, assert, fail and debug.](../images/ansible-stat/1796032189152-749395841.png)

*stat collects metadata on the target and hands it back as a variable.*

- **lstat by default:** with `follow: false` (the default) a symlink is described as a link, not as the file it points to.
- **Checksum:** on by default with `get_checksum: true` and `sha1`. The module reads the whole file to compute it, which takes time on a 38 GB dump.
- **Mime type:** on by default with `get_mime: true`, using the `file` utility to add `mimetype` and `charset`.
- **Attributes:** on by default with `get_attributes: true`, using `lsattr` when it is installed.

> **Note**
> 
> If you only need to know whether a path exists, set `get_checksum: false` and `get_mime: false`. On large files this turns a slow task into an instant one.

---

## 3. Your First stat Task

```yaml
- name: Read facts about the latest backup
  ansible.builtin.stat:
    path: /backups/pg/latest.sql.gz
    checksum_algorithm: sha256
  register: backup

- name: Show what stat found
  ansible.builtin.debug:
    var: backup.stat
```

*register saves the result. Everything useful lives under backup.stat.*

This is a shortened excerpt of the output from an Ubuntu 24.04 host; the full result has about 40 fields and your numbers will differ.

```plaintext
ok: [db03] => {
    "backup.stat": {
        "checksum": "4c1f0d6e9a7b2f3e8d5c6a1b0e9f8d7c6b5a4e3d2c1b0a9f8e7d6c5b4a3f2e1d",
        "exists": true,
        "gr_name": "postgres",
        "isdir": false,
        "islnk": false,
        "isreg": true,
        "mimetype": "application/gzip",
        "mode": "0640",
        "mtime": 1795985245.4410214,
        "path": "/backups/pg/latest.sql.gz",
        "pw_name": "postgres",
        "size": 4126853120,
        "uid": 113
    }
}
```

When the path does not exist, the task still succeeds. The result is small, and that matters for the next section.

```plaintext
ok: [db07] => {
    "backup": {
        "changed": false,
        "failed": false,
        "stat": {
            "exists": false
        }
    }
}
```

---

## 4. The Fields You Will Actually Use

| Field | Type | What it tells you |
|---|---|---|
| exists | bool | The path is there. Always present in the result |
| isreg, isdir, islnk | bool | Regular file, directory or symlink |
| size | int | Size in bytes |
| mtime, atime, ctime | float | Unix epoch seconds of modify, access and change time |
| mode | string | Permissions in octal such as 0640 |
| pw_name, gr_name, uid, gid | string or int | Owner and group |
| checksum | string | Hash of the content using checksum_algorithm |
| lnk_source, lnk_target | string | Where a symlink points, normalised and raw |
| readable, writeable, executable | bool | Access for the user Ansible runs as |

Every field except `exists` disappears when the path is missing. That is why careful playbooks always test `exists` first.

---

## 5. Making Decisions With when

The most common use of stat is guarding a task so it runs only in the right situation. Here a one time schema setup runs only if its marker file is not there yet.

```yaml
- name: Look for the schema marker
  ansible.builtin.stat:
    path: /opt/ledger/.schema_initialised
    get_checksum: false
    get_mime: false
  register: schema_marker

- name: Initialise the schema only once
  ansible.builtin.command: /opt/ledger/bin/init-schema.sh
  when: not schema_marker.stat.exists

- name: Inspect the current release link
  ansible.builtin.stat:
    path: /opt/app/current
  register: current

- name: Fail if current is a real directory instead of a symlink
  ansible.builtin.fail:
    msg: "/opt/app/current must be a symlink to a release"
  when: current.stat.exists and not current.stat.islnk

- name: Show where the link points
  ansible.builtin.debug:
    msg: "current -> {{ current.stat.lnk_source }}"
  when: current.stat.islnk | default(false)
```

*The init script should create the marker file when it finishes, so the next run skips it.*

- **Order matters:** `current.stat.exists and not current.stat.islnk` works because Jinja stops at the first false value, so `islnk` is never read on a missing path.
- **default(false):** is the safe way to read a field that may be missing.
- **When command alone is enough:** for a single command, `creates: /path` on the command module skips the task if the path exists. stat is better when several tasks depend on the answer or you need more than existence.

---

## 6. Checksums: Proving Two Copies Match

After the nightly dump, Saanvi's team copied it to an offsite mount. Comparing checksums proves the copy is complete, not just present.

```yaml
- name: Checksum the local backup
  ansible.builtin.stat:
    path: /backups/pg/latest.sql.gz
    checksum_algorithm: sha256
  register: local_copy

- name: Checksum the offsite copy
  ansible.builtin.stat:
    path: /mnt/offsite/pg/latest.sql.gz
    checksum_algorithm: sha256
  register: offsite_copy

- name: Both copies must match
  ansible.builtin.assert:
    that:
      - offsite_copy.stat.exists
      - offsite_copy.stat.checksum == local_copy.stat.checksum
    fail_msg: "Offsite copy differs from the local backup"
```

`checksum_algorithm` accepts `md5`, `sha1`, `sha224`, `sha256`, `sha384` and `sha512`. The default is `sha1`. On FIPS enabled systems, `md5` may be blocked, so `sha256` is a good habit.

> 💡 **Exists is not the same as correct**
> 
> A file can exist and be empty, half written, stale or corrupted. Decide what "good" means for that file, such as a minimum size, a maximum age or a matching checksum, and check those facts directly.

---

## 7. stat Compared With Other Ways to Check

| Approach | Good for | Weak spot |
|---|---|---|
| stat + register | Any decision about a file, many facts at once | Needs a when or assert to act on it |
| command: test -f path | Quick shell habit | Reports changed unless you add changed_when, fails on missing files |
| creates / removes on command | Skipping one command | Only checks existence |
| file module with state: file | Making sure a file has the right mode and owner | Fails if missing, and it is built to change things |
| find module | Many files by age, size or pattern | Heavier when you need one known path |

---

## 8. Saanvi's Backup Check, Replayed Properly

Here is the morning play that replaced the old existence check. It runs against all 14 database servers at 7 AM.

```yaml
---
- name: Verify nightly PostgreSQL backups
  hosts: db_servers
  become: true
  gather_facts: false
  vars:
    backup_file: /backups/pg/latest.sql.gz
    max_age_seconds: 93600
    min_size_bytes: 1048576
  tasks:
    - name: Read facts about the latest backup
      ansible.builtin.stat:
        path: "{{ backup_file }}"
        get_mime: false
        checksum_algorithm: sha256
      register: backup

    - name: Check the backup is present, fresh and not tiny
      ansible.builtin.assert:
        that:
          - backup.stat.exists
          - backup.stat.isreg
          - backup.stat.size >= min_size_bytes
          - (now().timestamp() - backup.stat.mtime) < max_age_seconds
        fail_msg: "Backup on {{ inventory_hostname }} is missing, stale or too small"
        success_msg: "Backup OK: {{ (backup.stat.size / 1048576) | round(1) }} MiB"
```

*93600 seconds is 26 hours, which leaves a little room for a slow dump. now() is an Ansible template function, so facts are not needed.*

![Flow of Saanvi's backup check from top to bottom. stat the backup to get size, mtime and sha256. assert in order: exists and regular file, in yellow. Size check, at least 1 MiB, in yellow. Age check, younger than 26 hours, in yellow. It splits into two results. All true gives a Backup OK message. Any false, in black: the host fails and the team is alerted.](../images/ansible-stat/1796032189858-216016453.png)

*assert stops at the first false condition, so missing files never reach the size check.*

This is the failure it produced against the 20 byte file, taken from a real test run with the host name changed:

```plaintext
fatal: [db07]: FAILED! => {
    "assertion": "backup.stat.size >= min_size_bytes",
    "changed": false,
    "evaluated_to": false,
    "msg": "Backup on db07 is missing, stale or too small"
}
```

1. **Fix the cause:** the new dump password went into the cron environment and `set -o pipefail` went into the backup script, so a failed dump fails the job.
2. **Check the facts:** the stat and assert play above runs at 7 AM on all 14 servers.
3. **Alert on failure:** the scheduler marks the job failed and the on call channel gets the host name.
4. **Verify the copy:** the checksum play from section 6 compares local and offsite files.
5. **Keep drilling:** the quarterly restore drill still runs, because only a restore proves a backup.

Two weeks later another password rotation broke a dump on a different server. The 7 AM play failed on that one host, and Saanvi had a good backup again before lunch.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: stat succeeds on a missing path and returns exists: false.
- Reality: stat is read only and always reports ok.
- Reality: by default stat describes a symlink itself; set follow: true to describe its target.
- Reality: checksums cost a full read of the file, so turn them off when you do not need them.

**❌ Cons**

- Myth: stat fails when the file is missing.
- Myth: stat can create or fix a file.
- Myth: stat on a symlink always shows the target file.
- Myth: stat is free, whatever the file size.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading size before exists | Undefined variable error on missing files | Test exists first or use default |
| Checking only exists for backups | Empty or stale files pass the check | Assert size, mtime and checksum too |
| Leaving checksum on for huge files | Task takes minutes on every host | get_checksum: false unless needed |
| Forgetting follow on symlinks | isreg is false for a link to a file | Use follow: true or check islnk |
| Using command test -f instead | changed on every run and noisy failures | Use stat with register and when |
| Comparing mtime to a string date | Comparison is wrong or errors out | mtime is epoch seconds, compare numbers |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you run a task only if a file exists? | stat, register, then when: result.stat.exists |
| What does stat return for a missing path? | ok status with stat.exists false and no other fields |
| How would you verify a backup with Ansible? | stat size, mtime and checksum, then assert with clear fail_msg |
| Why is stat slow on some hosts? | Checksum and mime detection read the file; disable what you do not need |
| stat vs creates on command? | creates only skips one command on existence; stat feeds any logic |

#### A weak answer and a strong one

> I use stat to check if a file exists before doing something.

> stat reads metadata on the target and I register it. For a missing path it returns exists false, so I check that first. For backups I assert exists, a minimum size, an mtime younger than 26 hours using now().timestamp(), and compare sha256 checksums with the offsite copy. Existence alone once hid 11 days of 20 byte backups on a loans database.

The strong answer covers how missing paths behave, goes beyond existence and ties it to a real incident.

---

## 11. Try This Today

You need ansible-core on a laptop or WSL. It takes about 15 minutes and only reads files you create.

- **Make two files:** `head -c 2000000 /dev/urandom | gzip > good.gz` and `printf '' | gzip > bad.gz`.
- **Write a play:** on `localhost` with `connection: local` that runs stat on both files and prints `size` and `mtime`.
- **Add an assert:** that requires exists, isreg and a size of at least 1 MiB, and watch `bad.gz` fail.
- **Try a missing path:** and print the whole registered result to see `exists: false`.
- **Compare checksums:** copy `good.gz`, stat both with `sha256` and assert they match.

---

## 12. Key Takeaways

- stat reads facts about a path on the target and never changes it.
- A missing path returns exists: false, so always test exists before other fields.
- size, mtime and checksum tell you whether a file is actually good, not just present.
- Turn off get_checksum and get_mime when you only need existence or type.
- Combine stat with when for decisions and assert for checks that must fail loudly.
- Next up is **debug**, which prints variables and messages during a run so you can see exactly what stat and other modules returned.
