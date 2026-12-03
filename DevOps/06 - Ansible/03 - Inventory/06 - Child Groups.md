# Child Groups

*Ansible › Inventory*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-child-groups

Harsh ran infrastructure for a health insurance company in Gurugram. Policy renewals, about 2,400 on a normal weekday, went through nine production servers and four staging ones, all managed by Ansible. The inventory had grown one group at a time, and the payment gateway mode, `live` or `sandbox`, was copied into four different group sections. Harsh decided to clean it up: one `prod` parent group that holds every production group, with `payment_gateway_mode: live` set once, and `sandbox` as the safe default for everything else.

The change was reviewed, merged and used for the Monday release at 11 AM. By 11:47 support had a queue of angry calls. Every renewal payment on the six production app servers was going to the gateway's test environment, so customers reached a payment page that could never complete. In those 47 minutes, 1,140 renewals failed. The cause was one missing letter. Under `prod`, Harsh had written the child `prod_ap` instead of `prod_app`. Ansible created a new, empty group with that name, said nothing, and the real app servers never became part of `prod`. They fell back to the sandbox default from `all`.

![Map of this topic. At the top is a black header node, Child Groups, pointing to a dashed box with six parts. Groups inside groups, written with children and :children. Two ways to slice a fleet, by environment and by role. Reading the tree with --graph prod. How variables flow, where the deeper group wins. The empty child trap, one missing letter. And Harsh's renewals, 1,140 failed in 47 minutes.](../images/ansible-child-groups/1796032319795-320579868.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Child Group Is

> 💡 **In one line**
> 
> A child group is a group listed inside another group, so the parent automatically contains every host of its children, and its variables flow down to them unless a deeper group overrides them.

In the last topic, groups were flat: web, api, chennai. Child groups add a hierarchy. `prod` can contain `prod_web`, `prod_app` and `prod_db`. Targeting `prod` reaches all nine servers, and a variable set on `prod` reaches all nine too.

You have been using a parent group from the start. `all` is the parent of every other group, which is why its variables act as defaults. A child group simply lets you build the same kind of relationship yourself, as many levels deep as you need.

---

## 2. Writing Children in YAML and INI

In YAML, a parent has a `children` key, and each child is a group with its own `hosts`, `vars` and `children`. A child can be defined right there or elsewhere in the file and referred to by name with an empty value.

```yaml
---
all:
  vars:
    ansible_user: deploy
    payment_gateway_mode: sandbox
  children:
    prod:
      vars:
        payment_gateway_mode: live
      children:
        prod_web:
          hosts:
            web-p[1:2].ggn.example.in:
        prod_app:
          hosts:
            app-p[1:6].ggn.example.in:
        prod_db:
          hosts:
            db-p1.ggn.example.in:
    staging:
      children:
        stg_web:
          hosts:
            web-s1.ggn.example.in:
        stg_app:
          hosts:
            app-s[1:2].ggn.example.in:
        stg_db:
          hosts:
            db-s1.ggn.example.in:
    web:
      children:
        prod_web:
        stg_web:
    app:
      children:
        prod_app:
        stg_app:
    db:
      children:
        prod_db:
        stg_db:
```

*inventory.yml after the fix. It passes yamllint and ansible-core 2.21 parses it into 13 hosts.*

In INI, the same parent is a section whose name ends in `:children`, listing group names, one per line.

```plaintext
[prod_web]
web-p[1:2].ggn.example.in

[prod_app]
app-p[1:6].ggn.example.in

[prod_db]
db-p1.ggn.example.in

[prod:children]
prod_web
prod_app
prod_db

[prod:vars]
payment_gateway_mode=live
```

*The prod part written as hosts.ini. ansible-inventory --graph prod gives the same tree.*

---

## 3. Two Ways to Slice One Fleet

Look at the bottom of the YAML file. `prod_app` is a child of `prod` and also a child of `app`. A group can have any number of parents. That lets you build a grid: environment parents across the top, role parents down the side, and small leaf groups where they meet. Every host is written exactly once, in its leaf group.

![Child groups forming a grid. Two yellow parent groups sit at the top: prod, the environment parent with 9 hosts, and app, the role parent with 8 hosts. prod points to prod_web with 2 hosts and to prod_app with 6 hosts. app points to prod_app and to stg_app with 2 hosts. prod_app, in black, has two parents. Below it are its hosts, app-p1 to app-p6, listed only once.](../images/ansible-child-groups/1796032320541-379716922.png)

*prod_app sits under both prod and app, so its six hosts are reachable by environment and by role.*

| You target | Hosts | Typical use |
|---|---|---|
| `prod` | 9 | Security patches for all of production |
| `app` | 8 | A Java upgrade on every app server, both environments |
| `prod_app` | 6 | The Monday release |
| `app:&prod` | 6 | Same six hosts, built from the two parents |
| `staging` | 4 | Trying a change before production |

Leaf groups carry the hosts, parents carry the meaning. A good rule is that a host should appear in exactly one leaf group, and every leaf group should sit under exactly one environment parent.

---

## 4. Reading the Tree

`ansible-inventory --graph` takes an optional group name and prints only that branch. This is the fastest way to see what a parent really contains. Output is from ansible-core 2.21 on the fixed file:

```bash
ansible-inventory -i inventory.yml --graph prod
ansible prod -i inventory.yml --list-hosts | head -1
ansible 'app:&prod' -i inventory.yml --list-hosts | head -1
```

```plaintext
@prod:
  |--@prod_web:
  |  |--web-p1.ggn.example.in
  |  |--web-p2.ggn.example.in
  |--@prod_app:
  |  |--app-p1.ggn.example.in
  |  |--app-p2.ggn.example.in
  |  |--app-p3.ggn.example.in
  |  |--app-p4.ggn.example.in
  |  |--app-p5.ggn.example.in
  |  |--app-p6.ggn.example.in
  |--@prod_db:
  |  |--db-p1.ggn.example.in
  hosts (9):
  hosts (6):
```

Nesting can go deeper, for example `prod` containing `prod_gurugram` containing `prod_gurugram_app`. Ansible refuses loops: if `a` contains `b` and `b` contains `a`, parsing fails with "Adding group 'b' as child to 'a' creates a recursive dependency loop". Two or three levels are enough for most fleets.

---

## 5. How Variables Flow Down

When the same variable is set on several groups, Ansible needs a winner. The rules for groups are short.

- **Deeper beats shallower:** a child group's value beats its parent's, and every group beats `all`.
- **Host beats group:** a variable set on the host itself beats every group value.
- **Same depth, alphabetical:** when two groups at the same depth set the same variable, the one whose name sorts later wins.
- **ansible_group_priority:** a number set as a group variable that changes the order for groups at the same depth. Higher wins, and the default is 1.

![How app-p3 gets its payment_gateway_mode, top to bottom. The grey node all sets the mode to sandbox. The yellow node prod, at depth 1, sets the mode to live. prod_app, at depth 2, can override it again. Host variables beat every group. The black result node says app-p3 gets live.](../images/ansible-child-groups/1796032321164-369612744.png)

*Each level down can override the one above it. Nothing below prod changes the value, so live wins.*

```bash
ansible-inventory -i inventory.yml --host app-p3.ggn.example.in
ansible-inventory -i inventory.yml --host app-s1.ggn.example.in
```

```plaintext
{
    "ansible_user": "deploy",
    "payment_gateway_mode": "live"
}
{
    "ansible_user": "deploy",
    "payment_gateway_mode": "sandbox"
}
```

*Output from ansible-core 2.21. The production host gets live, the staging host keeps the safe default.*

#### When two parents disagree

Suppose app-p1 is also in `gurugram` with `log_retention_days: 30` and in `team_payments` with `log_retention_days: 90`, both at depth 1. On ansible-core 2.21, `--host` shows 90, because `team_payments` sorts after `gurugram`. Adding `ansible_group_priority: 10` under `gurugram`'s vars flips the answer to 30. Group names should never decide behaviour by accident, so set each variable on one parent and use priority only when there is no other way.

---

## 6. The Empty Child Trap

Here is the line that cost Harsh 47 minutes.

```yaml
    prod:
      vars:
        payment_gateway_mode: live
      children:
        prod_web:
        prod_ap:
        prod_db:
```

*The prod section as it was merged. prod_ap with an empty value is valid YAML.*

In YAML, a child named with an empty value either points to an existing group or creates a new one. Ansible cannot tell a typo from a new group, so it creates `prod_ap` with no hosts and prints nothing, even at `-vvv`. The graph shows it, if you look:

```plaintext
@prod:
  |--@prod_web:
  |  |--web-p1.ggn.example.in
  |  |--web-p2.ggn.example.in
  |--@prod_ap:
  |--@prod_db:
  |  |--db-p1.ggn.example.in
```

*ansible-inventory --graph prod on the broken file. prod_ap has no hosts under it.*

> **Note**
> 
> INI behaves differently. A [prod:children] section that names an undefined group makes ansible-core 2.21 reject the file with "Section [prod:children] includes undefined group 'prod_ap'". Moving to YAML removed that safety net, so the check has to come from you.

A short script catches it. It reads the inventory as JSON and lists every child group that has neither hosts nor children of its own.

```bash
#!/usr/bin/env bash
set -euo pipefail

inv="${1:?usage: empty-groups.sh inventory.yml}"

empty=$(ansible-inventory -i "$inv" --list | jq -r '
  del(._meta) as $g
  | [$g[] | .children[]?] | unique[]
  | select(. != "ungrouped")
  | select((($g[.].hosts // []) + ($g[.].children // [])) | length == 0)')

if [ -n "$empty" ]; then
  echo "FAIL: these child groups have no hosts:" >&2
  echo "$empty" >&2
  exit 1
fi
echo "OK: every child group has hosts"
```

*empty-groups.sh. It passes shellcheck and needs jq.*

```plaintext
$ ./empty-groups.sh inventory.yml
FAIL: these child groups have no hosts:
prod_ap

$ ./empty-groups.sh inventory.yml
OK: every child group has hosts
```

*The first run is on the broken file, the second after the fix.*

---

## 7. Harsh's Inventory, Fixed Properly

1. **Stop the damage:** fix the name to `prod_app`, confirm `--host app-p3.ggn.example.in` shows `live`, and redeploy the six app servers.
2. **Guard the tree:** run `empty-groups.sh` in CI on every change to the inventory.
3. **Guard the values:** in CI, assert that every host in `prod` resolves `payment_gateway_mode` to `live`, using `ansible-inventory --host`.
4. **Make the default loud:** the app now refuses to start in sandbox mode when its hostname starts with `app-p`, so a wrong value fails at deploy instead of at the payment page.
5. **Review the graph:** paste `ansible-inventory --graph prod` into the pull request whenever groups change.

The next restructure, splitting `prod` by city, touched 40 lines of the inventory. CI caught a misspelt child on the first push, and the release that week went out with every renewal going to the live gateway.

> 💡 **What changed**
> 
> Harsh's idea was right: set a value once on a parent and let it flow down. What was missing was proof that the parent contained what everyone assumed. --graph shows the tree, --host shows the result, and a small script makes an empty child impossible to merge.

---

## 8. Common Myths

**✅ Pros**

- Reality: in YAML, a misspelt child silently becomes a new empty group.
- Reality: a group can have many parents, which is how environment and role grids work.
- Reality: the deeper group wins, so a child can override its parent.
- Reality: two or three levels cover most fleets, and loops are rejected.

**❌ Cons**

- Myth: Ansible warns you when a child group does not exist.
- Myth: each group can belong to only one parent.
- Myth: a parent group's variables always win over its children.
- Myth: deeper nesting always makes an inventory better organised.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Misspelt child name in YAML | An empty group, and hosts miss parent vars | Run empty-groups.sh and read --graph |
| Same variable on two sibling parents | Alphabetical order picks the winner | Set each variable on one parent only |
| Listing hosts in parent and leaf groups | Duplicates that are hard to keep in sync | Put hosts only in leaf groups |
| A leaf under both prod and staging | Values from both environments mix | One environment parent per leaf |
| Risky defaults in all | A missed parent falls back to them | Make all defaults safe or fail loudly |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you nest groups in YAML and INI? | A children key in YAML, a [parent:children] section in INI |
| Can a group have two parents? | Yes; environment and role parents over shared leaf groups |
| Parent and child set the same variable. Who wins? | The deeper child group, and host vars beat both |
| Two groups at the same depth disagree? | Later name alphabetically, unless ansible_group_priority says otherwise |
| How do you catch a wrong child name? | --graph, plus a CI check for empty child groups |

#### A weak answer and a strong one

> Child groups are groups inside other groups. You use them to organise the inventory.

> A child group sits inside a parent, so the parent targets all of its hosts and passes its variables down, with the deeper group winning on conflicts and alphabetical order or ansible_group_priority deciding between siblings. I build a grid of environment and role parents over leaf groups that hold each host once. In YAML a misspelt child silently becomes an empty group, which once sent our production payments to sandbox, so CI now fails on any empty child group.

The strong answer covers targeting, precedence, a design pattern and a real guardrail, in about thirty seconds.

---

## 11. Try This Today

This runs locally with ansible-core and jq, touches no servers and costs nothing.

- **Build:** the grid inventory above with `prod`, `staging`, `web`, `app` and `db` parents over six leaf groups.
- **Count:** predict the hosts in `prod`, `app` and `app:&prod`, then check each with `--list-hosts`.
- **Break it:** rename one child under `prod` to a misspelt name, run `--graph prod` and `--host` on an affected host.
- **Guard it:** save `empty-groups.sh`, watch it fail on the broken file and pass after the fix.

---

## 12. Key Takeaways

- A child group sits inside a parent, so the parent reaches all of its hosts and passes its variables down.
- Use children in YAML and [parent:children] in INI; a group can have many parents but no loops.
- Deeper groups win, host vars beat groups, and same depth ties go alphabetically unless ansible_group_priority is set.
- In YAML a misspelt child becomes a silent empty group, so read --graph and fail CI on empty children.
- Keep hosts in leaf groups once, and give every leaf exactly one environment parent.
- Next up is **Group Variables**, which moves these values out of the inventory into group_vars files that are easier to review and reuse.
