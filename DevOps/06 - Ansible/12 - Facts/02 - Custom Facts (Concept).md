# Custom Facts (Concept)

*Ansible › Facts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-custom-facts-concept

Harsh ran infrastructure for a payroll software company in Hyderabad. The product served 90 enterprise clients from 140 Linux servers, and big clients often sat on different releases because they signed off upgrades on their own schedule. On the last working day of the month, salary day, a large retail client complained that payslips were using the wrong tax slab. The engineering team found the bug quickly: it existed only in release 3.8.1. The next question came from the support head at 11:20 AM. Which clients are on 3.8.1, right now?

The release tracker, a shared spreadsheet, listed 6 servers on 3.8.1. Harsh did not trust it, so the team split the inventory and started logging into servers one by one to read `/opt/payroll/VERSION`. It took a little over two hours and found 11 servers on the buggy release, not 6. Five clients nearly had a second wrong payroll run that evening. Harsh already used Ansible for every deployment. The fix was to make each server describe its own release, so the answer would always be one command away.

![Map of this topic. A black header node, Custom Facts, points to a dashed box with six parts in two rows. Top row: facts.d files, facts the host keeps, in yellow; static INI and JSON files for versions, roles and owners, in white; and reading ansible_local, one key per file, in white. Bottom row: executable facts, scripts that print JSON, in yellow; deploying them with copy and then running setup again, in white; and Harsh's salary day, 11 servers, not 6, in grey.](../images/ansible-custom-facts-concept/1796032726102-575610071.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Custom Facts Are

> 💡 **In one line**
> 
> Custom facts, also called local facts, are files you place in `/etc/ansible/facts.d` on a managed host; the setup module reads or runs each `*.fact` file and adds the result under `ansible_local`, next to the built in facts.

The built in facts describe the machine: OS, kernel, memory, network. They know nothing about your business. They cannot tell you which payroll release a server runs, which client it belongs to, or which team owns it. Custom facts fill that gap with information only you can define.

The key idea is **where the truth lives**. A spreadsheet lives somewhere else and goes stale. A fact file lives on the server it describes, it is written by the same automation that changes the server, and it is collected every time Ansible gathers facts.

> Built in facts tell you what the machine is. Custom facts tell you what the machine is for.

---

## 2. How setup Finds and Loads Them

Local facts are a normal part of fact gathering. They belong to the `local` collector, which is included in the small `min` subset, so a default Gathering Facts task already loads them.

![Flow of how custom facts are loaded, top to bottom. A black node, setup runs on the host with the local subset included. It scans fact_path, /etc/ansible/facts.d for files ending in .fact. A yellow decision node asks whether the executable bit is set. If yes, setup runs the file and parses its standard output as JSON or INI. If no, setup reads the file and parses it as JSON or INI. Both paths end in a black node, ansible_local dot name, where the name is the file name without .fact.](../images/ansible-custom-facts-concept/1796032727394-63256665.png)

*The executable bit alone decides whether a fact file is read or run.*

- **The folder:** the `fact_path` option, default `/etc/ansible/facts.d`. Only files ending in `.fact` are used.
- **The key:** the file name without the extension. `payroll.fact` becomes `ansible_local.payroll`.
- **The format:** JSON or INI, whether the file is read directly or produced by a script.
- **Errors:** a file that cannot be parsed does not stop the play. Its key holds an error message string and Ansible prints a warning.

---

## 3. Static Facts: INI and JSON Files

A static fact is a plain text file with permissions like `0644`. INI suits flat key and value data. Each section becomes a nested dictionary.

```plaintext
[release]
version = 3.8.2
git_sha = 9f1c2ab
deployed_by = ansible

[client]
name = northwind-retail
region = ap-south-1
```

*Contents of /etc/ansible/facts.d/payroll.fact in INI format.*

JSON is better when you want numbers, booleans or lists to keep their types.

```json
{
  "team": "payroll-platform",
  "tier": 1,
  "pager": true
}
```

*Contents of /etc/ansible/facts.d/owner.fact in JSON format.*

Now ask the host for only its local facts. Gathering just the `local` subset keeps the run fast.

```bash
ansible payroll-api-07 -i inventory.ini -m ansible.builtin.setup \
  -a 'gather_subset=!all,!min,local'
```

*Collect only custom facts from one server.*

On one of Harsh's Ubuntu 24.04 servers the result looks like this; ansible-core also adds a few housekeeping keys that are trimmed here.

```plaintext
payroll-api-07 | SUCCESS => {
    "ansible_facts": {
        "ansible_local": {
            "owner": {
                "pager": true,
                "team": "payroll-platform",
                "tier": 1
            },
            "payroll": {
                "client": {
                    "name": "northwind-retail",
                    "region": "ap-south-1"
                },
                "release": {
                    "deployed_by": "ansible",
                    "git_sha": "9f1c2ab",
                    "version": "3.8.2"
                }
            }
        }
    },
    "changed": false
}
```

Look at two details. INI values always arrive as strings, so a value of `42` is `"42"` until you convert it with the `int` filter. And INI option names are turned into lowercase, while section names keep their case. JSON keeps `1` as a number and `true` as a boolean.

---

## 4. Executable Facts: Scripts That Print JSON

Sometimes the value changes between deployments, such as whether a service is running or how many workers are alive. Mark the fact file executable and setup runs it at gathering time, then parses whatever it prints.

```bash
#!/bin/bash
set -euo pipefail

version="unknown"
if [[ -r /opt/payroll/VERSION ]]; then
  version="$(tr -d '[:space:]' < /opt/payroll/VERSION)"
fi

state="$(systemctl is-active payroll-api || true)"
workers="$(pgrep -c -f payroll-worker || true)"

printf '{"version": "%s", "service_state": "%s", "workers": %d}\n' \
  "$version" "$state" "${workers:-0}"
```

*/etc/ansible/facts.d/payroll_runtime.fact with mode 0755. It must start with a shebang line.*

Run the same ad hoc command and the new key appears beside the static ones. This is the relevant part of the output on a healthy server.

```plaintext
            "payroll_runtime": {
                "service_state": "active",
                "version": "3.8.2",
                "workers": 6
            }
```

> **Note**
> 
> Fact scripts run on every gathering, on every host, as the user Ansible connects as or becomes. Keep them read only and fast, ideally well under a second. A slow script slows every playbook that gathers facts on that host.

---

## 5. Deploying Custom Facts With Ansible

Writing fact files by hand would create a second spreadsheet problem. Harsh made the deploy role write them, so the fact changes in the same run as the release.

```yaml
---
- name: Record the payroll release as local facts
  hosts: payroll_api
  become: true
  gather_facts: false
  vars:
    payroll_version: "3.8.2"
    payroll_git_sha: "9f1c2ab"
  tasks:
    - name: Make sure the facts folder exists
      ansible.builtin.file:
        path: /etc/ansible/facts.d
        state: directory
        owner: root
        group: root
        mode: "0755"

    - name: Write the static release fact
      ansible.builtin.copy:
        dest: /etc/ansible/facts.d/payroll.fact
        owner: root
        group: root
        mode: "0644"
        content: |
          [release]
          version = {{ payroll_version }}
          git_sha = {{ payroll_git_sha }}
          deployed_by = ansible

    - name: Install the runtime fact script
      ansible.builtin.copy:
        src: files/payroll_runtime.fact
        dest: /etc/ansible/facts.d/payroll_runtime.fact
        owner: root
        group: root
        mode: "0755"

    - name: Reload local facts so this play can see them
      ansible.builtin.setup:
        gather_subset:
          - "!all"
          - "!min"
          - local

    - name: Show what the host now reports
      ansible.builtin.debug:
        msg: "{{ inventory_hostname }} runs {{ ansible_facts['ansible_local']['payroll']['release']['version'] }}"
```

*record-release.yml. Note the fact files are created by root and the folder is created first.*

The setup task in the middle matters. Facts were gathered before the files existed, or not at all here, so without it the last task would fail with an undefined variable error.

#### How to read them

Inside `ansible_facts` the key keeps its full name: `ansible_facts['ansible_local']['payroll']['release']['version']`. The shorter `ansible_local.payroll.release.version` also works today because Ansible injects facts as top level variables. Recent ansible-core releases warn that this injection is planned to be off by default from 2.24, so prefer the `ansible_facts` form in new code.

---

## 6. Custom Facts Compared With Other Options

A facts.d file is not the only way to give a host extra facts. Pick by where the information comes from.

![Decision diagram. A black node asks, where should this fact come from? Three branches. Known on the host, highlighted in yellow, leads to a facts.d file. Worked out in this run leads to set_fact. Needs code or an API leads to a custom facts module. All three lead to a black node: the same place to read it, ansible_facts or a variable.](../images/ansible-custom-facts-concept/1796032732918-696876191.png)

*Each option suits a different source of truth.*

| Approach | Where it lives | Survives between runs | Good for |
|---|---|---|---|
| facts.d static file | On the managed host | Yes, until changed | Release version, server role, owning team |
| facts.d executable | On the host, run at gathering | Recomputed every gathering | Service state, worker count, local checks |
| set_fact | Control node memory | No, unless cacheable: true with a fact cache | Values derived from other facts in one play |
| Custom facts module | A collection or library folder | Recomputed when called | Complex logic, querying an API or database |

---

## 7. Harsh's Salary Day, Replayed Properly

Two months later a different bug turned up in release 3.9.0. This time the answer took under a minute.

1. **One command:** Harsh ran setup with the `local` subset against all 140 payroll servers, saving results with `--tree ./release-audit`.
2. **Filter the answer:** a short `jq` query over the saved files listed every host whose `payroll.release.version` was 3.9.0.
3. **Map to clients:** the `payroll.client.name` value in the same fact gave the client for each host, so support had the list at once.
4. **Act safely:** a patch playbook targeted only those hosts with a `when` condition on the fact.
5. **Trust the record:** because the deploy role writes the fact in the same run as the release, it cannot drift the way the spreadsheet did.

> 💡 **What changed**
> 
> The servers did not get smarter. Harsh moved the release record from a spreadsheet onto the servers themselves, written by the deploy and read by setup, so the question "which servers run what" stopped needing people to answer it.

---

## 8. Common Myths

**✅ Pros**

- Reality: custom facts need no plugin or module, only a file in facts.d.
- Reality: a static file is read; only files with the executable bit are run.
- Reality: a broken fact file gives a warning and an error string, not a failed play.
- Reality: custom facts are collected by the same setup run as built in facts.

**❌ Cons**

- Myth: you must write Python to create your own facts.
- Myth: every .fact file must be a script.
- Myth: one bad fact file stops the whole playbook.
- Myth: custom facts need a separate command to collect.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Giving a static JSON file mode 0755 | setup tries to execute it; in our test on ansible-core 2.21 gathering failed with Exec format error | Use 0644 for static files and 0755 only for scripts |
| A script with no shebang or extra echo lines | Output is not valid JSON or INI, so the key holds an error string | Start with #!/bin/bash and print only the JSON |
| Reading the fact right after writing it | Undefined variable, because facts were gathered earlier | Run setup with the local subset after copying the file |
| Comparing INI numbers directly | "10" is a string, so comparisons behave oddly | Use JSON, or convert with the int filter |
| Putting passwords or tokens in fact files | Anyone who can read facts or the fact cache can see them | Keep secrets in Ansible Vault or a secrets manager |

---

## 10. Interview Questions on This Topic

Custom facts are a common follow up once an interviewer sees you know basic facts.

| Question | What a strong answer includes |
|---|---|
| What are custom or local facts? | *.fact files in /etc/ansible/facts.d, loaded by setup into ansible_local |
| Which formats are allowed? | JSON or INI, read directly or printed by an executable script |
| How do you access them? | ansible_facts['ansible_local'][file][section][key] |
| You wrote a fact file in a task but cannot read it later in the play. Why? | Facts are a snapshot; rerun setup with the local subset |
| Custom fact versus set_fact? | Fact file lives on the host and persists; set_fact lives in the run unless cached |

#### A weak answer and a strong one

> Custom facts are extra facts you can add to Ansible using a file.

> Local facts are .fact files in /etc/ansible/facts.d. setup reads static JSON or INI files and runs executable ones, and puts each under ansible_local by file name. Our deploy role writes payroll.fact with the release version and client, then reruns setup with the local subset. When a bug hit one release, one ad hoc command listed every affected server in under a minute instead of two hours of SSH.

The strong answer covers location, formats, the executable rule and the namespace, then shows a real reason to use them.

---

## 11. Try This Today

You can try this in 15 minutes on a free tier VM, a Multipass VM or WSL, using a local folder so you do not need root.

- **Make a folder:** create `~/facts.d` and add `app.fact` in INI with a `[release]` section and a version.
- **Add JSON:** create `owner.fact` with a team name and a numeric tier.
- **Add a script:** write `disk.fact` that prints free space of / as JSON, then `chmod +x` it.
- **Collect:** run `ansible localhost -c local -m ansible.builtin.setup -a 'gather_subset=!all,!min,local fact_path=~/facts.d'` and find your three keys under ansible_local.
- **Break it:** set the executable bit on `owner.fact` and run again, then remove it. Note exactly what changes.

---

## 12. Key Takeaways

- Custom facts are *.fact files in /etc/ansible/facts.d that setup loads under ansible_local.
- Static files are read as JSON or INI; files with the executable bit are run and their output parsed.
- The file name becomes the key, and INI sections become nested dictionaries with string values.
- Write fact files from the same automation that changes the host, then rerun setup with the local subset.
- Use facts.d for what the host knows, set_fact for values worked out in a run, and a module for complex sources.
- Next up is **Using Facts in Playbooks**, which shows how to drive conditions, templates, variable files and cross host configuration from built in and custom facts.
