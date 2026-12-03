# Playbook Failures

*Ansible › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-playbook-failures

Charvi was the only DevOps engineer on call at an online learning company in Pune. On a Saturday at 11 PM the release of `class-api` 4.2.0 went out to 60 servers, the ones that serve live classes to about 80,000 students every morning. The playbook stopped the service, downloaded the new build, unpacked it and started it again. It had worked every week for a year.

This time PLAY RECAP showed `failed=1` on 23 hosts. Those 23 servers had stopped the old service and never started the new one, so a third of the fleet was down. Charvi and a teammate ran the whole playbook again three times with `-vvv`, producing about 40,000 lines of output, and each run restarted the 37 healthy servers again for nothing. It took 2 hours and 40 minutes to notice that all 23 failures had the same one line message, and that all 23 servers sat in the new rack that had come online that week.

This is the last topic of the Ansible course, and it puts the whole troubleshooting module together into one calm method for any failed run.

![Map of this topic. A black header node reads Playbook Failures and points to six parts in a dashed box. Read PLAY RECAP: who failed, how many. A calm method: group, classify, reproduce. Limit the damage: serial, rescue, fail fast. Narrow it down: limit, start-at-task, -vvv. Charvi's release: 60 servers, 23 down. Interview questions: what they really ask.](../images/ansible-playbook-failures/1796033370418-554373308.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Playbook Failure Is

> 💡 **In one line**
> 
> A playbook failure is a run where Ansible could not parse the playbook, could not reach some hosts, or had tasks fail on some hosts, and it always shows in PLAY RECAP and in a non zero exit code.

Ansible keeps going on healthy hosts when one host fails. A failed host is simply dropped from the rest of the play. That is useful, and it is also why a run can leave a fleet half changed. Your CI pipeline sees the result through the exit code of `ansible-playbook`.

| Exit code | Meaning | Typical cause |
|---|---|---|
| 0 | Every host finished without failures | A good run, or a run where every error was ignored |
| 1 | Generic error | Something went wrong outside a host task |
| 2 | One or more hosts failed | A task returned FAILED and was not rescued or ignored |
| 4 | Hosts unreachable, also used for parse errors | SSH problems, or a playbook that did not parse |
| 5 | Bad command line options | A wrong flag or a missing value |
| 99 | Run interrupted | Someone pressed Ctrl+C |

---

## 2. Read PLAY RECAP First

Before scrolling up through thousands of lines, read the last block. Here is a trimmed version of Charvi's recap; the real one had 60 lines.

```plaintext
PLAY RECAP *********************************************************************
class-api-01               : ok=7    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
class-api-02               : ok=7    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
class-api-41               : ok=2    changed=1    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
class-api-42               : ok=2    changed=1    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
class-api-43               : ok=2    changed=1    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
```

| Column | What it tells you |
|---|---|
| ok | Tasks that ran fine; a low number on some hosts shows where they stopped |
| changed | Tasks that changed something; `changed=1` before a failure means a half done host |
| unreachable | SSH or login problems; look at the connection, not the tasks |
| failed | Hosts that hit a failed task and left the play |
| rescued | Failures caught by a rescue section |
| ignored | Failures hidden by `ignore_errors`; worth a second look |

The recap already said a lot. The failing hosts all stopped after 2 tasks with 1 change: the service stop. Same position on every failed host usually means one shared cause.

---

## 3. A Calm Method for Any Failure

![The troubleshooting method in two rows. Top row from left to right: read PLAY RECAP, who failed and where; group by msg, one cause or many, in yellow; name the family, such as SSH, sudo, module or vars, in yellow. Bottom row: reproduce on one host with --limit and -vvv; then fix and rerun only the failed hosts, shown in black.](../images/ansible-playbook-failures/1796033372097-391670434.png)

*The same five steps work for every failure this module covered.*

Grouping is the step most people skip. Turn on `log_path` so every run is saved, then count failures by host and by message.

```plaintext
[defaults]
log_path = ./logs/ansible.log
retry_files_enabled = False
```

*ansible.cfg in the project. Every run is now saved to logs/ansible.log next to the playbooks.*

```bash
grep -o '"msg": "[^"]*"' logs/ansible.log | sort | uniq -c | sort -rn
grep -o 'fatal: \[[^]]*\]' logs/ansible.log | sed 's/fatal: \[\(.*\)\]/\1/' | sort -u > failed_hosts.txt
wc -l failed_hosts.txt
```

*Count failure messages, then save the failed host names to a file.*

```plaintext
     23 "msg": "Request failed: <urlopen error timed out>"
23 failed_hosts.txt
```

One message, 23 hosts. That is one cause, not 23 problems. The message comes from `get_url`, so it belongs to the module family from earlier in this module, and the words *timed out* point at the network path to the artifact server. Now name the family and reach for the matching tool.

| Family | Signs in the output | Tool to reach for |
|---|---|---|
| Parse or syntax | Fails before any host, YAML parsing failed | `--syntax-check`, `ansible-lint` |
| Connection | UNREACHABLE, SSH errors | `ssh -vvv`, `ansible -m ping` |
| Permission | FAILED with Permission denied or sudo text | `become`, `sudo -l` |
| Module | Unsupported parameters, Failed to import, Request failed | `ansible-doc`, the module's msg |
| Variable | is undefined, Conditionals must have a boolean result | `ansible-inventory --host`, debug |

---

## 4. Failures Before Any Host Runs

Some failures stop the run before a single task. They are the cheapest to catch, so catch them in CI. On ansible-core 2.20 a bad indent looks like this.

```plaintext
[ERROR]: YAML parsing failed: While parsing a block mapping did not find expected key.
Origin: /builds/platform/release.yml:8:8

6       ansible.builtin.apt:
7         name: nginx
8        state: present
         ^ column 8
```

Two other common ones are *conflicting action statements*, when one task names two modules because of a bad indent, and a template value like `msg: {{ port }}` without quotes, which Ansible flags as missing quotes around a template block.

```bash
ansible-playbook -i inventory.ini release.yml --syntax-check
ansible-lint release.yml
ansible-playbook -i inventory.ini release.yml --list-hosts
ansible-playbook -i inventory.ini release.yml --list-tasks
```

*Parse the playbook, lint it, then confirm which hosts and tasks a real run would touch. None of these change any server.*

---

## 5. Narrowing Down a Failed Run

Once you know the family, shrink the problem to one host and one task. These flags do the shrinking.

| Flag | What it does | When to use it |
|---|---|---|
| `--limit class-api-41` | Runs only on the named hosts | Reproduce on one failed host |
| `--limit @failed_hosts.txt` | Reads host names from a file | Rerun only the hosts that failed |
| `--start-at-task "Name"` | Skips tasks before the named one | Resume a long play after a fix |
| `--step` | Asks before every task | Walk slowly through a risky section |
| `--check --diff` | Shows changes without making them | Preview a fix safely |
| `-v` to `-vvvv` | More detail; `-vvvv` adds connection debugging | Read full results for one host, not sixty |

Charvi's reproduction took one ad hoc command from a failed host and one from a healthy host. The `uri` module makes the same kind of request as `get_url`.

```bash
ansible class-api-41 -i inventory.ini -m ansible.builtin.uri -a "url=https://artifacts.internal.example.in/health timeout=5"
ansible class-api-02 -i inventory.ini -m ansible.builtin.uri -a "url=https://artifacts.internal.example.in/health timeout=5"
```

*Same request from the new rack and the old rack. The output below is trimmed to the useful fields.*

```plaintext
class-api-41 | FAILED! => {
    "changed": false,
    "elapsed": 5,
    "msg": "Status code was -1 and not [200]: Request failed: <urlopen error timed out>",
    "redirected": false,
    "status": -1,
    "url": "https://artifacts.internal.example.in/health"
}
class-api-02 | SUCCESS => {
    "changed": false,
    "status": 200,
    "url": "https://artifacts.internal.example.in/health"
}
```

The new rack's subnet was missing from the artifact server's firewall allow list. Not an Ansible problem at all, and the network team fixed it in 6 minutes.

---

## 6. Limiting the Damage Next Time

Finding the cause is half the job. The other half is making sure one bad cause cannot take down a third of the fleet. Three play keywords control how failure spreads.

- **serial:** runs the play in batches, such as 2 hosts first and then 25% at a time.
- **max_fail_percentage:** stops the whole play if more than this share of a batch fails.
- **any_errors_fatal:** stops the play for everyone as soon as any host fails, for all or nothing changes.

![Batch flow with serial. Run one batch, with serial 2 then 25 percent. A yellow check asks: too many failures, above max_fail_percentage? No leads to the next batch, until every host is done. Yes leads to stop the play, shown in black, with later batches untouched.](../images/ansible-playbook-failures/1796033373593-153875566.png)

*With batches, a broken release stops after a couple of servers instead of 23.*

Inside the play, a `block` with `rescue` rolls a host back when a step fails. Charvi also moved the download before the stop, so a failed download no longer leaves a server down.

```yaml
- name: Release class-api
  hosts: class_api
  become: true
  serial:
    - 2
    - "25%"
  max_fail_percentage: 10
  tasks:
    - name: Download the release before touching the service
      ansible.builtin.get_url:
        url: "https://artifacts.internal.example.in/class-api/{{ release }}.tar.gz"
        dest: "/opt/class-api/releases/{{ release }}.tar.gz"
        checksum: "sha256:{{ release_sha256 }}"
        mode: "0644"

    - name: Switch to the new release
      block:
        - name: Create the release folder
          ansible.builtin.file:
            path: "/opt/class-api/releases/{{ release }}"
            state: directory
            mode: "0755"

        - name: Unpack the release
          ansible.builtin.unarchive:
            src: "/opt/class-api/releases/{{ release }}.tar.gz"
            dest: "/opt/class-api/releases/{{ release }}"
            remote_src: true

        - name: Point current at the new release
          ansible.builtin.file:
            src: "/opt/class-api/releases/{{ release }}"
            dest: /opt/class-api/current
            state: link

        - name: Restart class-api
          ansible.builtin.systemd_service:
            name: class-api
            state: restarted

        - name: Wait for the health check
          ansible.builtin.uri:
            url: http://127.0.0.1:8080/health
            status_code: 200
          register: health
          retries: 5
          delay: 3
          until: health.status == 200
      rescue:
        - name: Point current back at the previous release
          ansible.builtin.file:
            src: "/opt/class-api/releases/{{ previous_release }}"
            dest: /opt/class-api/current
            state: link

        - name: Restart on the previous release
          ansible.builtin.systemd_service:
            name: class-api
            state: restarted

        - name: Report the failure after rolling back
          ansible.builtin.fail:
            msg: "Release {{ release }} failed on {{ inventory_hostname }}, rolled back"
```

*release.yml after the fix. Download first, small batches, a failure budget and an automatic rollback.*

> **Note**
> 
> A host whose rescue finishes is counted as rescued, not failed, so it would not count toward max_fail_percentage. The final `fail` task keeps the host marked as failed after rolling back, so the batch limit still stops the release.

---

## 7. Charvi's Release, Replayed Properly

1. **Read the recap:** 23 hosts failed, all after 2 tasks. Same position means one shared cause.
2. **Group by message:** one `grep` on the log shows the same timed out message 23 times.
3. **Name the family:** a module failure from `get_url`, caused by the network path, and every host is in the new rack.
4. **Reproduce:** the `uri` check fails from class-api-41 and works from class-api-02. The firewall allow list is missing a subnet.
5. **Fix and rerun narrowly:** after the firewall change, run `--limit @failed_hosts.txt` so the 37 healthy servers are left alone.
6. **Prevent it:** download before stopping, add serial batches, max_fail_percentage and the rescue block, and put `--syntax-check` and `ansible-lint` in CI.

> 💡 **Why it took 14 minutes, not 160**
> 
> Nothing about Ansible changed between the two nights. On the second night Charvi read the recap before the scrollback, grouped failures before reading any one of them, and reran only what had failed. Rerunning everything with -vvv makes more output, not more understanding.

---

## 8. Common Myths

**✅ Pros**

- Reality: Ansible stops a failed host but keeps going on healthy ones unless you tell it otherwise.
- Reality: -vvv on one host is useful; on sixty it buries the answer.
- Reality: retry files are off by default; a hosts file with --limit @file does the same job.
- Reality: rescued hosts do not count as failed unless the rescue fails them on purpose.

**❌ Cons**

- Myth: one failed host stops the whole playbook.
- Myth: more verbosity on the full run always helps.
- Myth: Ansible always writes a .retry file after a failure.
- Myth: a rescue section makes a failed release safe to ignore.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rerunning the full playbook to see if it passes | Healthy hosts restart again and output grows | Rerun only failed hosts with --limit |
| Reading the first red line only | You chase one host's symptom, not the shared cause | Read PLAY RECAP, then group by message |
| Stopping a service before downloading | A failed download leaves the server down | Download and verify first, then switch |
| Releasing to every host at once | One bad cause hits the whole fleet | Use serial and max_fail_percentage |
| Adding ignore_errors to get a green run | Real failures hide in ignored=1 | Fix the cause or use failed_when with a clear rule |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A playbook failed on 20 of 60 hosts. What do you do? | Read PLAY RECAP, group by message, classify, reproduce on one host, rerun with --limit |
| serial versus any_errors_fatal? | serial sets batch size; any_errors_fatal stops all hosts on the first failure |
| How do you resume after fixing a task? | --limit for hosts and --start-at-task for the task, after a --check --diff preview |
| What do block and rescue give you? | Per host rollback steps; rescued hosts count as rescued unless failed on purpose |
| How do you catch failures before production? | --syntax-check, ansible-lint, --check --diff in CI, then a canary batch |

#### A weak answer and a strong one

> I run it again with -vvv and look at the errors until I find the problem.

> I start with PLAY RECAP to see which hosts failed and where they stopped. Then I count failures by msg in the log, because 23 identical messages is one cause. I name the family, connection, permission, module or variable, reproduce on one host with --limit and -vvv, fix it and rerun only the failed hosts. Afterwards I add serial batches and a max_fail_percentage so the next bad release stops after two servers.

---

## 11. Try This Today

Practise the whole method on your laptop with fake hosts that use the local connection.

- **Set up:** an inventory group with four hosts, each with `ansible_connection=local`, and `log_path` turned on in `ansible.cfg`.
- **Break it:** add a task with `failed_when: inventory_hostname == 'web2'` and a `block` whose command fails only on web1, with a `rescue`.
- **Read it:** check PLAY RECAP for failed and rescued counts, then build `failed_hosts.txt` from the log.
- **Contain it:** add `serial: 2` and `max_fail_percentage: 0` and watch the play stop after the first batch.

---

## 12. Key Takeaways

- Every failed run shows in PLAY RECAP and in the exit code: 2 for failed hosts, 4 for unreachable hosts or parse errors.
- Group failures by message before reading any single one; many identical messages mean one cause.
- Name the family, reproduce on one host with --limit and -vvv, then rerun only the failed hosts.
- serial, max_fail_percentage and any_errors_fatal decide how far one failure can spread.
- block and rescue give per host rollback, and a final fail keeps the host counted as failed.
- This completes the **Ansible** course. You can now install, write, structure, secure and debug Ansible automation for real fleets, so pick a small server task you do by hand at work and turn it into a playbook this week.
