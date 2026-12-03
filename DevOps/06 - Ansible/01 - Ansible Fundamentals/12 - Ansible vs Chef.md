# Ansible vs Chef

*Ansible › Ansible Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-ansible-vs-chef

Advik worked on the infrastructure team of a payroll SaaS company in Noida that processed salaries for about 60 client companies. Its 320 Ubuntu servers had been managed by Chef for six years. The cookbooks were written in Ruby by an engineer who had since left, and nobody on the current team of four was comfortable with Ruby. It worked, so nobody touched it.

On the last working day of the month, payroll jobs for 18,000 employees piled up, and the team needed 40 extra worker servers. Advik launched them on Ubuntu 24.04 and ran `knife bootstrap` on each. The `payroll_worker` cookbook failed: an unmaintained community cookbook it depended on did not support the newer Ubuntu release. Advik spent five hours reading Ruby stack traces, and payslips went out late for most clients. The next morning the CTO asked whether they should move to Ansible. Advik wanted to answer with facts, not frustration.

![Map of this topic. At the top is Ansible vs Chef. Below it are six parts: how Chef works, workstation, server and client. Ruby vs YAML, power and learning curve. One worker, two tools, a recipe and a playbook. Month end, fixed, Advik's 40 workers. Testing and licences, Test Kitchen, Molecule and Cinc. And interview questions, what they really ask.](../images/ansible-ansible-vs-chef/1796031677813-496683289.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Tools, One Goal

> 💡 **In one line**
> 
> Chef configures servers with recipes written in a Ruby based language, applied by a Chef Infra Client on every node that pulls its cookbooks from a Chef Infra Server, while Ansible configures servers with YAML playbooks pushed over SSH from a control node, with no agent on the targets.

Chef and Ansible want the same outcome: every server built the same way, from code in Git, with changes that are safe to repeat. They differ in three ways that matter day to day: the **language** you write, the **agent** you run on servers, and who starts each run.

Chef was released in 2009 and became popular with teams that liked writing infrastructure in a real programming language. Progress Software bought Chef in 2020, and the product family now includes Chef Infra for configuration and Chef InSpec for compliance testing. Ansible, from Red Hat, took the opposite path: plain YAML, nothing to install on targets, and a much gentler start.

> Chef gives you a programming language. Ansible gives you a description format. Both can build the same server.

---

## 2. How Chef Works

A typical Chef setup has three parts, and it is worth knowing each by its current name.

![Chef architecture from top to bottom. Chef Workstation, where you write cookbooks and run knife upload. Chef Infra Server, highlighted in yellow, which stores cookbooks, roles and node data. Chef Infra Client on each node, which collects facts with Ohai and pulls from the server every 30 minutes. Converge and report, shown in black, where resources are fixed and the run is saved. A dashed arrow labelled next run goes from the client back to the server.](../images/ansible-ansible-vs-chef/1796031702807-398858159.png)

*Chef is a pull loop like Puppet, but the code you write is Ruby.*

- **Chef Workstation:** your laptop toolkit: the `knife` and `chef` commands, Test Kitchen, Cookstyle and InSpec.
- **Chef Infra Server:** the central store for cookbooks, roles, environments, data bags and the latest data about every node.
- **Chef Infra Client:** the agent on each node. It gathers facts with **Ohai**, downloads the cookbooks in its **run list**, and converges the node. As a service it commonly runs every 1800 seconds, which is 30 minutes, with a random splay so all nodes do not hit the server at once.
- **Ansible by contrast:** has no server and no agent. The control node holds the playbooks, and the target only needs SSH and Python.

> **Note**
> 
> Chef can also run without a server. `chef-client -z` (local mode) applies cookbooks from the local disk, which is how many teams test and how some use Chef with images.

---

## 3. The Same Worker in Chef

Here is a simplified version of the `payroll_worker` recipe. Every line is valid Ruby, which is both Chef's strength and its learning curve.

```plaintext
package 'python3-venv'

user 'payroll' do
  system true
  shell '/usr/sbin/nologin'
end

directory '/etc/payroll' do
  owner 'root'
  group 'payroll'
  mode '0750'
end

template '/etc/payroll/worker.conf' do
  source 'worker.conf.erb'
  owner 'root'
  group 'payroll'
  mode '0640'
  variables(queue_url: node['payroll']['queue_url'], threads: 8)
  notifies :restart, 'service[payroll-worker]', :delayed
end

service 'payroll-worker' do
  action [:enable, :start]
end
```

*cookbooks/payroll_worker/recipes/default.rb. Each block is a **resource**; `notifies ... :delayed` restarts the service once at the end of the run.*

A new server joins Chef with `knife bootstrap`, which installs the client, registers the node and runs it once:

```bash
knife bootstrap 10.30.4.41 -U ubuntu --sudo -i ~/.ssh/id_ed25519 -N worker-41 -r 'role[payroll_worker]'
```

*`-U` is the SSH user, `-i` the key, `-N` the node name and `-r` the run list.*

A healthy bootstrap from Chef Workstation looks like this, trimmed. Versions and timings will differ on your setup.

```plaintext
Connecting to 10.30.4.41 using ssh
Creating new client for worker-41
Creating new node for worker-41
Bootstrapping 10.30.4.41
 [10.30.4.41] Starting Chef Infra Client, version 18.5.0
 [10.30.4.41] resolving cookbooks for run list: ["payroll_worker"]
 [10.30.4.41] Converging 5 resources
 [10.30.4.41] Recipe: payroll_worker::default
 [10.30.4.41]   * apt_package[python3-venv] action install
 [10.30.4.41]     - install version 3.12.3-0ubuntu2 of package python3-venv
 [10.30.4.41]   * template[/etc/payroll/worker.conf] action create
 [10.30.4.41]     - create new file /etc/payroll/worker.conf
 [10.30.4.41] Chef Infra Client finished, 5/5 resources updated in 01 minutes 48 seconds
```

---

## 4. The Same Worker in Ansible

The same server described as a playbook. If you can read YAML, you can review this in a pull request.

```yaml
- name: Configure payroll workers
  hosts: role_payroll_worker
  become: true
  tasks:
    - name: Install Python venv support
      ansible.builtin.apt:
        name: python3-venv
        state: present
        update_cache: true

    - name: Create the payroll system user
      ansible.builtin.user:
        name: payroll
        system: true
        shell: /usr/sbin/nologin

    - name: Create the config directory
      ansible.builtin.file:
        path: /etc/payroll
        state: directory
        owner: root
        group: payroll
        mode: "0750"

    - name: Write the worker config
      ansible.builtin.template:
        src: worker.conf.j2
        dest: /etc/payroll/worker.conf
        owner: root
        group: payroll
        mode: "0640"
      notify: Restart payroll worker

    - name: Start the worker on boot
      ansible.builtin.service:
        name: payroll-worker
        state: started
        enabled: true

  handlers:
    - name: Restart payroll worker
      ansible.builtin.service:
        name: payroll-worker
        state: restarted
```

*payroll_worker.yml. The template reads `queue_url` and `threads` from `group_vars/role_payroll_worker.yml`.*

| Chef | Ansible |
|---|---|
| Recipe and cookbook | Tasks, playbook and role |
| Resource such as package or template | Module such as ansible.builtin.apt or ansible.builtin.template |
| notifies ... :delayed | notify plus a handler |
| Attributes and data bags | group_vars, host_vars and Ansible Vault |
| Run list and roles | Inventory groups and the hosts line |
| ERB templates | Jinja2 templates |
| Chef Supermarket | Ansible Galaxy |

---

## 5. Ruby vs YAML: Power and Learning Curve

This is the difference people feel first.

- **Chef's power:** a recipe is Ruby, so you can write loops, conditionals, helper methods and even custom resources in the same language. Complex logic is easy to express.
- **Chef's cost:** a team must be comfortable with Ruby, with Chef's two phase run (compile, then converge), and with tools like Berkshelf or Policyfiles for dependencies. When the Ruby expert leaves, the knowledge often leaves too.
- **Ansible's simplicity:** playbooks read top to bottom and most tasks are a module plus a few parameters. Developers, testers and network engineers can review them.
- **Ansible's cost:** heavy logic in YAML with Jinja2 gets ugly fast. The answer is to move that logic into a custom module or filter written in Python.

> 💡 **Who will maintain it?**
> 
> The honest question is not which tool is more powerful. It is who on your team can fix the code at 7 PM on payroll day. For Advik's team of Python and shell people, that answer was clear.

---

## 6. Ansible and Chef Side by Side

|  | Ansible | Chef |
|---|---|---|
| Language | YAML with Jinja2 | Ruby based DSL |
| Model | Push from a control node | Pull by Chef Infra Client |
| On the target | SSH and Python | Chef Infra Client installed |
| Central server | Not required | Chef Infra Server, or local mode |
| Order | Top to bottom | Top to bottom within a run list |
| Dry run | --check --diff | chef-client --why-run |
| Testing | Molecule, ansible-lint | Test Kitchen, Cookstyle, ChefSpec |
| Compliance | Playbooks, plus scanners of your choice | Chef InSpec |
| Licence | ansible-core is GPLv3 | Apache 2.0 code; Progress binaries need a licence; Cinc offers free builds |

---

## 7. Testing, Compliance and Licences

Chef earned a strong reputation for testing. **Test Kitchen** spins up a VM or container, converges a cookbook and runs checks, and **Chef InSpec** describes compliance rules as readable tests that many teams use even without Chef Infra. Ansible's equivalent is **Molecule** for role testing, plus `ansible-lint` for style and common mistakes.

```bash
ansible-lint payroll_worker.yml
ansible-playbook -i inventory/aws_ec2.yml payroll_worker.yml --check --diff --limit worker-41
```

*Lint first, then preview on a single host.*

Licences also matter. Chef's source code is Apache 2.0, but since 2019 the binaries Progress ships require accepting the Chef licence, and commercial production use needs a paid agreement. The **Cinc** project publishes free community builds from the same source. `ansible-core` is GPLv3 and free to use anywhere; Red Hat sells Ansible Automation Platform for teams that want a UI, RBAC and support. Check the current terms on each vendor's site before you plan a renewal.

---

## 8. Advik's Month End, Done Properly

Advik did not rip out Chef in one go. The plan moved one role at a time, starting with the role that had just failed.

1. **Rewrite one role:** turn the `payroll_worker` recipe into the playbook above, using only `ansible.builtin` modules that support Ubuntu 24.04.
2. **Test it:** run Molecule against an Ubuntu 24.04 container and fix what fails, before any real server is touched.
3. **Find hosts by tag:** new workers carry the tag `Role=payroll_worker`, so the aws_ec2 inventory puts them in `role_payroll_worker`.
4. **Run on scale out:** the pipeline runs the playbook with `forks = 20` in `ansible.cfg` right after new workers launch.
5. **Keep Chef for the rest:** the other 280 servers stay on Chef until their roles are moved, and new workers never get a Chef client.

![Advik's month end flow in two rows. First row: a launch template brings up 40 Ubuntu workers. The aws_ec2 inventory puts them in the group role_payroll_worker. ansible-playbook runs with forks 20 and no agent, highlighted in yellow. Second row: the template and service tasks write the config, create the user and start the systemd service. A smoke test confirms the queue starts draining, highlighted in yellow. Payslips go out on time, with 40 servers ready in 11 minutes, shown in black.](../images/ansible-ansible-vs-chef/1796031704341-146130351.png)

*No bootstrap step, no agent, no Ruby. The same playbook every month.*

```plaintext
PLAY RECAP *********************************************************************
worker-41                  : ok=7    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
worker-42                  : ok=7    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
worker-43                  : ok=7    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
...
worker-80                  : ok=7    changed=6    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

*Trimmed recap from the next month end run. Each fresh server shows five changed tasks plus the restart handler; the extra ok is fact gathering.*

The next month end, all 40 workers were ready in 11 minutes and payslips for all 18,000 employees went out on time. When an engineer from the security team reviewed the playbook, they understood it without a single question about syntax.

---

## 9. Myths and Beginner Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: Chef still runs large fleets, and InSpec is widely used on its own.
- Reality: Chef can run agentless style in local mode or from images; the agent is the common setup, not the only one.
- Reality: Ansible handles complex logic too, by moving it into Python modules or filters.
- Reality: migrations go best one role at a time, with tests, not as a big bang rewrite.

**❌ Cons**

- Myth: nobody uses Chef any more.
- Myth: Chef always needs a server and an agent.
- Myth: Ansible only suits simple tasks.
- Myth: switching tools means rewriting everything in one sprint.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Translating Ruby line by line into YAML | Long, fragile playbooks full of shell tasks | Rethink each resource as a proper Ansible module |
| Running Chef and Ansible on the same files | Each run undoes the other | Move a whole role to one tool at a time |
| Depending on unmaintained community cookbooks or roles | Breaks on the next OS release | Pin versions and prefer maintained collections |
| Skipping tests during migration | Bugs reach production on payroll day | Use Molecule or Test Kitchen before real hosts |
| Ignoring licence terms | Unexpected cost at audit or renewal | Read current Progress and Red Hat terms, or use Cinc |

---

## 10. Interview Questions on This Topic

Companies with older Chef estates ask this to check whether you can work with what exists, not just what is fashionable.

| Question | What a strong answer includes |
|---|---|
| How does Chef differ from Ansible? | Ruby DSL versus YAML, agent and server pull versus agentless push |
| What are cookbooks, recipes and run lists? | Recipes hold resources, cookbooks package them, run lists say what a node applies |
| How do Chef notifies and Ansible handlers compare? | Both trigger a restart only on change; delayed by default to the end of the run |
| How would you migrate from Chef to Ansible? | Role by role, tests first, one owner per setting, retire agents as roles move |
| How do you dry run Chef? | chef-client --why-run, compared with ansible-playbook --check --diff |

#### A weak answer and a strong one

> Chef is hard because it uses Ruby, so everyone should use Ansible.

> Chef uses a Ruby based DSL and a Chef Infra Client that pulls cookbooks from a Chef Infra Server, which gives continuous enforcement and a lot of power. Ansible pushes YAML playbooks over SSH with no agent, which is easier for mixed teams to read and review. In my last team a cookbook broke on Ubuntu 24.04 during a month end scale out, so we moved that role to Ansible with Molecule tests and kept the rest on Chef while we migrated.

The strong answer is fair to both tools and shows a careful, tested migration rather than a rewrite driven by taste.

---

## 11. Try This Today

Compare both on your laptop in about 45 minutes, for free.

- **Set up:** create an Ubuntu 24.04 VM with Multipass or use WSL. Install Cinc Workstation, the free community build, and `pipx install ansible-core`.
- **Chef side:** write a recipe with one `package` and one `file` resource and apply it with `sudo cinc-client -z -o 'recipe[demo]'` from a local cookbooks folder.
- **Ansible side:** write the same two tasks as a playbook and run it against `localhost` with `--connection=local`.
- **Compare:** change the file content, run both again, and note how each reports the change and how long it took you to write each version.

---

## 12. Key Takeaways

- Chef uses Ruby recipes applied by a Chef Infra Client that pulls from a Chef Infra Server; Ansible pushes YAML playbooks over SSH with no agent.
- Chef offers more raw power through Ruby; Ansible is easier for mixed teams to read, review and maintain.
- Chef notifies and Ansible handlers solve the same problem: restart only when something changed.
- Test before you migrate: Test Kitchen for Chef, Molecule and ansible-lint for Ansible.
- Migrate one role at a time, and never let both tools manage the same setting.
- Next up is **Control Node**, which explains the machine Ansible runs from, what it needs installed, and how to set one up properly.
