# Module Errors

*Ansible › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-module-errors

Vanya ran infrastructure for a grocery delivery startup in Hyderabad. A weekend sale was coming, and the company had rented 40 new servers to handle the extra orders. The plan was simple: build them from the team's new slim Ubuntu 24.04 golden image, then run `site.yml` from the CI runner, the same playbook that had set up the old fleet many times without trouble.

At 11 PM on Thursday the pipeline went red before touching a single server. A teammate commented out the failing role and ran it again. This time all 40 hosts connected fine and then failed on a monitoring agent task. Someone patched another task in a hurry, and that one failed too, with a different message. Vanya spent 2 hours and 20 minutes reinstalling Ansible on the runner twice, convinced the new image was broken. The servers joined the load balancer at 4 AM instead of midnight.

Nothing was broken. There were three separate module errors, and each one said exactly what was wrong in its first line. This lesson teaches you to read those lines the way Vanya learned to read them.

![Map of this topic. A black header node reads Module Errors and points to six parts in a dashed box. Connected, then failed: FAILED, not UNREACHABLE. Read the msg: four error families. How a module runs: copy, run, return JSON. Vanya's sale night: 40 servers, three errors. Collections and libraries: what must be installed. Interview questions: what they really ask.](../images/ansible-module-errors/1796032925963-598340825.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Module Error Really Is

> 💡 **In one line**
> 
> A module error is a task failure where Ansible either could not find the module, or the module rejected its arguments, could not load what it needs, or ran and reported that its real work failed.

Every Ansible task calls a **module**: `ansible.builtin.apt`, `ansible.builtin.file`, `community.postgresql.postgresql_db` and so on. On Linux targets a module is a small Python program. Ansible ships it to the host, runs it with the host's Python, and reads back a JSON result.

That makes module errors different from the errors in the last few topics. A connection problem shows `UNREACHABLE!`. A module error shows `FAILED!`, which tells you SSH worked and Ansible got far enough to try. The useful part is almost always in the `msg` field of that FAILED line.

> UNREACHABLE means Ansible never got in. FAILED means it got in and something told it no. Read who said no.

---

## 2. The Journey of One Module Run

To place an error, picture what happens for every task on every host.

![How a module runs, in two rows. Top row from left to right: resolve the name, turning the FQCN into a collection; package and copy, sending the module zip over SSH; validate arguments, checking names, types and choices, highlighted in yellow. Bottom row: do the real work, such as install, write or restart, highlighted in yellow; then return JSON with ok, changed or failed, shown in black.](../images/ansible-module-errors/1796032927072-668636639.png)

*A failure at each stage produces its own kind of message.*

Each stage has its own family of errors. Once you know the family, you know the fix.

| Family | Typical message starts with | When it happens | First fix to try |
|---|---|---|---|
| Module not found | couldn't resolve module/action | Before any host runs | Install the collection, check the FQCN |
| Bad arguments | Unsupported parameters, missing required arguments, value of X must be one of | On the host, before any change | Read `ansible-doc` for that module |
| Missing dependency | Failed to import the required Python library, module interpreter was not found | On the host, before any change | Install the library or Python on the target |
| Real work failed | non-zero return code, No package matching | On the host, during the change | Read `rc`, `stderr` and the module's own text |

With ansible-core 2.19 and newer, the first line also says `Module failed` or `Action failed`. Action means the check ran in the action plugin on the control node, as it does for `copy` and `template`. Module means it came from the program running on the host.

---

## 3. Module Not Found

This was Vanya's first error. The new CI runner image installed only `ansible-core`, which contains the `ansible.builtin` collection and nothing else. The bigger `ansible` package, which the old runner used, bundles many community collections. The database role called a module from `community.postgresql`, which was no longer there.

On ansible-core 2.20 the output looks like this. The paths are from Vanya's repository.

```plaintext
[ERROR]: couldn't resolve module/action 'community.postgresql.postgresql_db'. This often indicates a misspelling, missing collection, or incorrect module path.
Origin: /builds/infra/roles/inventory_db/tasks/main.yml:3:3
```

Notice there is no host name in it. Ansible checks every module name while loading the playbook, so this error stops the run before any server is touched. Check what is installed, then install what the project needs from a pinned requirements file.

```bash
ansible-galaxy collection list community.postgresql
ansible-doc -l | grep postgresql_db
ansible-galaxy collection install -r collections/requirements.yml
```

*Check whether the collection exists on this control node, then install everything the project declares.*

```yaml
---
collections:
  - name: community.postgresql
    version: ">=3.0.0"
  - name: community.general
    version: ">=9.0.0"
```

*collections/requirements.yml, committed next to the playbooks so every runner installs the same set.*

Misspellings land in the same family. `ansible.builtin.servce` or `community.postgres.postgresql_db` give the same message, so compare the name letter by letter with `ansible-doc -l` before installing anything.

---

## 4. Bad Arguments

Arguments are checked on the host before the module changes anything. The checks come from the module's documented argument list, so the message tells you exactly which argument is wrong. These five messages cover most cases. All of them are real output from ansible-core 2.20, trimmed to the msg text.

| Mistake in the task | Message you see |
|---|---|
| Typo in an argument: `nam: nginx` | Unsupported parameters for (ansible.builtin.apt) module: nam. Supported parameters include: ... |
| Value not in the allowed list: `state: folder` | value of state must be one of: absent, directory, file, hard, link, touch, got: folder |
| Required argument left out | missing required arguments: url |
| Two arguments that cannot go together | src and content are mutually exclusive |
| Wrong type: `status_code: abc` | ... is of type str and we were unable to convert to int |

Vanya's third error was the second row. A teammate had written `state: folder` while patching a task at midnight.

```yaml
- name: Create the agent log directory
  ansible.builtin.file:
    path: /var/log/store-agent
    state: folder
    mode: "0755"
```

*The broken task. Everything looks reasonable until you check the allowed values.*

```plaintext
fatal: [store-web-07]: FAILED! => {"changed": false, "msg": "value of state must be one of: absent, directory, file, hard, link, touch, got: folder"}
```

The fastest check is the module documentation that ships with your installed version. It works offline and always matches what your control node will run.

```bash
ansible-doc ansible.builtin.file | grep -B2 -A2 'choices: \[absent'
```

*Show the allowed values for state, straight from the installed docs.*

```plaintext
           Default is the current state of the file if it exists,
           `directory' if `recurse=yes', or `file' otherwise.
        choices: [absent, directory, file, hard, link, touch]
        default: null
        type: str
```

> **Note**
> 
> Run `ansible-doc -s ansible.builtin.file` for a short task snippet with every argument listed. Check it again after every collection upgrade.

---

## 5. Missing Dependencies on the Target

Some modules need a Python library on the managed host, not on your laptop. `ansible.builtin.expect` needs `pexpect`, and most database and cloud modules in community collections need their own client libraries. The slim golden image had removed `python3-pexpect` to save space, and Vanya's monitoring agent installer used `expect` to answer its prompts.

```plaintext
fatal: [store-web-17]: FAILED! => {"changed": false, "msg": "Failed to import the required Python library (pexpect) on store-web-17's Python /usr/bin/python3. Please read the module documentation and install it in the appropriate location. If the required library is installed, but Ansible is using the wrong Python interpreter, please consult the documentation on ansible_python_interpreter"}
```

The message names the library, the host and the exact Python that tried to import it. That last part matters: if the library is installed for a different Python, such as a virtual environment, the fix is `ansible_python_interpreter`, not another install. The `REQUIREMENTS` section of `ansible-doc ansible.builtin.expect` lists the same library, so you can catch this before a run.

```yaml
- name: Install Python libraries that our modules need
  ansible.builtin.apt:
    name:
      - python3-pexpect
      - python3-psycopg2
    state: present
    update_cache: true
  become: true
```

*Install module dependencies early in the play, with the distribution's packages.*

#### When Python itself is missing

Very small images and some containers ship without Python. Every normal module then fails the same way, because nothing can run the module file.

```plaintext
fatal: [store-web-22]: FAILED! => {"changed": false, "module_stderr": "/bin/sh: 1: /usr/bin/python3: not found\n", "module_stdout": "", "msg": "The module interpreter '/usr/bin/python3' was not found.", "rc": 127}
```

```bash
ansible store-web-22 -i inventory.ini -m ansible.builtin.raw -a "command -v python3 || echo missing" --become
```

*The raw module sends a plain shell command and needs no Python, so it can check and bootstrap one.*

---

## 6. When the Module's Real Work Fails

The last family is the module doing its job and the job failing. The arguments were fine, the libraries were present, and something on the server said no. These messages come from the module's own logic, so read `rc`, `stderr` and `msg` together.

| Message | What it really means |
|---|---|
| The command exited with a non-zero return code | `command` or `shell` ran a program that failed; the real reason is in `stderr` and `rc` |
| No package matching 'nginx-ful' is available | `apt` found no such package; check the name or run with `update_cache: true` |
| Could not find the requested service | The unit name is wrong or the package that provides it is not installed yet |
| MODULE FAILURE with a Python traceback | The module crashed; collect detail with `-vvv` and report it if it is a real bug |

When the msg is not enough, raise verbosity for one host only and keep the module files Ansible normally deletes.

```bash
ANSIBLE_KEEP_REMOTE_FILES=1 ansible-playbook -i inventory.ini site.yml --limit store-web-17 -vvv
```

*-vvv prints the full JSON result and the remote paths. Keep remote files leaves the module zip in ~/.ansible/tmp on the host so you can inspect it.*

![Decision tree for a failed task. A black node says task is FAILED, read the msg first. It branches three ways. couldn't resolve module/action leads to a yellow node: install the collection from requirements.yml. Unsupported parameters or must be one of leads to a yellow node: run ansible-doc, then fix the argument. Failed to import a required Python library leads to a yellow node: install the library on the target host.](../images/ansible-module-errors/1796032928252-888297893.png)

*The first words of the msg tell you which fix to reach for.*

---

## 7. Vanya's Night, Replayed Properly

Here is the same Thursday once Vanya reads each message for its family. It takes about 15 minutes.

1. **Read the first error:** couldn't resolve module/action, no host named. That is the control node, not the servers.
2. **Compare runners:** `ansible --version` and `ansible-galaxy collection list` on the old and new images show the new one has ansible-core only.
3. **Fix it for good:** add `collections/requirements.yml` and a pipeline step that runs `ansible-galaxy collection install -r` before every run.
4. **Read the second error:** Failed to import the required Python library (pexpect) on 40 hosts. The slim image dropped it.
5. **Fix the image and the play:** add `python3-pexpect` to the image build and to the early package task.
6. **Read the third error:** value of state must be one of. Change `folder` to `directory` after a quick `ansible-doc`.
7. **Prove it:** run once with `--limit store-web-07`, then the full 40. PLAY RECAP shows `failed=0` everywhere.

> 💡 **What changed**
> 
> Vanya did not learn a new tool that night. The change was reading the msg before acting, and asking which stage failed: finding the module, checking its arguments, loading its libraries, or doing the work. Each stage has one obvious next step.

---

## 8. Common Myths

**✅ Pros**

- Reality: most module errors name the exact argument, library or collection that is wrong.
- Reality: ansible-core alone has only ansible.builtin; other collections must be installed.
- Reality: Python libraries for modules are needed on the managed host, not only the control node.
- Reality: a FAILED task means SSH and sudo worked; look at the module, not the network.

**❌ Cons**

- Myth: a module error means Ansible or the module has a bug.
- Myth: if a playbook worked last month, every collection is still available everywhere.
- Myth: pip installing a library on your laptop fixes a missing library error.
- Myth: any red output means the server is unreachable.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading only the last line of red text | The useful msg is missed and time goes into guessing | Read the msg field fully, it usually names the problem |
| Using short module names like `apt` | Name clashes between collections are hard to spot | Use FQCN such as `ansible.builtin.apt` |
| No requirements.yml in the repo | A new runner or laptop silently lacks collections | Pin collections in requirements.yml and install them in CI |
| Installing libraries on the control node only | The same import error keeps coming from the hosts | Install them on the targets, early in the play |
| Reinstalling Ansible as a first step | Hours lost while the real cause stays | Classify the error family, then apply its fix |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| FAILED versus UNREACHABLE? | UNREACHABLE is connection or auth; FAILED means the module ran or was rejected after connecting |
| couldn't resolve module/action, what now? | Misspelled FQCN or missing collection; check with ansible-galaxy collection list, install from requirements.yml |
| How do you find valid arguments for a module? | ansible-doc for the installed version, including choices and required fields |
| Failed to import the required Python library? | Library missing on the target, or wrong interpreter; fix with a package or ansible_python_interpreter |
| How do you dig into a crashing module? | -vvv on one host, ANSIBLE_KEEP_REMOTE_FILES=1, read module_stderr |

#### A weak answer and a strong one

> When a module fails I run the playbook again with -vvv and search the error on Google.

> First I check if it is FAILED or UNREACHABLE. For FAILED I read the msg and place it in a family. couldn't resolve module/action means a missing collection or a bad FQCN, so I check ansible-galaxy collection list and our requirements.yml. Unsupported parameters or must be one of means I compare the task with ansible-doc. A failed import names the library and the Python on the host, so I install it there. We once lost four hours to all three after moving to a slim image and an ansible-core only runner.

---

## 11. Try This Today

You can see every family of module error on your own machine in 20 minutes, without touching any server.

- **Install:** run `python3 -m venv lab && lab/bin/pip install ansible-core` on Linux, a Mac or WSL.
- **Break arguments:** write a play with `hosts: localhost` and `connection: local`, then add a `file` task with `state: folder` and an `apt` task with `nam: nginx`.
- **Break the name:** add a task that calls `community.postgresql.postgresql_db` and read the error that appears before any task runs.
- **Fix each one:** use `ansible-doc` for the arguments and `ansible-galaxy collection install community.postgresql` for the collection, then run again.

---

## 12. Key Takeaways

- FAILED means Ansible connected; the msg field says what the module or action plugin rejected.
- Module errors fall into four families: not found, bad arguments, missing dependency, and real work failed.
- ansible-core ships only ansible.builtin, so pin other collections in requirements.yml and install them in CI.
- ansible-doc for your installed version answers almost every argument error.
- Missing library errors name the host and its Python; install the library there or fix ansible_python_interpreter.
- Next up is **Variable Errors**, which shows how to track down undefined variables, wrong values and type problems that often look like module errors at first glance.
