# Template Module

*Ansible › Templates*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-template-module

Aarav was a platform engineer at a lending fintech in Pune. The company had just built a disaster recovery copy of its stack in the AWS Hyderabad region, ap-south-2: 40 new Ubuntu 24.04 servers, all managed by the same Ansible repo as production. Every server got its SSH settings from one template, `sshd_config.j2`, followed by a handler that restarted SSH.

The new `group_vars/dr.yml` had a placeholder line, `ssh_allow_groups: []`, meant to be filled in later. Nobody did. At 4:30 PM Aarav ran the hardening playbook against the `dr` group. The template rendered an `AllowGroups` line with nothing after it, the file was written, and the SSH restart failed on all 40 servers. Ansible could no longer log in. Neither could anyone else. The team spent three hours fixing each server through AWS Systems Manager Session Manager, and the quarterly recovery drill was pushed by a week.

Aarav knew Jinja2 well. What was missing was knowing the template module itself: its `validate`, `backup` and other options exist exactly so that one bad render cannot lock you out.

![Map of this topic. A black header node reads Template Module and points to six parts. The lifecycle, render, check and move. Every option, mode, backup and force. Search paths and the managed header. Curly brace files, raw blocks and custom markers. Aarav's SSH lockout, caused by one empty list. Interview questions, what they really ask.](../images/ansible-template-module/1796032837710-62672362.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Template Module Does

> 💡 **In one line**
> 
> `ansible.builtin.template` renders a Jinja2 file on the control node with each host's variables, then safely installs the result on that host, with options to check, back up and set permissions on the file before it goes live.

The earlier topics in this module were about the language inside the file: variables, filters, loops and conditions. This topic is about the **task** that renders it. The same template can be harmless or dangerous depending on how that task is written.

| Tool | What it does | Use it when |
|---|---|---|
| template module | Renders a .j2 file and installs it on the host | Most of the file is yours and some values vary |
| copy module | Sends a file byte for byte, no rendering | The file is the same on every host |
| template lookup | Renders a file into a variable on the control node | You need the text inside another task or variable |
| lineinfile, blockinfile | Change part of a file another tool owns | A package owns the file and you need one setting |
| win_template | Same idea for Windows hosts, CRLF line endings | The target runs Windows |

---

## 2. The Full Lifecycle of One Template Task

A lot happens between `src` and `dest`. Knowing the order explains why the module is safe when used well.

![Two rows. First row from left to right: find src in the templates folder, render on the control node, then compare, highlighted in yellow, where a matching file reports ok and stops. Second row: a temp file on the host, validate with percent s as the temp file, highlighted in yellow, and finally in black an atomic move that sets owner, mode and backup.](../images/ansible-template-module/1796032838546-796900863.png)

*Rendering, comparing, validating and moving happen in a fixed order on every run.*

1. **Find the source** using the search path, covered in Section 4.
2. **Render** on the control node. The host never needs Jinja2.
3. **Compare** the checksum of the result with the file already on the host. If they match, the task reports `ok`, nothing is written and handlers do not fire.
4. **Copy** the new content to a temporary file on the host.
5. **Validate**, if you set it, by running your command against that temp file.
6. **Move** the temp file over `dest` in one atomic rename, and apply owner, group, mode and SELinux context.

---

## 3. Every Option Worth Knowing

`src` and `dest` are required. The rest are optional, and most production tasks use at least four of them. Defaults below are from the ansible-core 2.21 module documentation.

| Option | Default | What it does |
|---|---|---|
| owner, group | Current user, or kept when root | Who owns the installed file |
| mode | umask for new files, else kept | Permissions; quote it, like "0644" |
| validate | none | Command run against the temp file; must contain %s |
| backup | false | Keeps a timestamped copy of the old file |
| force | true | false means write only if dest does not exist yet |
| follow | false | Follow a symlink at dest instead of replacing it |
| trim_blocks | true | Removes the newline after a block tag |
| lstrip_blocks | false | Removes spaces before a block tag |
| newline_sequence | \n | Line ending: \n, \r or \r\n |
| output_encoding | utf-8 | Encoding of the written file |
| setype and friends | none | SELinux context on RHEL family hosts |

> **Note**
> 
> Always set `mode` as a quoted string. An unquoted `0644` usually works, but an unquoted `644` is read as the decimal number 644, which becomes a very strange permission. The module documentation warns about this, and leaving `mode` out on a new file means the host's umask decides.

---

## 4. Search Paths and the Managed Header

You rarely give `src` a full path. Ansible looks for the file in a fixed order: inside a role, it checks the role's `templates/` folder first; in a plain playbook, it checks a `templates/` folder next to the playbook, then the playbook folder itself.

```plaintext
infra/
  harden-ssh.yml
  templates/
    sshd_config.j2
  roles/
    nginx/
      templates/
        nginx.conf.j2
      tasks/
        main.yml
```

*In roles/nginx/tasks/main.yml, src: nginx.conf.j2 is enough. In harden-ssh.yml, src: sshd_config.j2 finds templates/sshd_config.j2.*

#### ansible_managed and the template variables

Every template can print `ansible_managed`, a string that warns people not to edit the file by hand. The `comment` filter wraps it in comment lines using `#` by default.

```yaml
ansible_managed: "Managed by Ansible from the infra repo. Local edits will be overwritten."
```

*group_vars/all.yml. In ansible-core 2.21, setting this in ansible.cfg prints a deprecation warning; set it like any other variable instead.*

```plaintext
#
# Managed by Ansible from the infra repo. Local edits will be overwritten.
#
```

*What {{ ansible_managed | comment }} renders to.*

The module also exposes `template_host` (the control node's name), `template_path`, `template_fullpath`, `template_destpath`, `template_uid` (the template file's owner) and `template_run_date`. Use `template_run_date` with care: a date that changes every run makes the file change every run, so the task always reports `changed`.

---

## 5. validate: The Safety Net

`validate` runs a command on the managed host against the temporary file, before it replaces `dest`. Ansible puts the temp file's path where you write `%s`. If the command exits with anything other than 0, the task fails and the live file is not touched. The command runs without a shell, so pipes and `&&` do not work.

| File | validate command | Checks |
|---|---|---|
| /etc/ssh/sshd_config | /usr/sbin/sshd -t -f %s | SSH server syntax and values |
| /etc/sudoers.d/devops | /usr/sbin/visudo -cf %s | sudo rules, so you keep root access |
| /etc/nginx/nginx.conf | nginx -t -c %s | A complete nginx config |
| /etc/haproxy/haproxy.cfg | haproxy -c -f %s | HAProxy config |
| Prometheus rule files | promtool check rules %s | Alert and recording rules |

![Decision flow. A white node shows the rendered temp file on the managed host. A yellow decision asks whether validate exits with 0. If yes, the black node shows the file moved into dest and the handler reloading sshd. If no, a white node shows the task fails and the live file is untouched, which leads to a grey node: sshd keeps running with the old config.](../images/ansible-template-module/1796032839287-930183791.png)

*A failed validation costs you one red task, not a production outage.*

Here is what Aarav's run would have printed with `validate` set, trimmed for width. The temp path will differ on your host.

```plaintext
fatal: [dr-app-01]: FAILED! => {"changed": false, "exit_status": 255,
"msg": "failed to validate",
"stderr": ".../.source line 8: no argument after keyword \"AllowGroups\"\r\n
.../.source: terminating, 1 bad configuration options\r\n"}
```

Line 8, not line 6, because the three line managed header sits at the top. The SSH config on the server never changed.

---

## 6. backup, force and Other Write Options

#### backup

With `backup: true`, the old file is kept next to the new one whenever the content changes. The name holds a process ID and a timestamp:

```plaintext
/etc/ssh/sshd_config
/etc/ssh/sshd_config.62735.2026-11-30@15:27:27~
```

Old backups are never deleted for you, so clean them up with a `find` task or a cron job.

#### force: false for seed files

Some files should be written once and then belong to the app, such as a starter `application.properties` that admins tune later. `force: false` writes the file only if `dest` does not exist, and leaves it alone after that.

#### Line endings and symlinks

`newline_sequence: '\r\n'` writes Windows style line endings for a file a Windows tool will read from a Linux share. `follow: true` writes through a symlink, which matters when `/etc/nginx/nginx.conf` is a link into a versioned folder.

---

## 7. Files That Already Use Curly Braces

Prometheus alert annotations, Helm charts and Go templates all use `{{ }}` themselves. Jinja2 will try to render them and fail on `$labels`. There are two clean fixes, both tested on ansible-core 2.21.

```yaml
groups:
  - name: {{ team }}-node
    rules:
      - alert: HighDiskUsage
        expr: (1 - node_filesystem_avail_bytes / node_filesystem_size_bytes) * 100 > {{ disk_alert_percent }}
        for: 10m
        annotations:
          summary: {% raw %}"Disk {{ $labels.mountpoint }} on {{ $labels.instance }} is above{% endraw %} {{ disk_alert_percent }}%"
```

*Fix one: wrap the Prometheus part in raw and endraw. Good when only a few lines need it.*

```yaml
#jinja2: variable_start_string: '[[', variable_end_string: ']]'
groups:
  - name: [[ team ]]-node
    rules:
      - alert: HighDiskUsage
        expr: (1 - node_filesystem_avail_bytes / node_filesystem_size_bytes) * 100 > [[ disk_alert_percent ]]
        for: 10m
        annotations:
          summary: "Disk {{ $labels.mountpoint }} on {{ $labels.instance }} is above [[ disk_alert_percent ]]%"
```

*Fix two: a header on the first line switches Ansible's own markers to [[ ]]. The same can be set with the variable_start_string and variable_end_string task options.*

With `team: lending` and `disk_alert_percent: 85`, both render to the same file:

```plaintext
      - alert: HighDiskUsage
        expr: (1 - node_filesystem_avail_bytes / node_filesystem_size_bytes) * 100 > 85
        for: 10m
        annotations:
          summary: "Disk {{ $labels.mountpoint }} on {{ $labels.instance }} is above 85%"
```

---

## 8. Aarav's Fix, Done Properly

The next week Aarav rewrote the SSH play so that the same mistake would stop at the first server.

```plaintext
{{ ansible_managed | comment }}
Port {{ ssh_port | default(22) }}
PermitRootLogin no
PasswordAuthentication {{ ssh_password_auth | default(false) | bool | ternary('yes', 'no') }}
PubkeyAuthentication yes
AllowGroups {{ ssh_allow_groups | join(' ') }}
ClientAliveInterval 300
X11Forwarding no
Subsystem sftp /usr/lib/openssh/sftp-server
```

*templates/sshd_config.j2. The ternary filter writes yes or no, because a YAML false would otherwise render as the word False.*

```yaml
---
- name: Harden SSH on every server
  hosts: all
  become: true
  serial: 10
  max_fail_percentage: 0
  tasks:
    - name: Stop early if no SSH groups are set
      ansible.builtin.assert:
        that:
          - ssh_allow_groups | default([]) | length > 0
        fail_msg: "ssh_allow_groups is empty for {{ inventory_hostname }}"

    - name: Render sshd_config
      ansible.builtin.template:
        src: sshd_config.j2
        dest: /etc/ssh/sshd_config
        owner: root
        group: root
        mode: "0600"
        backup: true
        validate: /usr/sbin/sshd -t -f %s
      notify: Reload ssh

  handlers:
    - name: Reload ssh
      ansible.builtin.service:
        name: ssh
        state: reloaded
```

*harden-ssh.yml. On Ubuntu the service is called ssh; on RHEL family hosts it is sshd.*

- **assert:** catches the empty list before anything renders, with a message that names the host.
- **validate:** catches any other bad value, such as a typo in a group variable, on the host itself.
- **backup:** keeps the previous file for a one command rollback.
- **serial: 10 with max_fail_percentage: 0:** means a failure in the first batch stops the play before the other 30 servers are touched.
- **reloaded instead of restarted:** keeps existing sessions alive while the new config loads.

A month later a teammate made the same placeholder mistake for a new `uat` group. The play stopped on the assert in four seconds, with the message *ssh_allow_groups is empty for uat-app-01*. No server was touched and nobody had to open Session Manager.

> 💡 **What changed**
> 
> Aarav stopped trusting the variables and started making the task prove the file is good before it goes live. The template stayed almost the same. The options around it did the protecting.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: validate runs on the managed host, so the checking tool must be installed there.
- Reality: if the rendered file matches, nothing is written and handlers stay quiet.
- Reality: backups pile up until you delete them.
- Reality: Jinja2 renders on the control node; the host only needs Python for the module.

**❌ Cons**

- Myth: validate runs on the control node, so you need nginx installed on your laptop.
- Myth: the template module rewrites the file on every run.
- Myth: backup: true keeps only the last few copies.
- Myth: every managed host needs Jinja2 installed.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No validate on SSH or sudoers files | One bad render locks everyone out | Use sshd -t -f %s or visudo -cf %s |
| validate without %s | The task fails before doing anything | Always include %s where the file path goes |
| Unquoted mode like 644 | Odd permissions from a decimal number | Write mode: "0644" |
| template_run_date in the file | Task shows changed on every run | Leave dates out of config files |
| Rendering Prometheus rules as is | Jinja2 errors on $labels | Use raw blocks or custom delimiters |
| Restart handler for sshd | Risky if the new config is wrong | Validate first, then reload |

---

## 10. Interview Questions on This Topic

These come up in most Ansible rounds once templates are mentioned, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| What happens when a template task runs? | Render on control node, checksum compare, temp file, validate, atomic move |
| How do you avoid an SSH lockout from a template? | validate with sshd -t -f %s, assert inputs, serial batches, reload |
| template vs copy? | Rendering with host variables versus sending fixed bytes |
| How do you template a file that uses {{ }} itself? | raw blocks, a #jinja2 header or delimiter options |
| Why does a template task always show changed? | Something dynamic in the output, like a date or unsorted data |

#### A weak answer and a strong one

> The template module copies a Jinja2 file to the server and replaces the variables.

> It renders the Jinja2 file on the control node with that host's variables, compares the checksum with the file on the host, and only if it differs copies it to a temp file, runs validate against it, then moves it into place atomically with the right owner and mode. For SSH I always use validate with sshd -t -f %s, backup: true and a reload handler, and roll out with serial. After we added that, a bad group variable failed one task instead of locking us out of 40 servers.

The strong answer walks through the lifecycle, names the safety options and ties them to a real outcome.

---

## 11. Try This Today

About 20 minutes on a laptop with ansible-core and OpenSSH installed. Everything is written inside a folder you choose.

- **Render:** save the `sshd_config.j2` from Section 8 under `templates/` and run `ansible localhost -c local -m ansible.builtin.template -a "src=templates/sshd_config.j2 dest=./out/sshd_config backup=true" -e '{"ssh_allow_groups": ["devops"]}'`.
- **Re-run:** run it again unchanged and confirm it reports SUCCESS with changed set to false.
- **Break it:** run with `-e '{"ssh_allow_groups": []}'` and `validate='/usr/sbin/sshd -t -f %s'` added to the arguments. Read the failed to validate message and confirm `out/sshd_config` did not change.
- **Back up:** change a value, run once more and list `out/` to see the timestamped backup.
- **Braces:** render the Prometheus rule example both ways and compare the output.

---

## 12. Key Takeaways

- The module renders on the control node, compares checksums, copies to a temp file, validates and then moves the file atomically.
- validate with %s is the most important option for SSH, sudoers, nginx and HAProxy files.
- backup, force, mode, follow and newline_sequence control how and when the file is written.
- Set ansible_managed as a variable and print it with the comment filter.
- Use raw blocks or custom delimiters for files that already contain double curly braces.
- Next up is **Configuration File Generation**, which brings variables, filters, loops, conditions and this module together to generate whole configs from data.
