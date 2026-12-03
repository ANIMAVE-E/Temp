# Retry Mechanism

*Ansible › Error Handling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-retry-mechanism

Samar was an SRE at an edtech company in Hyderabad. Once a month, on Sunday at 6 AM, an Ansible playbook patched 60 Ubuntu 24.04 servers that ran the learning app, the video service and the exam engine. The window was two hours, because by 8:30 AM students started logging in for weekend mock tests.

One Sunday the run ended with 10 hosts failed. Seven had died on `Could not get lock /var/lib/dpkg/lock-frontend` because unattended upgrades was busy on them. Two had failed to download the monitoring agent because the internal Nexus server returned 503 while it restarted. One had a single SSH timeout over the VPN. None of these were real problems; each would have passed on a second try. But Samar reran the whole playbook against all 60 servers, three times, at 25 minutes each. The extra runs restarted services on 50 healthy servers, two of them blipped during warm up, and the window ran 40 minutes into student traffic.

![Map of this topic. A black header node reads Retry Mechanism and points to six parts in a dashed box. Top row from left to right: four layers of retry, SSH, module, task and run, in yellow; task retries with until, retries and delay; module and SSH waits, lock_timeout and reconnection. Bottom row: retry files, rerun only failed hosts, in yellow; patching in practice, Samar's Sunday window; interview questions, what they really ask, in grey.](../images/ansible-retry-mechanism/1796033002390-847659296.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Retry Mechanism Actually Is

> 💡 **In one line**
> 
> A retry mechanism in Ansible is any built in way to try something again after a temporary failure: a task repeated with `until` and `retries`, a module waiting for a lock, SSH reconnecting, or a whole run repeated only on the hosts that failed using a retry file.

Most failures during automation are not bugs. A package manager is locked for a minute, an API returns 503 during a restart, a VPN drops one packet too many. Retrying is the right answer for these **transient** failures. It is the wrong answer for **permanent** ones, like a typo in a package name, and a good retry setup knows the difference.

Ansible has no single retry switch. It has several, at different levels, and knowing which level a failure belongs to is the real skill.

> Retry the thing that failed, at the level where it failed, and nothing else.

---

## 2. Four Layers of Retry in Ansible

![Stack of retry layers from top to bottom. The run level, in black: a retry file used with --limit @file. The task level, in yellow: until, retries and delay. The module level: lock_timeout and cache retries. The connection level: SSH reconnection_retries. At the bottom is the managed host, where the real work happens.](../images/ansible-retry-mechanism/1796033003392-931487196.png)

*Each layer catches a different kind of temporary failure.*

| Layer | What it retries | How you turn it on | Default |
|---|---|---|---|
| Connection | An SSH connection that failed with exit code 255 | reconnection_retries, set as retries under [connection] in ansible.cfg | 0, no retries |
| Module | A lock or cache update inside one module | Options like lock_timeout and update_cache_retries | apt waits 60 s for its lock, dnf 30 s |
| Task | The whole task, until a condition is true | until, retries and delay on the task | Only when you add them |
| Run | The whole playbook, on failed hosts only | retry_files_enabled = True, then --limit @file | Off since Ansible 2.8 |

---

## 3. Task Level: until, retries and delay

You met `until` in an earlier module. Here is the part that matters for retrying. Ansible runs the task, checks the `until` condition, and if it is false waits `delay` seconds and runs it again.

```yaml
- name: Task level retry
  hosts: web
  gather_facts: false
  tasks:
    - name: Fetch the release manifest
      ansible.builtin.uri:
        url: https://artifacts.internal.example.com/learn-api/manifest.json
        return_content: true
        status_code: 200
      register: manifest
      until: manifest.status == 200
      retries: 5
      delay: 10
      delegate_to: localhost
      run_once: true

    - name: Restart a service that sometimes needs a second try
      ansible.builtin.systemd_service:
        name: learn-api
        state: restarted
      become: true
      retries: 2
      delay: 5
```

*The second task has retries without until. Since ansible-core 2.16 that means retry until the task succeeds.*

- **How many runs:** `retries: 5` means the first run plus up to five retries, so six runs at most. Plan your total wait as retries times delay, here about 50 seconds.
- **Defaults:** if you set `until` but not `retries`, Ansible uses 3 retries with a 5 second delay.
- **Fixed delay:** the delay is the same every time. There is no built in exponential backoff at task level.
- **Tasks only:** until and retries work on a single task, not on a block. To retry a group of steps, make each step safe to retry on its own.

When the artifact server is restarting, the first task prints this on ansible-core 2.21 and then carries on:

```plaintext
TASK [Fetch the release manifest] **********************************************
FAILED - RETRYING: [web01 -> localhost]: Fetch the release manifest (5 retries left).
FAILED - RETRYING: [web01 -> localhost]: Fetch the release manifest (4 retries left).
ok: [web01 -> localhost]
```

*The count in brackets is retries left after that attempt. Here the third run succeeded.*

---

## 4. Below the Task: Module and SSH Retries

#### Modules that already wait

Some modules know their own common failure and wait for it. The apt module waits up to `lock_timeout` seconds (default 60) for the dpkg lock and retries a failed cache update `update_cache_retries` times (default 5) with a growing delay capped by `update_cache_retry_max_delay` (default 12 seconds). The dnf module has its own `lock_timeout`, default 30. Using these is cleaner than wrapping the task in until.

```yaml
- name: Module level waits
  hosts: web
  become: true
  tasks:
    - name: Install packages, waiting for the dpkg lock
      ansible.builtin.apt:
        name:
          - nginx
          - chrony
        state: present
        update_cache: true
        update_cache_retries: 5
        update_cache_retry_max_delay: 12
        lock_timeout: 600

    - name: Same idea on RHEL family hosts
      ansible.builtin.dnf:
        name: nginx
        state: present
        lock_timeout: 300
      when: ansible_facts['os_family'] == 'RedHat'
```

*On fresh cloud servers, unattended upgrades often holds the apt lock for several minutes after boot, so 600 seconds is a sensible value.*

#### SSH reconnection

The SSH connection plugin can retry a connection, but only when ssh itself exits with code 255, which means the connection failed. A command that ran and returned an error is never retried here. Set it in `ansible.cfg`:

```plaintext
[defaults]
inventory = inventory/prod.ini
timeout = 30
retry_files_enabled = True
retry_files_save_path = ~/.ansible/retry

[connection]
retries = 3
```

*ansible.cfg in the project folder. timeout is the SSH connection timeout in seconds, default 10.*

```bash
ansible-config dump --only-changed -t all
```

*Shows every setting that differs from the default, and which file set it.*

```plaintext
CONFIG_FILE() = /home/samar/patching/ansible.cfg
DEFAULT_HOST_LIST(/home/samar/patching/ansible.cfg) = ['/home/samar/patching/inventory/prod.ini']
DEFAULT_TIMEOUT(/home/samar/patching/ansible.cfg) = 30
RETRY_FILES_ENABLED(/home/samar/patching/ansible.cfg) = True
RETRY_FILES_SAVE_PATH(/home/samar/patching/ansible.cfg) = /home/samar/.ansible/retry

CONNECTION:
==========

ssh:
___
reconnection_retries(/home/samar/patching/ansible.cfg) = 3
timeout(/home/samar/patching/ansible.cfg) = 30
```

*Trimmed output on a Linux control node with ansible-core 2.21; deprecation warnings removed.*

---

## 5. Run Level: Retry Files and --limit @

When a play ends with failed or unreachable hosts and retry files are enabled, Ansible writes their names to a file named after the playbook, such as `patch.retry`. It goes next to the playbook, or into `retry_files_save_path` when set. The file is overwritten on every run, so it always holds the latest failures.

```bash
ansible-playbook patch.yml
cat ~/.ansible/retry/patch.retry
ansible-playbook patch.yml --limit @~/.ansible/retry/patch.retry
```

*The @ tells --limit to read host names from a file instead of treating it as a pattern.*

```plaintext
	to retry, use: --limit @/home/samar/.ansible/retry/patch.retry

PLAY RECAP *********************************************************************
learn-web07                : ok=4    changed=1    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
learn-web08                : ok=9    changed=4    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
video-03                   : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0

learn-web07
video-03
```

*End of the first run (recap trimmed to three hosts), then the contents of patch.retry. Unreachable hosts are included too.*

> **Note**
> 
> Retry files were on by default in old Ansible versions and filled project folders with clutter, which is why the default changed to off in 2.8. Many tutorials still describe the old behaviour, so check `ansible-config dump --only-changed` before assuming the file exists.

---

## 6. Samar's Patch Window, Done Properly

Samar matched each of last month's failures to its layer: the dpkg lock to apt's `lock_timeout`, the Nexus 503 to a task level until, the VPN timeout to SSH reconnection, and anything left over to a retry file.

![Flow in two rows. Top row from left to right: patch 60 servers, 10 at a time; apt waits for its lock for up to 600 seconds, in yellow; the agent download gets 5 retries on a 503, in yellow. Second row: 2 hosts still fail and are saved to the retry file; rerun with limit on only those hosts, in yellow; final black node, all 60 patched and healthy hosts untouched.](../images/ansible-retry-mechanism/1796033004331-100360296.png)

*Small failures are absorbed in place; the rest are retried only where they happened.*

```yaml
- name: Monthly security patching
  hosts: web
  become: true
  serial: 10
  tasks:
    - name: Upgrade all packages
      ansible.builtin.apt:
        upgrade: dist
        update_cache: true
        cache_valid_time: 3600
        lock_timeout: 600

    - name: Check whether a reboot is needed
      ansible.builtin.stat:
        path: /var/run/reboot-required
      register: reboot_flag

    - name: Reboot when the kernel changed
      ansible.builtin.reboot:
        reboot_timeout: 900
      when: reboot_flag.stat.exists

    - name: Download the monitoring agent update
      ansible.builtin.get_url:
        url: https://nexus.internal.example.com/repository/tools/node-agent/2.4.1/node-agent_2.4.1_amd64.deb
        dest: /var/cache/node-agent_2.4.1_amd64.deb
        mode: "0644"
        timeout: 30
      register: agent_download
      until: agent_download is succeeded
      retries: 5
      delay: 15

    - name: Install the agent
      ansible.builtin.apt:
        deb: /var/cache/node-agent_2.4.1_amd64.deb
        lock_timeout: 600

    - name: Wait for the app health check
      ansible.builtin.uri:
        url: http://127.0.0.1:8080/health
        status_code: 200
      register: health
      until: health.status == 200
      retries: 20
      delay: 6
```

*`patch.yml`. The reboot module has its own wait built in: it polls until the host is back or reboot_timeout passes.*

1. **Absorb lock waits in the module:** `lock_timeout: 600` lets apt wait out unattended upgrades instead of failing in one minute.
2. **Retry flaky downloads at task level:** `until: agent_download is succeeded` covers a Nexus restart of up to about 75 seconds.
3. **Let SSH reconnect:** `retries = 3` under `[connection]` handles a single dropped VPN connection.
4. **Rerun only what is left:** with retry files on, the final failures go to `patch.retry`, and the second run uses `--limit @`.
5. **Read the reason before rerunning:** if the same host fails twice with the same error, it is not transient. Stop and look.

The next Sunday, 58 servers passed in the first run. The log showed a dozen `FAILED - RETRYING` lines on the agent download while Nexus restarted, and apt quietly waited on six servers. Two hosts were left in the retry file: one with a full `/var` partition, a real problem Samar fixed by hand, and one that had been stopped for maintenance. The limited rerun took 4 minutes and touched only those two. The window closed at 7:10 AM, an hour and twenty minutes before the first mock test.

> 💡 **What changed**
> 
> Samar did not add more retries everywhere. Each failure was retried at its own level, with a limit and a delay that matched how long the problem usually lasts, and the run level retry only touched hosts that still needed work.

---

## 7. What to Retry and What Not To

| Failure | Retry? | Better approach |
|---|---|---|
| apt or dnf lock held | Yes, in the module | lock_timeout |
| HTTP 502, 503 or 504 from an internal service | Yes, at task level | until with a delay longer than a restart |
| SSH connection dropped | Yes, at connection level | retries under [connection] |
| Package name typo or 404 on a URL | No | Fix the playbook |
| Disk full or permission denied | No | Fix the host, then rerun with --limit |
| A task that is not safe to run twice | Not until it is | Make it idempotent first, for example with creates |

---

## 8. Common Myths

**✅ Pros**

- Reality: retry files are off by default since Ansible 2.8.
- Reality: retries: 5 gives up to six runs, the first plus five retries.
- Reality: SSH retries only cover connection failures with exit code 255.
- Reality: until and retries work on tasks, not on blocks.

**❌ Cons**

- Myth: every failed run writes a .retry file automatically.
- Myth: retries: 5 means exactly five runs in total.
- Myth: SSH retries rerun any task that fails on the host.
- Myth: you can put until on a block to retry a group of steps.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rerunning the whole playbook on every host | Healthy servers restart and the window overruns | Enable retry files and use --limit @file |
| High retries with no delay | A restarting service is hammered and never recovers | Set delay to roughly how long the failure lasts |
| Wrapping apt in until for lock errors | Extra noise for a problem the module already handles | Use lock_timeout |
| Retrying permanent errors | The run takes longer and still fails | Retry only transient failures |
| Retrying a task that is not idempotent | Duplicate data, double appends | Make the task safe to repeat first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you retry a flaky task? | register, until, retries, delay; retries is extra runs after the first |
| What is a .retry file? | List of failed and unreachable hosts; off by default since 2.8; used with --limit @file |
| How do you handle apt lock errors? | apt lock_timeout, not a blind sleep or until |
| Does Ansible retry SSH? | reconnection_retries, only on ssh exit 255; default 0 |
| When should you not retry? | Permanent errors and tasks that are not idempotent |

#### A weak answer and a strong one

> If something fails I use retries and until so it tries again.

> I first ask which layer failed. For package locks I use the module's lock_timeout. For a service that returns 503 while restarting I use until with retries and a delay longer than the restart. For dropped SSH I set retries under [connection], which only covers exit code 255. If hosts still fail, I enable retry files and rerun with --limit @patch.retry so healthy servers are not touched. And I never retry permanent errors like a 404 or a full disk.

The strong answer shows a layered model, names the real settings and knows when not to retry. That last part tells the interviewer the candidate has run this in production.

---

## 11. Try This Today

About 20 minutes on your laptop or a free Ubuntu VM from Multipass or WSL, with `pipx install ansible-core` and `hosts: localhost`, `connection: local`.

- **Simulate a flaky step:** a shell task that adds a line to `/tmp/lab/runs.log` and exits 1 until the file has three lines, with `until: result.rc == 0`, `retries: 5` and `delay: 2`.
- **Count the runs:** run it, then `wc -l /tmp/lab/runs.log`. Change it to always exit 1 and confirm that retries: 5 means six runs.
- **Try retries alone:** remove until and keep retries, and see that the task still retries until it succeeds.
- **Retry file:** add an inventory host that points to a closed port, run with `ANSIBLE_RETRY_FILES_ENABLED=True`, then open the .retry file and rerun with `--limit @`.

---

## 12. Key Takeaways

- Ansible retries at four levels: SSH connection, module, task and whole run.
- until, retries and delay repeat one task; retries: N means up to N plus 1 runs.
- Modules like apt and dnf wait for their own locks with lock_timeout.
- Retry files are off by default; turn them on and use --limit @file to rerun only failed hosts.
- Retry only transient failures, and only tasks that are safe to repeat.
- Next up is **Idempotency**, which explains why running a playbook twice should change nothing the second time, and why that makes retries safe.
