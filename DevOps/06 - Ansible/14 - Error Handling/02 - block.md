# block

*Ansible › Error Handling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-block

Yuvan worked on the platform team of an insurance company in Chennai. Claims for about 40,000 policy holders a day passed through 40 Linux servers: 28 on Ubuntu 24.04 and 12 on Red Hat Enterprise Linux 9. One playbook installed the in house monitoring agent, `inspect-agent`. Nine of its tasks were for RHEL only, and every one of them carried the same two lines: `become: true` and `when: ansible_facts['os_family'] == 'RedHat'`.

In March a new teammate added a tenth RHEL task to relabel the agent folder for SELinux. They copied the module line and forgot the `when`. On the 28 Ubuntu servers, `restorecon` did not exist, the task failed, and Ansible dropped those hosts before they reached the Ubuntu install steps. For 31 hours, 28 servers sent no metrics. During that window a claims API server ran out of memory, nobody was paged, and about 1,100 claim uploads failed before a customer complaint reached the team. One missing line had done all of that. Yuvan's fix was to stop writing that line ten times and write it once, on a `block`.

![Map of this topic. A black header node reads block and points to six parts in a dashed box. Top row from left to right: what a block is, a named group of tasks, in yellow; why group tasks, stop repeating keywords; what it passes down, when, become and tags. Bottom row: when per task, checked before each one, in yellow; error handling preview, rescue and always; interview questions, what they really ask, in grey.](../images/ansible-block/1796032332214-426901948.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What block Actually Is

> 💡 **In one line**
> 
> A `block` is a group of tasks written under one entry in a play, so that keywords like `when`, `become` and `tags` are written once on the block and apply to every task inside it.

A block does not run anything by itself. It is a container. Ansible reads it, copies the block level keywords down onto each task inside, and then runs those tasks one after another in the usual way. The block can also have a `name`, which is there for the humans reading the playbook. The default output shows the task names, not the block name.

Blocks are also the base of error handling in Ansible. A block can have a `rescue` section that runs when something inside it fails, and an `always` section that runs no matter what. Those two get their own topics next. This topic is about the block itself.

> Write the shared keywords once, on the group, and the tasks inside cannot forget them.

---

## 2. The Problem It Solves

Here is a cut down version of Yuvan's playbook before the change. Look at how much of it is the same two lines repeated.

```yaml
- name: Install the claims monitoring agent
  hosts: claims
  tasks:
    - name: Add the internal agent repo
      ansible.builtin.yum_repository:
        name: inspect
        description: Internal inspect agent repo
        baseurl: https://repo.internal.example.com/inspect/el9/
        gpgcheck: true
        gpgkey: https://repo.internal.example.com/keys/inspect.asc
      become: true
      when: ansible_facts['os_family'] == 'RedHat'

    - name: Install the agent
      ansible.builtin.dnf:
        name: inspect-agent
        state: present
      become: true
      when: ansible_facts['os_family'] == 'RedHat'

    - name: Relabel the agent folder for SELinux
      ansible.builtin.command: restorecon -Rv /opt/inspect-agent
      become: true
```

*`agent.yml` before. The third task is missing its when line.*

Against one Ubuntu host and one RHEL host with ansible-core 2.21, the third task produces this. The `Origin` lines are trimmed.

```plaintext
TASK [Relabel the agent folder for SELinux] ************************************
[ERROR]: Task failed: Module failed: Error executing command: [Errno 2] No such file or directory: b'restorecon'
fatal: [claims-u01]: FAILED! => {"changed": false, "cmd": "restorecon -Rv /opt/inspect-agent", "msg": "Error executing command.", "rc": 2, "stderr": "", "stderr_lines": [], "stdout": "", "stdout_lines": []}
changed: [claims-r01]
```

Repeated keywords are fragile in three ways. A new task can forget them, as happened here. A change, such as also allowing Rocky Linux, has to be made in nine places. And a reviewer cannot see at a glance which tasks belong together.

---

## 3. The Syntax

A block is a task list item with a `block:` key that holds a list of tasks. Keywords for the whole group sit beside `block:`, not inside it. ansible-lint's key order rule expects `block` to be the last key, so put the name and keywords first.

```yaml
- name: RHEL agent setup
  when: ansible_facts['os_family'] == 'RedHat'
  become: true
  tags: agent
  block:
    - name: Add the internal agent repo
      ansible.builtin.yum_repository:
        name: inspect
        description: Internal inspect agent repo
        baseurl: https://repo.internal.example.com/inspect/el9/
        gpgcheck: true
        gpgkey: https://repo.internal.example.com/keys/inspect.asc

    - name: Install the agent
      ansible.builtin.dnf:
        name: inspect-agent
        state: present

    - name: Relabel the agent folder for SELinux
      ansible.builtin.command: restorecon -Rv /opt/inspect-agent
      register: relabel
      changed_when: relabel.stdout | length > 0
```

*The condition, privilege escalation and tag are written once. A new task added inside the block gets all three.*

Running it on the same two hosts gives output like this. Notice that the block name *RHEL agent setup* never appears; only the task names do.

```plaintext
TASK [Add the internal agent repo] *********************************************
skipping: [claims-u01]
changed: [claims-r01]

TASK [Install the agent] *******************************************************
skipping: [claims-u01]
changed: [claims-r01]

TASK [Relabel the agent folder for SELinux] ************************************
skipping: [claims-u01]
changed: [claims-r01]

PLAY RECAP *********************************************************************
claims-r01                 : ok=4    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
claims-u01                 : ok=1    changed=0    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0
```

The `ok=1` on each host is fact gathering. The Ubuntu host now skips the whole group cleanly instead of failing on its third task.

---

## 4. What a Block Passes Down, and What It Cannot

![A black node at the top reads block: RHEL agent setup, with when RedHat, become and tags. It points to three white task nodes: add the repo with yum_repository, install the agent with dnf, and relabel for SELinux with restorecon. All three point to a yellow node, every task inherits the same keywords. That leads to a black outcome node: Ubuntu hosts skip all three, RHEL hosts run all three.](../images/ansible-block/1796032333090-890396643.png)

*Keywords on the block are copied to every task inside it.*

| Keyword on a block | Effect on the tasks inside | Typical use |
|---|---|---|
| when | Added to each task's own condition | OS family, environment or feature flags |
| become, become_user | Each task runs with that privilege | A group of root only steps |
| tags | Each task gets the tag | Run only the agent part with --tags agent |
| vars | Variables visible to the tasks in the block | Paths or versions used by the group |
| environment | Environment variables for each task | Proxy settings for downloads |
| ignore_errors, delegate_to, no_log | Applied to each task | Use with care, same rules as on a task |
| loop, register | Not allowed: Ansible stops with an error | Loop over include_tasks; register on a task |

Try a loop on a block and ansible-core 2.21 refuses to start the play:

```plaintext
[ERROR]: 'loop' is not a valid attribute for a Block
```

To repeat a group of tasks for each item, put them in their own file and loop over `ansible.builtin.include_tasks` instead. A task inside the block can still override an inherited value: if the block says `become: true`, one task can say `become: false`.

#### Nesting

Blocks can sit inside blocks. A common pattern is an outer block for the OS family and an inner block for one major version, such as tasks that only apply to RHEL 9. Keep it to two levels; deeper nesting gets hard to read quickly, and a separate task file is clearer at that point.

---

## 5. when Is Checked Before Every Task

This is the detail that trips people up. A `when` on a block is not evaluated once at the top. It is copied onto every task inside and checked again before each one runs. If a task in the block changes a variable the condition uses, the remaining tasks see the new value.

![Flow in two rows. Top row from left to right: the block has when, run_setup is true; before task 1 the condition is true and it runs, in yellow; task 1 sets run_setup to false. Second row: before task 2 the condition is checked again, in yellow; task 2 is skipped, in a black node.](../images/ansible-block/1796032333949-347990255.png)

*The block condition is checked again before each task, not once.*

```yaml
- name: Show how block conditions are checked
  hosts: localhost
  connection: local
  gather_facts: false
  vars:
    run_setup: true
  tasks:
    - name: Setup group
      when: run_setup
      block:
        - name: Flip the flag
          ansible.builtin.set_fact:
            run_setup: false

        - name: Second task in the block
          ansible.builtin.debug:
            msg: You will not see this
```

*A tiny demo you can run on any machine with Ansible installed.*

```plaintext
TASK [Flip the flag] ***********************************************************
ok: [localhost]

TASK [Second task in the block] ************************************************
skipping: [localhost]
```

*Output from ansible-core 2.21 on a laptop.*

> **Note**
> 
> If you need a decision made once, compute it into a variable before the block with set_fact, and do not change that variable inside the block.

---

## 6. A Preview of rescue and always

The biggest reason blocks exist is error handling. A block can carry two more sections at the same level as `block:`.

```yaml
- name: Upgrade the agent
  become: true
  block:
    - name: Install the new agent version
      ansible.builtin.dnf:
        name: inspect-agent-3.2.1
        state: present
  rescue:
    - name: Tell the team the upgrade failed
      ansible.builtin.debug:
        msg: "Agent upgrade failed on {{ inventory_hostname }}"
  always:
    - name: Make sure the agent is running
      ansible.builtin.systemd_service:
        name: inspect-agent
        state: started
```

*rescue runs only when a task in block fails. always runs every time.*

If the install fails, Ansible runs the rescue tasks, then the always tasks, and the recap shows `rescued=1` instead of `failed=1`. The `become: true` on the outer entry applies to all three sections. The next two topics cover rescue and always in depth.

---

## 7. Yuvan's Playbook, Fixed Properly

1. **Group by OS family:** one block for RedHat and one for Debian, each with its own `when` written once.
2. **Lift shared keywords:** `become: true` and `tags: agent` move up to the blocks.
3. **Keep common tasks outside:** the config template and service start apply to both families and sit in a third block.
4. **Test both paths:** run with `--check --limit claims-u01,claims-r01` before the full fleet.
5. **Lint in CI:** ansible-lint on every pull request so key order and missing names are caught early.

```yaml
- name: Install the claims monitoring agent
  hosts: claims
  tasks:
    - name: RHEL agent setup
      when: ansible_facts['os_family'] == 'RedHat'
      become: true
      tags: agent
      block:
        - name: Add the internal agent repo
          ansible.builtin.yum_repository:
            name: inspect
            description: Internal inspect agent repo
            baseurl: https://repo.internal.example.com/inspect/el9/
            gpgcheck: true
            gpgkey: https://repo.internal.example.com/keys/inspect.asc

        - name: Install the agent
          ansible.builtin.dnf:
            name: inspect-agent
            state: present

        - name: Relabel the agent folder for SELinux
          ansible.builtin.command: restorecon -Rv /opt/inspect-agent
          register: relabel
          changed_when: relabel.stdout | length > 0

    - name: Ubuntu agent setup
      when: ansible_facts['os_family'] == 'Debian'
      become: true
      tags: agent
      block:
        - name: Install the agent package
          ansible.builtin.apt:
            deb: https://repo.internal.example.com/inspect/inspect-agent_3.2.1_amd64.deb

    - name: Common agent config
      become: true
      tags: agent
      block:
        - name: Write the agent config
          ansible.builtin.template:
            src: inspect-agent.yml.j2
            dest: /etc/inspect-agent/agent.yml
            mode: "0640"

        - name: Start and enable the agent
          ansible.builtin.systemd_service:
            name: inspect-agent
            state: started
            enabled: true
```

*`agent.yml` after. Each condition exists in exactly one place.*

The next rollout covered all 40 servers in one run: 12 RHEL hosts took the first block, 28 Ubuntu hosts took the second, and all 40 ran the common block. A month later another teammate added a SELinux boolean task inside the RHEL block and it simply worked on the right hosts, with no `when` to remember. The monitoring gap never came back.

> 💡 **What changed**
> 
> Yuvan stopped trusting every author to remember the same two lines. Once the rule lived on the block, a new task could not break it by accident. That is the real value of a block: it moves a decision from many places into one.

---

## 8. Common Myths

**✅ Pros**

- Reality: a block is a container; its tasks run one by one in the normal way.
- Reality: the block's when is checked again before each task inside it.
- Reality: loop and register are not allowed on a block; use include_tasks.
- Reality: blocks group any tasks, with or without rescue and always.

**❌ Cons**

- Myth: a block runs its tasks in parallel.
- Myth: a block's when is evaluated only once at the start.
- Myth: you can loop over a block like any task.
- Myth: blocks are only useful for error handling.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting when inside the block list | Ansible treats it as a broken task entry | Put keywords beside block:, at the same indent |
| Adding loop or register to the block | The play refuses to start with an error | Loop over include_tasks; register on tasks |
| Changing the condition variable inside the block | Later tasks in the block are skipped | Compute the decision before the block |
| Nesting blocks four levels deep | Nobody can tell which keywords apply | Two levels at most, then a task file |
| Expecting the block name in the output | Searching logs for a name that is never printed | Give every task inside a clear name |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a block in Ansible? | A group of tasks with shared keywords, and the base for rescue and always |
| Which keywords does a block pass down? | when, become, tags, vars, environment and others; not loop or register |
| How is when on a block evaluated? | Copied to every task and checked before each one |
| How do you loop over several tasks? | Put them in a file and loop over include_tasks |
| Why use blocks at all? | Less repetition, fewer forgotten conditions, clear grouping, error handling |

#### A weak answer and a strong one

> A block is used to group tasks together in a playbook so it looks neat.

> A block groups tasks so keywords like when, become and tags are written once and inherited by every task inside. The when is checked again before each task, so changing its variable inside the block skips later tasks. You cannot loop or register on a block; for loops I use include_tasks. Blocks also carry rescue and always for error handling. On my last team a missing when on one RHEL task broke 28 Ubuntu hosts, and moving those tasks into a block made that mistake impossible.

The strong answer covers inheritance, the evaluation detail, the limits and a real reason to care. Interviewers often follow up on the when detail, so be ready to explain it with an example.

---

## 11. Try This Today

This needs only a laptop with Ansible, or a free Ubuntu VM from Multipass or WSL, and about 20 minutes.

- **Install:** `pipx install ansible-core`, then create `lab.yml` with `hosts: localhost` and `connection: local`.
- **Group three tasks:** write three debug tasks inside a block named *Demo group* with `when: run_demo` and `tags: demo`. Run with `-e run_demo=true` and then `-e run_demo=false`.
- **Watch inheritance:** run with `--tags demo` and then `--list-tasks` to see the tag on all three tasks.
- **See the re check:** add a set_fact task first in the block that sets `run_demo` to false, and confirm the rest are skipped.
- **Break it on purpose:** add `loop: [1, 2]` to the block and read the error, then rewrite it with `include_tasks`.

---

## 12. Key Takeaways

- A block groups tasks so shared keywords are written once and inherited by every task inside.
- when, become, tags, vars and environment pass down; loop and register are not allowed on a block.
- A block's when is checked before each task, not once at the start.
- The block name is for readers; the output shows only task names.
- Blocks are the base for rescue and always, Ansible's structured error handling.
- Next up is **rescue**, which runs recovery tasks when anything inside a block fails.
