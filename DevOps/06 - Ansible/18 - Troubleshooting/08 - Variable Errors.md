# Variable Errors

*Ansible › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-variable-errors

Kartik looked after the card payments API at a fintech company in Chennai. Twelve servers, one Ansible playbook, and a release window from 10 PM to 10:30 PM on Tuesdays, when traffic was lowest. That week a teammate had tidied the repository and moved the gateway settings into a new file under `group_vars`, and the CI runner had moved to a newer ansible-core.

At 10:04 PM the run failed on all 12 servers: `'payment_gateway_url' is undefined`. The value was right there in the new file, so Kartik passed it with `-e` to get moving. The next run failed on a `when: enable_tls` line. The error message mentioned an option called `ALLOW_BROKEN_CONDITIONALS`, so Kartik set it and ran again. Everything went green with a few warnings.

Then nginx refused to start on all 12 servers. The TLS task had run even though the file said `enable_tls: "false"`, and it pointed nginx at a certificate those servers did not have. For 25 minutes card payments failed, about 3,100 of them. Three variable mistakes, each with a clear message, and each one patched over instead of understood. This lesson is about reading them properly.

![Map of this topic. A black header node reads Variable Errors and points to six parts in a dashed box. Three kinds: undefined, wrong value and wrong type. Where values come from: defaults up to -e. Guard rails: default, mandatory, assert. See the real value: ansible-inventory --host. Kartik's release: 12 servers, one string. Interview questions: what they really ask.](../images/ansible-variable-errors/1796033119078-653449234.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Variable Error Really Is

> 💡 **In one line**
> 
> A variable error is a task failure or wrong result caused by a variable that Ansible could not find for that host, found with a value you did not expect, or found with the wrong type for how it is used.

Ansible resolves variables per host, at the moment a task runs. So a variable error is really a question: what did *this host* see for *this name* at *this task*? There are three shapes of answer.

- **Undefined:** no source gave this host a value. The run stops with `is undefined` or `has no attribute`.
- **Wrong value:** a value exists but a different source won. Nothing fails, the server just ends up wrong. This is the dangerous one.
- **Wrong type:** the string `"8"` where a number was needed, or `"false"` where a boolean was needed.

> Undefined variables fail loudly. Wrong values fail quietly. Spend your care on the quiet ones.

---

## 2. Where Ansible Looks for a Value

Values come from many places, and when two places define the same name, the one with higher precedence wins. The full list has more than twenty levels; these five groups explain most real problems.

![Variable precedence in two rows, from lowest to highest. Top row: role defaults, lowest priority; then inventory vars from group_vars and host_vars; then play and role vars from vars and vars_files. Bottom row: set_fact and register, values set during the run, highlighted in yellow; then extra vars passed with -e, which always win, shown in black.](../images/ansible-variable-errors/1796033120175-434209668.png)

*Later boxes override earlier ones. Extra vars with -e beat everything.*

| Source | Where it lives | Typical trap |
|---|---|---|
| Role defaults | `roles/x/defaults/main.yml` | Silently used when the real value is missing |
| Group vars | `group_vars/<group name>.yml` | File name must match the group name exactly |
| Host vars | `host_vars/<host name>.yml` | A typo in the host name means the file is ignored |
| Play vars | `vars:` and `vars_files:` | Overrides inventory values without anyone noticing |
| Extra vars | `-e` on the command line | Always win, and `key=value` gives strings |

---

## 3. Undefined Variables

Kartik's first error came from the new file. The group in the inventory was `payments`, but the file was named `group_vars/payment.yml`. Ansible loads group vars only from a file or folder named exactly after the group, so it ignored the file without any warning.

On ansible-core 2.20 the error looks like this, trimmed. Releases before 2.19 say *The task includes an option with an undefined variable* instead, with the same variable name inside.

```plaintext
[ERROR]: Task failed: Finalization of task args for 'ansible.builtin.lineinfile' failed: Error while resolving value for 'line': 'payment_gateway_url' is undefined
fatal: [pay-api-01]: FAILED! => {"msg": "Task failed: Finalization of task args for 'ansible.builtin.lineinfile' failed: Error while resolving value for 'line': 'payment_gateway_url' is undefined"}
```

Undefined errors usually come from one of these causes.

| Cause | What you see | Quick check |
|---|---|---|
| Typo in the task: `app_prot` | 'app_prot' is undefined | Search the repo for the exact name |
| Vars file not loaded | 'payment_gateway_url' is undefined | Does the file name match the group or host name? |
| Missing key in a dictionary | object of type 'dict' has no attribute 'user' | Print the whole dictionary with debug |
| Register from a skipped task | object of type 'dict' has no attribute 'stdout' | Check whether the earlier task was skipped |
| Host not in the group | Undefined on some hosts only | Run `ansible-inventory --graph` |

---

## 4. See the Real Value Before Guessing

Do not open five vars files and resolve precedence in your head. Ask Ansible what a host actually gets. This needs no playbook run and touches no server.

```bash
ansible-inventory -i inventory.ini --host pay-api-01
```

*Prints every inventory variable for one host after merging group_vars and host_vars.*

This is what Kartik would have seen that night. Only the host address appears, which proves the group file never loaded.

```plaintext
{
    "ansible_host": "10.20.1.11"
}
```

After renaming the file to `group_vars/payments.yml`, the same command shows everything, including the clue for the next error: `enable_tls` is in quotes, so it is a string.

```plaintext
{
    "ansible_host": "10.20.1.11",
    "app_port": 8443,
    "db": {
        "host": "10.20.3.40",
        "port": 5432
    },
    "enable_tls": "false",
    "payment_gateway_url": "https://pg.internal.example.in/v2",
    "workers": 4
}
```

`ansible-inventory` sees only inventory variables. For values from play vars, roles, facts or `-e`, check inside the run with a debug task or an ad hoc call.

```bash
ansible-inventory -i inventory.ini --graph --vars
ansible pay-api-01 -i inventory.ini -m ansible.builtin.debug -a "var=db.port"
ansible pay-api-01 -i inventory.ini -e workers=8 -m ansible.builtin.debug -a "msg={{ workers | type_debug }}"
```

*The graph shows which group each value came through. The last line prints the type, and here it prints str.*

---

## 5. Type Errors and Broken Conditionals

YAML decides types by how you write values. `workers: 4` is a number, `enable_tls: false` is a boolean, and `enable_tls: "false"` is a five letter string. On the command line, `-e workers=8` always gives a string. Use the JSON form when the type matters.

```bash
ansible-playbook -i inventory.ini site.yml -e '{"workers": 8, "enable_tls": false}'
```

*JSON extra vars keep numbers as numbers and booleans as booleans.*

Comparing a string with a number fails. In ansible-core 2.20 the type shows up with an internal name, but the meaning is the same: a string met an integer.

```plaintext
fatal: [pay-api-01]: FAILED! => {"msg": "Task failed: A 'when' expression failed: Error rendering expression: '>' not supported between instances of '_AnsibleTaggedStr' and 'int'"}
```

#### Conditionals must be booleans

ansible-core 2.19 made conditionals strict. A `when` that ends up as a string, number or list is now an error, because the old loose rules let typos and strings slip through. This was Kartik's second error.

```plaintext
fatal: [pay-api-01]: FAILED! => {"msg": "Task failed: A 'when' expression failed: Conditional result (True) was derived from value of type 'str' at '/builds/payments/group_vars/payments.yml:3:13'. Conditionals must have a boolean result."}
```

Read it slowly. *Conditional result (True)*: any non empty string, including `"false"`, counts as true. The message even points at line 3 of the vars file. Setting `ALLOW_BROKEN_CONDITIONALS` turned the error into a warning, so the task ran as true on all 12 servers. That option exists for short migrations, and it is due to stop working in ansible-core 2.23.

```yaml
- name: Enable TLS listener
  ansible.builtin.template:
    src: tls.conf.j2
    dest: /etc/nginx/conf.d/tls.conf
    mode: "0644"
  when: enable_tls | bool
  notify: Reload nginx

- name: Scale workers
  ansible.builtin.lineinfile:
    path: /etc/payments/api.env
    regexp: '^WORKERS='
    line: "WORKERS={{ workers }}"
  when: workers | int > 4
```

*Convert at the point of use. Better still, write real booleans and numbers in the vars files.*

---

## 6. Guard Rails That Catch Errors Early

The best variable error is the one that stops the play before any server changes. Three tools do this.

- **default:** `{{ log_level | default('info') }}` for values that are truly optional.
- **mandatory:** `{{ release_tag | mandatory('pass release_tag with -e') }}` fails with your own message if the value is missing.
- **assert:** checks several facts at the start of the play and fails with a clear reason.

```yaml
- name: Check required variables before changing anything
  ansible.builtin.assert:
    that:
      - payment_gateway_url is defined
      - enable_tls is boolean
      - workers | int >= 2
    fail_msg: "Release vars are incomplete, check group_vars/payments.yml"
    quiet: true
```

*The first task of the play. It touches nothing and stops all 12 hosts if one rule is broken.*

```plaintext
fatal: [pay-api-01]: FAILED! => {"assertion": "enable_tls is boolean", "changed": false, "evaluated_to": false, "msg": "Release vars are incomplete, check group_vars/payments.yml"}
```

The `assertion` field names the exact rule that failed. Kartik's night would have ended here at 10:04 PM with no change made to any server.

![Decision tree for a variable problem. A black node asks what the msg says. Three branches. is undefined or has no attribute leads to a yellow node: check spelling and vars file names. Runs, but with the wrong value leads to a yellow node: ansible-inventory --host, then trace precedence. not supported or must have a boolean leads to a yellow node: fix the type with int, bool or real YAML.](../images/ansible-variable-errors/1796033121113-662985370.png)

*Match the message to its kind, then use the check for that kind.*

---

## 7. Kartik's Release, Replayed Properly

1. **Read the first error:** 'payment_gateway_url' is undefined on every host, so the problem is shared, not one server.
2. **Ask Ansible:** `ansible-inventory --host pay-api-01` shows no gateway settings at all, so the file is not loading.
3. **Find why:** the group is `payments` and the file is `payment.yml`. Rename it with `git mv`.
4. **Read the second error:** Conditional result (True) from a str. Change the file to `enable_tls: false` and the task to `enable_tls | bool`.
5. **Add the guard:** the assert task above goes first in the play, and the CI job runs `--check --diff` against one host.
6. **Release:** `--limit pay-api-01` first, then all 12. PLAY RECAP shows `failed=0` by 10:18 PM.

> 💡 **The lesson Kartik kept**
> 
> Passing a value with -e or turning on a compatibility switch makes an error go away. It does not answer why the error happened. Two minutes with ansible-inventory and the message text would have saved 25 minutes of failed payments.

---

## 8. Common Myths

**✅ Pros**

- Reality: misnamed vars files are ignored silently, so a value can exist in the repo and still be undefined.
- Reality: any non empty string is truthy, so "false" means true in a loose check.
- Reality: -e key=value always gives strings; use JSON for numbers and booleans.
- Reality: ansible-inventory --host shows the merged inventory value in one command.

**❌ Cons**

- Myth: if the variable is in the repo, Ansible will find it.
- Myth: the string "false" behaves like the boolean false.
- Myth: extra vars keep the type you meant.
- Myth: you must read every vars file to know a value.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pushing a missing value through with -e | The real cause stays and returns next release | Find why the source did not load |
| Quoting booleans in YAML | "false" is a string and acts as true | Write `true` and `false` without quotes |
| Using default for required values | Servers get a silent fallback in production | Use mandatory or assert for required values |
| Turning on ALLOW_BROKEN_CONDITIONALS | Bad conditions run as true | Fix the value and add `\| bool` |
| Same name in many places | Precedence picks a value nobody expected | Define each variable in one obvious place |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you debug an undefined variable? | Exact name, vars file names versus group and host names, ansible-inventory --host, debug task |
| Highest variable precedence? | Extra vars with -e always win; role defaults are lowest |
| Why does -e workers=8 break a comparison? | key=value extra vars are strings; use JSON or the int filter |
| What changed for conditionals in 2.19? | Conditionals must be booleans; non boolean results now fail |
| default versus mandatory? | default for optional values, mandatory or assert for required ones |

#### A weak answer and a strong one

> If a variable is undefined I define it in the playbook or pass it with -e so the run works.

> I first check what the host really sees with ansible-inventory --host, because most undefined errors are a vars file that never loaded, like group_vars/payment.yml for a group called payments. For wrong values I trace precedence, and for type errors I fix the YAML and convert with int or bool. I also put an assert task first so a bad release stops before changing anything. Passing values with -e hides the cause, and I learned that the hard way.

---

## 11. Try This Today

This runs on any laptop with ansible-core and touches no server.

- **Set up:** create `inventory.ini` with a group `payments` and two hosts, then `group_vars/payment.yml` with a few values.
- **Break it:** run `ansible-inventory -i inventory.ini --host` for one host and notice the values are missing. Rename the file and run it again.
- **Types:** add `enable_tls: "false"`, write a local play with `when: enable_tls`, and read the error. Fix it two ways: real YAML boolean, then `| bool`.
- **Guard:** add the assert task from section 6 and make each rule fail once.

---

## 12. Key Takeaways

- Variable trouble comes in three kinds: undefined, wrong value and wrong type.
- group_vars and host_vars files load only when their names match the group or host exactly.
- ansible-inventory --host shows the merged inventory value for one host without running anything.
- Extra vars always win, and key=value extra vars are strings; use JSON for real types.
- Since ansible-core 2.19, conditionals must be booleans; fix the value, do not switch the check off.
- Next up is **Playbook Failures**, which brings every troubleshooting tool from this module together into one calm method for any failed run.
