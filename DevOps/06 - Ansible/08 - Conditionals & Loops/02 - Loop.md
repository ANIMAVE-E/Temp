# Loop

*Ansible › Conditionals & Loops*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-loop

Aarav was the only DevOps engineer at an edtech company in Pune. The product ran on 40 Ubuntu servers, and every Monday a few new engineers joined. The onboarding playbook had grown one copy paste at a time. Each engineer had their own two tasks, one to create the account and one to add the SSH key. With 23 engineers that was 46 tasks and about 520 lines of YAML. Seven more tasks installed one package each. A full run across the fleet took 11 minutes.

One Monday Aarav copied Kabir's block for a new hire named Meera, changed the user name and forgot the key line. Meera's account went live on 40 servers with Kabir's public key in it. The same week, an audit found that Rohan, who had left three weeks earlier, could still log in, because nobody had remembered to write a removal task. Two security findings, both caused by repetition. The fix was a single Ansible keyword that Aarav had seen many times and never really used: `loop`.

![Map of this topic. A black header node says Loop and points to six parts. What loop does, one task for many items. Your first loop, accounts for three engineers. Lists of dictionaries, using item.name and item.active. Dicts and filters, dict2items, flatten and range. register with loop and the results list. And interview questions, what they really ask.](../images/ansible-loop/1796032014527-416846470.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What loop Does

> 💡 **In one line**
> 
> `loop` runs one task once for every element of a list, and on each pass the current element is available inside the task as the variable `item`.

You write the task once. You give it a list. Ansible repeats the task for each element, swapping in a new `item` every time. If the list has three names, the module runs three times on each host. If the list has 300, it runs 300 times, and your YAML does not grow at all.

The `loop` keyword arrived in Ansible 2.5 and is now the recommended way to repeat a task. Older playbooks use `with_items` and other `with_` keywords, which still work and get their own topic later in this module. For anything new, reach for `loop` first.

- **loop:** sits at the task level, next to `name`, `when` and `register`, not inside the module arguments.
- **item:** the default name of the loop variable. You can rename it with `loop_control`, covered in the next topic.
- **The list:** can be written inline in YAML, or come from a variable, a fact, a filter or a lookup. It must end up as a real list.

---

## 2. Your First Loop: Three Accounts, One Task

Here is the smallest useful version of Aarav's onboarding playbook. One group task, then one user task with a loop over three names.

```yaml
- name: Onboard engineers on app servers
  hosts: app
  become: true
  tasks:
    - name: Make sure the developers group exists
      ansible.builtin.group:
        name: developers
        state: present

    - name: Create one account per engineer
      ansible.builtin.user:
        name: "{{ item }}"
        shell: /bin/bash
        groups: developers
        append: true
        state: present
      loop:
        - aarav
        - meera
        - kabir
```

*onboard.yml. The user module runs three times per host, once with each name.*

- **name: "{{ item }}":** the quotes are required because the value starts with `{{`, which YAML would otherwise read as the start of a dictionary.
- **append: true:** adds the user to `developers` without removing any other groups they already have.
- **loop:** is indented at the same level as `ansible.builtin.user`, because it belongs to the task, not the module.

```bash
ansible-playbook -i inventory.ini onboard.yml --limit app-01,app-02
```

Against two Ubuntu 24.04 servers where the aarav account already existed, the output looks like this; your host names will differ.

```plaintext
PLAY [Onboard engineers on app servers] ****************************************

TASK [Gathering Facts] *********************************************************
ok: [app-01]
ok: [app-02]

TASK [Make sure the developers group exists] ***********************************
ok: [app-01]
ok: [app-02]

TASK [Create one account per engineer] *****************************************
ok: [app-01] => (item=aarav)
ok: [app-02] => (item=aarav)
changed: [app-01] => (item=meera)
changed: [app-02] => (item=meera)
changed: [app-01] => (item=kabir)
changed: [app-02] => (item=kabir)

PLAY RECAP *********************************************************************
app-01                     : ok=3    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
app-02                     : ok=3    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

Each line ends with `(item=...)`, so you can see exactly which element changed something. Notice the recap says `changed=1` even though two accounts were created on each host. The recap counts tasks, not items. A looped task counts as changed if at least one of its items changed.

---

## 3. How Ansible Runs a Loop

Hosts still run in parallel, up to the `forks` setting, which defaults to 5. Inside one host, the items run one after another, in list order. Before the first item, Ansible templates the loop expression once for that host, so a variable list is resolved before any item runs.

![How one looped task runs on one host, top to bottom. The task starts on a host and the loop list is templated. Ansible takes the next item, for example item equals meera, shown in yellow. A yellow decision asks whether when is true for this item. If no, the item is skipped for this item only. If yes, the module runs and reports ok or changed. Either way the result is saved as one entry per item. A second yellow decision asks whether more items are left. If yes, it goes back to take the next item. If no, the task is finished and the next task begins, shown in black.](../images/ansible-loop/1796032020023-410689383.png)

*The when condition is checked again for every item, and every item leaves a result behind.*

The important detail is that `when` is evaluated per item, not once for the whole task. That is what lets one task create accounts for active engineers and skip the ones who left, which is exactly what Aarav needed.

---

## 4. Looping Over a List of Dictionaries

Real data has more than one field. Aarav moved every engineer into a vars file, one dictionary each, with a name, a shell, an active flag and a public key.

```yaml
engineers:
  - name: aarav
    shell: /bin/bash
    active: true
    pubkey: "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK7aarav aarav@laptop"
  - name: meera
    shell: /bin/bash
    active: true
    pubkey: "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK7meera meera@laptop"
  - name: rohan
    shell: /bin/bash
    active: false
    pubkey: "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK7rohan rohan@laptop"
```

*vars/engineers.yml. The keys shown are shortened placeholders.*

```yaml
- name: Manage engineer access
  hosts: app
  become: true
  vars_files:
    - vars/engineers.yml
  tasks:
    - name: Make sure the developers group exists
      ansible.builtin.group:
        name: developers
        state: present

    - name: Create accounts for active engineers
      ansible.builtin.user:
        name: "{{ item.name }}"
        shell: "{{ item.shell }}"
        groups: developers
        append: true
        state: present
      loop: "{{ engineers }}"
      when: item.active

    - name: Install SSH keys for active engineers
      ansible.posix.authorized_key:
        user: "{{ item.name }}"
        key: "{{ item.pubkey }}"
        state: present
      loop: "{{ engineers }}"
      when: item.active

    - name: Remove accounts of people who left
      ansible.builtin.user:
        name: "{{ item.name }}"
        state: absent
        remove: true
      loop: "{{ engineers }}"
      when: not item.active
```

*access.yml. Each field is read with item.field. authorized_key lives in the ansible.posix collection.*

Now a name and its key always travel together in one dictionary, so Meera can never get Kabir's key by accident. Offboarding is one edit: set `active: false`. Here is the removal task's output on one host:

```plaintext
TASK [Remove accounts of people who left] **************************************
skipping: [app-01] => (item={'name': 'aarav', 'shell': '/bin/bash', 'active': True, 'pubkey': 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK7aarav aarav@laptop'})
skipping: [app-01] => (item={'name': 'meera', 'shell': '/bin/bash', 'active': True, 'pubkey': 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK7meera meera@laptop'})
changed: [app-01] => (item={'name': 'rohan', 'shell': '/bin/bash', 'active': False, 'pubkey': 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK7rohan rohan@laptop'})
```

It works, but the whole dictionary is printed for every item. With real 600 character keys this gets hard to read fast. The `label` option of `loop_control` fixes that, and it is the next topic.

---

## 5. Dictionaries, Nested Lists and Ranges

`loop` needs a list. When your data is shaped differently, a Jinja2 filter turns it into one. This table covers the shapes you will meet most often.

| Your data | Write this | What item holds |
|---|---|---|
| A short fixed list | loop: [git, curl] | Each string |
| A list variable | loop: "{{ engineers }}" | Each element, for example item.name |
| A dictionary | loop: "{{ sysctl_tuning \| dict2items }}" | item.key and item.value |
| A list of lists | loop: "{{ nested \| flatten(levels=1) }}" | Each inner element |
| A number range | loop: "{{ range(1, 4) \| list }}" | 1, then 2, then 3 |
| Files on the control node | loop: "{{ query('fileglob', 'files/*.conf') }}" | Each matching path |
| Every pair from two lists | loop: "{{ users \| product(dbs) \| list }}" | item.0 and item.1 |

The dictionary case is the one Aarav used next, for kernel settings. A dictionary is a natural way to store them, and `dict2items` turns it into a list of key and value pairs.

```yaml
- name: Base setup for app servers
  hosts: app
  become: true
  vars:
    base_packages:
      - git
      - curl
      - jq
      - htop
    sysctl_tuning:
      net.core.somaxconn: 4096
      vm.swappiness: 10
      fs.file-max: 2097152
  tasks:
    - name: Install base tools in one apt transaction
      ansible.builtin.apt:
        name: "{{ base_packages }}"
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Apply kernel settings
      ansible.posix.sysctl:
        name: "{{ item.key }}"
        value: "{{ item.value }}"
        state: present
        sysctl_set: true
      loop: "{{ sysctl_tuning | dict2items }}"
```

*tuning.yml. Packages go to apt as one list. Kernel settings use a loop over dict2items.*

```plaintext
TASK [Apply kernel settings] ***************************************************
changed: [app-01] => (item={'key': 'net.core.somaxconn', 'value': 4096})
changed: [app-01] => (item={'key': 'vm.swappiness', 'value': 10})
ok: [app-01] => (item={'key': 'fs.file-max', 'value': 2097152})
```

> **Note**
> 
> Look closely at the apt task. It has no loop at all. Package modules like `apt` and `dnf` accept a list in `name` and install everything in one transaction. Looping over them calls the package manager once per item, which is slower and was a big part of Aarav's 11 minute run.

---

## 6. register With loop: The results List

When you add `register` to a looped task, the variable does not hold one result. It holds a `results` list with one entry per item, and each entry remembers its own `item`.

![How register works with a loop, in two rows. First row, left to right: a loop task runs systemctl is-active per service, then register svc stores everything in one variable, shown in yellow, then svc.results holds one entry per item, also yellow. Second row: each entry holds item, rc and stdout. The next task loops over svc.results. And it acts per result, reporting only the broken ones, shown in black.](../images/ansible-loop/1796032021391-118330611.png)

*One registered variable, one results entry per item, and a second loop to act on them.*

```yaml
- name: Check app services
  hosts: app
  become: true
  tasks:
    - name: Ask systemd about each service
      ansible.builtin.command: systemctl is-active {{ item }}
      loop:
        - nginx
        - payment-api
        - node_exporter
      register: svc
      changed_when: false
      failed_when: false

    - name: Show services that are not active
      ansible.builtin.debug:
        msg: "{{ item.item }} is {{ item.stdout }}"
      loop: "{{ svc.results }}"
      loop_control:
        label: "{{ item.item }}"
      when: item.rc != 0
```

*services.yml. systemctl is-active exits non zero for a stopped service, so failed_when: false keeps the play going.*

On one server where payment-api had crashed, the second task prints this:

```plaintext
TASK [Show services that are not active] ***************************************
skipping: [app-01] => (item=nginx)
ok: [app-01] => (item=payment-api) => {
    "msg": "payment-api is inactive"
}
skipping: [app-01] => (item=node_exporter)
```

- **svc.results:** the list to loop over. `svc` on its own is a wrapper and is not what you want.
- **item.item:** inside the second loop, `item` is a result entry, and its `item` field is the original service name.
- **item.rc and item.stdout:** the same fields a single `command` result would have, just one set per element.

> 💡 **The mental model**
> 
> A loop is not a new kind of task. It is the same task run several times, and everything that normally happens once, such as `when`, `register` and the changed status, now happens once per item. When something looks strange in a loop, ask what is per item and what is per task.

---

## 7. Common Myths

**✅ Pros**

- Reality: loop works on almost every module, but package modules should get the list directly in name.
- Reality: when is checked per item, so one task can act on some elements and skip others.
- Reality: hosts still run in parallel; only the items inside one host run in order.
- Reality: with_items still works, but loop is the documented default for new playbooks.

**❌ Cons**

- Myth: every list in a playbook should be fed to loop, including package lists.
- Myth: when on a looped task decides once whether the whole loop runs.
- Myth: a loop makes Ansible handle one host at a time.
- Myth: with_items has been removed, so old playbooks are broken.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looping over apt or dnf one package at a time | One package manager call per item, much slower runs | Pass the whole list to name |
| Writing loop: {{ engineers }} without quotes | YAML reads the braces as a dictionary and fails to parse | Quote it: loop: "{{ engineers }}" |
| Looping over a dictionary directly | Error: loop requires a list | Use dict2items first |
| Reading svc.stdout after a looped register | The field does not exist, the task fails | Loop over svc.results and read item.stdout |
| Putting loop on a block | Ansible rejects loop as a block keyword | Move the tasks to a file and use include_tasks with loop |
| Expecting loop to flatten nested lists | item is a whole inner list, not one value | Use flatten(levels=1) on the list |

---

## 9. Interview Questions on This Topic

Loops come up in almost every Ansible round, usually right after variables and conditionals.

| Question | What a strong answer includes |
|---|---|
| How do you repeat a task in Ansible? | loop at the task level, item as the variable, list from YAML or a variable |
| How do you loop over a dictionary? | dict2items filter, then item.key and item.value |
| What does register hold with a loop? | A results list, one entry per item, each with its own item field |
| How do when and loop interact? | when is evaluated per item, skipped items show as skipping |
| Why not loop over the apt module? | apt takes a list in name and installs in one transaction, faster and cleaner |
| Can you loop a block? | No, use include_tasks with loop to repeat a group of tasks |

#### A weak answer and a strong one

> loop is used to run a task many times. You write loop and give it items.

> loop runs one task once per element of a list and exposes the element as item. For dictionaries I use dict2items, and for nested data flatten or subelements. when is checked per item, and register gives me a results list I can loop over in the next task. I avoid looping package modules because apt takes the whole list in one transaction. In my last role I replaced 46 copy pasted user tasks with three looped tasks driven by a vars file, which also made offboarding a one line change.

The second answer shows the candidate knows the per item behaviour, the data shaping filters and a real performance trap, and it ends with a concrete story the interviewer can dig into.

---

## 10. Aarav's Playbook, Done Properly

Here is how Aarav rebuilt onboarding in one afternoon.

1. **Move the data out:** every engineer became one dictionary in `vars/engineers.yml` with name, shell, active and pubkey.
2. **Replace 46 tasks with 3:** create accounts, install keys and remove leavers, each a single task looping over `engineers` with a `when` on `item.active`.
3. **Stop looping packages:** seven package tasks became one apt task with a list in `name`.
4. **Use dict2items for settings:** kernel tuning moved into a dictionary and one looped sysctl task.
5. **Check before applying:** run with `--check --diff` on two servers, then on the full fleet.
6. **Verify:** a looped `systemctl is-active` check with `register` reports only broken services.

The playbook dropped from about 520 lines to about 70. A full run across 40 servers went from 11 minutes to just under 4, mostly from the single apt transaction. Rohan's account disappeared from every server the moment Aarav set `active: false` and ran the play. The next Monday, onboarding a new engineer was a five line pull request to the vars file that anyone on the team could review.

---

## 11. Try This Today

You only need Ansible on a laptop, WSL or a free tier VM. This lab runs on localhost and only touches `/tmp`.

```yaml
- name: Loop lab on localhost
  hosts: localhost
  connection: local
  gather_facts: false
  vars:
    teams:
      payments: 3
      search: 2
  tasks:
    - name: Create a folder per team
      ansible.builtin.file:
        path: "/tmp/loop-lab/{{ item.key }}"
        state: directory
        mode: "0755"
      loop: "{{ teams | dict2items }}"

    - name: List files in each folder
      ansible.builtin.command: ls -1 /tmp/loop-lab/{{ item }}
      loop: "{{ teams.keys() | list }}"
      register: listing
      changed_when: false

    - name: Print what register collected
      ansible.builtin.debug:
        msg: "{{ item.item }} has {{ item.stdout_lines | length }} files"
      loop: "{{ listing.results }}"
```

*lab.yml. Run it with ansible-playbook lab.yml.*

- **Step 1:** run it twice and confirm the first task says changed the first time and ok the second time.
- **Step 2:** add a team called `infra` to `teams` and run again. Only the new folder should change.
- **Step 3:** add `when: item.value > 2` to the first task and watch which items show as skipping.
- **Step 4:** add `ansible.builtin.debug: var=listing` and read the shape of the results list yourself.

---

## 12. Key Takeaways

- `loop` runs one task once per list element, and the element is available as `item`.
- `when`, `register` and the changed status all work per item inside a loop.
- Use `dict2items`, `flatten`, `range` and `product` to turn your data into the list that loop needs.
- A looped `register` gives you a `results` list; loop over it and read `item.item` for the original element.
- Do not loop package modules; give apt or dnf the whole list in `name`.
- Next up is **loop_control**, which shows how to print clean labels instead of whole dictionaries, rename item for nested loops and pause between items.
