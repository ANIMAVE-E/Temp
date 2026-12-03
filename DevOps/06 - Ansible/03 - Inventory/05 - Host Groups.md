# Host Groups

*Ansible › Inventory*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-host-groups

Esha worked on the platform team of a grocery delivery startup in Chennai. Orders flowed through 18 Linux servers split across two data centres: six nginx web servers, eight servers running the orders API and four PostgreSQL machines, half in Mumbai and half in Chennai. Every server was in the Ansible inventory, grouped by role and by city.

One Tuesday at 7:40 PM, peak dinner time, a config change needed the orders API restarted on the four Chennai API servers only. Esha typed `ansible 'api:chennai' -m ansible.builtin.systemd_service -a 'name=orders-api state=restarted' --become` and pressed Enter. The colon does not mean "api in chennai". It means "api or chennai". Ansible restarted the orders API on all eight API servers at once and tried to restart it on five Chennai web and database servers that do not even run it. For about 90 seconds no API server in either city was taking orders, and 2,300 checkouts failed. The command did exactly what it was told. Esha had just never learned what groups and patterns really say.

![Map of this topic. At the top is a black header node, Host Groups, pointing to a dashed box with six parts. What a group is, a named set of hosts. The two free groups, all and ungrouped. Many groups per host, by role and location. Patterns with colon, ampersand and exclamation mark. Checking first with --list-hosts and --limit. And Esha's restart, 13 hosts instead of 4.](../images/ansible-host-groups/1796032131976-926716346.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Host Group Is

> 💡 **In one line**
> 
> A host group is a named set of hosts in the Ansible inventory, so a play, an ad hoc command or a variable file can refer to many servers by one name instead of listing them one by one.

Groups do three jobs. They are **targets**: `hosts: api` in a play means every server in the api group. They are **variable scopes**: values in `group_vars/api.yml` apply to every api host. And they are **documentation**: reading the group list tells a new teammate how the fleet is organised.

A group lives only in the inventory. The servers do not know which groups they are in, and nothing changes on a machine when you add it to a group. That makes groups cheap to create, and it is also why a wrong group or a wrong pattern can reach the wrong servers so easily.

---

## 2. The Two Groups You Get for Free

Every inventory has two groups even if you never write them.

- **all:** contains every host in the inventory. `hosts: all` reaches the whole fleet, which is useful for read only checks and dangerous for anything else.
- **ungrouped:** contains hosts that belong to no group except all. In a well kept inventory it is empty, so a host appearing there usually means someone forgot to place it.

You can see both at the top of any `--graph` output. If `ungrouped` lists a server, that server will be missed by every play that targets a role group.

---

## 3. Designing Groups by Role and Location

Good groups answer the questions you ask during real work: which servers run the API, which ones are in Chennai, which one gets a change first. Here is Esha's inventory. Each host appears once under its role and once under its city.

```yaml
---
all:
  vars:
    ansible_user: deploy
  children:
    web:
      hosts:
        web-mum-[1:3].example.in:
        web-che-[1:3].example.in:
    api:
      hosts:
        api-mum-[1:4].example.in:
        api-che-[1:4].example.in:
    db:
      hosts:
        db-mum-[1:2].example.in:
        db-che-[1:2].example.in:
    mumbai:
      hosts:
        web-mum-[1:3].example.in:
        api-mum-[1:4].example.in:
        db-mum-[1:2].example.in:
    chennai:
      hosts:
        web-che-[1:3].example.in:
        api-che-[1:4].example.in:
        db-che-[1:2].example.in:
    canary:
      hosts:
        api-che-1.example.in:
```

*inventory.yml with all 18 servers. It passes yamllint and ansible-core 2.21 parses it cleanly.*

| Kind of group | Examples | Answers the question |
|---|---|---|
| Role | web, api, db, cache | What does this server do? |
| Location | mumbai, chennai, ap_south_1 | Where is it? |
| Environment | prod, staging, dev | How careful must I be? |
| Rollout | canary, batch_a, batch_b | Which servers change first? |
| Operating system | ubuntu, rhel | Which package manager and paths apply? |

#### Naming rules

Use lowercase letters, digits and underscores, and do not start with a digit. Group names become variable names in places like `groups['chennai']`, so Ansible warns about dashes and dots. A group called `web-servers` still works, but every run prints this line from ansible-core 2.21:

```plaintext
[WARNING]: Invalid characters were found in group names but not replaced, use -vvvv to see details
```

Host names can contain dashes freely. The rule is only about group names.

---

## 4. One Host, Many Groups

A host can sit in as many groups as you like. api-che-2 is in `api` because of its role and in `chennai` because of its city, and like every host it is also in `all`.

![One host in several groups. Three groups point down to one host. The api role group with 8 hosts, highlighted in yellow. The chennai location group with 9 hosts. The all group, which holds every host always, in grey. They all point to the black node api-che-2.example.in, listed in two groups. From the host an arrow leads to group_names, which holds api and chennai.](../images/ansible-host-groups/1796032133091-878032594.png)

*Groups overlap. That is what makes them useful and what makes patterns matter.*

Inside a play, two magic variables expose this. `group_names` lists the groups of the current host, and `groups` maps every group name to its hosts. Both ad hoc commands below run the debug module on the control node only, so they touch no servers. Output is from ansible-core 2.21.

```bash
ansible api-che-2.example.in -i inventory.yml -m ansible.builtin.debug -a var=group_names
ansible localhost -i inventory.yml -m ansible.builtin.debug -a "msg={{ groups['chennai'] | length }}"
```

```plaintext
api-che-2.example.in | SUCCESS => {
    "group_names": [
        "api",
        "chennai"
    ]
}
localhost | SUCCESS => {
    "msg": 9
}
```

Notice that `group_names` does not include `all`. Templates often use it, for example `{% if 'canary' in group_names %}` to turn on extra logging on canary servers only.

---

## 5. Targeting Groups with Patterns

A pattern is the string after `hosts:` in a play, or the first argument of an ad hoc command. Groups become powerful when you combine them.

| Pattern | Meaning | Hosts in Esha's inventory |
|---|---|---|
| `api` | Every host in api | 8 |
| `api:chennai` | In api **or** in chennai (union) | 13 |
| `api:&chennai` | In api **and** in chennai (intersection) | 4 |
| `api:&chennai:!canary` | API in Chennai, but not the canary | 3 |
| `api[0:1]` | The first two hosts of api, counting from 0 | 2 |
| `~api-che-[12]` | Host names matching a regular expression | 2 |

You may also see a comma used instead of a colon, as in `api,chennai`. It means the same union. Always wrap patterns in single quotes in the shell, because `!` and `&` mean something to bash.

![How Ansible resolves the pattern api:&chennai:!canary, in two rows. First row: the black node Pattern, api:&chennai:!canary, leads to Union first, api with 8 hosts, which leads to Then intersect, &chennai with 4 hosts, highlighted in yellow. Second row: Then exclude, !canary with 3 hosts, leads to the black Result node, api-che-2, 3 and 4.](../images/ansible-host-groups/1796032134414-765391445.png)

*Ansible applies plain groups first, then every &, then every !, whatever order you write them in.*

Because of that fixed order, `'!canary:&chennai:api'` gives the same three hosts. The order you type does not change the result. The operator you type does.

---

## 6. Checking Before You Run

`--list-hosts` resolves the pattern and prints the hosts without connecting to anything. It is the cheapest safety check in Ansible. Here is the command Esha should have run first, with output from ansible-core 2.21:

```bash
ansible 'api:chennai' -i inventory.yml --list-hosts
ansible 'api:&chennai' -i inventory.yml --list-hosts
```

```plaintext
  hosts (13):
    api-mum-1.example.in
    api-mum-2.example.in
    api-mum-3.example.in
    api-mum-4.example.in
    api-che-1.example.in
    api-che-2.example.in
    api-che-3.example.in
    api-che-4.example.in
    web-che-1.example.in
    web-che-2.example.in
    web-che-3.example.in
    db-che-1.example.in
    db-che-2.example.in
  hosts (4):
    api-che-1.example.in
    api-che-2.example.in
    api-che-3.example.in
    api-che-4.example.in
```

Thirteen hosts against four is impossible to miss when it is on the screen. For playbooks, `--limit` narrows the play's own `hosts:` further and never widens it. It accepts the same patterns.

---

## 7. Esha's Restart, Done Properly

After the incident Esha replaced the ad hoc habit with a small playbook. The play targets the role group, and the city comes from `--limit` at run time, so one file serves both data centres.

```yaml
---
- name: Restart the orders API
  hosts: api
  become: true
  serial: 2
  tasks:
    - name: Restart orders-api
      ansible.builtin.systemd_service:
        name: orders-api
        state: restarted
```

*restart-api.yml. It passes yamllint and ansible-playbook --syntax-check. serial: 2 restarts two servers at a time, so the rest keep serving orders.*

```bash
ansible-playbook -i inventory.yml restart-api.yml --limit 'chennai:!canary' --list-hosts
```

```plaintext
playbook: restart-api.yml

  play #1 (api): Restart the orders API	TAGS: []
    pattern: ['api']
    hosts (3):
      api-che-3.example.in
      api-che-4.example.in
      api-che-2.example.in
```

*Output from ansible-core 2.21. Hosts can appear in any order here.*

1. **Preview:** run the playbook with `--list-hosts` and read the count out loud.
2. **Canary first:** run it with `--limit canary` and watch error rates for five minutes.
3. **Then the rest:** run it with `--limit 'chennai:!canary'`; serial keeps two of the three serving while the others restart.
4. **Write it down:** the runbook shows the exact command with quotes, not a description of it.

The next config change went out the following Tuesday at 7:45 PM, in the middle of dinner orders again. One canary, then three servers two at a time. The checkout error graph did not move.

> 💡 **What changed**
> 
> The inventory was already good: clear role and city groups and a canary. What changed was reading patterns as set operations. Colon is union, ampersand is intersection, exclamation is exclusion, and --list-hosts shows the result before anything runs.

---

## 8. Common Myths

**✅ Pros**

- Reality: api:chennai is a union, every host in either group.
- Reality: a host can be in any number of groups at once.
- Reality: --limit can only shrink the hosts a play targets.
- Reality: adding a server to a group changes nothing until a play runs.

**❌ Cons**

- Myth: api:chennai means API servers that are in Chennai.
- Myth: each host belongs to exactly one group.
- Myth: --limit can add hosts that the play's hosts line does not match.
- Myth: group membership is stored on the servers themselves.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using : when you mean :& | Union hits far more hosts than intended | Write api:&chennai and preview it |
| Patterns without quotes | bash expands ! and treats & as background | Always wrap patterns in single quotes |
| Dashes in group names | A warning on every run, awkward in Jinja2 | Use lowercase and underscores |
| New server left in ungrouped | Role plays never touch it | Check ungrouped in --graph after each change |
| hosts: all for a risky change | The whole fleet changes at once | Target a role group, add --limit and serial |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the default groups? | all holds every host; ungrouped holds hosts with no other group |
| Can a host be in two groups? | Yes; group_names lists them, and variables from both apply |
| How do you target API servers in one city? | api:&city, previewed with --list-hosts |
| What order are patterns applied in? | Plain groups, then &, then !, regardless of how they are written |
| How do you restart a service safely across a group? | Canary group first, then --limit, serial and a preview |

#### A weak answer and a strong one

> Host groups are sections in the inventory file. You put servers under them and use the group name in the playbook.

> A host group is a named set of hosts used for targeting and for group variables, and a host can be in many groups, usually by role, location and environment. Patterns combine them: colon is union, ampersand is intersection, exclamation is exclusion. I always preview with --list-hosts. We once restarted every API server in two cities because someone wrote api:chennai instead of api:&chennai, so our runbooks now use a canary group, --limit and serial.

The strong answer treats patterns as set operations and backs it up with a habit that came from a real outage.

---

## 11. Try This Today

All of this runs locally with ansible-core. `--list-hosts` and the debug module never connect to the made up servers, so it costs nothing.

- **Build:** the inventory above with role groups, city groups and a canary group.
- **Predict, then check:** write down how many hosts `api:chennai`, `api:&chennai` and `api:&chennai:!canary` should match, then run each with `--list-hosts`.
- **Reorder:** try `'!canary:&chennai:api'` and confirm the result does not change.
- **Inspect:** print `group_names` for one host and `groups['mumbai'] | length` on localhost.

---

## 12. Key Takeaways

- A host group is a named set of hosts used for targeting, for variables and as documentation.
- all and ungrouped always exist; a host in ungrouped is usually a mistake.
- One host can be in many groups, such as a role group and a location group.
- In patterns, colon is union, ampersand is intersection and exclamation is exclusion, applied in that order.
- Preview with --list-hosts, roll out with a canary group, --limit and serial.
- Next up is **Child Groups**, which nests groups inside groups so one name like prod or chennai can cover many role groups at once.
