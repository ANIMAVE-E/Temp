# with_items (Concept)

*Ansible › Conditionals & Loops*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-with-items-concept

Advik joined the platform team of an insurance company in Chennai and inherited an Ansible repository first written in 2018. It had 31 roles managing 220 servers for the policy and claims systems. The new team lead asked for one quick cleanup: replace every `with_items` with `loop`, because loop was "the modern way". Advik ran a find and replace across 140 tasks in about 25 minutes. The syntax check in CI passed, and the change was merged on a Thursday evening.

At 11 AM on Friday the base role ran across all 220 servers and the admin accounts task failed on every one of them. The task had looped over two list variables, `admins` and `developers`. With `with_items` it had created three accounts. With `loop`, `item` was suddenly a whole list instead of a name. The rollback took 40 minutes, and nobody new could get onto the servers in that time. The two keywords looked identical, but they were not. This topic is about the one small difference that caught Advik, and how to read and migrate `with_items` without surprises.

![Map of this topic. A black header node says with_items (Concept) and points to six parts. What with_items is, the older loop keyword. Side by side, with_items and loop. Under the hood, the items lookup plugin. The flattening trap, lists inside lists. Migrating safely, every with_ keyword mapped to loop. And interview questions, what they really ask.](../images/ansible-with-items-concept/1796032401424-45798436.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What with_items Is

> 💡 **In one line**
> 
> `with_items` is the older way to repeat a task over a list; it works like `loop`, exposes each element as `item`, but quietly flattens nested lists by one level before looping.

Before Ansible 2.5, every loop in a playbook was written with a `with_` keyword. `with_items` was by far the most common, and you will still find it in older roles, Ansible Galaxy content, blog posts and Stack Overflow answers. The `loop` keyword you learned two topics ago was added later to give one simple, consistent way to loop.

`with_items` has not been deprecated. The Ansible documentation says the `with_` syntax remains valid, and current ansible-core runs it without any warning. So this is not a topic about broken code. It is about reading older code correctly and changing it safely.

---

## 2. with_items and loop, Side by Side

Here is a typical task from Advik's old repository, followed by the same task written with `loop`. For a flat list of plain values they behave exactly the same.

```yaml
- name: Legacy app setup
  hosts: app
  become: true
  tasks:
    - name: Create app directories
      file:
        path: "{{ item }}"
        state: directory
        owner: app
        mode: "0755"
      with_items:
        - /opt/policy-api
        - /opt/policy-api/logs
        - /var/lib/policy-api

    - name: Create app directories, loop version
      ansible.builtin.file:
        path: "{{ item }}"
        state: directory
        owner: app
        mode: "0755"
      loop:
        - /opt/policy-api
        - /opt/policy-api/logs
        - /var/lib/policy-api
```

*old.yml. Both tasks create the same three directories. The first also shows the old short module name.*

On an Ubuntu 24.04 app server, the first run prints the same item lines for both tasks; your host names will differ.

```plaintext
TASK [Create app directories] **************************************************
changed: [app-01] => (item=/opt/policy-api)
changed: [app-01] => (item=/opt/policy-api/logs)
changed: [app-01] => (item=/var/lib/policy-api)

TASK [Create app directories, loop version] ************************************
ok: [app-01] => (item=/opt/policy-api)
ok: [app-01] => (item=/opt/policy-api/logs)
ok: [app-01] => (item=/var/lib/policy-api)
```

The second task reports `ok` because the first one already created the directories. Everything else carries over too: `when` is evaluated per item, `register` gives a `results` list, and `loop_control` with `label`, `loop_var` and `pause` works on `with_items` tasks as well.

---

## 3. Under the Hood: The items Lookup

Every `with_` keyword is a shortcut for a **lookup plugin**. `with_items` calls the `items` lookup, `with_dict` calls the `dict` lookup, `with_fileglob` calls `fileglob`, and so on. Lookups run on the control node and return a list, which Ansible then loops over. You can read the plugin's own documentation with `ansible-doc -t lookup items`.

![Two paths that end in the same place. Left path: with_items value in an older task goes to the items lookup plugin, which runs on the control node, shown in yellow, then the value is flattened one level so inner lists are merged, also yellow. Right path: loop value in a newer task goes to a white box saying no lookup is involved and the list is used exactly as given. Both paths end in a black box: each element becomes item and the task runs once per element.](../images/ansible-with-items-concept/1796032402493-612717555.png)

*with_items goes through a lookup that flattens. loop takes the list exactly as you wrote it.*

The `items` lookup does one extra thing on the way: it flattens the list by one level. If an element of the list is itself a list, its elements are pulled up into the main list. `loop` skips the lookup entirely, so it never flattens anything unless you ask it to.

---

## 4. The Flattening Trap

This is the pattern that broke Advik's Friday. Two list variables are listed under `with_items`, which was a common way to combine lists in older playbooks.

```yaml
- name: Admin accounts
  hosts: all
  become: true
  vars:
    admins:
      - advik
      - nisha
    developers:
      - farhan
  tasks:
    - name: Create accounts, old style
      ansible.builtin.user:
        name: "{{ item }}"
        groups: sudo
        append: true
      with_items:
        - "{{ admins }}"
        - "{{ developers }}"

    - name: Create accounts, safe loop version
      ansible.builtin.user:
        name: "{{ item }}"
        groups: sudo
        append: true
      loop: "{{ [admins, developers] | flatten(levels=1) }}"
```

*trap.yml. The old task gets three names. A plain rename to loop would get two lists.*

To see the difference without touching any server, run the same data through `debug` on localhost. With ansible-core 2.21 the output looks like this:

```plaintext
TASK [Old style with two lists] ************************************************
ok: [localhost] => (item=advik) => {
    "msg": "advik"
}
ok: [localhost] => (item=nisha) => {
    "msg": "nisha"
}
ok: [localhost] => (item=farhan) => {
    "msg": "farhan"
}

TASK [Same data with loop] *****************************************************
ok: [localhost] => (item=['advik', 'nisha']) => {
    "msg": [
        "advik",
        "nisha"
    ]
}
ok: [localhost] => (item=['farhan']) => {
    "msg": [
        "farhan"
    ]
}
```

`with_items` ran three times with one name each. `loop` ran twice, and each `item` was a list. Passing a list where the user module expects one name is exactly why Advik's task failed. The fix is the `flatten(levels=1)` filter, which reproduces the old behaviour on purpose.

> **Note**
> 
> Flattening is only one level deep. `with_items` on `[[a, [b]], c]` gives `a`, `[b]` and `c`. That is why the safe translation is `flatten(levels=1)`, not plain `flatten`, which would flatten every level.

---

## 5. Every with_ Keyword Mapped to loop

Older roles use more than `with_items`. This table shows the common ones and their `loop` equivalents.

| Old keyword | loop equivalent | Note |
|---|---|---|
| with_items | loop: "{{ things \| flatten(levels=1) }}" | Plain loop is enough for a flat list |
| with_list | loop: "{{ things }}" | No flattening, closest to plain loop |
| with_dict | loop: "{{ ports \| dict2items }}" | item.key and item.value in both |
| with_indexed_items | loop with loop_control index_var: idx | Old style gave item.0 index, item.1 value |
| with_nested | loop: "{{ users \| product(dbs) \| list }}" | item.0 and item.1 in both |
| with_together | loop: "{{ names \| zip(ports) \| list }}" | Pairs elements by position |
| with_subelements | loop: "{{ users \| subelements('keys') }}" | Parent in item.0, child in item.1 |
| with_sequence | loop: "{{ range(1, 6) \| list }}" | range end is exclusive |
| with_fileglob | loop: "{{ query('fileglob', 'files/*.conf') }}" | query returns a list, lookup a string |

> 💡 **The mental model**
> 
> Think of `with_items` as `loop` plus an invisible `flatten(levels=1)`. Every surprise during migration comes from that hidden step. If a value has no lists inside it, the two keywords are the same; if it does, make the flattening visible.

---

## 6. Myths About with_items

**✅ Pros**

- Reality: with_items is still supported and runs without warnings in current ansible-core.
- Reality: for a flat list of values, with_items and loop give identical results.
- Reality: a find and replace is safe only after checking for lists inside the value.
- Reality: loop_control, when and register all work with with_items too.

**❌ Cons**

- Myth: with_items is deprecated and will break in the next release.
- Myth: with_items and loop are completely different features.
- Myth: with_items can always be renamed to loop with no other change.
- Myth: options like label only exist for the new loop keyword.

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Blind find and replace to loop | item becomes a list where values were nested | Check each value; add flatten(levels=1) where needed |
| Writing with_items: admins with no braces | Loops once over the literal string admins | Always write "{{ admins }}" |
| Trusting the syntax check alone | Syntax passes, the run fails on real data | Run --check --diff on a staging group first |
| Using plain flatten when migrating | Deeper lists also get flattened, changing data | Use flatten(levels=1) to match exactly |
| Rewriting every old task at once | One huge risky change across all roles | Migrate role by role, or leave working code alone |

The bare variable mistake is sneaky. Very old Ansible versions treated `with_items: admins` as the variable. Current versions treat it as a plain string, so the task runs once with `item` set to the word `admins`, and no error appears.

---

## 8. Interview Questions on This Topic

This comes up when an interviewer wants to know whether you have maintained real, older Ansible code and not only written new playbooks.

| Question | What a strong answer includes |
|---|---|
| What is the difference between with_items and loop? | with_items uses the items lookup and flattens one level; loop does not |
| Is with_items deprecated? | No, still supported; loop is recommended for new code |
| How do you migrate with_items safely? | Check for nested lists, use flatten(levels=1), test on staging |
| What replaces with_dict? | loop with dict2items, then item.key and item.value |
| What replaces with_nested? | loop with the product filter, then item.0 and item.1 |
| Does loop_control work with with_items? | Yes, label, loop_var, index_var and pause all apply |

#### A weak answer and a strong one

> with_items is the old version of loop. They are the same, you can just replace one with the other.

> with_items is the older loop keyword. It is backed by the items lookup, which flattens the list by one level, while loop takes the list exactly as written. For flat lists they behave the same. When I migrate, I look for values that contain lists, translate those to loop with flatten(levels=1), and test on a staging group with check and diff. In one migration a plain rename turned item into a list in an accounts task, so I now treat that check as mandatory.

The strong answer names the real difference, explains why it exists, gives a safe process and backs it with experience.

---

## 9. How Advik Redid the Migration

After the rollback, Advik planned the change properly. The first step was to find every old style loop in the repository.

```bash
grep -rn --include='*.yml' 'with_' roles/ | wc -l
grep -rn --include='*.yml' -A3 'with_items:$' roles/users/
```

*The first command counts old style loops. The second shows the lines under each block style with_items.*

```plaintext
152
roles/users/tasks/main.yml:14:      with_items:
roles/users/tasks/main.yml-15-        - "{{ admins }}"
roles/users/tasks/main.yml-16-        - "{{ developers }}"
roles/users/tasks/main.yml-17-
```

In grep output a colon after the line number marks a matching line and a dash marks a context line. A list entry that holds a whole variable, like `"{{ admins }}"`, is the warning sign that flattening matters.

![Decision flow for migrating one task, top to bottom. Start with a with_items task found in an old role. A yellow decision asks whether there are lists inside the value. If no, rename to loop and nothing else changes. If yes, use loop plus flatten with levels equal to 1, shown in yellow. Both paths lead to testing on staging with check and diff, then a real run. The final black box is merge, with the same items and the same results.](../images/ansible-with-items-concept/1796032403278-942871856.png)

*One question decides whether a rename is enough.*

1. **Inventory the work:** 152 `with_` lines, 140 of them `with_items`.
2. **Sort them:** 131 flat lists, 9 values that combined list variables.
3. **Rename the flat ones:** plain `loop`, one role per pull request.
4. **Translate the nested ones:** `loop` with `flatten(levels=1)`, reviewed line by line.
5. **Test on staging:** five staging servers with `--check --diff`, then a real run.
6. **Roll out:** production in two batches, with the item lines compared against the old run.

This time the base role ran across all 220 servers with zero failures, and the item lines matched the previous week's run exactly. The migration took two days instead of 25 minutes, and nobody had to roll anything back.

---

## 10. Try This Today

This lab only uses `debug` on localhost, so it changes nothing. Any machine with Ansible installed, WSL or a free tier VM is enough.

```yaml
- name: with_items lab
  hosts: localhost
  connection: local
  gather_facts: false
  vars:
    admins:
      - advik
      - nisha
    developers:
      - farhan
    ports:
      http: 80
      https: 443
  tasks:
    - name: Old style with two lists
      ansible.builtin.debug:
        msg: "{{ item }}"
      with_items:
        - "{{ admins }}"
        - "{{ developers }}"

    - name: Same data with loop
      ansible.builtin.debug:
        msg: "{{ item }}"
      loop:
        - "{{ admins }}"
        - "{{ developers }}"

    - name: Old with_dict
      ansible.builtin.debug:
        msg: "{{ item.key }} uses port {{ item.value }}"
      with_dict: "{{ ports }}"
```

*lab.yml. Run it with ansible-playbook lab.yml.*

- **Step 1:** run it and count the item lines in the first two tasks: three, then two.
- **Step 2:** change the second task to `loop: "{{ [admins, developers] | flatten(levels=1) }}"` and confirm it now matches the first.
- **Step 3:** rewrite the third task with `loop` and `dict2items` and check the output is identical.
- **Step 4:** change the first task to `with_items: admins` without braces and see the single item it prints.

---

## 11. Key Takeaways

- `with_items` is the older loop keyword; it still works and is not deprecated.
- It runs through the `items` lookup, which flattens the list by one level; `loop` never flattens on its own.
- For flat lists the two are identical; for nested values, translate to `loop` with `flatten(levels=1)`.
- Every `with_` keyword has a `loop` equivalent built from filters such as `dict2items`, `product` and `zip`.
- Migrate role by role and test on staging; a passing syntax check does not prove the data is the same.
- Next up is **until**, which repeats a single task until a condition becomes true, perfect for waiting on services and health checks.
