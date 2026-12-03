# YAML Errors

*Ansible › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-yaml-errors

Samar was a DevOps engineer at a B2B invoicing company in Chennai. The billing service ran on 14 servers, and releases went out through an Ansible playbook that downloaded a versioned JAR from the artifact bucket and restarted the service. On a Thursday at 3 PM, release 2.10 was due, with a fix for GST rounding on invoices. Samar changed one line in `group_vars/billing.yml` to `app_version: 2.10` and ran the playbook.

Every task went green. The recap was clean. Twenty minutes later the finance team called: new invoices still had the rounding bug, and some had a bug that had been fixed months ago. YAML had read `2.10` as the number 2.1, and the bucket still held `billing-2.1.jar`, a build from nine months earlier. For 47 minutes, 14 servers produced 2,300 wrong invoices that had to be reissued. In the rush to fix it, a teammate edited the file in the browser, pasted a line with a tab in it, and the pipeline then failed outright with a YAML error. Another 20 minutes gone.

Both failures were YAML errors. One stopped the play loudly; the other let it run and quietly did the wrong thing. This lesson covers both kinds.

![Map of this topic. A black header node reads YAML Errors and points to six parts. Parse errors: the play never starts. Reading the message: line, column and caret. Tabs, colons and Jinja: the usual suspects. Valid but wrong: 2.10 becomes 2.1. Samar's green release: 14 servers, old build. Interview questions: what they really ask.](../images/ansible-yaml-errors/1796032799370-722303981.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a YAML Error Is

> 💡 **In one line**
> 
> A YAML error in Ansible is any mistake in how a playbook, inventory or vars file is written, either one the YAML parser rejects so nothing runs, or one it accepts but reads as a different structure or type than you meant.

Playbooks, roles, `group_vars` and YAML inventories are all YAML. Ansible has to turn that text into Python lists, dictionaries, strings and numbers before it can do anything. That gives three kinds of failure.

| Kind | When you find out | Example |
|---|---|---|
| Parse error | Before any host is contacted | A tab, a bad indent, an unquoted {{ at the start of a value |
| Wrong type | Never, unless you check | 2.10 read as 2.1, yes read as true, 644 read as decimal |
| Wrong shape | When the task runs | notify indented under the module, so it becomes a module argument |

Parse errors are annoying but safe. The other two are the dangerous ones, because the run looks normal.

---

## 2. How Ansible Reads a Playbook

![How Ansible reads a playbook, top to bottom. Playbook and vars files are plain text on disk. The YAML parser turns the text into lists and maps, highlighted in yellow. That produces typed values: string, int, float or bool, also in yellow. Ansible then checks keywords for plays, tasks and handlers. Finally, in black, the module checks its own arguments on the target at run time.](../images/ansible-yaml-errors/1796032800271-842657612.png)

*Each layer catches a different mistake. A file can pass the first two and still fail at the last.*

- **YAML parser:** rejects anything that is not valid YAML. Indentation, tabs and stray colons die here.
- **Typed values:** unquoted scalars get a type. This is where 2.10 turns into a float and NO turns into false.
- **Ansible keywords:** Ansible checks that plays and tasks use known keywords like hosts, tasks, become and when.
- **Module arguments:** each module rejects options it does not know, but only when the task actually runs.

---

## 3. Reading the Error Message

Recent ansible-core versions print YAML errors in a short, clear format: a one line reason, an `Origin` with file, line and column, and a caret under the spot. This is from `ansible-playbook --syntax-check` on ansible-core 2.21; older versions print a longer block that starts with *Syntax Error while loading YAML*, but the line and column work the same way.

```bash
ansible-playbook --syntax-check site.yml -i inventory.yml
```

*Parses every play and included file without contacting any host.*

```plaintext
[ERROR]: YAML parsing failed: While parsing a block mapping did not find expected key.
Origin: /home/samar/billing-deploy/site.yml:7:8

5       ansible.builtin.copy:
6         src: billing.conf
7        dest: /etc/billing/billing.conf
         ^ column 8
```

Line 7 is one space short of line 6, so the parser no longer knows which mapping `dest` belongs to. The caret is often on the line after the real mistake, so always read a few lines above it.

| Message starts with | Usual cause | Fix |
|---|---|---|
| did not find expected key | A line indented differently from its siblings | Line up keys at the same level |
| Tabs are usually invalid in YAML | A tab character used for indentation | Replace tabs with spaces; set your editor to spaces |
| missing quotes around a template block | A value starts with {{ without quotes | Quote the whole value: "{{ var }}" |
| Colons in unquoted values must be followed | A colon and space inside an unquoted string | Quote the string |
| Found duplicate mapping key (warning) | The same key twice in one mapping | Delete one; only the last value is used |

---

## 4. Tabs, Colons and Jinja: The Usual Suspects

#### Tabs

YAML indentation must be spaces. The teammate's browser edit put a tab before `dest`.

```plaintext
[ERROR]: YAML parsing failed: Tabs are usually invalid in YAML.
Origin: /home/samar/billing-deploy/site.yml:7:1

5       ansible.builtin.copy:
6         src: billing.conf
7  dest: /etc/billing/billing.conf
  ^ column 1
```

Tabs are invisible in most viewers, which is why the line looks fine on screen. `cat -A site.yml` on Linux shows them as `^I`.

#### Colons inside values

A colon followed by a space starts a new key in YAML. Text like `msg: Warning: disk is full` confuses the parser.

```plaintext
[ERROR]: YAML parsing failed: Colons in unquoted values must be followed by a non-space character.
Origin: /home/samar/billing-deploy/site.yml:6:21

4     - name: Show note
5       ansible.builtin.debug:
6         msg: Warning: disk is full
                      ^ column 21
```

#### Jinja at the start of a value

In YAML, `{` at the start of a value begins an inline dictionary, so `msg: {{ app_version }}` is not what you think. Ansible even prints the fix for you.

```plaintext
[ERROR]: YAML parsing failed: This may be an issue with missing quotes around a template block.
Origin: /home/samar/billing-deploy/site.yml:6:14

4     - name: Show version
5       ansible.builtin.debug:
6         msg: {{ app_version }}
               ^ column 14


For example:

    raw: {{ some_var }}

Should be:

    raw: "{{ some_var }}"
```

> **Note**
> 
> A simple habit prevents all three: quote any value that starts with {{, contains a colon and space, or could look like a number, a boolean or a version.

---

## 5. Valid YAML That Still Breaks

#### Values that change type

This is the class of error that hit Samar. The file below is valid YAML and passes `--syntax-check`. Printing the values with debug shows what Ansible actually received.

```yaml
- name: Check how YAML reads values
  hosts: localhost
  connection: local
  gather_facts: false
  vars:
    app_version: 2.10
    app_version_quoted: "2.10"
    file_mode: 644
    country: NO
  tasks:
    - name: Show values and types
      ansible.builtin.debug:
        msg: "{{ app_version }} {{ app_version_quoted }} {{ file_mode }} {{ country }} {{ file_mode | type_debug }}"
```

*types.yml. Safe to run anywhere; debug only prints.*

```plaintext
TASK [Show values and types] ***************************************************
ok: [localhost] => {
    "msg": "2.1 2.10 644 False int"
}
```

| You wrote | YAML reads it as | Write this instead |
|---|---|---|
| app_version: 2.10 | The float 2.1 | app_version: "2.10" |
| country: NO | The boolean false | country: "NO" |
| enabled: yes | The boolean true; fine for Ansible, flagged by yamllint | enabled: true |
| mode: 644 | The decimal number 644, which is octal 1204 | mode: "0644" |
| port twice in one mapping | Only the last value, with a warning | One key per mapping |

ansible-lint catches the mode mistake. On the file module, `mode: 644` would set permissions `01204`, which is never what anyone wants.

```plaintext
risky-octal: `mode: 644` should have a string value with leading zero `mode: "01204"` or use symbolic mode.
site.yml:5 Task/Handler: Copy config
```

#### Keys in the wrong place

Indent `notify` two spaces too far and it stops being a task keyword and becomes a module argument. The YAML is valid and `--syntax-check` passes, so you only find out at run time.

```plaintext
[ERROR]: Task failed: Module failed: Unsupported parameters for (ansible.legacy.copy) module: notify. Supported parameters include: _original_basename, attributes, backup, checksum, content, dest, directory_mode, follow, force, group, local_follow, mode, owner, remote_src, selevel, serole, setype, seuser, src, unsafe_writes, validate (attr).
```

---

## 6. Catching YAML Errors Before They Ship

Each check below is cheap and catches a different layer, so teams run all of them on every pull request.

![Checks before deploy in two rows. First row from left to right: a commit or pull request changes playbooks or group_vars. yamllint checks tabs, duplicate keys and truthy values, in yellow. ansible-playbook --syntax-check confirms Ansible can load it, in yellow. Second row: ansible-lint finds risky octal modes and bad practice, in yellow. An assert task in the play checks that values look right. Deploy, in black, happens only after all of these pass.](../images/ansible-yaml-errors/1796032801125-425148965.png)

*Four layers of checks. The assert step is the one that would have stopped 2.10 becoming 2.1.*

```yaml
extends: default
rules:
  document-start: disable
  line-length:
    max: 160
  truthy:
    allowed-values: ["true", "false"]
  octal-values:
    forbid-implicit-octal: true
    forbid-explicit-octal: true
```

*.yamllint in the repo root. Strict about tabs, duplicate keys, yes/no and unquoted octal numbers.*

```yaml
name: ansible-checks
on:
  pull_request:
    paths:
      - "ansible/**"
jobs:
  lint:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - name: Install tools
        run: pip install ansible-core ansible-lint yamllint
      - name: yamllint
        run: yamllint ansible/
      - name: Syntax check
        run: ansible-playbook --syntax-check ansible/site.yml -i ansible/inventory.yml
      - name: ansible-lint
        run: ansible-lint ansible/
```

*.github/workflows/ansible-checks.yml. Runs free on GitHub hosted runners for public repos.*

Linters cannot know that your versions must be strings. A two line `assert` at the top of the play can.

```yaml
- name: Release billing
  hosts: billing
  become: true
  pre_tasks:
    - name: Refuse versions that YAML turned into numbers
      ansible.builtin.assert:
        that:
          - app_version is string
          - app_version is match('^[0-9]+[.][0-9]+([.][0-9]+)?$')
        fail_msg: "app_version must be a quoted string like '2.10', got {{ app_version }}"
```

*site.yml. If someone writes 2.10 without quotes, the play stops before anything is downloaded.*

---

## 7. Samar's Release, Replayed Properly

After the incident, Samar changed the process, not just the one line. The next release took 9 minutes and nobody had to check invoices.

1. **Quote the value:** `app_version: "2.10"` in group_vars, and the same for every version and mode in the repo.
2. **Add the guard:** the assert pre_task fails any play where app_version is not a string.
3. **Lint locally:** `yamllint .` and `ansible-lint` before every push.
4. **Block bad merges:** the GitHub Actions workflow runs yamllint, syntax check and ansible-lint on each pull request.
5. **Fix the editor:** the team set VS Code to insert spaces for YAML and turned off editing in the browser for the deploy repo.
6. **Release:** the debug output in the run now shows `billing-2.10.jar` before the service restarts.

> 💡 **What changed**
> 
> The YAML was never the real enemy. The problem was that nothing checked what the YAML meant. Quoting values that look like numbers, linting every change and asserting the values that matter turns a silent wrong deploy into a loud failure before anything runs.

---

## 8. Common Myths

**✅ Pros**

- Reality: a green run only means Ansible did what the YAML said, not what you meant.
- Reality: --syntax-check catches parse errors but not wrong types or misplaced module arguments.
- Reality: two spaces is a convention; YAML only needs siblings to line up and no tabs.
- Reality: quoting strings is never wrong in Ansible and avoids most type surprises.

**❌ Cons**

- Myth: if the playbook ran green, the YAML was correct.
- Myth: --syntax-check proves a playbook will work.
- Myth: YAML requires exactly two spaces per level.
- Myth: quotes in YAML are only for strings with spaces.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving versions unquoted | 2.10 becomes 2.1 and an old build ships | Quote every version string |
| Writing mode: 644 | Files get mode 01204 | Write mode: "0644" or symbolic u=rw,g=r,o=r |
| Editing YAML in a tool that inserts tabs | Parse error with an invisible cause | Set editors to spaces; run yamllint in CI |
| Starting a value with {{ unquoted | YAML reads it as an inline dictionary | Quote the whole value |
| Indenting notify or when under the module | Unsupported parameters error at run time | Keep task keywords level with the module name |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you have shipped real playbooks or only read about them.

| Question | What a strong answer includes |
|---|---|
| How do you find a YAML syntax error quickly? | Read the Origin line and column, look above the caret, run --syntax-check and yamllint |
| Why must {{ var }} be quoted at the start of a value? | A leading { starts a YAML inline dictionary |
| What is a YAML error that does not fail the run? | Type coercion: 2.10 to 2.1, NO to false, 644 as decimal |
| What does ansible-lint add over yamllint? | Ansible aware rules like risky-octal, FQCN and no-changed-when |
| How do you stop bad values reaching production? | Quote, lint in CI, and assert key variables in pre_tasks |

#### A weak answer and a strong one

> YAML errors happen when indentation is wrong, so I check the spaces and run the playbook again.

> There are parse errors and silent ones. Parse errors I find from the Origin line and column plus yamllint. Silent ones are type coercion, like app_version 2.10 being read as 2.1, which once made us deploy a nine month old build to 14 servers. Now we quote versions and modes, run yamllint, syntax check and ansible-lint on every pull request, and assert that app_version is a string before the play downloads anything.

The strong answer separates loud and silent errors, names the tools and shows a real guard that came from a real incident.

---

## 11. Try This Today

Everything here runs on your laptop with localhost and debug, so nothing is changed. About 20 minutes.

- **Install:** `python3 -m pip install --user ansible-core ansible-lint yamllint`, or use WSL on Windows.
- **See the types:** save types.yml from section 5 and run `ansible-playbook types.yml`. Note which values changed.
- **Break it on purpose:** add a tab, a `msg: {{ x }}` and a `msg: a: b` one at a time and read each error.
- **Lint it:** add a copy task with `mode: 644` and run `ansible-lint` to see risky-octal.
- **Guard it:** add the assert pre_task from section 6 and watch it stop an unquoted 2.10.

---

## 12. Key Takeaways

- YAML errors come in three kinds: parse errors, wrong types and wrong shape.
- The Origin line and column point at the problem, but the real mistake is often a line or two above.
- Quote values that start with {{, contain a colon and space, or look like numbers, booleans or versions.
- --syntax-check, yamllint and ansible-lint each catch different mistakes; run all three in CI.
- An assert on key variables turns a silent wrong deploy into a loud early failure.
- Next up is **Module Errors**, which covers what to do when the YAML is fine but a module fails with missing dependencies, bad arguments or unexpected results.
