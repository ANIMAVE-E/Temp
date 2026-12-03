# Debug Module

*Ansible › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-debug-module

Aadhya ran the platform team at an edtech company in Hyderabad that hosts online mock tests for engineering entrance exams. Sixteen app servers carried the exam traffic. Before each release, an Ansible playbook counted the live exam sessions on every server and restarted a server only if it had fewer than 5 students on it. The rule was simple, and for months nobody thought about it.

Then one Sunday at 10:40 AM, during a national mock test, a hotfix release restarted 4 servers that had 38 to 51 students each. 173 students were thrown out of their test for about six minutes, and support got 300 angry messages before lunch. The playbook output showed every task green. Aadhya opened the task that guarded the restart and read it three times. It looked correct. The only way to find the bug was to make Ansible show what it was really comparing, and that is exactly what the debug module is for.

![Map of this topic. A black header node, Debug Module, points to six parts in a dashed box. Top row: what debug is, print values mid run, in yellow; var or msg, expression or sentence; and types and structure, type_debug and full results. Bottom row: hosts and loops, hostvars and item labels, in yellow; Aadhya's exam Sunday, 173 students cut off; and interview questions, what they really ask, in grey.](../images/ansible-debug-module/1796032980416-404648740.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Debug Module Is

> 💡 **In one line**
> 
> ansible.builtin.debug is a module that prints a variable or a message during a playbook run, on every host it targets, without changing anything on those hosts, so you can see the exact values Ansible is working with.

Most Ansible bugs are not broken modules. They are wrong data: a variable from the wrong group, a number that is really a string, a registered result with a different shape than you assumed. Verbose mode shows you what modules returned. The debug module lets you ask a precise question in the middle of the play, such as "what is the value of this one expression on this one host, right now?"

It runs on the control node through an action plugin, so it does not need Python on the target and never reports `changed`. It works the same for Linux and Windows hosts. In troubleshooting it is the tool you reach for most, which is why it gets its own lesson in this module.

---

## 2. var or msg: Pick the Right Option

debug takes one of two options, and they are mutually exclusive. Mixing them up is the most common debug mistake.

![How the debug module handles its two options. A debug task runs on each targeted host and reaches a yellow question: which option? With var, Ansible reads the value as an expression because the braces are implied, and prints name: value while keeping the real type. With msg, Ansible templates the string, so braces are required, and prints msg: text, which is always a string. Both outcomes are black nodes.](../images/ansible-debug-module/1796032981476-463648243.png)

*var is an expression with hidden braces. msg is a string that you template yourself.*

```yaml
- name: Show the raw value
  ansible.builtin.debug:
    var: sessions.stdout

- name: Explain it in a sentence
  ansible.builtin.debug:
    msg: "{{ inventory_hostname }} reports {{ sessions.stdout }} live sessions"
```

*var takes a bare expression. msg takes a string with Jinja2 braces.*

Run against one host, the output looks like this:

```plaintext
TASK [Show the raw value] ******************************************************
ok: [app03] => {
    "sessions.stdout": "12"
}

TASK [Explain it in a sentence] ************************************************
ok: [app03] => {
    "msg": "app03 reports 12 live sessions"
}
```

- **var:** already runs inside Jinja2. Write `var: sessions.stdout`, never `var: "{{ sessions.stdout }}"`. With braces, Ansible evaluates twice and looks up a variable named after the value.
- **msg:** is a plain string. `msg: users` prints the word users. You need `msg: "{{ users }}"` to see the variable.
- **Quotes:** the value of `var` appears in quotes in the output when it is a string. `"12"` in quotes is a text value, not a number. Keep that in mind for the next section.

---

## 3. Seeing Types and Structure

Half of all data bugs are type bugs. The `type_debug` filter prints the Python type of any value, and combined with debug it settles arguments quickly.

```yaml
- name: Show type and length
  ansible.builtin.debug:
    msg: "type={{ sessions.stdout | type_debug }} length={{ sessions.stdout | length }} as_int={{ sessions.stdout | int }}"
```

```plaintext
TASK [Show type and length] ****************************************************
ok: [app03] => {
    "msg": "type=str length=2 as_int=12"
}
```

*Output on ansible-core 2.21. `length` of the string "12" is 2 characters, not twelve.*

#### Dump a whole registered result

When you are not sure which keys a module returns, print the entire registered variable once. On ansible-core 2.21 with a `command` task, it looks like this; your times will differ.

```yaml
- name: Count live exam sessions
  ansible.builtin.command: /opt/exam/bin/session-count
  register: sessions
  changed_when: false

- name: Show the whole result
  ansible.builtin.debug:
    var: sessions
```

```plaintext
ok: [app03] => {
    "sessions": {
        "changed": false,
        "changed_when_result": false,
        "cmd": [
            "/opt/exam/bin/session-count"
        ],
        "delta": "0:00:00.014221",
        "end": "2026-11-29 10:38:12.442190",
        "failed": false,
        "msg": "",
        "rc": 0,
        "start": "2026-11-29 10:38:12.427969",
        "stderr": "",
        "stderr_lines": [],
        "stdout": "12",
        "stdout_lines": [
            "12"
        ]
    }
}
```

Now you can see that `stdout` is one string, `stdout_lines` is a list, and `rc` is a real integer. Pick the key you need and stop guessing.

> **Note**
> 
> An undefined variable does not crash a `var` debug on recent versions. ansible-core 2.21, for example, prints a template error warning and a value like `"<< error 1 - 'redis_host' is undefined >>"`, while the same variable inside `msg` fails the task. Either way, the message names the missing variable.

---

## 4. Debugging Across Hosts and Loops

Variables differ per host, so the question is often "what does this host think?" Three tools help.

```yaml
- name: Which groups is this host in
  ansible.builtin.debug:
    var: group_names

- name: Read another host's variable
  ansible.builtin.debug:
    var: hostvars['app01']['app_port']

- name: Print each user with a short label
  ansible.builtin.debug:
    msg: "{{ item.name }} uses {{ item.shell }}"
  loop: "{{ users }}"
  loop_control:
    label: "{{ item.name }}"
```

*group_names shows group membership, hostvars reads any host's variables, and label keeps loop output short.*

```plaintext
TASK [Print each user with a short label] **************************************
ok: [app03] => (item=riya) => {
    "msg": "riya uses /bin/bash"
}
ok: [app03] => (item=kabir) => {
    "msg": "kabir uses /bin/zsh"
}
```

- **group_names:** a list of every group the current host belongs to. If a host is missing a group, its group_vars never load.
- **hostvars:** a dictionary of all hosts and their variables, so a task on app03 can check what app01 has.
- **--limit:** run debug against one suspicious host first, then widen. Sixteen identical blocks of output hide the one odd value.

---

## 5. Keeping Debug Tasks Without the Noise

Deleting debug tasks after every incident means writing them again next time. Two built in options let them stay in the code and stay quiet.

```yaml
- name: Show the whole result only at -vv
  ansible.builtin.debug:
    var: sessions
    verbosity: 2

- name: Show group membership only when asked
  ansible.builtin.debug:
    var: group_names
  tags: [never, debug]
```

*verbosity hides the task below -vv. The never tag skips the task unless you run with --tags debug.*

```bash
ansible-playbook -i inventory/prod.ini release.yml --limit app03 -vv
ansible-playbook -i inventory/prod.ini release.yml --limit app03 --tags debug
```

*First line shows the verbosity 2 task. Second line runs only the tasks tagged debug.*

In a normal run, the first task prints `skipping: [app03]` and the second does not appear at all.

> 💡 **Print, then prove**
> 
> debug shows you a value once, to a human. assert checks the same value on every run and fails the play when it is wrong. A good habit: use debug to find the bug, then turn what you learned into an assert so the bug can never come back silently.

---

## 6. debug Compared With Other Troubleshooting Tools

| Tool | What it shows | Best for |
|---|---|---|
| ansible.builtin.debug | One variable or message per host, mid play | Checking a value or type at an exact point |
| -v to -vvvv | Full module results and connection details | Seeing everything a run did |
| ansible.builtin.assert | Pass or fail with your own message | Guarding a condition on every run |
| ansible-inventory --host | Final variables from inventory files | Checking inventory and group_vars, outside a play |
| debugger: on_failed | Interactive prompt when a task fails | Inspecting task.args and the result, then redo |

The playbook debugger is worth knowing for local runs: add `debugger: on_failed` to a task or play, and on failure you get a prompt where `p task.args` prints the arguments, `p result._result` prints the result, `redo` reruns the task and `c` continues. It needs an interactive terminal, so it is no use in CI. debug works everywhere.

---

## 7. Aadhya's Exam Sunday, Replayed Properly

This is the original restart gate that let the bug through:

```yaml
- name: Restart only quiet servers
  ansible.builtin.service:
    name: exam-api
    state: restarted
  when: sessions.stdout | length < 5
```

*The bug: length of a string counts characters, so any count from 0 to 9999 passes.*

1. **Reproduce safely:** copy the counting task and two debug tasks into a small `debug.yml` and run it with `--limit app03`, a server that had 12 sessions.
2. **Print the raw value:** `var: sessions.stdout` shows `"12"`, in quotes.
3. **Print the type:** `type_debug` says `str` and `length` says 2. Two is less than five, so the gate opened.
4. **Fix the expression:** convert with `sessions.stdout | int` before comparing.
5. **Prove it every run:** add an assert that fails loudly for busy servers. A failed host drops out of the play before the restart task, while quiet servers carry on.
6. **Keep the debug:** leave the type check in with `verbosity: 2` for the next person.

```yaml
- name: Refuse to restart busy servers
  ansible.builtin.assert:
    that:
      - sessions.stdout | int < 5
    fail_msg: "{{ inventory_hostname }} has {{ sessions.stdout }} live sessions, not restarting"
    success_msg: "{{ inventory_hostname }} is safe to restart"

- name: Restart only quiet servers
  ansible.builtin.service:
    name: exam-api
    state: restarted
```

*Busy hosts fail the assert and drop out of the play before the restart task. The rest continue.*

```plaintext
TASK [Refuse to restart busy servers] ******************************************
fatal: [app03]: FAILED! => {
    "assertion": "sessions.stdout | int < 5",
    "changed": false,
    "evaluated_to": false,
    "msg": "app03 has 12 live sessions, not restarting"
}
```

*Output on ansible-core 2.21, trimmed. The host that would have kicked out 12 students stops here.*

![Aadhya's investigation in two rows. Top row: the symptom, busy servers restarted; debug var shows sessions.stdout is 12, in yellow; type_debug shows str with length 2, in yellow. Bottom row: fix the gate with stdout piped to int, then an assert; and a black final node, busy servers skipped and no student cut off.](../images/ansible-debug-module/1796032982395-940916762.png)

*Two debug tasks turned a silent bug into a one line fix.*

The next Sunday release ran during a live mock test. Eleven quiet servers restarted, five busy ones were skipped with a clear message, and support heard nothing.

---

## 8. Common Myths

**✅ Pros**

- Reality: debug never changes a host, so it is safe in production playbooks.
- Reality: verbosity and the never tag keep debug tasks quiet until you need them.
- Reality: var already evaluates as Jinja2, so it needs no braces.
- Reality: debug shows the value; assert enforces it on every run.

**❌ Cons**

- Myth: debug tasks are risky and must be removed before going live.
- Myth: debug tasks always clutter the output.
- Myth: var needs {{ }} just like every other template.
- Myth: once debug prints the right value, the bug cannot come back.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing var: "{{ name }}" | Double evaluation, looks up a variable named after the value | Write var: name |
| Writing msg: name without braces | Prints the literal word, not the value | Write msg: "{{ name }}" |
| Comparing stdout \| length to a number | Counts characters of the text | Use stdout \| int, or stdout_lines \| length for lines |
| Printing secrets with debug | Passwords land in CI logs | Print only length or type, or use no_log |
| Debugging all 16 hosts at once | The one odd value is buried | Use --limit on a failing host first |

---

## 10. Interview Questions on This Topic

Interviewers like debug questions because they reveal whether you have really troubleshot playbooks.

| Question | What a strong answer includes |
|---|---|
| Difference between var and msg? | var is an expression with implicit braces; msg is a templated string; they are mutually exclusive |
| How do you keep debug tasks in code? | verbosity option, or tags [never, debug] and --tags debug |
| How do you check a variable's type? | type_debug filter inside a debug msg |
| How do you see another host's variable? | hostvars['host']['var'] in a debug task |
| debug versus assert? | debug prints for humans; assert fails the play when a condition is false |

#### A weak answer and a strong one

> I use debug to print variables when something is wrong.

> I use debug with var for a raw value and msg for a sentence, and add type_debug when a comparison behaves oddly. I keep useful debug tasks with verbosity 2 so normal runs stay clean. Once I find the bug, I add an assert so it fails loudly next time. A restart gate once used stdout | length on a string count, debug showed type str with length 2, and the fix was stdout | int plus an assert.

The strong answer knows the options, shows a habit for keeping code clean, and closes with a real bug and its permanent fix.

---

## 11. Try This Today

All of this runs on your own laptop or a free tier Ubuntu VM in 15 minutes, against localhost.

- **Install:** `python3 -m venv ~/ansible-lab && ~/ansible-lab/bin/pip install ansible-core`.
- **Write a play:** with `hosts: localhost`, `connection: local`, a `command: echo 12` task that registers `out`, and three debug tasks: `var: out`, `var: out.stdout` and a msg with `type_debug` and `length`.
- **Break it:** change `var: out.stdout` to `var: "{{ out.stdout }}"` and read the warning.
- **Quiet it:** add `verbosity: 2` to one task, run once plain and once with `-vv`.
- **Prove it:** add an assert with `out.stdout | int < 5` and watch it fail with your message.

---

## 12. Key Takeaways

- debug prints a variable or message per host and never changes anything.
- var is an expression with hidden braces; msg is a string you template yourself.
- type_debug and a full dump of a registered result end most data guessing.
- verbosity and the never tag keep debug tasks in code without noise.
- Find the bug with debug, then lock the fix in with assert.
- Next up is **Inventory Issues**, which covers hosts that never match, groups that never load and how to read what Ansible really parsed.
