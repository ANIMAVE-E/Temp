# Configuration Management

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-configuration-management

Yuvan was a site reliability engineer at a digital lending company in Mumbai. The mobile app talked to 30 API servers on AWS, all built from the same Ubuntu 24.04 image two years earlier. On a month end Saturday, users started getting logged out a few seconds after logging in. Not everyone, just some of them, again and again. By Sunday morning about 6,000 login attempts had failed and the support inbox was overflowing.

It took Yuvan nine hours to find the cause. Server api-14 was running 3 minutes behind every other server. Four months earlier, an engineer had stopped the time sync service on it while debugging and never started it again. When api-14 received a login token signed by another server, the token's issue time looked 3 minutes in the future, so api-14 rejected it as invalid. One server in 30 was quietly different from the rest, and nobody knew. The fix took one command. Making sure it could never happen silently again took configuration management.

![Map of this topic. At the top is Configuration Management. Below it, inside a dashed box, are six parts. First row: desired state, describe, not script. Drift, how servers change. A baseline playbook with packages, files and services. Second row: catching drift with nightly check mode. CM at work, the 3 minute clock. And interview questions, what they really ask.](../images/ansible-configuration-management/1796032028229-309901316.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Configuration Management Means

> 💡 **In one line**
> 
> Configuration management is the practice of writing down the desired state of your servers, such as packages, files, services, users and kernel settings, as version controlled code, and using a tool to bring every server to that state and keep it there.

The word "configuration" covers everything that makes a server behave the way it does, apart from the application code itself. Which packages are installed and at what version. What is inside `/etc/chrony/chrony.conf`. Whether a service is running and enabled at boot. Which users exist and what they may do with sudo.

Configuration management has three parts. A **definition** of the desired state, kept in Git. A **tool** that compares each server with that definition and fixes differences. And a **habit** of changing servers only through that definition, never by hand. Ansible is one such tool, and the one this course uses.

> If a setting matters, it lives in Git. If it lives only on the server, it will be lost or changed.

---

## 2. Configuration Drift and Snowflake Servers

**Configuration drift** is what happens when servers that started identical slowly become different. A server that has drifted so far that nobody could rebuild it exactly is called a **snowflake server**: unique, fragile and scary to touch.

| How drift starts | Real example | Why it hurts later |
|---|---|---|
| Hand fixes during incidents | Stopping chrony to debug and forgetting it | Clock skew breaks tokens and logs |
| Partial rollouts | A config change reaches 27 of 30 servers | Three servers behave differently under load |
| Automatic updates at different times | Package versions differ across the fleet | Bugs appear on some servers only |
| Copying files around | One server gets a tuned sysctl file | Performance varies with no clear reason |
| Rebuilding from memory | A replacement server misses a setting | The new server fails differently from the old |

Drift is rarely anyone's fault. It is what happens naturally when people can change servers directly. Configuration management makes the definition, not the server, the source of truth.

---

## 3. Desired State, Not Steps

A shell script is **imperative**: do this, then this, then this. A configuration management tool is **declarative**: this is how the server should look, work out the rest. The tool then follows the same loop for every resource on every server.

![The desired state loop, from top to bottom. The desired state lives in Git as playbooks and templates. The tool gathers the current state: facts, files and services. It compares them, asking what differs from the plan, highlighted in yellow. If they match, it reports ok and touches nothing. If they differ, it changes only that and reports changed, highlighted in yellow. Both paths end at the same outcome: every server matches and the run can be repeated any time.](../images/ansible-configuration-management/1796032029892-509516125.png)

*Compare first, change only what differs, report what happened.*

This loop is why configuration management runs are **idempotent**. Running the same definition ten times gives the same server as running it once, and the second run reports nothing changed. That property turns a risky manual job into something you can run every night.

|  | Imperative script | Declarative configuration |
|---|---|---|
| You describe | The steps | The end state |
| Second run | Repeats every step, may fail or duplicate | Changes nothing if already correct |
| Partial failure | Server left half done, unclear where | Rerun finishes only what is missing |
| Detecting drift | Not possible without extra code | Built in with a dry run |

---

## 4. What Gets Managed

Almost everything about a server's setup can be described as state. Here is what a typical baseline covers, with the Ansible modules that manage each part.

| What | Desired state example | Ansible module |
|---|---|---|
| Packages | chrony present, telnet absent | ansible.builtin.apt, ansible.builtin.dnf, ansible.builtin.package |
| Config files | chrony.conf from a template | ansible.builtin.template, ansible.builtin.copy |
| Single lines in files | One setting in a vendor file | ansible.builtin.lineinfile |
| Services | chrony running and enabled at boot | ansible.builtin.service, ansible.builtin.systemd_service |
| Users and groups | deploy user in the www-data group | ansible.builtin.user, ansible.builtin.group |
| Scheduled jobs | Nightly log cleanup at 2 AM | ansible.builtin.cron |
| Kernel settings | somaxconn 4096 in /etc/sysctl.d | ansible.builtin.copy plus a handler, or ansible.posix.sysctl |

> **Note**
> 
> Application code and data are usually not part of the baseline. Code ships through a deploy pipeline and data lives in databases with its own backups. Configuration management looks after the server they run on.

---

## 5. A Baseline Playbook With Ansible

Yuvan wrote one playbook that describes how every API server must look. The chrony config is a template, so the time server address lives in a variable.

```plaintext
server {{ ntp_server }} prefer iburst minpoll 4 maxpoll 4
pool ntp.ubuntu.com iburst maxsources 2
driftfile /var/lib/chrony/chrony.drift
makestep 1.0 3
rtcsync
```

*templates/chrony.conf.j2: Ansible fills in {{ ntp_server }} with Jinja2 before writing the file. makestep 1.0 3 lets chrony jump the clock if it is more than a second off during its first three updates.*

```yaml
---
- name: Apply the API server baseline
  hosts: api
  become: true
  vars:
    ntp_server: 169.254.169.123
  tasks:
    - name: Install baseline packages
      ansible.builtin.apt:
        name:
          - chrony
          - curl
          - unattended-upgrades
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Make sure telnet is not installed
      ansible.builtin.apt:
        name: telnet
        state: absent

    - name: Configure chrony
      ansible.builtin.template:
        src: templates/chrony.conf.j2
        dest: /etc/chrony/chrony.conf
        owner: root
        group: root
        mode: "0644"
      notify: Restart chrony

    - name: Keep chrony running and enabled
      ansible.builtin.service:
        name: chrony
        state: started
        enabled: true

    - name: Set kernel settings for the API
      ansible.builtin.copy:
        dest: /etc/sysctl.d/90-api.conf
        content: |
          net.core.somaxconn = 4096
          vm.swappiness = 10
        owner: root
        group: root
        mode: "0644"
      notify: Reload sysctl

  handlers:
    - name: Restart chrony
      ansible.builtin.service:
        name: chrony
        state: restarted

    - name: Reload sysctl
      ansible.builtin.command: sysctl --system
      changed_when: true
```

*baseline.yml*

- **169.254.169.123:** the Amazon Time Sync Service address, reachable from every EC2 instance without internet access.
- **state: absent:** desired state also means things that must *not* exist, like telnet.
- **Handlers:** chrony restarts and sysctl reloads only on servers where the file actually changed.
- **changed_when: true:** the sysctl handler is a plain command, so it is marked as a change on purpose.

This playbook is the definition of a healthy API server. A new server gets it on day one, and old servers get it again every time it runs.

---

## 6. Catching Drift Before Users Do

The same playbook in check mode becomes a drift detector. It reports which servers would change without changing them. Here is the output from Yuvan's first check run across the fleet, trimmed to the interesting parts.

```bash
ansible-playbook -i inventory.ini baseline.yml --check --diff
```

```plaintext
TASK [Keep chrony running and enabled] *****************************************
ok: [api-01]
ok: [api-02]
changed: [api-14]

PLAY RECAP *********************************************************************
api-01  : ok=6  changed=0  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
api-02  : ok=6  changed=0  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
api-14  : ok=6  changed=1  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
```

*On api-14 the service task would change, because chrony is stopped and disabled. Every other server matches the plan.*

Running this by hand once is useful. Running it every night is configuration management. Yuvan scheduled it from a self hosted GitHub Actions runner inside the VPC, since the API servers have no public SSH.

```yaml
name: nightly-drift-check
on:
  schedule:
    - cron: "30 20 * * *"
  workflow_dispatch:
jobs:
  drift:
    runs-on: [self-hosted, linux]
    steps:
      - uses: actions/checkout@v5
      - name: Check the baseline without changing anything
        shell: bash
        run: |
          ansible-playbook -i inventory.ini baseline.yml --check --diff | tee drift.log
          if grep -Eq 'changed=[1-9]' drift.log; then
            echo "Drift found, see the diff above"
            exit 1
          fi
```

*.github/workflows/drift.yml: cron in GitHub Actions uses UTC, so 20:30 UTC is 2:00 AM IST. shell: bash turns on pipefail, so an Ansible failure also fails the job.*

![Nightly drift detection from top to bottom. A nightly schedule at 2 AM IST starts a self hosted runner inside the VPC, which runs the playbook in check mode with --check --diff, highlighted in yellow. The run splits two ways. On the left, if the recap shows changed=0, the job passes quietly. On the right, if changed is above 0, highlighted in yellow, the job fails and the team is alerted, which leads to the final step in black: fix it in Git or rerun the playbook, and the servers are back to plan.](../images/ansible-configuration-management/1796032031261-197725772.png)

*Check mode every night turns drift into an alert instead of an outage.*

---

## 7. Tools and Approaches

Ansible is not the only way to manage configuration. Knowing the others helps you choose and helps in interviews.

| Approach | Examples | How it keeps servers in line | Good fit |
|---|---|---|---|
| Push, agentless | Ansible | You or a schedule runs playbooks over SSH | Mixed fleets, quick adoption, ordered changes |
| Pull with agents | Puppet, Chef | Agents check in on a timer and correct drift | Large fleets that need constant enforcement |
| Master and minions | Salt | A master sends states to minions over a message bus | Fast remote execution at scale |
| Golden images | Packer with Ansible inside | Bake config into a machine image, then launch copies | Auto scaling groups, fast boot |
| Immutable containers | Docker images on Kubernetes | Replace instead of change; config in images and manifests | Stateless apps |

These approaches mix well. Many teams use Ansible inside Packer to build a golden image, then run the same playbook in check mode against live servers to catch drift.

---

## 8. Yuvan's Clock Problem, Fixed Properly

Here is the same weekend with configuration management in place.

1. **The nightly check catches it:** the night after the engineer stops chrony on api-14, the drift job fails and posts to the on call channel.
2. **Confirm on the server:** `chronyc tracking` on api-14 answers `506 Cannot talk to daemon`, so chrony really is down.
3. **Fix through the definition:** run `ansible-playbook -i inventory.ini baseline.yml --limit api-14`, which starts and enables chrony.
4. **Verify:** run `chronyc tracking` again and check the offset.
5. **Close the loop:** the next nightly run shows `changed=0` on all 30 servers.

```plaintext
Reference ID    : A9FEA97B (169.254.169.123)
Stratum         : 4
System time     : 0.000031207 seconds slow of NTP time
Last offset     : -0.000012440 seconds
Leap status     : Normal
```

*Trimmed chronyc tracking output on api-14 a minute after the fix; your numbers will differ. chrony stepped the clock on start, so the offset is now microseconds, not minutes.*

Total user impact: zero. The drift was found the same night, long before month end, and fixed in five minutes. Yuvan also added the time sync checks to the team's runbook.

> 💡 **What changed**
> 
> The engineer who stopped chrony did nothing different. Servers still drifted. What changed was that the desired state lived in Git and was compared with reality every night, so drift became a failed job at 2 AM instead of 6,000 failed logins on a Saturday.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: configuration management is a practice; tools only enforce what you write down.
- Reality: containers still run on hosts that need managed packages, time sync and kernel settings.
- Reality: running a playbook once is setup; running it regularly is management.
- Reality: small teams gain the most, because nobody remembers every hand fix.

**❌ Cons**

- Myth: installing Ansible means you have configuration management.
- Myth: with containers, server configuration no longer matters.
- Myth: a playbook that worked at build time keeps servers correct forever.
- Myth: configuration management is only for companies with thousands of servers.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fixing servers by hand during incidents | The fix is lost or becomes drift | Make the fix in Git and apply it with the playbook |
| Only running playbooks at build time | Drift builds up for months unseen | Schedule check mode runs and alert on changed |
| Managing half a file with lineinfile | Unmanaged lines differ across servers | Own whole files with template where you can |
| Using command tasks without changed_when | Every run reports changes, so real drift is hidden | Use modules, or set changed_when honestly |
| Putting secrets in plain vars | Passwords end up in Git history | Use Ansible Vault or a secrets manager |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is configuration management? | Desired state as code in Git, a tool enforcing it, no hand changes |
| What is configuration drift? | Identical servers diverging through hand fixes and partial rollouts; snowflakes |
| Declarative vs imperative? | End state vs steps; idempotent reruns; dry runs possible |
| How do you detect drift with Ansible? | Scheduled --check --diff runs, alert when changed is above 0 |
| Push vs pull tools? | Ansible pushes over SSH; Puppet and Chef agents pull on a timer |

#### A weak answer and a strong one

> Configuration management means using Ansible or Puppet to set up servers automatically.

> Configuration management is keeping the desired state of servers, like packages, config files, services and users, as code in Git, and having a tool enforce it so every server matches. The real enemy is drift. We once had one of 30 API servers with time sync stopped by hand, which broke logins. After that we ran our Ansible baseline in check mode every night and failed the job on any change, so drift showed up within a day.

The strong answer defines the practice, names drift and shows how detection works in real life, not just the tool names.

---

## 11. Try This Today

Build and break a baseline in about 30 minutes, for free, on WSL or a Multipass VM.

- **Write a small baseline:** with `hosts: localhost` and `connection: local` that installs chrony, keeps it running and writes a file in `/etc/sysctl.d`.
- **Apply it twice:** and confirm the second recap shows `changed=0`.
- **Cause drift:** run `sudo systemctl stop chrony` and edit the sysctl file by hand.
- **Detect it:** run the playbook with `--check --diff` and read exactly what it reports, then run it for real to fix both.

---

## 12. Key Takeaways

- Configuration management means desired state in Git, a tool that enforces it, and no hand changes.
- Drift turns identical servers into snowflakes, usually through well meant manual fixes.
- Declarative tools compare first and change only what differs, so reruns are safe.
- An Ansible baseline playbook plus a nightly --check --diff run turns drift into an alert.
- Agents, golden images and containers are other approaches, and they combine well with Ansible.
- Next up is **Infrastructure Automation**, which shows how provisioning, configuration and deployment tools fit together into one pipeline.
