# debug

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-debug

Advik was a DevOps engineer at an online learning company in Pune. The main web app ran on 12 Linux servers: eight in the Pune data centre and four in a Mumbai one. Every Tuesday evening a release went out through an Ansible playbook that rendered the app config from a template and restarted the service. It had worked for months.

One Tuesday at 7:05 PM, five minutes after the release, the support channel lit up. Students on a live maths class were being logged out again and again. Eight servers were fine. Four were throwing *Redis connection refused* errors. Advik and a teammate opened the template, the role defaults, the vars files and the inventory, and read them line by line for 75 minutes. About 3,000 students lost their session at least once. The cause was one missing letter, and Ansible could have shown it in under a minute if anyone had asked it to.

The tool they should have reached for first is the smallest module in Ansible: `debug`. This lesson covers it properly.

![Map of this topic. A black header node reads debug and points to six parts. What debug does: prints values mid run. Quiet by default: the verbosity option. var or msg: raw value or a sentence. Advik's broken release: one typo, four servers. Registered results: stdout, rc and nested keys. Interview questions: what they really ask.](../images/ansible-debug/1796032238378-341061887.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the debug Module Does

> 💡 **In one line**
> 
> The `ansible.builtin.debug` module prints a variable or a message into the playbook output for each host while the play runs, without connecting to or changing anything on the target.

Most modules do real work on a server: install a package, copy a file, restart a service. `debug` does none of that. It is an action plugin that runs on the control node, looks at the variables Ansible already holds for each host, and prints what you ask for. That is why it is fast, why it is safe to run against production, and why it always reports `ok` and never `changed`.

It has only three options, and you will use all three.

| Option | What it takes | Default |
|---|---|---|
| var | A variable name or expression, written without curly braces | None |
| msg | A string or a list, with Jinja2 like {{ name }} inside | "Hello world!" |
| verbosity | A number. The task only prints when the run uses at least that many -v flags | 0, always prints |

`var` and `msg` cannot be used together in one task. Pick one per task, and add more tasks if you need both.

---

## 2. var or msg: Two Ways to Print

Here is the check Advik should have run. The inventory has a `pune` group with web01 to web08 and a `mumbai` group with web09 to web12, both inside `app_servers`.

```yaml
- name: Check what each server will use
  hosts: app_servers
  gather_facts: false
  tasks:
    - name: Show the Redis host
      ansible.builtin.debug:
        var: redis_host

    - name: Show a readable summary
      ansible.builtin.debug:
        msg: "{{ inventory_hostname }} will use {{ redis_host }}:{{ redis_port }}"
```

*check.yml. `gather_facts: false` keeps the run fast because these tasks only need inventory variables.*

```bash
ansible-playbook -i inventory.ini check.yml --limit web07:web08:web09:web10
```

This output is from ansible-core 2.21; the asterisk lines are shortened here. With all 12 hosts you would see 12 lines per task.

```plaintext
TASK [Show the Redis host] *****************************
ok: [web07] => {
    "redis_host": "redis.pune.internal"
}
ok: [web08] => {
    "redis_host": "redis.pune.internal"
}
ok: [web09] => {
    "redis_host": "redis.mum.internl"
}
ok: [web10] => {
    "redis_host": "redis.mum.internl"
}

TASK [Show a readable summary] *************************
ok: [web07] => {
    "msg": "web07 will use redis.pune.internal:6379"
}
ok: [web08] => {
    "msg": "web08 will use redis.pune.internal:6379"
}
ok: [web09] => {
    "msg": "web09 will use redis.mum.internl:6379"
}
ok: [web10] => {
    "msg": "web10 will use redis.mum.internl:6379"
}
```

There it is: `internl` instead of `internal`, only on the Mumbai servers. Notice the difference between the two styles.

- **var:** prints the variable under its own name, keeping its full structure. Best for checking one value or a whole dictionary.
- **msg:** prints whatever text you build. Best for a sentence that mixes several values, like a summary line per host.

> **Note**
> 
> Write `var: redis_host`, not `var: "{{ redis_host }}"`. The var option already treats its value as a variable name. With braces, Ansible first renders the value and then tries to look up a variable called `redis.pune.internal`, which gives you a confusing error.

---

## 3. Printing Registered Results and Nested Values

The most common use of `debug` is looking inside a registered result. Print only the part you need instead of the whole thing.

```yaml
- name: Read the deployed version
  ansible.builtin.command: cat /opt/learnapp/VERSION
  register: app_version
  changed_when: false

- name: Print only the output
  ansible.builtin.debug:
    var: app_version.stdout

- name: Print several values together
  ansible.builtin.debug:
    msg:
      - "Version: {{ app_version.stdout }}"
      - "Return code: {{ app_version.rc }}"
      - "Redis: {{ redis_host }}"
```

*A list under msg prints as a neat list, one line per item.*

Against web09 the output looks like this; your version string will differ.

```plaintext
TASK [Print only the output] ***************************
ok: [web09] => {
    "app_version.stdout": "2026.11.4"
}

TASK [Print several values together] *******************
ok: [web09] => {
    "msg": [
        "Version: 2026.11.4",
        "Return code: 0",
        "Redis: redis.mum.internl"
    ]
}
```

Dot notation and bracket notation both work inside var and msg: `app_version.stdout_lines[0]`, `ansible_facts['default_ipv4']['address']` or `hostvars['web01']['redis_host']`. Two filters are handy while debugging.

- **type_debug:** `{{ app_port | type_debug }}` prints `str` or `int`. Many "the condition never matches" bugs are a number stored as a string.
- **to_nice_json:** formats a dictionary, but inside msg the newlines show up as `\n`. Using `var` on the dictionary itself is easier to read.

---

## 4. Keeping Output Quiet With verbosity

A playbook full of debug tasks is noisy, and nobody reads a wall of output during a normal release. The `verbosity` option solves this. A task with `verbosity: 1` is skipped unless the run uses `-v` or more.

![Decision flow for a debug task, top to bottom. The play reaches a debug task on every targeted host. A yellow check asks whether the run verbosity is high enough, comparing the -v count with the task level. If no, a grey node says skipping, nothing printed. If yes, Ansible templates var or msg with that host's variables. The black final node shows ok, host, value, and notes that changed is always false.](../images/ansible-debug/1796032239056-772696270.png)

*Each host makes this check on its own, using its own variables.*

```yaml
- name: Show final app settings
  ansible.builtin.debug:
    var: app_settings
    verbosity: 1
```

*Safe to leave in the playbook forever. Normal runs stay clean.*

```bash
ansible-playbook -i inventory.ini deploy.yml --limit web09
ansible-playbook -i inventory.ini deploy.yml --limit web09 -v
```

```plaintext
TASK [Show final app settings] *************************
skipping: [web09]

TASK [Show final app settings] *************************
ok: [web09] => {
    "app_settings": {
        "redis_host": "redis.mum.internl",
        "redis_port": 6379,
        "workers": 4
    }
}
```

*The first block is the plain run. The second is the same task with -v.*

| Flag | Verbosity level | debug tasks that print |
|---|---|---|
| none | 0 | Tasks with no verbosity or verbosity: 0 |
| -v | 1 | Also verbosity: 1 |
| -vv | 2 | Also verbosity: 2 |
| -vvv | 3 | Also verbosity: 3, plus SSH connection details from Ansible itself |

---

## 5. debug Compared With Other Troubleshooting Tools

`debug` is the first tool, not the only one. Knowing the neighbours helps you pick the fastest one.

| Tool | What it shows | Use it when |
|---|---|---|
| debug module | Any variable or message, per host, at that point in the play | You want to see a value mid run |
| ansible-inventory --host web09 | Inventory and group_vars values for one host, without running a play | You suspect a group or host variable |
| ansible app_servers -m ansible.builtin.debug -a "var=redis_host" | The same as the debug task, ad hoc, no playbook needed | A quick check across many hosts |
| -v to -vvvv | Full module results and connection details | A task fails and you need its whole result |
| ansible.builtin.assert | Fails the play when a condition is false | You want a guard, not just a printout |
| debugger: on_failed | An interactive prompt when a task fails | You need to inspect and retry a failing task by hand |

```bash
ansible-inventory -i inventory.ini --host web09
```

```plaintext
{
    "redis_host": "redis.mum.internl",
    "redis_port": 6379
}
```

`ansible-inventory` merges group_vars and host_vars the same way a play does, so it tells you which value a host gets before you run anything. It does not show play vars, role defaults or registered values. For those, a debug task inside the play is the answer.

---

## 6. Advik's Release, Replayed Properly

Here is how the same Tuesday evening goes once Advik reaches for `debug` first.

![Troubleshooting flow in two rows. First row: the symptom, 4 of 12 servers fail. Then a yellow step, debug var redis_host on all 12 hosts. Then a yellow step, odd value spotted, redis.mum.internl. Second row: ansible-inventory --host shows the value comes from the mumbai group. The black final step: fix the group_vars file, rerun, 12 servers green.](../images/ansible-debug/1796032239688-388953082.png)

*From symptom to fix in a few minutes, without reading every file.*

1. **Notice the pattern:** only web09 to web12 fail, and they are exactly the `mumbai` group.
2. **Print the value every host gets:** `ansible app_servers -i inventory.ini -m ansible.builtin.debug -a "var=redis_host"`.
3. **Spot the odd one:** the four Mumbai servers show `redis.mum.internl`.
4. **Find the source:** `ansible-inventory -i inventory.ini --host web09` confirms it, and `group_vars/mumbai.yml` holds the typo.
5. **Fix and rerun:** correct the file, run the playbook again, and all 12 servers reconnect to Redis.
6. **Leave a guard behind:** keep a `verbosity: 1` debug of the final settings, and add an `assert` that the Redis host ends in `.internal`.

```yaml
- name: Stop the release if the Redis host looks wrong
  ansible.builtin.assert:
    that:
      - redis_host is match('^redis\\.[a-z]+\\.internal$')
    fail_msg: "Bad redis_host on {{ inventory_hostname }}: {{ redis_host }}"
    success_msg: "Redis host looks fine"
```

*debug shows a problem to a human. assert stops the play before a human has to notice.*

> 💡 **What changed**
> 
> The playbook, servers and typo were the same. What changed was the first question. Instead of reading files and guessing what Ansible would compute, Advik asked Ansible to print what it had actually computed for each host. Debugging Ansible starts with seeing the real values.

---

## 7. Common Myths

**✅ Pros**

- Reality: debug runs on the control node and never changes the target, so it is safe in production.
- Reality: with verbosity set, debug tasks can stay in a playbook and print only when asked.
- Reality: debug prints per host, so one run across 12 servers shows exactly which ones differ.
- Reality: registered results, facts and hostvars are all just variables that debug can print.

**❌ Cons**

- Myth: debug tasks are risky to run against live servers.
- Myth: every debug task must be deleted before a playbook goes to Git.
- Myth: debug shows one value for the whole play.
- Myth: you need -vvvv to see what a module returned.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting braces inside var | Ansible looks up a variable named after the value and errors | Write var: redis_host with no braces |
| Using var and msg in one task | The task fails because they cannot be combined | Split into two debug tasks |
| Printing a whole registered result every time | Pages of output hide the one field you need | Print app_version.stdout or app_version.rc |
| Leaving loud debug tasks in releases | Normal runs become hard to read | Add verbosity: 1 and run with -v when needed |
| Printing secrets from Vault | Passwords end up in CI logs | Never debug secret variables; use no_log on tasks that handle them |
| Using debug as a check | The play prints a bad value and carries on | Use assert or fail for real guards |

---

## 9. Interview Questions on This Topic

debug comes up when interviewers ask how you troubleshoot a playbook, which is almost every Ansible interview.

| Question | What a strong answer includes |
|---|---|
| What are the options of the debug module? | var, msg and verbosity, and that var and msg cannot be combined |
| Difference between var and msg? | var prints a variable by name with its structure; msg prints a templated string or list |
| Does debug change the target? | No, it is an action plugin on the control node and always reports ok |
| How do you keep debug output out of normal runs? | verbosity: 1 or 2, then run with -v or -vv |
| A playbook works on some hosts and not others. First step? | Print the suspect variable for all hosts with debug, then trace its source with ansible-inventory --host |

#### A weak answer and a strong one

> I use the debug module to print messages when something goes wrong.

> debug prints a variable with var or a templated message with msg, per host, without touching the server. When 4 of 12 servers failed after a release, I ran debug on redis_host across all hosts, saw a typo only in the mumbai group, confirmed it with ansible-inventory --host and fixed group_vars. I keep useful debug tasks with verbosity: 1 and use assert when a bad value must stop the play.

The strong answer names the options, shows the per host idea, connects debug to assert and gives a real incident with numbers.

---

## 10. Try This Today

You need only a laptop with Python. This takes about 15 minutes and touches no real server.

- **Install:** `python3 -m pip install --user ansible-core`, or use WSL or a free tier Ubuntu instance.
- **Build an inventory:** a `pune` group with web01 and web02, a `mumbai` group with web03, all with `ansible_connection=local`.
- **Add group_vars:** a `redis_host` in `group_vars/all.yml` and a different one in `group_vars/mumbai.yml`.
- **Print it:** run the check.yml playbook from section 2 and confirm web03 shows a different value.
- **Go quiet:** add `verbosity: 1` to one task, run once without and once with `-v`, and compare.

---

## 11. Key Takeaways

- debug prints a variable or message per host and never changes the target.
- Use var for one value with its structure and msg for a readable sentence or list.
- Write var without curly braces; msg needs them.
- verbosity lets debug tasks stay in a playbook and print only with -v or more.
- Pair debug with ansible-inventory --host to find where a value comes from, and with assert to stop bad values.
- Next up is **setup**, which shows how Ansible gathers facts about each server and how to collect only the facts you need.
