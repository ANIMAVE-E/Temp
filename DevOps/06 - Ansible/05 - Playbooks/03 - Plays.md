# Plays

*Ansible › Playbooks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-plays

Charvi was a DevOps engineer at a bus and train ticket booking startup in Gurugram. The platform ran on 10 Ubuntu servers: 2 HAProxy load balancers, 6 app servers and 2 PostgreSQL servers. Everything was managed by one playbook with one play, `hosts: all`, and 52 tasks. Each task decided where it belonged with a line like `when: "'app' in group_names"`. Every run showed hundreds of *skipped* lines, and people had stopped reading them.

Two problems came out of that one play in the same month. First, a typo, `'databse' in group_names`, meant the PostgreSQL tuning tasks had been silently skipped on both database servers for three weeks. Second, at 8:40 PM on a Friday, a release restarted all 6 app servers at the same moment. For about 4 minutes roughly 9,000 people trying to book weekend tickets saw `502 Bad Gateway`. Charvi's lead asked for a simple thing: database first, then app servers two at a time, then the load balancers. The tool for that is the play.

![Map of this topic. A black header node says Plays and points to six parts. What a play is, hosts mapped to tasks. Several plays in order, db then app then lb. One play or many, Charvi's 52 task play. Inside one play, from pre_tasks to post_tasks. Play keywords such as hosts, serial and become. And interview questions, what they really ask.](../images/ansible-plays/1796031936501-481875396.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Play Is

> 💡 **In one line**
> 
> A play is one item in a playbook's top level list that maps a set of hosts to an ordered list of tasks, together with settings such as become, vars and serial that apply to that whole group of hosts.

A playbook is a list of plays, and Ansible runs them top to bottom. Each play answers three questions: **which hosts** (`hosts:`), **how** (keywords like `become`, `serial`, `gather_facts`) and **what** (`tasks`, plus optional `pre_tasks`, `post_tasks`, `handlers` and `roles`).

The only keyword every play needs is `hosts`. A play with no tasks is legal but does nothing except gather facts.

---

## 2. One Big Play or Several Plays

|  | One play on hosts: all | One play per tier |
|---|---|---|
| Targeting | when: group_names checks on every task | hosts: db, hosts: app, hosts: lb |
| Typo in a group name | Tasks silently skipped | Play matches no hosts and warns |
| Order between tiers | Mixed, task by task | Whole db play finishes before app starts |
| Rolling restarts | serial applies to all 10 hosts | serial: 2 only on the app play |
| Output | Hundreds of skipped lines | Short, grouped by tier |
| Reading the file | 52 tasks, each with a condition | Three short plays, no conditions |

Conditions are still useful, for example to handle Ubuntu and Red Hat differently. But if a condition only exists to pick a group of hosts, it belongs in `hosts:`, and that means a separate play.

---

## 3. Anatomy of a Play

Here is Charvi's new `site.yml`. Three plays, one per tier, in the order the business asked for.

```yaml
---
- name: Prepare database servers
  hosts: db
  become: true

  tasks:
    - name: Install PostgreSQL 16
      ansible.builtin.apt:
        name: postgresql-16
        state: present
        update_cache: true

- name: Roll out the booking app
  hosts: app
  become: true
  serial: 2
  max_fail_percentage: 0
  vars:
    app_version: "4.7.2"

  tasks:
    - name: Install the release package
      ansible.builtin.apt:
        deb: "https://repo.example.in/booking_{{ app_version }}_amd64.deb"

    - name: Restart the booking service
      ansible.builtin.systemd_service:
        name: booking
        state: restarted

    - name: Wait until the health check passes
      ansible.builtin.uri:
        url: "http://{{ ansible_host }}:8080/health"
        status_code: 200
      register: health
      retries: 10
      delay: 3
      until: health.status == 200

- name: Reload the load balancers
  hosts: lb
  become: true

  tasks:
    - name: Reload haproxy
      ansible.builtin.systemd_service:
        name: haproxy
        state: reloaded
```

*site.yml: three plays. Only the app play has serial and its own vars.*

| Play keyword | What it does | Example |
|---|---|---|
| name | Label shown in the PLAY line of the output | Roll out the booking app |
| hosts | Host pattern from the inventory (required) | app, db:lb, all:!lb |
| become / become_user | Run tasks with sudo, as root or another user | become: true |
| gather_facts | Run the setup module first (default true) | gather_facts: false |
| vars / vars_files | Variables for this play only | app_version: "4.7.2" |
| serial | Run the whole play on batches of hosts | 2, "25%", or [1, 5, "50%"] |
| max_fail_percentage | Stop the play if more than this share of a batch fails | 0 means any failure stops it |
| any_errors_fatal | One failure on any host stops all hosts | true |
| strategy | How tasks are scheduled (default linear) | free |
| order | Order hosts are processed in | sorted, shuffle |

#### Host patterns

The `hosts:` value is a pattern, not just a group name. With Charvi's inventory of 10 hosts:

| Pattern | Meaning | Hosts matched |
|---|---|---|
| app | One group | 6 |
| app:db | Union: app or db | 8 |
| all:!lb | Everything except lb | 8 |
| app:!app-01 | app without one host | 5 |
| app:&canary | Intersection: in both groups | Only hosts in both |

Check a pattern before trusting it. This is the output of `ansible-playbook -i inventory.ini site.yml --list-hosts` with ansible-core 2.21, trimmed to the second play:

```plaintext
  play #2 (app): Roll out the booking app	TAGS: []
    pattern: ['app']
    hosts (6):
      app-06
      app-02
      app-04
      app-03
      app-05
      app-01
```

The listing order is not the run order. During a run Ansible follows the inventory order, unless the play sets `order`.

---

## 4. Running Several Plays in Order

![Multi play run in two rows. Top row: site.yml with three plays, in black, then play 1 on db with db-01 and db-02, then play 2 on app with serial 2, in yellow. Bottom row: three batches, in yellow, with two app servers each, then play 3 on lb which reloads haproxy, and finally the PLAY RECAP for all 10 hosts in black.](../images/ansible-plays/1796031937584-925182093.png)

*Plays run one after another. serial splits only the app play into batches of two.*

A play finishes on all its hosts before the next play starts. Inside the app play, `serial: 2` runs the *entire* play, all three tasks, on two servers before touching the next two, so four app servers are always serving traffic. With `max_fail_percentage: 0`, if the health check fails in batch one, the play stops before more servers are touched. In current Ansible a stopped play also ends the run, so the load balancer play does not start either.

A run against the 10 servers produces output in this shape (task lines trimmed; your order may differ):

```plaintext
PLAY [Prepare database servers] ************************************************
TASK [Gathering Facts] *********************************************************
TASK [Install PostgreSQL 16] ***************************************************

PLAY [Roll out the booking app] ************************************************
TASK [Gathering Facts] *********************************************************
TASK [Install the release package] *********************************************
changed: [app-01]
changed: [app-02]
...
PLAY [Roll out the booking app] ************************************************
...
PLAY [Roll out the booking app] ************************************************
...
PLAY [Reload the load balancers] ***********************************************
...
PLAY RECAP *********************************************************************
app-01                     : ok=4    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
db-01                      : ok=2    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
lb-01                      : ok=2    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

The `PLAY [Roll out the booking app]` header appears three times, once per batch of two. That is the easiest way to confirm `serial` is working.

---

## 5. Inside One Play: The Order of Sections

A play can have more than `tasks`. When it does, Ansible runs the sections in a fixed order, no matter how you arrange them in the file.

![Order inside one play, in two rows. Top row: gather facts unless turned off, then pre_tasks in yellow for draining and checks, then handlers run if notified. Bottom row: roles then tasks in yellow for the main work, then handlers run again if notified, then post_tasks in black, followed by their own handlers.](../images/ansible-plays/1796031938537-659603029.png)

*Handlers are flushed after each section, so a restart notified in pre_tasks happens before roles and tasks start.*

- **pre_tasks:** work that must happen first, such as taking a server out of the load balancer or checking free disk space.
- **roles:** reusable bundles of tasks; they run before the play's own `tasks`. Roles get their own module later in this course.
- **tasks:** the main list.
- **post_tasks:** work after the main change, such as putting the server back into the load balancer or posting to Slack.
- **handlers:** tasks that run only when notified, for example a restart after a config change. They have their own topic in this module.

---

## 6. What Carries Over Between Plays

Plays are separate, but they share one run. Some things survive from one play to the next and some do not. Charvi tested it with two small plays on `db-01`: the first set a fact with `set_fact` and also had a play variable, the second printed both.

```yaml
- name: Show
  ansible.builtin.debug:
    msg: "{{ db_ready }} {{ play_var | default('undefined') }}"
```

```plaintext
    "msg": "True undefined"
```

| Item | Visible in later plays? | Why |
|---|---|---|
| Gathered facts | Yes | Stored per host for the whole run |
| set_fact and register results | Yes | Saved on the host, available as hostvars |
| Play vars and vars_files | No | Scoped to the play that defines them |
| Inventory group_vars and host_vars | Yes | Belong to the host, not the play |
| become, serial, gather_facts | No | Each play sets its own |

> 💡 **Use this on purpose**
> 
> A first play can collect information, for example the primary database's IP, with `set_fact`. Later plays read it through `hostvars['db-01']`. That is how multi tier playbooks pass data between tiers without hardcoding it.

---

## 7. Charvi's Rollout, Done Right

1. **Split by tier:** one play each for `db`, `app` and `lb`, and delete every `group_names` condition.
2. **Check targets:** `--list-hosts` shows 2, 6 and 2 hosts. The old *databse* typo can no longer hide.
3. **Batch the app play:** `serial: 2` with a health check task and `max_fail_percentage: 0`.
4. **Dry run:** `--check --diff`, then the PostgreSQL tuning that had been skipped is finally applied to both database servers.
5. **Release:** run the full playbook at the usual evening slot and watch the three app batches go by.

The next Friday release went out at 8:40 PM again. It took 11 minutes, the app play printed its header three times, and the load balancer logs showed zero 502 errors.

---

## 8. Common Myths

**✅ Pros**

- Reality: a playbook can hold as many plays as you need, and most real ones have several.
- Reality: facts and set_fact values do carry across plays in the same run.
- Reality: serial batches the whole play, not just one task.
- Reality: plays always run top to bottom; only hosts inside a play run in parallel.

**❌ Cons**

- Myth: one playbook means one play.
- Myth: nothing at all is shared between plays.
- Myth: serial makes each task wait for the previous host.
- Myth: separate plays in one file run in parallel.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| hosts: all with when on group_names | Typos skip tasks silently | One play per group in hosts: |
| No serial on app servers | All servers restart at once | serial: 2 or "25%" with a health check |
| Expecting play vars in the next play | Variable is undefined | Use group_vars or set_fact |
| Not checking the pattern | Play hits the wrong or zero hosts | Run --list-hosts first |
| Gathering facts when not needed | Slow runs on large fleets | gather_facts: false on plays that never use facts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a play? | Maps a host pattern to ordered tasks with play level settings |
| Why use several plays? | Different groups, different settings, strict order between tiers |
| What does serial do? | Runs the whole play in host batches for rolling updates |
| What runs first in a play? | Facts, pre_tasks, roles, tasks, post_tasks, handlers after each |
| Do variables carry between plays? | Facts and set_fact yes, play vars no |

#### A weak answer and a strong one

> A play is a part of the playbook where you write the hosts and tasks.

> A play maps a host pattern from the inventory to an ordered list of tasks, with settings like become, vars and serial for that group. I write one play per tier, for example db, then app with serial 2 and a health check, then the load balancers, because plays run in order and each finishes before the next. Facts and set_fact values carry across plays, but play vars do not. Splitting a 52 task play this way removed 4 minutes of 502s from our releases.

The strong answer defines the play, explains ordering and serial, covers variable scope and ends with a real result.

---

## 11. Try This Today

Free, safe, about 20 minutes on your laptop. No servers needed.

- **Fake fleet:** write an inventory with groups `lb`, `app` and `db` where every host has `ansible_connection=local`.
- **Three plays:** write one play per group using only `ansible.builtin.debug` tasks and `gather_facts: false`.
- **Patterns:** run `ansible 'all:!lb' -i inventory.ini --list-hosts` and try `app:db`.
- **Batches:** add `serial: 2` to the app play and count how many times its PLAY header appears.
- **Scope:** set a fact in play one and a play var, then print both in play two and confirm which one is undefined.

---

## 12. Key Takeaways

- A play maps a host pattern to ordered tasks, with settings that apply to that group only.
- Use one play per tier instead of hosts: all with group conditions.
- Plays run top to bottom; serial batches the whole play for rolling updates.
- Inside a play the order is facts, pre_tasks, roles, tasks, post_tasks, with handlers after each section.
- Facts and set_fact values carry across plays; play vars do not.
- Next up is **Tasks**, which looks closely at the individual steps inside a play: names, modules, arguments and the options that control them.
