# when

*Ansible › Conditionals & Loops*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-when

Charvi was a DevOps engineer at a logistics company in Ahmedabad. In March the company bought a smaller freight startup, and overnight Charvi's fleet grew from 46 Ubuntu servers to 64. The 18 new ones ran Red Hat Enterprise Linux 9. The CTO wanted every server on the same baseline within a week: time sync, audit logging and nginx with the company TLS settings.

Charvi ran the existing baseline playbook against all 64 servers. It took 35 minutes, and all 18 RHEL servers went red on the first task, because the `apt` module could not import the Python apt libraries that only Debian family systems have. A teammate suggested copying the playbook into `baseline-ubuntu.yml` and `baseline-rhel.yml`. That works for a week. After a year, two copies of the same idea quietly drift apart, and nobody remembers which one has the latest audit rules.

Charvi wanted one playbook that knows which kind of server it is talking to. That is exactly what the `when` keyword is for.

![Map of this topic. A black header node reads when and points to six parts. What when does: run a task only if true. Facts and registers: conditions from real data. Writing conditions: and, or, not, in and tests. Blocks and includes: one condition, many tasks. Mixed fleets: Charvi's Ubuntu and RHEL. Interview questions: what they really ask.](../images/ansible-when/1796032621742-599544973.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What when Does

> 💡 **In one line**
> 
> when is a task keyword that holds a condition; Ansible evaluates it separately for every host just before the task, runs the task where it is true, and marks it skipping where it is false.

Without `when`, every task runs on every host in the play. With it, a single playbook can handle different operating systems, environments and situations. The condition can use facts, inventory variables, registered results from earlier tasks and extra variables.

```yaml
- name: Install packages on Ubuntu
  ansible.builtin.apt:
    name: [chrony, auditd, nginx]
    state: present
    update_cache: true
  when: ansible_facts['os_family'] == "Debian"
```

*The simplest form: one task, one condition.*

Two rules apply from the first day. First, `when` is already a Jinja expression, so you write the bare condition without `{{ }}`. Second, the condition is checked **per host**. In the same task, some hosts can run and others skip.

---

## 2. How Ansible Evaluates a Condition

![How when is evaluated for one host. A black node, task reached for one host, leads to fill in variables from facts, inventory and registers. That leads to a yellow node: evaluate the condition, the result must be true or false. If true: run the task, which ends ok, changed or failed. If false: mark it skipping, the module never runs. Both paths lead to a black node: next task, same check again.](../images/ansible-when/1796032622478-429600046.png)

*The module only runs on hosts where the condition came out true.*

Here is a small test run against three hosts, where `app01` and `app02` are Ubuntu and `rhel01` is RHEL. The task prints a message only on Debian family hosts. This is real output from ansible-core 2.21; hosts can appear in any order because they run in parallel.

```plaintext
TASK [Debian only] *************************************************************
ok: [app01] => {
    "msg": "apt here"
}
ok: [app02] => {
    "msg": "apt here"
}
skipping: [rhel01]

PLAY RECAP *********************************************************************
app01                      : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
app02                      : ok=1    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
rhel01                     : ok=0    changed=0    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
```

A skipped task is not a failure. It shows up in the `skipped` column of the recap, which is an easy way to confirm that a condition did what you expected.

> **Note**
> 
> Since ansible-core 2.19, a condition must produce a real boolean. A string like "yes" or "false" from an inventory file or `-e` now stops the task with an error instead of being guessed. Use the `bool` filter for those: `when: enable_tuning | bool`.

---

## 3. Writing Conditions

The condition is a normal Jinja expression, so you get comparisons, logic and a set of tests.

| Need | Example condition | Notes |
|---|---|---|
| Equals, not equals | ansible_facts['os_family'] == "RedHat" | Strings are case sensitive |
| Numbers | ansible_facts['memtotal_mb'] > 4096 | Facts like memtotal_mb are already integers |
| Version from facts | ansible_facts['distribution_major_version'] \| int >= 9 | This fact is a string, so cast it |
| And, or, not | env == "prod" and not maintenance_mode \| bool | Use brackets when mixing and with or |
| Membership | inventory_hostname in groups['db'] | Also works on strings and lists |
| Defined or not | app_version is defined | Avoids undefined variable errors |
| Task result tests | result is failed, result is changed | Also succeeded and skipped |

#### A list means AND

When you write `when` as a YAML list, every item must be true. It reads cleaner than a long line with `and`.

```yaml
- name: Apply kernel tuning on new Ubuntu only
  ansible.builtin.copy:
    src: 99-tuning.conf
    dest: /etc/sysctl.d/99-tuning.conf
    mode: "0644"
  when:
    - ansible_facts['distribution'] == "Ubuntu"
    - ansible_facts['distribution_major_version'] | int >= 24
```

*Both conditions must hold for the task to run.*

There is a useful detail here. Ansible checks list items in order and stops at the first false one. Put the cheap guard first, and later items can safely use values that only exist when the first item is true.

#### Conditions inside a loop

When a task has a `loop`, the condition is checked for **each item**, and `item` can be part of it.

```yaml
- name: Create only the users meant for this environment
  ansible.builtin.user:
    name: "{{ item.name }}"
    state: present
  loop: "{{ team_users }}"
  when: env in item.envs
```

---

## 4. Conditions From Facts and Registered Results

Most real conditions come from two places: facts Ansible gathered about the host, and results you saved from an earlier task with `register`.

- **ansible_facts['os_family']:** Debian for Ubuntu and Debian, RedHat for RHEL, Rocky, AlmaLinux and Amazon Linux.
- **ansible_facts['distribution']:** the specific name, such as Ubuntu, RedHat or Rocky.
- **ansible_facts['distribution_major_version']:** for example "24" or "9", always a string.
- **ansible_facts['virtualization_type']:** useful to skip hardware tasks on cloud VMs or containers.

Here Charvi reboots Ubuntu hosts only when a package update left behind the `/var/run/reboot-required` file.

```yaml
- name: Check if a reboot is needed
  ansible.builtin.stat:
    path: /var/run/reboot-required
  register: reboot_file
  when: ansible_facts['os_family'] == "Debian"

- name: Reboot Ubuntu hosts that need it
  ansible.builtin.reboot:
    reboot_timeout: 600
  when:
    - ansible_facts['os_family'] == "Debian"
    - reboot_file.stat.exists
```

On RHEL hosts the `stat` task is skipped, so `reboot_file` has no `stat` key. The list form is safe because the first item is false there and Ansible stops. Charvi tried the same logic as one line with the order reversed, `reboot_file.stat.exists and ansible_facts['os_family'] == "Debian"`, and the RHEL host failed with this error on ansible-core 2.21:

```plaintext
fatal: [rhel01]: FAILED! => {"msg": "Task failed: A 'when' expression failed: Error while evaluating conditional: object of type 'dict' has no attribute 'stat'"}
```

> 💡 **Why order matters**
> 
> A condition is evaluated left to right and stops as soon as the answer is known. Put the guard that is cheapest and always defined first, and the parts that depend on it after.

---

## 5. One Condition for Many Tasks

Repeating the same `when` on ten tasks is noisy and easy to get wrong. Put the tasks in a `block` and write the condition once.

```yaml
- name: RHEL specific setup
  when: ansible_facts['os_family'] == "RedHat"
  block:
    - name: Install packages on RHEL
      ansible.builtin.dnf:
        name: [chrony, audit, nginx]
        state: present

    - name: Start and enable auditd
      ansible.builtin.service:
        name: auditd
        state: started
        enabled: true
```

*The condition is applied to every task inside the block.*

#### import_tasks versus include_tasks

A `when` on an import and on an include looks the same but behaves differently. This is a favourite interview question.

|  | import_tasks (static) | include_tasks (dynamic) |
|---|---|---|
| When the file is read | At parse time, before the play runs | At run time, when the task is reached |
| Where when is applied | Copied onto every task inside | Checked once for the include itself |
| If a task inside changes the variable | Later tasks see the new value and may skip | All tasks run once the include ran |
| Shows in --list-tasks | Yes, every inner task | No, only the include line |

Charvi tested it with a file whose first task sets `agent_installed: true` and whose second task registers the agent, called with `when: not agent_installed`. With `import_tasks` the second task was skipped, because the condition was checked again on each task. With `include_tasks` both tasks ran. If a condition should be checked only once, use an include.

---

## 6. Charvi's Baseline, Done Properly

![Charvi's mixed fleet run. A black node, gather facts on 64 servers in one play, splits into two yellow nodes: os_family is Debian, 46 Ubuntu hosts, and os_family is RedHat, 18 RHEL 9 hosts. The Debian path goes to the apt module installing chrony, auditd and nginx. The RedHat path goes to the dnf module installing chrony, audit and nginx. Both meet at a black node: one run, 0 failed, 64 hosts.](../images/ansible-when/1796032623144-734635863.png)

*One play, two package paths, chosen per host by facts.*

1. **Keep fact gathering on:** the play needs `ansible_facts` before any condition can use them.
2. **Split only what differs:** package installs go into two tasks with `os_family` conditions, because the package is `auditd` on Ubuntu and `audit` on RHEL.
3. **Group RHEL only work in a block:** one `when` for the dnf install and auditd service.
4. **Leave shared tasks alone:** the nginx TLS template and chrony config have no condition, so both families get identical settings.
5. **Check the plan first:** run `ansible-playbook baseline.yml --check --diff --limit rhel01` on one host from each family.
6. **Read the recap:** skipped counts should match what you expect for each family.

```bash
ansible-playbook -i inventory/prod.ini baseline.yml
```

The recap from the final run is shortened here to one host per family.

```plaintext
PLAY RECAP *********************************************************************
app01                      : ok=8    changed=4    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0
rhel01                     : ok=8    changed=5    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0
```

All 64 servers finished in 11 minutes with zero failures, from a single playbook. When the audit team later added a new rule, it went into one file and reached both families in the same run.

---

## 7. Common Myths

**✅ Pros**

- Reality: when is already an expression; {{ }} around it is deprecated and slated for removal in ansible-core 2.23.
- Reality: the condition is checked per host, so one task can run on some hosts and skip on others.
- Reality: a skipped task is a normal outcome and does not fail the play.
- Reality: strings like "yes" need the bool filter; modern ansible-core does not guess.

**❌ Cons**

- Myth: you must wrap a when condition in {{ }} like any other variable.
- Myth: when decides once for the whole play.
- Myth: skipped tasks mean something went wrong.
- Myth: any value that looks true will work in a condition.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing when: "{{ x == 1 }}" | Deprecation warning now, an error in future | Write when: x == 1 |
| Comparing distribution_major_version to a number | String versus integer error | Add \| int before comparing |
| Using a skipped register later | No attribute 'stat' errors on other hosts | Guard it first or test result is skipped |
| Disabling gather_facts | ansible_facts is empty and conditions fail | Keep facts on or gather only a subset |
| Repeating one condition on many tasks | One task gets missed in an edit | Use a block with one when |
| when on import_tasks expecting one check | Inner tasks skip after a variable changes | Use include_tasks for a single check |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does when work? | Bare Jinja expression, evaluated per host before the task, skipping where false |
| How do you run a task only on RHEL? | ansible_facts['os_family'] == "RedHat", with facts gathered |
| What does a list under when mean? | All items must be true, checked in order, stopping at the first false |
| when on import_tasks versus include_tasks? | Import copies it to every task; include checks it once |
| Why does when: my_flag fail with a string? | ansible-core 2.19 and later need a boolean; use \| bool |

#### A weak answer and a strong one

> when is used to put an if condition on a task so it only runs sometimes.

> when holds a bare Jinja expression that Ansible checks per host just before the task, so one task can run on Ubuntu and skip on RHEL in the same play. I usually drive it with facts like os_family or with registered results, use a list for AND because it checks items in order, and put a shared condition on a block. I also know that on import_tasks the condition is copied to each inner task, while include_tasks checks it once. We used this to run one baseline across 46 Ubuntu and 18 RHEL servers with zero failures.

The strong answer explains per host evaluation, real sources of conditions, the import versus include difference and a real result.

---

## 10. Try This Today

You can practise with no servers at all, using fake hosts that all connect locally. It takes about 20 minutes.

- **Inventory:** create `inv.ini` with hosts `app01 osf=Debian` and `rhel01 osf=RedHat` under a group, plus `ansible_connection=local` in `[all:vars]`.
- **First condition:** write a debug task with `when: osf == "Debian"` and check the skipped column in the recap.
- **List form:** add a second condition, then reverse the order with a registered variable and watch which one errors.
- **Block:** move two tasks into a block with one `when`.
- **Import versus include:** repeat Charvi's agent_installed test and compare the output.

---

## 11. Key Takeaways

- `when` runs a task only where its condition is true, and it is checked separately for every host.
- Write the bare expression without `{{ }}`; the result must be a real boolean, so use `| bool` and `| int` where needed.
- A list under `when` means AND, checked in order, so put the safe guard first.
- Facts like `os_family` and registered results are the most common inputs to conditions.
- A `block` shares one condition across many tasks; `import_tasks` copies it to each task while `include_tasks` checks it once.
- Next up is **Loop**, which shows how to repeat a task over a list of packages, users or files, and how loops and conditions work together.
