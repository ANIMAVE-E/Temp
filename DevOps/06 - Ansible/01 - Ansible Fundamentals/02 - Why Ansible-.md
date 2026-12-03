# Why Ansible?

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-why-ansible

Aadhya was a DevOps engineer at a retail company in Chennai that ran billing for about 500 stores. The backend lived on 120 servers: RHEL 9 machines in two data centres and Ubuntu 24.04 instances on AWS. Building one new app server meant following a 60 step checklist, and it took about three hours of careful typing. Then the quarterly security audit landed. On 14 servers, the `deploy` user had full sudo rights instead of permission to restart services only. Someone had widened it by hand during an incident and never put it back.

The head of infrastructure called a meeting and asked three blunt questions. Why not just write better bash scripts? Why not use Puppet, since another team already ran it? And why should anyone trust a new tool on production billing servers? Aadhya had used Ansible before and believed it was the right fit, but "I like it" is not an answer that gets a tool approved. Aadhya needed real reasons, real limits and a small pilot to prove them.

![Map of this topic. At the top is Why Ansible. Below it, inside a dashed box, are six parts. First row: no agents, only SSH needed. Readable YAML, not bash loops. When not to use it, know the limits. Second row: safe reruns, check mode and diffs. Ansible at work, a two week pilot. And interview questions, what they really ask.](../images/ansible-why-ansible/1796031836064-708531499.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Real Question Behind "Why Ansible?"

> 💡 **In one line**
> 
> Teams choose Ansible because it automates servers, network devices and cloud tasks with readable YAML over the SSH access they already have, installs nothing on the targets, and can be run again and again safely, which makes it the quickest configuration tool to adopt.

Every tool choice is a trade off. The honest version of "Why Ansible?" is "Why Ansible for *this* job, compared with what we have today?" For most teams, what they have today is a mix of wiki pages, bash scripts and SSH sessions. Against that, Ansible wins on four points, and each one maps to a real pain.

| Pain today | What Ansible gives | Covered in |
|---|---|---|
| Agents and servers to install before you start | Nothing to install on targets | Section 2 |
| Scripts only the author understands | Plain YAML anyone can review | Section 3 |
| Rerunning a script might break things | Idempotent modules and check mode | Section 4 |
| Different tools for Linux, Windows, network, cloud | One tool with thousands of modules | Section 5 |

---

## 2. Reason 1: There Is Nothing to Install on the Servers

Puppet and Chef use agents. Each server runs a daemon that pulls its configuration from a central server. That works well at scale, but you must install, upgrade and monitor the agent, manage its certificates, and open a port such as 8140 for Puppet Server through every firewall. On 120 servers across two data centres and AWS, that alone is weeks of change requests.

![Two models side by side. Left, Ansible push, agentless, in black: the control node connects over the existing SSH, highlighted in yellow, and runs when you say, from the CLI, a CI job or a schedule, also in yellow. Right, agent based pull, used by Puppet and Chef, in grey: an agent runs on every server, which means a daemon, certificates and upgrades, and it checks in on a timer, every 30 minutes for Puppet by default.](../images/ansible-why-ansible/1796031838017-441050585.png)

*Ansible pushes when you run it. Agents pull on a timer.*

Ansible needs only what is already there: SSH access, a user with sudo, and Python on the host. Aadhya's servers already allowed SSH from the bastion host, so the pilot could start the same day with no firewall change.

> **Note**
> 
> Agentless has a cost too. Every run opens SSH connections, so very large fleets need tuning such as more forks (the default is 5 hosts at a time) and SSH pipelining. If you truly need a pull model, Ansible ships `ansible-pull`, which lets a server fetch a playbook from Git and run it on itself.

---

## 3. Reason 2: Readable YAML Instead of Clever Bash

Here is the onboarding step that caused the audit finding, written the way many teams write it: a bash loop over SSH.

```bash
#!/usr/bin/env bash
set -euo pipefail
while read -r host; do
  scp deploy.pub "ubuntu@$host:/tmp/deploy.pub"
  ssh -n "ubuntu@$host" 'id deploy || sudo useradd -m -s /bin/bash deploy
sudo mkdir -p /home/deploy/.ssh
sudo cp /tmp/deploy.pub /home/deploy/.ssh/authorized_keys
sudo chown -R deploy:deploy /home/deploy/.ssh
sudo chmod 700 /home/deploy/.ssh
echo "deploy ALL=(ALL) NOPASSWD: /usr/bin/systemctl" | sudo tee /etc/sudoers.d/deploy'
done < servers.txt
```

*onboard.sh: it works, but it hardcodes the ubuntu user (the RHEL servers have none), stops at the first unreachable host and never checks the sudoers syntax.*

The same job as an Ansible playbook:

```yaml
---
- name: Onboard the deploy user
  hosts: all
  become: true
  tasks:
    - name: Create the deploy user
      ansible.builtin.user:
        name: deploy
        shell: /bin/bash
        create_home: true

    - name: Create the .ssh folder
      ansible.builtin.file:
        path: /home/deploy/.ssh
        state: directory
        owner: deploy
        group: deploy
        mode: "0700"

    - name: Install the public key
      ansible.builtin.copy:
        src: files/deploy.pub
        dest: /home/deploy/.ssh/authorized_keys
        owner: deploy
        group: deploy
        mode: "0600"

    - name: Allow deploy to manage services only
      ansible.builtin.copy:
        dest: /etc/sudoers.d/deploy
        content: "deploy ALL=(ALL) NOPASSWD: /usr/bin/systemctl\n"
        owner: root
        group: root
        mode: "0440"
        validate: /usr/sbin/visudo -cf %s
```

*onboard.yml*

- **Named tasks:** each step says what it does in plain English, so a reviewer can read the intent.
- **validate:** Ansible writes the sudoers file to a temp path, runs `visudo -cf` on it and only moves it into place if the syntax is valid. A broken sudoers file can lock everyone out of sudo.
- **No per distro logic:** the user, file and copy modules behave the same on RHEL and Ubuntu, and the SSH user comes from the inventory, not the script.

Ansible itself is written in Python, but you do not write Python to use it. A new team member can read this playbook on day one and review a pull request against it.

---

## 4. Reason 3: Safe to Run Again, and to Preview First

Each module checks the current state before acting. If the user exists and the file is identical, the task reports ok and touches nothing. This is **idempotency**, and it is what makes it safe to run a playbook on all 120 servers every night.

Even better, you can ask Ansible what it *would* change without changing anything. `--check` turns on dry run mode and `--diff` prints the file differences.

```bash
ansible-playbook -i inventory.ini onboard.yml --check --diff --limit rhel-app-07
```

```plaintext
TASK [Allow deploy to manage services only] ************************************
--- before: /etc/sudoers.d/deploy
+++ after: /home/aadhya/.ansible/tmp/ansible-local-48213x9k2/tmpq1w7e3ab
@@ -1 +1 @@
-deploy ALL=(ALL) NOPASSWD: ALL
+deploy ALL=(ALL) NOPASSWD: /usr/bin/systemctl

changed: [rhel-app-07]

PLAY RECAP *********************************************************************
rhel-app-07  : ok=5  changed=1  unreachable=0  failed=0  skipped=0  rescued=0  ignored=0
```

*Trimmed output from one of the 14 drifted servers. The diff shows exactly what someone widened by hand, and nothing was written.*

This is the audit answer in one command. Run in check mode across the fleet, every `changed` line is a server that drifted from the approved state.

---

## 5. Reason 4: One Tool for Almost Everything You Touch

Ansible content is shipped in **collections**. The `ansible.builtin` collection covers packages, files, users, services and templates. The community package adds many more: `amazon.aws`, `azure.azcollection` and `google.cloud` for clouds, `cisco.ios` and `arista.eos` for network devices, `ansible.windows` for Windows servers and `kubernetes.core` for clusters.

```bash
ansible-galaxy collection install amazon.aws ansible.windows
ansible-doc ansible.builtin.user
```

*Install extra collections from Ansible Galaxy, and read any module's documentation and examples offline with ansible-doc.*

For a team that looks after Linux servers, a few Windows boxes and store network switches, learning one tool and one way of reviewing changes is a big saving.

---

## 6. Reason 5: You Control the Order

Configuration is not just a list of settings. Deploys need order: take a batch of servers, update them, check health, then move on. Ansible runs tasks top to bottom and lets you roll through hosts in batches.

```yaml
---
- name: Deploy the billing app in batches
  hosts: billing
  become: true
  serial: "25%"
  max_fail_percentage: 10
  tasks:
    - name: Copy the new release
      ansible.builtin.copy:
        src: release/billing-4.2.0.jar
        dest: /opt/billing/billing.jar
        owner: billing
        mode: "0644"
      notify: Restart billing

    - name: Restart now if the release changed
      ansible.builtin.meta: flush_handlers

    - name: Wait until the health check passes
      ansible.builtin.uri:
        url: "http://{{ ansible_host }}:8080/health"
        status_code: 200
      register: health
      retries: 10
      delay: 6
      until: health.status == 200

  handlers:
    - name: Restart billing
      ansible.builtin.service:
        name: billing
        state: restarted
```

*rolling.yml: a quarter of the servers at a time, restart, wait up to a minute for a healthy response, and stop the rollout if more than 10% of a batch fails.*

Handlers normally run at the end of a play, so `flush_handlers` forces the restart before the health check. Agent based tools converge each server on its own timer, which is great for steady state but awkward for ordered rollouts like this.

---

## 7. Where Ansible Fits and Where It Does Not

|  | Ansible | Bash over SSH | Puppet | Chef | Salt |
|---|---|---|---|---|---|
| Agent needed | No | No | Yes | Yes | Usually a minion; salt-ssh is agentless |
| Language | YAML | Shell | Puppet DSL | Ruby DSL | YAML with Jinja |
| Model | Push | Push | Pull | Pull | Push over a message bus |
| Learning curve | Low | Low to start, high to maintain | Medium | Higher | Medium |
| Strength | Config, deploys, ordered tasks | Tiny one off jobs | Continuous enforcement at scale | Flexible code driven config | Fast remote execution |

![Decision flow. At the top: what is the job? Three branches. Create cloud resources such as VPCs, VMs and buckets leads to Terraform or OpenTofu, with state, plan and apply. Configure servers, meaning packages, files, users and deploys, highlighted in yellow, leads to Ansible, playbooks over SSH, also in yellow. Package and run apps as images and pods leads to Docker and Kubernetes, where Ansible can still deploy.](../images/ansible-why-ansible/1796031839426-818168649.png)

*Pick the tool by the job, not by habit.*

- **Creating cloud infrastructure:** Ansible has cloud modules, but Terraform or OpenTofu track state and show a plan, which suits long lived resources better.
- **Running containers:** inside Kubernetes, the desired state lives in manifests and Helm charts; Ansible is at most the tool that applies them.
- **Constant enforcement on thousands of servers:** an agent based tool that corrects drift every 30 minutes may fit better than scheduled push runs.

---

## 8. Aadhya's Pilot, Done Properly

Aadhya proposed a two week pilot on 20 non critical servers instead of a big bang rollout.

1. **Inventory first:** an `inventory.ini` with `rhel` and `ubuntu` groups and the right `ansible_user` for each.
2. **Turn the checklist into playbooks:** the 60 steps became 38 named tasks across three playbooks, reviewed through pull requests.
3. **Prove safety:** run each playbook with `--check --diff`, then for real, then again to confirm `changed=0`.
4. **Fix the audit item:** one run corrected the sudoers file on all 14 drifted servers.
5. **Schedule a nightly check mode run** from the CI server, and alert on any host that reports changed.

At the end of the pilot, a new app server went from three hours to 12 minutes, and the drift report had been empty for nine nights straight. The head of infrastructure approved the rollout to all 120 servers, with Puppet left in place for the team that already used it well.

> 💡 **What changed**
> 
> Aadhya did not win by saying Ansible was the best tool. Aadhya won by matching each reason to a real pain, naming the limits honestly, and showing numbers from a small, safe pilot.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Ansible is not always the best tool; it is often the fastest to adopt for server configuration.
- Reality: Ansible and Terraform work best together, one creating and one configuring.
- Reality: Ansible scales to thousands of hosts with forks, pipelining and batching.
- Reality: idempotency comes from modules; command and shell tasks need extra care.

**❌ Cons**

- Myth: Ansible replaces every other DevOps tool.
- Myth: you must choose between Ansible and Terraform.
- Myth: agentless means Ansible cannot handle large fleets.
- Myth: every Ansible task is automatically safe to rerun.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pitching the tool, not the pain | The proposal is rejected as a fashion choice | Map each reason to a real problem with numbers |
| Rolling out to production first | One bad task hits every server | Pilot on non critical hosts, use serial batches |
| Using Ansible to manage cloud state | No plan or state file, surprise deletions | Use Terraform for long lived infrastructure |
| Writing sudoers without validate | A typo breaks sudo on every server | Use validate: /usr/sbin/visudo -cf %s |
| Never running check mode again | Manual drift returns unnoticed | Schedule a nightly --check --diff run |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why Ansible over bash scripts? | Idempotent modules, check mode, clear per host results, readable YAML |
| Why Ansible over Puppet or Chef? | Agentless, push, low learning curve; admit pull agents suit continuous enforcement |
| When would you not use Ansible? | Cloud resource state (Terraform), container runtime state (Kubernetes) |
| How does Ansible handle scale? | Forks, SSH pipelining, serial batches, ansible-pull if needed |
| What does --check --diff do? | Dry run that reports and shows changes without writing them |

#### A weak answer and a strong one

> Ansible is better because it is simple and popular, and it uses YAML.

> For configuring servers, Ansible was the quickest win for us: no agents on 120 servers, plain YAML that anyone could review, and idempotent modules so nightly check mode runs showed drift. I would still use Terraform to create cloud resources and leave continuous enforcement on a huge fleet to an agent based tool. Our pilot cut new server setup from three hours to 12 minutes.

The strong answer compares against real alternatives, admits limits and ends with a measured result.

---

## 11. Try This Today

Feel the difference between a script and a playbook in about 30 minutes, for free, on WSL or a Multipass VM.

- **Write a small bash script:** that creates a user and a sudoers file, run it twice and note what breaks or repeats.
- **Write the same as a playbook:** with `hosts: localhost`, `connection: local` and `become: true`, using the user and copy modules with `validate`.
- **Run it three ways:** with `--check --diff`, then for real, then again, and compare the three recaps.
- **Break it on purpose:** change the sudoers file by hand, then rerun in check mode and watch the diff catch it.

---

## 12. Key Takeaways

- Ansible is agentless: SSH, sudo and Python on the target are enough, so adoption is fast.
- Readable YAML playbooks replace fragile bash loops and can be reviewed like any code.
- Idempotent modules plus --check --diff make it safe to run often and to detect drift.
- Collections cover Linux, Windows, network devices and clouds with one way of working.
- Use Terraform for cloud resources and Kubernetes for running containers; Ansible configures and orchestrates.
- Next up is **Configuration Management**, which explains desired state, drift and how tools like Ansible keep every server matching the plan.
