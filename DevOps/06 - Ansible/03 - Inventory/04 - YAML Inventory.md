# YAML Inventory

*Ansible › Inventory*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-yaml-inventory

Yuvan looked after the servers of a logistics startup in Pune whose app tracks about 60,000 parcel deliveries a day. Ten Linux machines did the work: six nginx web servers, two Java app servers and a PostgreSQL primary with one replica. In October Yuvan rewrote the old INI inventory as YAML, so that variables like heap sizes and feature flags would finally keep their real types.

Two weeks later, ahead of the festive sale, Yuvan added web05 and web06 to the inventory. The same week a critical OpenSSH security update came out, and the patch playbook finished green with `failed=0`. Nine days later the security team's weekly scan flagged two servers still running the old OpenSSH package: web05 and web06, which were carrying a third of the sale traffic. The play had never touched them. The two hosts sat in the file at the wrong indentation, and Ansible had skipped them without printing a single warning. That afternoon Yuvan sat down to learn exactly how Ansible reads a YAML inventory.

![Map of this topic. At the top is a black header node, YAML Inventory, pointing to a dashed box with six parts. The four keys all, children, hosts and vars. Ranges and ports, like web 01:06  and host:2222. Real value types, such as false, 3.10 and 0644. The silent skip, hosts that vanish. Converting from INI with ansible-inventory --export. And Yuvan's missed patch, 2 servers for 9 days.](../images/ansible-yaml-inventory/1796031946930-671985088.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a YAML Inventory Is

> 💡 **In one line**
> 
> A YAML inventory is a static Ansible inventory written as nested YAML mappings, where every group can hold three keys, hosts, vars and children, and every value keeps its real YAML type.

It holds exactly the same information as an INI inventory: hosts, groups, groups inside groups, and variables. The built in `ansible.builtin.yaml` inventory plugin reads it. It is enabled by default and accepts files ending in `.yml`, `.yaml` or `.json`, plus files with no extension at all.

Teams pick YAML for two reasons. Playbooks, roles and group_vars are already YAML, so one syntax covers everything. And YAML has types, so `enable_debug: false` is a real boolean, not a five letter string. The price is indentation. In YAML, two spaces decide which group a host belongs to, and Yuvan found out what happens when those two spaces are wrong.

---

## 2. The Shape: all, children, hosts and vars

Every YAML inventory is a tree. The usual root is `all`, the group that always contains every host. Under any group, only three keys mean something.

- **hosts:** a mapping of host names. Each host maps to its own variables, or to nothing.
- **vars:** a mapping of variables that apply to every host in the group.
- **children:** a mapping of groups nested inside this group. Each child is a group with the same three keys.

Here is Yuvan's inventory after the fix, with all ten servers in the right place.

```yaml
---
all:
  vars:
    ansible_user: deploy
    ansible_python_interpreter: /usr/bin/python3
  children:
    web:
      hosts:
        web[01:06].pune.example.in:
      vars:
        nginx_worker_connections: 2048
    app:
      hosts:
        app01:
          ansible_host: 10.40.2.11
        app02:
          ansible_host: 10.40.2.12
          jvm_heap_mb: 3072
      vars:
        jvm_heap_mb: 2048
        enable_debug: false
        allowed_ports: [8080, 8443]
    db:
      hosts:
        db-primary:
          ansible_host: 10.40.3.10
          ansible_port: 2222
        "db-replica.pune.example.in:2222":
```

*inventory.yml. It passes yamllint and ansible-core 2.21 parses it into 10 hosts.*

![Anatomy of a YAML inventory, top to bottom. The black root node is all:, the root group. It has vars:, defaults for every host, and children:, groups inside all, highlighted in yellow. Under children is web:, one group. The web group has hosts:, a mapping and never a list, highlighted in yellow, and vars:, values for this group. Under hosts is web01.example.in:, which holds its own vars or stays empty.](../images/ansible-yaml-inventory/1796031947885-658419102.png)

*Every group repeats the same three keys. The yellow ones are where indentation mistakes happen.*

A host with no variables ends with a bare colon, like `web01.pune.example.in:`. YAML reads that as a key whose value is empty, which is exactly what Ansible wants. Top level keys other than `all` also work as groups, so a file that starts with `web:` is valid, but starting from `all` keeps every file looking the same.

---

## 3. Hosts, Ranges and Ports

The yaml plugin understands the same host patterns as INI, written as mapping keys.

| You write | What Ansible creates | Note |
|---|---|---|
| `web[01:06].pune.example.in:` | web01 to web06, leading zero kept | Letters work too, like `cache-[a:c]` |
| `app01:` with `ansible_host: 10.40.2.11` | Host app01 that connects to the IP | A readable alias for an address |
| `"db-replica.pune.example.in:2222":` | Host db-replica.pune.example.in with ansible_port 2222 | Quote it, because of the extra colon |
| `ansible_port: 2222` under a host | Same result, written as a variable | Easier to read and to override |
| The same host under two groups | One host that belongs to both groups | Variables merge; set each one in one place |

Check what Ansible built before you trust it. These commands only read files, so they are safe on any laptop. The output is from ansible-core 2.21 on the file above.

```bash
ansible-inventory -i inventory.yml --graph
ansible all -i inventory.yml --list-hosts | head -1
```

```plaintext
@all:
  |--@ungrouped:
  |--@web:
  |  |--web01.pune.example.in
  |  |--web02.pune.example.in
  |  |--web03.pune.example.in
  |  |--web04.pune.example.in
  |  |--web05.pune.example.in
  |  |--web06.pune.example.in
  |--@app:
  |  |--app01
  |  |--app02
  |--@db:
  |  |--db-primary
  |  |--db-replica.pune.example.in
  hosts (10):
```

---

## 4. Values Keep Their Real Types

This is the main reason to choose YAML. `--host` prints the final variables of one host as JSON, and the types are visible: numbers and booleans have no quotes.

```bash
ansible-inventory -i inventory.yml --host app02
```

```plaintext
{
    "allowed_ports": [
        8080,
        8443
    ],
    "ansible_host": "10.40.2.12",
    "ansible_python_interpreter": "/usr/bin/python3",
    "ansible_user": "deploy",
    "enable_debug": false,
    "jvm_heap_mb": 3072
}
```

Notice that app02 has `jvm_heap_mb: 3072`. The host value beat the group value of 2048, because a host variable is more specific than a group variable. app01 still gets 2048.

#### Types that surprise people

Ansible reads YAML with YAML 1.1 rules, so a few values change shape. This file shows the classic cases, and the output is from ansible-core 2.21.

```yaml
---
all:
  hosts:
    app01:
      python_version: 3.10
      python_version_quoted: "3.10"
      use_cache: yes
      file_mode: 0644
      file_mode_quoted: "0644"
```

*types.yml*

```plaintext
{
    "file_mode": 420,
    "file_mode_quoted": "0644",
    "python_version": 3.1,
    "python_version_quoted": "3.10",
    "use_cache": true
}
```

Unquoted `3.10` became the float 3.1, unquoted `yes` became `true`, and `0644` was read as octal and stored as the number 420. The rule is simple: quote versions, file modes and anything else that must stay text.

---

## 5. Converting an INI Inventory

You do not have to rewrite an INI file by hand. `ansible-inventory` can print any inventory it understands as YAML. Add `--export` so group variables stay on their groups instead of being copied onto every host.

```bash
ansible-inventory -i hosts.ini --list --yaml --export --output inventory.yml
norm='walk(if type == "array" then sort else . end)'
diff <(ansible-inventory -i hosts.ini --list | jq -S "$norm") \
     <(ansible-inventory -i inventory.yml --list | jq -S "$norm") \
  && echo "same hosts, groups and values"
```

*Convert, then prove both files give the same result. jq sorts keys and lists so that group order does not matter.*

```plaintext
all:
  children:
    app:
      hosts:
        app01:
          ansible_host: 10.40.2.11
      vars:
        jvm_heap_mb: 2048
    web:
      hosts:
        web01.pune.example.in: {}
        web02.pune.example.in: {}
  vars:
    ansible_user: deploy
```

*inventory.yml generated from a small hosts.ini with a web range, one app host and two :vars sections.*

Ranges come out expanded and hosts without variables appear as `{}`, which is valid YAML for an empty mapping. Tidy the file afterwards and put ranges back if you like, then run the diff again. When it prints `same hosts, groups and values`, the two files are interchangeable.

---

## 6. The Silent Skip

Here is the part of Yuvan's file that caused the incident. web05 and web06 were indented two spaces too little, so they became siblings of `hosts` instead of entries inside it.

```yaml
---
all:
  children:
    web:
      hosts:
        web01.pune.example.in:
        web02.pune.example.in:
      web05.pune.example.in:
      web06.pune.example.in:
```

*Valid YAML, so yamllint is happy. The meaning is wrong.*

The yaml plugin looks at every key under a group. Only `hosts`, `vars` and `children` mean something. Anything else is skipped, and how loudly depends on its value.

![How the yaml plugin treats a key under a group, top to bottom. The black node is a key under a group, for example web05:. The question is whether it is vars, children or hosts. If yes, it is parsed normally. If no and the value is empty, it is skipped and only shown at -vvv, highlighted in yellow. If no and the key has values, it is skipped with a warning, shown in grey. The empty case leads to the black guard node: grep for Skipping and count the hosts.](../images/ansible-yaml-inventory/1796031948566-573202679.png)

*Yuvan's two hosts took the yellow path, which prints nothing at normal verbosity.*

```bash
ansible web -i inventory.yml --list-hosts
ansible-inventory -i inventory.yml --graph -vvv 2>&1 | grep Skipping
```

```plaintext
  hosts (2):
    web01.pune.example.in
    web02.pune.example.in
Skipping empty key (web05.pune.example.in) in group (web)
Skipping empty key (web06.pune.example.in) in group (web)
```

*ansible-core 2.21 on the broken file. The Skipping lines appear only with -vvv.*

> **Note**
> 
> If a misplaced host has variables under it, Ansible prints a warning like "Skipping unexpected key (web05.pune.example.in) in group (web), only "vars", "children" and "hosts" are valid". A bare host with nothing under it gets no warning at all. That is the dangerous case.

---

## 7. Yuvan's Inventory, Fixed Properly

Fixing two lines of indentation took ten seconds. Making sure it could never happen silently again took one afternoon.

1. **Patch first:** fix the indentation and rerun the OpenSSH playbook with `--limit web05.pune.example.in,web06.pune.example.in`.
2. **Confirm the tree:** `ansible-inventory --graph` now lists six web servers.
3. **Add a guard script:** fail when Ansible skips a key or the host count is wrong.
4. **Run it in CI:** every pull request that touches `inventory.yml` runs the script with the expected count.
5. **Set the default:** add `inventory = inventory.yml` under `[defaults]` in `ansible.cfg`, so nobody runs a play against an old copy.

```bash
#!/usr/bin/env bash
set -euo pipefail

inv="${1:?usage: check-inventory.sh inventory.yml expected_hosts}"
expected="${2:?usage: check-inventory.sh inventory.yml expected_hosts}"

yamllint -d relaxed "$inv"

if ansible-inventory -i "$inv" --graph -vvv 2>&1 | grep -q "Skipping"; then
  echo "FAIL: Ansible skipped keys in $inv" >&2
  ansible-inventory -i "$inv" --graph -vvv 2>&1 | grep "Skipping" >&2
  exit 1
fi

actual=$(ansible all -i "$inv" --list-hosts | tail -n +2 | wc -l | tr -d ' ')
if [ "$actual" -ne "$expected" ]; then
  echo "FAIL: expected $expected hosts, found $actual" >&2
  exit 1
fi
echo "OK: $actual hosts, no skipped keys"
```

*check-inventory.sh. It passes shellcheck.*

```plaintext
$ ./check-inventory.sh inventory.yml 10
FAIL: Ansible skipped keys in inventory.yml
Skipping empty key (web05.pune.example.in) in group (web)
Skipping empty key (web06.pune.example.in) in group (web)

$ ./check-inventory.sh inventory.yml 10
OK: 10 hosts, no skipped keys
```

*The first run is on the broken file, the second after the fix.*

When two more servers arrived the next month, the first pull request failed in CI because the expected count was still 10. Yuvan bumped it to 12, the check passed, and the next patch run reported all 12 hosts.

> 💡 **What changed**
> 
> The YAML did not get safer by itself. Yuvan stopped trusting a green play and started checking what the inventory actually contains: the tree with --graph, the types with --host, and the skips with -vvv. A wrong file now fails in review, not in a security scan.

---

## 8. Common Myths

**✅ Pros**

- Reality: yamllint only checks YAML syntax and style; a host at the wrong depth is still valid YAML.
- Reality: YAML and INI build the same groups and follow the same variable precedence.
- Reality: a green play only covers the hosts the inventory gave it.
- Reality: ansible-inventory converts INI to YAML in one command.

**❌ Cons**

- Myth: if yamllint passes, the inventory is correct.
- Myth: YAML inventories are a newer feature with different rules.
- Myth: failed=0 means every server in the fleet was patched.
- Myth: moving to YAML means rewriting every host by hand.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Host indented at the level of hosts: | Host is skipped with no warning | Run the guard script and check --graph |
| hosts written as a list with dashes | The file fails to parse | Write hosts as a mapping ending in colons |
| Tabs or mixed indentation | YAML parsing fails | Use two spaces and run yamllint |
| Unquoted 3.10 or 0644 | Stored as 3.1 or the number 420 | Quote versions and file modes |
| Converting without --export | Group vars copied onto every host | Use --list --yaml --export |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Which keys can a group have in YAML? | hosts, vars and children, each a mapping |
| Why choose YAML over INI? | Real types, nested data, same syntax as playbooks |
| How do you convert INI to YAML? | ansible-inventory --list --yaml --export, then diff the graphs |
| A play skipped hosts. Where do you look? | --list-hosts, --graph, and -vvv for Skipping lines |
| What does 0644 become in YAML? | The integer 420, so quote file modes |

#### A weak answer and a strong one

> A YAML inventory is the same as INI but in YAML format, so it is easier to read.

> A YAML inventory is a tree from all, where each group has hosts, vars and children as mappings, and values keep real types. I convert INI with ansible-inventory --export and diff the --graph output. The trap is indentation: a bare host at the wrong level is skipped and only shows at -vvv. We once missed patching two servers that way, so CI now fails on any Skipping line or a wrong host count.

The strong answer explains the structure, gives the conversion command and shows a guardrail that came from a real failure.

---

## 11. Try This Today

Everything here runs locally with ansible-core and touches no servers, so it is free. Install it with `pipx install ansible-core` if needed.

- **Build:** an `inventory.yml` with `all`, a `web` group using a range, an `app` group with two hosts and group vars.
- **Inspect:** run `ansible-inventory -i inventory.yml --graph` and `--host` on one app host, and note which values have quotes.
- **Break it:** move one web host two spaces to the left and run `ansible web --list-hosts`, then the same with `-vvv`.
- **Guard it:** save the check script, run it with the right count, and watch it fail on the broken file.

---

## 12. Key Takeaways

- A YAML inventory is a tree from all, and every group uses only hosts, vars and children.
- Values keep YAML types, so quote versions, file modes and words like yes that must stay text.
- ansible-inventory --list --yaml --export converts an INI inventory, and --graph proves the result.
- A bare host at the wrong indentation is skipped silently; -vvv shows a Skipping line.
- Guard inventories in CI with yamllint, a Skipping check and an expected host count.
- Next up is **Host Groups**, which shows how to design groups by role, place and environment, and how to target them safely with patterns.
