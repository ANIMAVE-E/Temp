# lineinfile

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-lineinfile

Kartik worked on the infrastructure team of a payments software company in Chennai. A security audit was due in three days, and two findings had to be closed on all 40 Linux servers: root login over SSH had to be off, and password logins had to be off. Kartik wrote a quick Ansible task with `lineinfile`, set `line: PermitRootLogin no`, ran it across the fleet and watched 40 green `changed` results scroll by.

The next morning the audit scanner still flagged 12 servers. Those were older RHEL machines where a build script had once written `PermitRootLogin yes` near the top of `/etc/ssh/sshd_config`. Without a `regexp`, lineinfile could not know that line was the same setting, so it simply appended `PermitRootLogin no` at the bottom. OpenSSH uses the *first* value it finds for most keywords, so the old `yes` still won. Kartik lost a full day of the three, and the audit lead was not amused.

The module was the right tool. Kartik just had not understood how it decides which line to touch.

![Map of this topic. A black header node named lineinfile points to a dashed box with six parts. One line, one state, present or absent, in yellow. Validate first, sshd -t before writing, in yellow. Your first task, regexp plus line. Remove and backrefs, delete or rewrite safely. Where lines land, with insertafter and insertbefore. And interview questions, what they really ask, in grey.](../images/ansible-lineinfile/1796032552773-40282163.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What lineinfile Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.lineinfile` makes sure one particular line is present in a text file, replacing an existing line that matches your pattern if there is one, or makes sure lines matching a pattern are absent, while leaving the rest of the file exactly as it was.

It ships with ansible-core and is built for small, surgical edits in files you do not fully own: a setting in `sshd_config`, an entry in `/etc/hosts`, a kernel parameter in `/etc/sysctl.conf`. It supports `--check`, `--diff`, `backup`, `validate`, and the usual `owner`, `group` and `mode`.

It is one of four tools for editing files. Picking the right one saves a lot of pain.

| Module | What it manages | Best for |
|---|---|---|
| lineinfile | One line | A single setting in a file the OS or package owns |
| replace | Every match of a regex | Changing a value that appears in many places |
| blockinfile | A marked block of several lines | A group of lines you add as one unit |
| template | The whole file | Files your team fully owns |

> If you are calling lineinfile ten times on the same file, you probably want a template.

---

## 2. How lineinfile Decides Which Line to Touch

![How lineinfile decides, for state present, from top to bottom. First, in yellow: does regexp match a line? It checks every line in the file. If yes, it replaces the last match with the line you gave. If no, it checks whether the exact line is already there; if it is, there is nothing to do. If not, it inserts the line using insertafter, insertbefore, or at the end of the file. Both paths reach the black final node: write only if different, so the task reports changed or ok.](../images/ansible-lineinfile/1796032553424-125723194.png)

*regexp is what lets lineinfile recognise an old version of your line.*

- **With regexp:** every line is tested. If any match, the **last** matching line is replaced by `line`. If none match, `line` is added.
- **Without regexp:** the module only looks for the exact `line`. A line with a different value, like `PermitRootLogin yes`, is not recognised, so a second line is appended. That was Kartik's bug.
- **Idempotence:** your new line must still match your regexp. Then the second run finds it, sees nothing to change and reports `ok`.
- **search_string:** a plain text alternative to `regexp` when you do not need a pattern. Only one of the two can be used.

---

## 3. Your First lineinfile Task

Here is the task Kartik should have written. The pattern matches the setting whether it is commented out or not, and whatever its old value was.

```yaml
- name: Disable root login over SSH
  ansible.builtin.lineinfile:
    path: /etc/ssh/sshd_config
    regexp: '^#?PermitRootLogin\s'
    line: PermitRootLogin no
```

*^ anchors at the start of the line, #? allows an optional comment sign, \s needs whitespace so PermitRootLoginX would not match.*

With `--diff`, against the stock `sshd_config` of an Ubuntu 24.04 server, ansible-core 2.21 shows this; line numbers will differ on other systems.

```plaintext
TASK [Disable root login over SSH] *********************************************
--- before: /etc/ssh/sshd_config (content)
+++ after: /etc/ssh/sshd_config (content)
@@ -5,7 +5,7 @@
 #ListenAddress 0.0.0.0
 
 #LoginGraceTime 2m
-#PermitRootLogin prohibit-password
+PermitRootLogin no
 #StrictModes yes
 #MaxAuthTries 6
 

changed: [web01]
```

The commented default became a real setting in the same place, so the file still reads naturally. The second run reports `ok`.

---

## 4. Choosing Where a New Line Lands

When nothing matches, the new line goes to the end of the file by default. Two options change that.

| Option | What it does | Example |
|---|---|---|
| insertafter | Insert after the last line matching a regex, or EOF (default) | insertafter: '^#?PermitRootLogin' |
| insertbefore | Insert before the last line matching a regex, or BOF for the top | insertbefore: '^Include' |
| firstmatch | Use the first matching line instead of the last | firstmatch: true |
| create | Create the file if it does not exist | create: true |
| backup | Keep a timestamped copy of the old file | backup: true |
| validate | Test the new file before it replaces the old one | validate: /usr/sbin/sshd -t -f %s |

```yaml
- name: Limit SSH login attempts
  ansible.builtin.lineinfile:
    path: /etc/ssh/sshd_config
    regexp: '^#?MaxAuthTries\s'
    line: MaxAuthTries 3

- name: Point the app at the internal database name
  ansible.builtin.lineinfile:
    path: /etc/hosts
    regexp: '\sdb\.internal$'
    line: 10.0.2.15 db.internal
```

> **Note**
> 
> insertafter and insertbefore are used only when regexp finds nothing. If regexp matches, the matching line is replaced where it already is.

---

## 5. Removing Lines and Using backrefs

#### Remove every matching line

```yaml
- name: Remove X11 forwarding settings
  ansible.builtin.lineinfile:
    path: /etc/ssh/sshd_config
    regexp: '^X11Forwarding\s'
    state: absent
```

*With state: absent, every matching line is removed, not only the last one.*

#### Rewrite part of a line

Sometimes you want to keep part of an existing line. `backrefs: true` lets `line` use groups from `regexp`, like `\1`.

```yaml
- name: Also accept the TZ variable from clients
  ansible.builtin.lineinfile:
    path: /etc/ssh/sshd_config
    regexp: '^(AcceptEnv\s+LANG LC_\*)$'
    line: '\1 TZ'
    backrefs: true
```

*Turns AcceptEnv LANG LC_* into AcceptEnv LANG LC_* TZ, and matches nothing on the second run.*

backrefs changes one more rule: if the regexp matches nothing, the file is left alone instead of getting a new line. That makes it safe for "edit only if it exists" jobs. Notice the `$` anchor: once `TZ` is added, the pattern no longer matches, so the task stays idempotent and never adds `TZ` twice.

---

## 6. Validate Before Writing, Then Reload

A broken `sshd_config` can lock everyone out of a server. lineinfile can test the new content before it replaces the real file.

![The safe edit flow in two rows. Top row from left to right: edit a temp copy, the new sshd_config. Then validate, in yellow, runs sshd -t -f %s. Then test passes, exit code 0, in yellow. Bottom row: replace the real file with an atomic move. The handler reloads the SSH service. And finally, in black, check the effective config, where sshd -T shows no.](../images/ansible-lineinfile/1796032554294-328725515.png)

*If the validate command fails, the real file is never touched.*

- **validate:** the module writes the new content to a temporary file and runs your command with `%s` replaced by that path. A non zero exit code fails the task and the original file stays untouched.
- **Reload, not restart:** a reload makes sshd read the new config without dropping existing sessions, including the one Ansible is using.
- **Service name:** the unit is `sshd` on RHEL family systems and `ssh` on Ubuntu and Debian.
- **Effective config:** `sudo sshd -T` prints the settings sshd will really use, after all includes. Trust it over reading the file.

> 💡 **The first value wins**
> 
> For most sshd keywords, the first value read is the one used. Ubuntu and RHEL both start sshd_config with an Include of /etc/ssh/sshd_config.d/*.conf, so a drop in file such as 50-cloud-init.conf can override a line you fixed lower down. That is why checking sshd -T matters more than looking at the file.

---

## 7. Kartik's Hardening, Replayed Properly

1. **Use regexp for every setting** so old values, commented or not, are replaced in place.
2. **Validate** every edit with `sshd -t -f %s` before it is written.
3. **Check drop in files** under `/etc/ssh/sshd_config.d` for overriding values.
4. **Reload** the right service through a handler, only when something changed.
5. **Prove it** with `sshd -T` on every host, not by reading the file.

```yaml
- name: Harden SSH
  hosts: all
  become: true
  vars:
    ssh_service: "{{ 'sshd' if ansible_facts['os_family'] == 'RedHat' else 'ssh' }}"
    ssh_settings:
      - { key: PermitRootLogin, value: "no" }
      - { key: PasswordAuthentication, value: "no" }
      - { key: MaxAuthTries, value: "3" }
  tasks:
    - name: Set SSH options in the main config
      ansible.builtin.lineinfile:
        path: /etc/ssh/sshd_config
        regexp: '^#?{{ item.key }}\s'
        line: "{{ item.key }} {{ item.value }}"
        insertbefore: '^Include'
        firstmatch: true
        validate: /usr/sbin/sshd -t -f %s
      loop: "{{ ssh_settings }}"
      notify: Reload SSH

    - name: Remove overrides from drop in files
      ansible.builtin.lineinfile:
        path: "/etc/ssh/sshd_config.d/{{ item }}"
        regexp: '^(PermitRootLogin|PasswordAuthentication)\s'
        state: absent
      loop:
        - 50-cloud-init.conf
        - 50-redhat.conf
      notify: Reload SSH

    - name: Reload now if needed
      ansible.builtin.meta: flush_handlers

    - name: Read the effective settings
      ansible.builtin.command: /usr/sbin/sshd -T
      register: sshd_effective
      changed_when: false

    - name: Fail if root or password login is still on
      ansible.builtin.assert:
        that:
          - "'permitrootlogin no' in sshd_effective.stdout_lines"
          - "'passwordauthentication no' in sshd_effective.stdout_lines"

  handlers:
    - name: Reload SSH
      ansible.builtin.service:
        name: "{{ ssh_service }}"
        state: reloaded
```

*harden-ssh.yml. insertbefore Include puts new settings above the drop in files, so they are read first. With state: absent, a missing drop in file simply reports ok.*

On the next run across all 40 servers, the recap looked like this. Hosts with an overriding drop in file showed one extra change, and the assert task proved every host was compliant.

```plaintext
TASK [Fail if root or password login is still on] ******************************
ok: [app01] => {
    "changed": false,
    "msg": "All assertions passed"
}
...
PLAY RECAP *********************************************************************
app01                      : ok=6    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
app27                      : ok=6    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

The scanner came back clean on all 40 servers a day before the deadline, and the playbook now runs every night in check mode to catch drift.

---

## 8. Common Myths

**✅ Pros**

- Reality: without regexp, lineinfile only knows the exact line, so a different old value stays in the file.
- Reality: with state: present only the last match is replaced; state: absent removes every match.
- Reality: what matters is what the service reads, which sshd -T and similar tools show.
- Reality: a good regexp matches both the old line and your new one, so reruns report ok.

**❌ Cons**

- Myth: line on its own will replace the old setting.
- Myth: a regexp replaces every matching line in the file.
- Myth: if the line is in the file, the setting is active.
- Myth: lineinfile is never idempotent, so it always reports changed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using line without regexp | A duplicate line is appended and the old value may win | Add a regexp that matches the setting name |
| A regexp that misses the new line | Every run adds the line again | Make sure line also matches regexp |
| Unanchored patterns like 'Port' | Matches GatewayPorts or comments by accident | Anchor with ^ and end the key with \s |
| No validate on critical files | A typo can stop sshd or sudo from working | validate with sshd -t -f %s or visudo -cf %s |
| Ten lineinfile tasks on one file | Slow, fragile and hard to read | Use template if your team owns the file |
| Forgetting drop in files | The setting is overridden by an included file | Check sshd -T for the effective value |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does regexp do in lineinfile? | Finds an existing line to replace; the last match is replaced; no match means the line is added |
| How do you keep lineinfile idempotent? | The new line must also match regexp, so the next run finds it |
| lineinfile, replace, blockinfile or template? | One line, every match, a marked block, or the whole file |
| How do you avoid locking yourself out of SSH? | validate with sshd -t, reload instead of restart, keep a session open |
| What do backrefs do? | Allow groups in line, and skip the file when nothing matches |

#### A weak answer and a strong one

> lineinfile adds a line to a file if it is not already there.

> lineinfile manages one line. With a regexp anchored on the setting name, it replaces the last matching line wherever it is, commented or not, and the new line also matches the pattern, so reruns are ok. For sshd I add validate with sshd -t -f %s and reload through a handler. I check the result with sshd -T, because an Include at the top can override the main file. Without a regexp it only appends, which once left 12 of our servers with root login still on.

The strong answer explains the matching rule, idempotence, validation and the include trap, which are exactly the follow up questions an interviewer would ask next.

---

## 11. Try This Today

You need only ansible-core on your laptop. Everything happens in a practice file, so nothing on your system changes.

```bash
mkdir -p ~/lineinfile-lab
printf 'Include /etc/ssh/sshd_config.d/*.conf\nPermitRootLogin yes\nUsePAM yes\n' > ~/lineinfile-lab/sshd_config
```

```yaml
- name: Practise lineinfile
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: Set PermitRootLogin
      ansible.builtin.lineinfile:
        path: "{{ lookup('env', 'HOME') }}/lineinfile-lab/sshd_config"
        line: PermitRootLogin no
```

*try-lineinfile.yml*

- **Run it with --diff:** see `PermitRootLogin no` appended at the bottom while `yes` stays at the top. This is Kartik's bug.
- **Fix it:** add `regexp: '^#?PermitRootLogin\s'`, reset the file and run again. The old line is replaced in place.
- **Run it twice:** the second run reports ok.
- **Break idempotence on purpose:** change the regexp to `'^PermitRootLogin yes'` and run twice. Count the lines.

---

## 12. Key Takeaways

- `ansible.builtin.lineinfile` manages one line and leaves the rest of the file untouched.
- Always pair `line` with an anchored `regexp` that matches both the old and the new line.
- With state present, the last match is replaced; with state absent, every match is removed.
- Use `validate` on critical files and check the effective config, such as `sshd -T`.
- If you need many lines in one file, use a template or a block instead.
- Next up is **blockinfile**, which manages a whole group of lines between marker comments, for when one line is not enough.
