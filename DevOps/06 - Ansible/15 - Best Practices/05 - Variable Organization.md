# Variable Organization

*Ansible › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-variable-organization

Saanvi was a DevOps engineer at a logistics startup in Hyderabad. Delivery partners used the company app to upload a photo as proof of delivery, and those uploads landed on 18 nginx web servers managed by Ansible. One Tuesday a teammate shipped a cleaned up version of the nginx role and rolled it out to 6 servers first with `--limit`, as a canary. Within an hour, partners in Kukatpally and Gachibowli started calling support. Photos above 1 MB were failing with `413 Request Entity Too Large`.

The group variables clearly said `nginx_client_max_body_size: 20m`. Saanvi checked them three times. It took 3 hours, and 4,200 failed uploads, to find the reason. The same variable was defined in seven different files: the role defaults, the role `vars` folder, `group_vars/all`, `group_vars/web`, two `host_vars` files and a `vars:` block inside one playbook. The new role version had moved the value into `vars/main.yml` with `1m`, and role vars quietly beat group variables.

Nothing in Ansible was broken. The project simply had no rule for where a variable should live. This lesson is that rule.

![Map of this topic. A black header node reads Variable Organization and points to six parts. One home per value: the layering rule. Which layer wins: precedence traps. Where layers live: defaults, group_vars and host_vars. Checking the result: ansible-inventory --host. Secrets beside config: vars plus vault files. Interview questions: what they really ask.](../images/ansible-variable-organization/1796032745128-472254199.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Variable Organization Means

> 💡 **In one line**
> 
> Variable organization is the habit of giving every Ansible variable exactly one deliberate home, chosen by who should be able to change it and how widely it applies, so anyone can answer "where does this value come from" in seconds.

Ansible lets you define a variable in more than twenty places. That freedom is useful, but it also means two people can put the same variable in two places and both feel correct. Ansible then picks a winner using its **variable precedence** rules, and the loser is silently ignored.

Good organization does not fight precedence. It uses only a few layers, gives each layer one job, and writes that down for the team. The result is a project where the folder a value sits in already tells you why it is there.

---

## 2. The Layers You Actually Need

In daily work, almost every well run project uses the same five layers. The table goes from the weakest to the strongest.

| Layer | File | Its one job | Example |
|---|---|---|---|
| Role defaults | roles/nginx/defaults/main.yml | Safe values that work anywhere and are meant to be overridden | nginx_worker_connections: 1024 |
| Group variables for all | inventories/production/group_vars/all/ | Facts true for every host in that environment | env_name: production |
| Group variables per group | inventories/production/group_vars/web/ | What differs by server role or region | nginx_client_max_body_size: 20m |
| Host variables | inventories/production/host_vars/web3.prod.internal.yml | Rare exceptions for one machine | nginx_worker_connections: 8192 |
| Role vars | roles/nginx/vars/main.yml | Internal constants nobody should change | nginx_conf_path: /etc/nginx/nginx.conf |

Notice where role vars sit. They are not the weakest layer, they are one of the strongest. A value in `roles/nginx/vars/main.yml` beats every group and host variable from the inventory. That is exactly what hit Saanvi's canary servers.

Play `vars:`, `set_fact` and extra variables with `-e` also exist. Treat them as tools for special cases, not as places to store configuration.

---

## 3. A Project Layout That Keeps Values Findable

This is the structure Saanvi moved the team to. Each environment gets its own inventory folder, and the variables for that environment live right beside its hosts file.

```plaintext
ansible/
  site.yml
  inventories/
    production/
      hosts.yml
      group_vars/
        all/
          main.yml
        web/
          main.yml
          vault.yml
      host_vars/
        web3.prod.internal.yml
    staging/
      hosts.yml
      group_vars/
        all/
          main.yml
  roles/
    nginx/
      defaults/main.yml
      vars/main.yml
      tasks/main.yml
```

*One inventory folder per environment, with group_vars and host_vars next to the hosts file.*

Because `group_vars` sits next to the inventory, running against staging can never load a production value by accident. Switching environments is just a different `-i` path.

#### The role keeps its own safe defaults

```yaml
nginx_listen_port: 80
nginx_worker_connections: 1024
nginx_client_max_body_size: 1m
nginx_log_retention_days: 14
```

*roles/nginx/defaults/main.yml: every variable is prefixed with the role name.*

```yaml
nginx_package_name: nginx
nginx_conf_path: /etc/nginx/nginx.conf
```

*roles/nginx/vars/main.yml: only constants the role depends on, never tunable settings.*

#### The inventory says what this environment needs

```yaml
env_name: production
ntp_server: time.aws.com
timezone: Asia/Kolkata
```

*inventories/production/group_vars/all/main.yml*

```yaml
nginx_worker_connections: 4096
nginx_client_max_body_size: 20m
app_db_password: "{{ vault_app_db_password }}"
```

*inventories/production/group_vars/web/main.yml*

```yaml
nginx_worker_connections: 8192
```

*inventories/production/host_vars/web3.prod.internal.yml: web3 also handles bulk uploads from warehouses.*

![How one variable resolves. In a top row from left to right: role defaults set workers to 1024, group_vars/web sets workers to 4096, and host_vars/web3 sets workers to 8192, highlighted in yellow. Below that are two black outcome nodes: web1 and web2 end up with 4096, and web3 ends up with 8192.](../images/ansible-variable-organization/1796032746533-707641305.png)

*Each layer overrides the one before it only where it really needs to.*

---

## 4. Secrets Sit Next to Config, Not Inside It

Passwords and API keys belong to a group just like any other value, so they live in the same group folder. The trick is to split them into two files.

- **main.yml:** plain text, readable in code review, and it refers to the secret by name: `app_db_password: "{{ vault_app_db_password }}"`.
- **vault.yml:** encrypted with Ansible Vault, holding only `vault_` prefixed variables.

```bash
ansible-vault encrypt inventories/production/group_vars/web/vault.yml
grep -rn "vault_app_db_password" inventories/production/group_vars/web/
```

*Encrypt the secrets file once, then search plain files to see where the secret is used.*

```plaintext
Encryption successful
inventories/production/group_vars/web/main.yml:3:app_db_password: "{{ vault_app_db_password }}"
```

The search only finds the reference in `main.yml`, because `vault.yml` is now ciphertext. A reviewer can still see that `app_db_password` exists and where its value comes from, without ever seeing the password itself.

> **Note**
> 
> Ansible loads every file inside a group folder such as group_vars/web/, in alphabetical order. That is why main.yml and vault.yml can sit side by side without any include statement.

---

## 5. Proving Where a Value Comes From

Organization is only useful if you can check it. Two commands do most of the work. The outputs below come from the layout above, run with ansible-core 2.21 on a laptop.

#### What does the inventory give one host?

```bash
ansible-inventory -i inventories/production --host web3.prod.internal --ask-vault-pass | grep nginx_
```

*`ansible-inventory --host` merges group_vars and host_vars for one host. It needs the vault password because the group folder has an encrypted file.*

```plaintext
Vault password:
    "nginx_client_max_body_size": "20m",
    "nginx_worker_connections": 8192,
```

This command only sees the inventory layers. Role defaults and role vars are not included, so it cannot show the trap that hit Saanvi.

#### What will the play really use?

For the final answer, run a debug task inside the role, or run the play in check mode and look at the values.

```plaintext
TASK [nginx : Show the values this host will get] ******************************
ok: [web1.prod.internal] => {
    "msg": "port=80 workers=4096 body=20m env=production"
}
ok: [web2.prod.internal] => {
    "msg": "port=80 workers=4096 body=20m env=production"
}
ok: [web3.prod.internal] => {
    "msg": "port=80 workers=8192 body=20m env=production"
}
```

Port 80 came from role defaults, body size from group_vars/web, 8192 from host_vars and env_name from group_vars/all. Every value can be traced to exactly one file.

---

## 6. A Small Script That Finds Duplicate Definitions

Saanvi did not want to discover the next duplicate during an incident, so the team added this script to CI. It lists every variable name defined in more than one variables file, skipping encrypted vault files.

```bash
#!/usr/bin/env bash
set -euo pipefail
root="${1:-.}"
find "$root" \( -path '*/defaults/*' -o -path '*vars/*' \) -name '*.yml' ! -name 'vault.yml' -print0 |
  xargs -0 grep -HoE '^[a-z_][a-z0-9_]*:' |
  awk -F: '{count[$2]++; files[$2] = files[$2] " " $1} END {for (v in count) if (count[v] > 1) print count[v], v, files[v]}' |
  sort -rn
```

*var-dupes.sh: find picks role defaults, role vars, group_vars and host_vars files; grep pulls top level keys; awk counts them.*

```plaintext
3 nginx_worker_connections  ./roles/nginx/defaults/main.yml ./inventories/production/group_vars/web/main.yml ./inventories/production/host_vars/web3.prod.internal.yml
2 timezone  ./inventories/staging/group_vars/all/main.yml ./inventories/production/group_vars/all/main.yml
2 ntp_server  ./inventories/staging/group_vars/all/main.yml ./inventories/production/group_vars/all/main.yml
2 nginx_client_max_body_size  ./roles/nginx/defaults/main.yml ./inventories/production/group_vars/web/main.yml
2 env_name  ./inventories/staging/group_vars/all/main.yml ./inventories/production/group_vars/all/main.yml
```

Not every duplicate is a bug. A default overridden once per environment is the design. What you look for is a variable in a role's `vars` folder that also appears in the inventory, or a name defined in four or five places. Those are the ones that surprise people.

ansible-lint helps too. Its `var-naming[no-role-prefix]` rule flags role variables that do not start with the role name, which stops two roles from fighting over a generic name like `port`.

```plaintext
var-naming[no-role-prefix]: Variables names from within roles should use nginx_ as a prefix. (vars: max_body)
roles/nginx/defaults/main.yml:4:1
```

---

## 7. Common Myths

**✅ Pros**

- Reality: role vars are among the strongest layers, so only constants belong there.
- Reality: five layers with clear jobs beat twenty layers used randomly.
- Reality: secrets live in the same group folder, split into an encrypted vault.yml.
- Reality: ansible-inventory shows inventory layers only; check role values with a debug task.

**❌ Cons**

- Myth: vars/main.yml is just a safer place for role defaults.
- Myth: more places to define variables means more flexibility.
- Myth: secrets need a completely separate folder structure.
- Myth: ansible-inventory --host shows every value the play will use.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting tunable settings in role vars | Inventory overrides are silently ignored | Use defaults/main.yml for anything users may change |
| Dumping everything into group_vars/all | Nobody knows which values are truly universal | Keep all for facts that apply to every host |
| Many host_vars files for small tweaks | Hosts drift apart and debugging slows down | Create a group for hosts that share the tweak |
| Short names like port or user | Two roles overwrite each other | Prefix with the role name, such as nginx_port |
| Secrets in the same file as config | Whole file must be encrypted and reviews go blind | Use main.yml plus vault.yml with vault_ names |
| Using -e for permanent config | Values exist only in someone's shell history | Move them into the right group_vars file |

---

## 9. Interview Questions on This Topic

Interviewers like this topic because it shows whether a candidate has maintained a real Ansible project or only written single playbooks.

| Question | What a strong answer includes |
|---|---|
| Where do you put role variables meant to be overridden? | defaults/main.yml, the lowest precedence, prefixed with the role name |
| What is the difference between role defaults and role vars? | Defaults are weakest; role vars beat inventory group and host vars |
| How do you separate environments? | One inventory folder per environment with its own group_vars and host_vars |
| How do you store secrets with normal variables? | main.yml refers to vault_ variables kept in an encrypted vault.yml |
| How do you find where a value comes from? | ansible-inventory --host for inventory layers, a debug task for the final value |

#### A weak answer and a strong one

> I put variables in group_vars and host_vars, and if something is wrong I check the precedence order.

> Each variable has one home based on who should change it. Tunables go in role defaults with the role prefix, environment values in group_vars under that environment's inventory, rare exceptions in host_vars, and only constants in role vars because those beat the inventory. Secrets sit beside config as vault_ variables in an encrypted vault.yml. We once lost 3 hours because a value moved into role vars, so now CI runs a script that flags duplicate definitions.

The strong answer gives a rule, explains the role vars trap and ends with a real fix the candidate can talk about.

---

## 10. Saanvi's Fix, Step by Step

Here is how the team cleaned up the project over two afternoons, without changing a single resolved value.

1. **Record the current truth:** run the playbook in check mode with a debug task and save the values every host gets today.
2. **Find duplicates:** run `var-dupes.sh` and list every variable defined in more than one place.
3. **Pick one home:** for each variable, decide its layer using the rule in the diagram below.
4. **Move tunables out of role vars:** `nginx_client_max_body_size` went back to `defaults/main.yml`.
5. **Split secrets:** move passwords into `vault.yml` and reference them from `main.yml`.
6. **Compare:** run the same debug play again and confirm every host gets exactly the values from step 1.
7. **Guard it:** add `var-dupes.sh` and ansible-lint to the pipeline.

![Decision flow for where a variable should live, from top to bottom. First question, in yellow: is it a secret? If yes, put it in vault.yml as a vault_ variable, shown as a black node. If no, ask: should users override it? If no, it goes in role vars, vars/main.yml. If yes, ask: does it differ by environment or group? If no, it goes in role defaults, defaults/main.yml. If yes, ask: only one host? If yes, use host_vars with one file per host. If no, use group_vars with one folder per group.](../images/ansible-variable-organization/1796032747817-942688850.png)

*Four questions decide the home of almost every variable.*

> 💡 **What changed**
> 
> A month later the product team asked for 25 MB uploads. Saanvi changed one line in inventories/production/group_vars/web/main.yml, ran the play on staging, then production, and was done in 10 minutes. Nobody had to search seven files, and no canary server disagreed with the rest.

---

## 11. Try This Today

This exercise needs only Python and pip, so it is free and runs on your laptop or WSL.

- **Install:** `python3 -m pip install ansible-core ansible-lint` inside a virtual environment.
- **Build:** create the layout from section 3 with one role, two inventories and a debug task that prints three variables.
- **Break it:** add `nginx_client_max_body_size: 1m` to `roles/nginx/vars/main.yml` and run `ansible-playbook -i inventories/production site.yml -c local`. Watch group_vars lose.
- **Fix it:** move the line back to defaults, run the play again, then run the duplicate script and ansible-lint.

---

## 12. Key Takeaways

- Give every variable one home, chosen by who should change it and how widely it applies.
- Role defaults hold tunables; role vars hold constants, because they beat inventory variables.
- Keep group_vars and host_vars inside each environment's inventory folder.
- Store secrets beside config as vault_ variables in an encrypted vault.yml.
- Check with ansible-inventory --host for inventory layers and a debug task for final values.
- Next up is **Inventory Organization**, which shows how to structure hosts, groups and environments so the variable layout in this lesson stays clean as you grow.
