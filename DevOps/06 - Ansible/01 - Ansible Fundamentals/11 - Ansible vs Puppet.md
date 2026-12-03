# Ansible vs Puppet

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-ansible-vs-puppet

Saanvi joined the platform team of an insurance company in Pune that ran about 1,400 RHEL 9 servers. Puppet had managed them for eight years. Every server ran a Puppet agent that checked in with the Puppet server every 30 minutes, and the team trusted it completely. Then an external audit found that SSH password login was still enabled across the fleet, and the auditors wanted it fixed by Monday.

The change was small: a new `sshd` drop in file with `PasswordAuthentication no`. Saanvi merged it into the Puppet control repository at 11 AM on Friday and waited for the agents to pick it up. On Saturday morning the compliance scan still flagged 63 servers. Their agents had quietly stopped weeks earlier: some after a rebuild left them with an unsigned certificate, some because someone had disabled the service while debugging. Nobody had noticed, because a pull model only works when the agent pulls. In the Monday meeting a manager asked the obvious question: should they replace Puppet with Ansible? Saanvi needed a real answer, not a fashion opinion.

![Map of this topic. At the top is Ansible vs Puppet. Below it are six parts: push vs pull, who starts each run. Drift, who notices and when. One change, two tools, a manifest and a playbook. Licences in 2026, Perforce, OpenVox and GPL. Side by side, agents, language and scale. And interview questions, what they really ask.](../images/ansible-ansible-vs-puppet/1796031489292-96063261.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Ways to Keep Servers in Shape

> 💡 **In one line**
> 
> Puppet keeps servers in a declared state by running an agent on every machine that pulls its configuration from a Puppet server on a schedule, while Ansible pushes changes from a control node over SSH only when you run it, with nothing installed on the targets.

Both are configuration management tools, and both describe the end state you want rather than a list of shell commands. The big difference is **who starts the run**. With Puppet, every server starts its own run on a timer. With Ansible, you or your pipeline start the run, and it ends when the playbook finishes.

Puppet appeared in 2005 and shaped how a whole generation of operations teams worked. It is still common in banks, telecoms and large enterprises with thousands of long lived servers. Ansible arrived in 2012, was bought by Red Hat in 2015, and became the default choice for many newer teams because it needs only SSH and Python on the targets.

> Puppet asks every server to keep checking itself. Ansible lets you decide when to check.

---

## 2. How Each One Works: Pull vs Push

![Two flows side by side. On the left, Puppet: the Puppet agent wakes every 30 minutes, then the Puppet server compiles a catalog from the agent's facts on port 8140, highlighted in yellow, then the agent applies the catalog, sends a report and sleeps again, shown in black. On the right, Ansible: you run a playbook from the control node, then Ansible pushes over SSH batch by batch, highlighted in yellow, then modules run, a recap is printed and nothing is left running, shown in black.](../images/ansible-ansible-vs-puppet/1796031490892-91119676.png)

*Puppet is a loop that never stops. Ansible is a run that you start and that ends.*

- **Puppet agent:** a service on every node. It sends **facts** gathered by Facter (OS, IPs, memory) to the Puppet server.
- **Puppet server:** listens on port 8140, compiles a **catalog** for that node from manifests and Hiera data, and sends it back. Agents and server trust each other through TLS certificates.
- **PuppetDB:** stores facts, catalogs and reports, so you can query which nodes reported and what changed.
- **Ansible control node:** any Linux or macOS machine with Ansible installed. It reads the inventory, connects over SSH, runs modules and disconnects. There is no server process and no certificate authority to run.

> **Note**
> 
> The lines are not absolute. Ansible has `ansible-pull` for a pull style setup from Git, and Puppet's own **Bolt** tool runs tasks agentlessly over SSH or WinRM. The defaults still shape how teams use each tool.

---

## 3. The Same Change in Puppet

Here is Saanvi's change written as a Puppet class. Puppet code lives in `.pp` files and uses its own declarative language.

```plaintext
class profile::ssh_hardening {
  file { '/etc/ssh/sshd_config.d/40-hardening.conf':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0600',
    content => "PermitRootLogin no\nPasswordAuthentication no\nMaxAuthTries 3\n",
    notify  => Service['sshd'],
  }

  service { 'sshd':
    ensure => running,
    enable => true,
  }
}
```

*site/profile/manifests/ssh_hardening.pp in the control repository. `notify` refreshes sshd only when the file changes. RHEL 9 reads drop in files in name order and the first value wins, so 40 comes before the stock 50-redhat.conf.*

To test it on one node without changing anything, run the agent once in no operation mode:

```bash
sudo puppet agent -t --noop
```

On one of Saanvi's RHEL 9 nodes the real run, without `--noop`, printed this. Your hashes and timings will differ.

```plaintext
Info: Using environment 'production'
Info: Retrieving pluginfacts
Info: Retrieving plugin
Info: Loading facts
Info: Caching catalog for app-0412.pune.corp.example
Info: Applying configuration version '1764482410'
Notice: /Stage[main]/Profile::Ssh_hardening/File[/etc/ssh/sshd_config.d/40-hardening.conf]/ensure: defined content as '{sha256}4f1c9a07d2b8e6f35a91c0d4e7b2f8a6c3d5e9f1a2b4c6d8e0f2a4b6c8d0e2f4'
Info: /Stage[main]/Profile::Ssh_hardening/File[/etc/ssh/sshd_config.d/40-hardening.conf]: Scheduling refresh of Service[sshd]
Notice: /Stage[main]/Profile::Ssh_hardening/Service[sshd]: Triggered 'refresh' from 1 event
Notice: Applied catalog in 3.84 seconds
```

---

## 4. The Same Change in Ansible

The same intent as a playbook. Notice the extra safety Ansible makes easy: the file is checked with `sshd -t` before it replaces anything, and servers change in batches.

```yaml
- name: Harden SSH on RHEL servers
  hosts: rhel_servers
  become: true
  serial: "10%"
  tasks:
    - name: Write the hardening drop in file
      ansible.builtin.copy:
        dest: /etc/ssh/sshd_config.d/40-hardening.conf
        content: |
          PermitRootLogin no
          PasswordAuthentication no
          MaxAuthTries 3
        owner: root
        group: root
        mode: "0600"
        validate: /usr/sbin/sshd -t -f %s
      notify: Reload sshd

  handlers:
    - name: Reload sshd
      ansible.builtin.service:
        name: sshd
        state: reloaded
```

*ssh_hardening.yml. `serial: "10%"` touches about 140 servers per batch, and a failed batch stops the play before it spreads.*

- **validate:** runs `sshd -t` on the new file first. A typo fails the task instead of locking everyone out.
- **Handler:** reloads sshd only where the file actually changed. Existing SSH sessions stay open.
- **Run it:** `ansible-playbook -i inventory ssh_hardening.yml --check --diff --limit app-0412` first, then without `--check`.

---

## 5. Drift: Who Notices, and When

**Drift** is when a server slowly stops matching its definition, usually because someone made a manual change. This is where Puppet's design genuinely shines.

- **Puppet:** if someone edits the file by hand at 3 PM, the agent puts it back by about 3:30 PM, without anyone running anything. The report in PuppetDB shows exactly what was corrected.
- **Ansible:** drift stays until the next time someone runs the playbook. Teams close this gap with scheduled runs from a CI pipeline, AWX, or Ansible Automation Platform.
- **The catch:** Puppet only corrects drift on nodes whose agents are alive. A stopped agent is silent drift, which is exactly what hit Saanvi's 63 servers.

> 💡 **The real lesson**
> 
> Continuous enforcement is only as good as your view of which agents are actually reporting. Saanvi's problem was not Puppet itself; it was that nobody alerted on nodes that had not reported for more than an hour.

---

## 6. Ansible and Puppet Side by Side

|  | Ansible | Puppet |
|---|---|---|
| Model | Push from a control node | Pull by agents on a schedule |
| On the target | SSH and Python, no agent | Puppet agent service |
| Central server | None needed | Puppet server, often PuppetDB too |
| Language | YAML with Jinja2 | Puppet DSL in .pp files |
| Order | Tasks run top to bottom | Manifest order plus explicit relationships |
| Default run | When you start it | Every 30 minutes (runinterval) |
| Dry run | --check --diff | puppet agent -t --noop |
| Data | group_vars, host_vars | Hiera |
| Shared content | Ansible Galaxy collections | Puppet Forge modules |
| Strongest at | Orchestration, ordered rollouts, network gear | Continuous enforcement on long lived servers |

---

## 7. The Licensing Question in 2026

Licences now matter in this comparison, and you should know the facts before an architecture review.

- **Ansible:** `ansible-core` is open source under GPLv3 and installs with `pip` or your distribution's packages. The paid product is Red Hat Ansible Automation Platform, which adds a web UI, RBAC, Event-Driven Ansible and support.
- **Puppet:** owned by Perforce since 2022. In late 2024 Perforce announced that new official Puppet builds would come from a private repository under its own licence terms. Puppet Enterprise remains the commercial product.
- **OpenVox:** the community fork of open source Puppet, maintained by Vox Pupuli, created after that announcement so teams can keep using freely available builds.

For Saanvi's company, this meant a migration was not forced, but the next renewal conversation would include OpenVox as an option. Always check the current terms on the vendor's site before you plan around them.

---

## 8. Saanvi's Rollout, Done Properly

Saanvi's answer to the manager was not "replace Puppet". It was "use each tool where it is strong".

1. **Find the silent nodes:** an Ansible ad hoc command checks the agent on all 1,400 servers in parallel.
2. **Repair the agents:** a short playbook starts and enables the `puppet` service and requests fresh certificates where needed, which Saanvi signs with `puppetserver ca sign`.
3. **Push the urgent change now:** run `ssh_hardening.yml` with `serial: "10%"` instead of waiting up to 30 minutes for agents.
4. **Keep enforcement in Puppet:** the same file stays in the Puppet class, so manual edits are reverted every 30 minutes.
5. **Alert on silence:** a PuppetDB query feeds an alert for any node with no report in the last hour.

```bash
ansible rhel_servers -b -m ansible.builtin.command -a "systemctl is-active puppet" -o -f 50
```

*`-o` prints one line per host and `-f 50` runs 50 hosts at a time.*

```plaintext
app-0411 | CHANGED | rc=0 | (stdout) active
app-0412 | CHANGED | rc=0 | (stdout) active
db-0037 | FAILED | rc=3 | (stdout) inactive
app-0598 | FAILED | rc=3 | (stdout) inactive
batch-0113 | FAILED | rc=3 | (stdout) inactive
```

*A trimmed sample. Exit code 3 from systemctl means the unit is not running.*

![Saanvi's fix in two rows. First row: the compliance scan shows 63 servers still allow passwords. An Ansible ad hoc command finds the stopped agents, highlighted in yellow. Ansible fixes the agents by starting them, enabling them and renewing certificates. Second row: the playbook pushes the change now with serial 10% and an sshd -t check, highlighted in yellow. Puppet then enforces the file every 30 minutes. The result, shown in black, is 1,400 servers compliant and watched.](../images/ansible-ansible-vs-puppet/1796031491988-200660495.png)

*Ansible handles the urgent, ordered work. Puppet keeps it true afterwards.*

By Sunday evening all 1,400 servers passed the scan. The 63 silent nodes were back under Puppet, and a new alert caught two more agents that stopped the following month within an hour.

---

## 9. Myths and Beginner Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: Puppet is still widely used in large enterprises and is not going away overnight.
- Reality: Ansible can run on a schedule through CI, AWX or Automation Platform to correct drift.
- Reality: both describe end state; most Ansible modules are declarative too.
- Reality: many companies run both, Puppet for enforcement and Ansible for orchestration.

**❌ Cons**

- Myth: Puppet is dead, so nobody needs to learn it.
- Myth: Ansible cannot handle drift at all.
- Myth: Puppet is declarative and Ansible is just shell scripts in YAML.
- Myth: a company must choose exactly one tool.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting the agent without monitoring it | Stopped agents mean silent drift | Alert on nodes with no recent report in PuppetDB |
| Both tools managing the same file differently | They overwrite each other every run | Keep one source of truth, even if both deliver it |
| Editing sshd config without validation | One typo locks everyone out | Use validate with sshd -t, and roll out in batches |
| Assuming Puppet applies changes instantly | Up to 30 minutes of mixed state | Trigger runs with puppet agent -t, or push urgent changes with Ansible |
| Planning a migration on old licence facts | Surprise costs at renewal | Check current Perforce and Red Hat terms first |

---

## 10. Interview Questions on This Topic

Enterprises that still run Puppet often ask this to see whether you understand both models.

| Question | What a strong answer includes |
|---|---|
| Push vs pull, what is the difference? | Who starts the run, agents on a timer versus a control node on demand |
| How does Puppet correct drift? | Agent runs every 30 minutes, compiles a catalog, reverts changes, reports to PuppetDB |
| What does Ansible need on a target? | SSH and Python; no agent or certificates |
| When would you pick Puppet? | Thousands of long lived servers needing continuous enforcement, existing Puppet skills |
| How do you dry run each tool? | puppet agent -t --noop and ansible-playbook --check --diff |

#### A weak answer and a strong one

> Ansible is better because it is agentless and Puppet is old.

> Puppet runs an agent on each node that pulls a compiled catalog every 30 minutes, so it corrects drift on its own as long as agents keep reporting. Ansible pushes over SSH only when I run it, which makes ordered, batched rollouts easy. At my last team we kept Puppet for enforcement, used Ansible to find 63 servers whose agents had stopped, and pushed an urgent sshd change in batches of 10%.

The strong answer explains the mechanism, admits what each tool is good at, and shows that the candidate has dealt with a real failure mode.

---

## 11. Try This Today

Try both models on one free virtual machine in under an hour.

- **Set up:** create an Ubuntu 24.04 VM with Multipass (`multipass launch --name lab`) or use WSL.
- **Puppet side:** install an agent package (OpenVox packages, or `puppet-agent` from your distribution), write a manifest with one `file` resource, and run `sudo puppet apply --noop motd.pp`, then without `--noop`.
- **Ansible side:** write the same file with `ansible.builtin.copy` and run it with `--check --diff`, then for real.
- **Create drift:** edit the file by hand, then run each tool again and compare how they report the correction.

---

## 12. Key Takeaways

- Puppet agents pull a catalog from the Puppet server every 30 minutes by default; Ansible pushes over SSH only when you run it.
- Puppet is strong at continuous drift correction, but only on nodes whose agents are alive and reporting.
- Ansible is strong at ordered, batched, urgent changes and needs no agent, server or certificates.
- Know the licence picture: ansible-core is GPLv3, Puppet is owned by Perforce, and OpenVox is the community fork.
- Many real teams run both, with one clear source of truth for each setting.
- Next up is **Ansible vs Chef**, which compares Ansible's YAML playbooks with Chef's Ruby based cookbooks and its own agent and server model.
