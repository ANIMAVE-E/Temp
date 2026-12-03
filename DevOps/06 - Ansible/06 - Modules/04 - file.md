# file

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-file

Kartik was the only DevOps engineer at an edtech company in Pune that ran mock tests for engineering entrance exams. Eighteen Ubuntu servers sat behind a load balancer, and on a Sunday evening about 40,000 students were due to take a full length test. At 6:30 PM Kartik shipped release v2.4.1, which fixed a bug in the test timer. The deploy playbook was mostly shell tasks: unpack the build, then `ln -sfn /opt/app/releases/v2.4.1 /opt/app/current`, then restart the app. Every host reported **changed**, so Kartik moved on.

At 7:05 PM support tickets started arriving. Students on some servers still saw the old timer, which cut tests short by four minutes. On 5 of the 18 servers someone had copied files straight into `/opt/app/current` during a hotfix weeks earlier, so it had become a real directory instead of a symlink. On a real directory, `ln` quietly created a new link *inside* it and exited with success. The app kept running the old code for 50 minutes, and about 1,100 students had to retake the test. The next morning Kartik decided to stop using shell for filesystem work and learn the module built for it.

![Map of this topic. At the top is a black header node, file, pointing to a dashed box with six parts. The six states: directory, link, absent and touch, highlighted in yellow. Owner, group and mode, quoted and explicit. Recurse and cleanup, for trees and old releases. Symlink releases, switching current safely, highlighted in yellow. ok or changed, how file decides. And Kartik's exam night, with 5 servers on old code, in grey.](../images/ansible-file/1796031675746-929212315.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the file Module Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.file` makes sure a path on a managed host is the right *kind* of thing (a file, a directory, a symlink, a hard link or nothing at all) with the right owner, group and permissions, and it never writes the content inside a file.

Content is somebody else's job. `copy` puts a fixed file on the host and `template` renders one from Jinja2. `file` handles everything around the content: does the path exist, what type is it, who owns it, what mode it has, and where a link points. In real playbooks you will see these modules side by side, with `file` preparing the structure and the others filling it.

Because `file` ships with ansible-core, it is available on every control node without installing a collection. Use the full name `ansible.builtin.file` in playbooks so ansible-lint stays quiet and nobody wonders which module you meant.

---

## 2. The Six States and How file Decides

Almost everything about this module is controlled by one option, `state`. Pick the state that describes the end result you want.

| state | End result | If the path is missing | Typical use |
|---|---|---|---|
| `directory` | Path is a directory | Created, with parents like mkdir -p | App, log and release folders |
| `file` (default) | Existing file gets owner, group, mode | Task fails, it never creates a file | Fix permissions on a file that already exists |
| `link` | Path is a symlink to `src` | Symlink created | Release switching, config enable links |
| `hard` | Path is a hard link to `src` | Hard link created | Rare, same filesystem only |
| `touch` | Empty file exists, times updated | Empty file created | Flag files, marker files |
| `absent` | Nothing at that path | Nothing to do, reports ok | Remove files, links and whole directories |

Whatever the state, the module follows the same loop on the host. It looks at what is there now, compares it with what you asked for, and changes only the difference.

![How the file module decides, top to bottom. A black node: the task reaches the host with path, state, owner and mode. Next, look at the path now: its type, owner, mode and link target. Then a yellow decision: already as asked? If yes, report ok, nothing is touched. If no, a yellow node: fix only the gap by creating, running chown, chmod or relinking. That leads to a black node: report changed with the final state.](../images/ansible-file/1796031678735-884590876.png)

*file compares first and acts second. That is why a second run reports ok.*

---

## 3. Owner, Group and Mode

Every state accepts `owner`, `group` and `mode`. Here is a play that sets up the layout for an app run by a `deploy` user.

```yaml
---
- name: Prepare release layout
  hosts: web
  become: true
  tasks:
    - name: Create the releases directory
      ansible.builtin.file:
        path: /opt/app/releases
        state: directory
        owner: deploy
        group: deploy
        mode: "0755"

    - name: Create the log directory the app writes to
      ansible.builtin.file:
        path: /var/log/app
        state: directory
        owner: deploy
        group: deploy
        mode: "0750"

    - name: Lock down the existing secrets file
      ansible.builtin.file:
        path: /etc/app/secrets.env
        owner: root
        group: deploy
        mode: "0640"
```

*The third task has no state, so it uses state=file. It only fixes permissions and fails if secrets.env is missing.*

- **Quote the mode:** write `"0640"` as a string. An unquoted `640` without the leading zero is read by YAML as the decimal number 640, which becomes a very wrong octal mode.
- **Symbolic modes work too:** `u=rw,g=r,o=` means read and write for the owner, read for the group and nothing for others.
- **become:** changing ownership to another user needs root, so the play uses `become: true`.

You can try one task without a playbook. On an Ubuntu 24.04 host the first run prints this; your IDs will differ.

```bash
ansible web01 -i inventory.ini -b -m ansible.builtin.file \
  -a "path=/var/log/app state=directory owner=deploy group=deploy mode=0750"
```

```plaintext
web01 | CHANGED => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": true,
    "gid": 1001,
    "group": "deploy",
    "mode": "0750",
    "owner": "deploy",
    "path": "/var/log/app",
    "size": 4096,
    "state": "directory",
    "uid": 1001
}
```

Run it again and you get **SUCCESS** with `"changed": false`, because the stat on the host already matches.

---

## 4. Whole Trees with recurse

With `state: directory` you can add `recurse: true` to apply owner, group and mode to everything inside the directory, like `chown -R` and `chmod -R` in one task.

```yaml
- name: Give deploy ownership of the uploads tree
  ansible.builtin.file:
    path: /opt/app/shared/uploads
    state: directory
    owner: deploy
    group: deploy
    mode: "u=rwX,g=rX,o="
    recurse: true
```

*Capital X adds execute only on directories and on files that already have it.*

The capital `X` matters. A numeric mode like `"0755"` with recurse makes every uploaded image executable. The symbolic form keeps directories enterable and leaves plain files alone. On a tree with lakhs of files, recurse also walks every single one, so expect it to be slow and keep it off paths that do not need it.

---

## 5. Symlinks for Safe Releases

The release pattern Kartik used is common: each build goes into its own folder under `/opt/app/releases`, and `/opt/app/current` is a symlink to the live one. Rolling back means pointing the link at the previous folder.

```yaml
- name: Point current at the new release
  ansible.builtin.file:
    src: "/opt/app/releases/{{ release_version }}"
    dest: /opt/app/current
    state: link
```

*For links, src is the target and dest (an alias of path) is the link itself.*

When `current` is already a symlink, the module replaces it with the new target. On an Ubuntu 24.04 host the result looks like this:

```plaintext
web01 | CHANGED => {
    "changed": true,
    "dest": "/opt/app/current",
    "gid": 0,
    "group": "root",
    "mode": "0777",
    "owner": "root",
    "size": 24,
    "src": "/opt/app/releases/v2.4.1",
    "state": "link",
    "uid": 0
}
```

The important part is what happens when `current` is *not* a symlink. On Kartik's five broken servers it was a real directory with files in it. Instead of nesting a link inside, the module stops:

```plaintext
fatal: [web07]: FAILED! => {"changed": false, "gid": 1001, "group": "deploy", "mode": "0755", "msg": "refusing to convert from directory to symlink for /opt/app/current", "owner": "deploy", "path": "/opt/app/current", "size": 4096, "state": "directory", "uid": 1001}
```

Adding `force: true` does not bulldoze a directory with files in it either; you get *the directory /opt/app/current is not empty, refusing to convert it*. `force` is for two narrower cases: the `src` does not exist yet, or `dest` is a regular file that should become a link.

![Release switch in two rows. Top row, left to right: unpack the build into releases/v2.4.1, then a yellow node, file state=link with src v2.4.1 and dest current, then a yellow node, current now points at v2.4.1. Bottom row: restart the app, which reads /opt/app/current, then a black node, old releases removed with state=absent while the live one is kept.](../images/ansible-file/1796031680599-520491068.png)

*The link is the switch. Changing one symlink moves the whole server to a new build.*

---

## 6. Removing Paths and Touching Flags

`state: absent` deletes a file, a link or a whole directory tree. Pair it with `find` to clean old releases, and use `stat` so you never delete the live one.

```yaml
- name: Read where current points now
  ansible.builtin.stat:
    path: /opt/app/current
  register: current_link

- name: Find releases older than 14 days
  ansible.builtin.find:
    paths: /opt/app/releases
    file_type: directory
    age: 14d
  register: old_releases

- name: Remove old releases except the live one
  ansible.builtin.file:
    path: "{{ item.path }}"
    state: absent
  loop: "{{ old_releases.files }}"
  when: item.path != current_link.stat.lnk_source
```

*stat returns lnk_source, the real path a symlink points to. The when line skips it.*

`state: touch` creates an empty file or updates its timestamps. Plain touch reports **changed** on every run because it always updates the time. If you only want the file to exist, preserve both times:

```yaml
- name: Create the maintenance flag without bumping its timestamp
  ansible.builtin.file:
    path: /opt/app/shared/maintenance.flag
    state: touch
    mode: "0644"
    modification_time: preserve
    access_time: preserve
```

> **Note**
> 
> Before running any play that uses state: absent on a real fleet, run it with `--check --diff` first. Check mode reports what would be deleted without deleting anything.

---

## 7. Kartik's Deploy, Replayed Properly

Kartik rewrote the deploy that week. The next Sunday release went out to all 18 servers in under four minutes.

1. **Prepare:** `state: directory` tasks create `/opt/app/releases` and `/var/log/app` owned by `deploy`.
2. **Unpack:** `unarchive` places the build in `/opt/app/releases/v2.4.2`.
3. **Switch:** `file` with `state: link` points `current` at the new folder.
4. **Catch drift:** on two servers where `current` was still a real directory, the task failed loudly instead of passing silently.
5. **Fix once:** Kartik moved those directories aside, reran the play, and both servers switched cleanly.
6. **Restart and clean:** a handler restarts the app, then old releases past 14 days are removed with `state: absent`, keeping the live one.

```plaintext
PLAY RECAP *********************************************************************
web01                      : ok=7    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
web02                      : ok=7    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
web07                      : ok=7    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

> 💡 **What changed**
> 
> The shell command and the file module both make a symlink. The difference is that the module checks what is already at the path before acting, so a surprise on one server becomes a red failure in the run instead of 1,100 angry students.

---

## 8. Common Myths

**✅ Pros**

- Reality: file never writes content. Use copy or template for that.
- Reality: state=file only adjusts an existing file. Use touch to create one.
- Reality: force only covers a missing src or a regular file at dest. It refuses to replace a directory that has files in it.
- Reality: absent removes a directory and everything inside it, with no confirmation.

**❌ Cons**

- Myth: file can create a config file with the right content.
- Myth: state=file creates the file if it is missing.
- Myth: force: true lets a link replace anything in its way.
- Myth: absent is safe on a directory because it only removes empty ones.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unquoted `mode: 644` | YAML reads a decimal number, so the octal mode is wrong | Write `mode: "0644"` or a symbolic mode |
| Using shell `ln -sfn` for releases | Nests a link inside a real directory and still exits 0 | Use file with `state: link` |
| Expecting `state: file` to create | Task fails with "is absent, cannot continue" | Use `touch`, or copy or template for content |
| Numeric mode with `recurse` | Every file in the tree becomes executable | Use a symbolic mode with capital X |
| `state: absent` on a templated path | An empty variable can point the task at a parent folder | Assert the variable first and test with `--check` |

---

## 10. Interview Questions on This Topic

The file module comes up whenever an interviewer wants to test whether you really understand idempotence.

| Question | What a strong answer includes |
|---|---|
| What does the file module manage? | Type, existence, owner, group, mode and links of a path, never content |
| Difference between file, copy and template? | file for structure, copy for fixed content, template for Jinja2 rendered content |
| Why does state=touch always report changed? | It updates timestamps; preserve both times to make it idempotent |
| How would you do release symlinks? | Versioned release folders, state=link on current, rollback by relinking |
| How do you delete safely? | state=absent with find and a guard, dry run with --check --diff first |

#### A weak answer and a strong one

> The file module is used to create files and folders on servers.

> file manages what a path is and who owns it: directories, symlinks, hard links, empty files, removal and permissions, but never content, which is copy or template. It compares first, so reruns report ok. I use it for release symlinks: state=link on /opt/app/current. Unlike ln -sfn, it refuses to turn a real directory into a link, which once caught drift on two of our servers.

The strong answer states the boundary with copy and template, explains idempotence, and ends with a real pattern and a real catch.

---

## 11. Try This Today

You need a free Ubuntu VM (Multipass, WSL or a free tier cloud instance) and Ansible on your laptop. It takes about 30 minutes.

- **Layout:** write a play that creates `/opt/demo/releases/v1` and `/opt/demo/releases/v2` with `state: directory` and mode `"0755"`.
- **Switch:** point `/opt/demo/current` at v1 with `state: link`, then change a variable and point it at v2. Check with `readlink /opt/demo/current`.
- **Break it:** replace `current` with a real directory that holds one file, rerun, and read the refusal message.
- **Touch:** create a flag with `state: touch`, run twice, then add `preserve` for both times and see changed turn into ok.
- **Clean:** remove v1 with `state: absent`, first with `--check --diff`, then for real.

---

## 12. Key Takeaways

- `ansible.builtin.file` manages what a path is and who owns it, never what is inside a file.
- Pick the end result with `state`: directory, file, link, hard, touch or absent.
- `state: file` is the default and never creates a file; use touch or copy for that.
- Quote modes like `"0644"` and prefer symbolic modes with capital X when you recurse.
- Release symlinks with `state: link` fail loudly on drift, where `ln -sfn` fails silently.
- Next up is **template**, which renders Jinja2 files with per host values so one source file can produce the right config on every server.
