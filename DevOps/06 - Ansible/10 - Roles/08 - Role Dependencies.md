# Role Dependencies

*Ansible › Roles*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-role-dependencies

Kartik was a DevOps engineer at an online marketplace in Gurugram. Thirty six app servers ran the company's Java services in Docker, and twelve of them hosted both the payments API on port 8443 and the orders API on port 9443. Each service had its own Ansible role, and each role listed the same helper roles in `meta/main.yml`: `docker` to install the engine and `firewall` to open its port.

On a Thursday evening Kartik ran the usual playbook to roll out a small orders change. Five minutes later the payments dashboard went red on exactly those twelve servers. The firewall role had run twice, once for each service with a different port, and the second run wrote a ruleset that no longer had 8443 in it. For 25 minutes about 1,140 payments failed at checkout. Nothing in the playbook looked wrong. The answer was in how Ansible handles role dependencies, and in one rule about when a dependency runs again.

![Map of this topic. A black header node says Role Dependencies and points to six parts. What a dependency is, a role that runs first. Declaring them, with vars, when and tags. Run order, deepest role first. Run once rules, what happens when a role repeats. Kartik's outage, a firewall run twice. And interview questions, what they really ask.](../images/ansible-role-dependencies/1796032493760-587556509.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Role Dependency Is

> 💡 **In one line**
> 
> A role dependency is another role listed under `dependencies` in a role's `meta/main.yml`; Ansible runs it automatically before the role that lists it, resolves chains deepest first, and by default runs each role only once per play unless it is called with different parameters or allows duplicates.

You saw the `dependencies` key in the previous topic. It answers a simple question: what must already be true on this server before my role can work? A container app role needs Docker. Docker needs the base packages and time settings from `common`. Writing that down in `meta` means nobody has to remember the order.

The play only names the roles it cares about. Ansible pulls in the rest.

```yaml
- name: App servers
  hosts: app_servers
  become: true
  roles:
    - payments_api
    - orders_api
```

*site.yml. Two roles named, three more pulled in through dependencies.*

---

## 2. Declaring Dependencies

Here are Kartik's original `meta` files. Each entry under `dependencies` accepts the same keywords as a role in a play.

```yaml
dependencies:
  - role: common
```

*roles/docker/meta/main.yml*

```yaml
dependencies:
  - role: docker
  - role: firewall
    vars:
      firewall_allowed_ports: [22, 8443]
```

*roles/payments_api/meta/main.yml*

```yaml
dependencies:
  - role: docker
  - role: firewall
    vars:
      firewall_allowed_ports: [22, 9443]
```

*roles/orders_api/meta/main.yml*

Entries can also carry a condition and tags. A batch worker role elsewhere in the same repo pulls in the metrics exporter only when monitoring is turned on.

```yaml
dependencies:
  - role: docker
  - role: node_exporter
    when: monitoring_enabled | default(true) | bool
    tags: [monitoring]
```

*roles/batch_worker/meta/main.yml*

- **role:** the dependency's name, found in the same roles path as any other role.
- **vars:** values passed to that dependency for this use. Parameters written directly on the entry, without `vars`, work too.
- **when:** the condition is applied to every task of the dependency. Here, node_exporter is skipped when monitoring is turned off.
- **tags:** added to every task of the dependency, so `--tags monitoring` can run just that part.

> **Note**
> 
> Dependencies also run when a role is pulled in with `include_role` or `import_role`, not only from a play's `roles:` list.

---

## 3. How Ansible Orders the Chain

Ansible walks the tree before running anything. For each role it first runs that role's dependencies, in the order they are listed, and each of those first runs its own dependencies.

![Dependency tree for payments_api, shown in black at the top as the role listed in the play. It points to docker, dependency 1, and to firewall, dependency 2, with ports 22 and 8443. docker points down to common, its own dependency. At the bottom, in yellow, the resulting run order: common, docker, firewall, payments_api.](../images/ansible-role-dependencies/1796032494784-936215093.png)

*Deepest dependency first, then left to right, then the role itself.*

For a play that lists `payments_api` and then `orders_api`, you would expect common and docker twice. Here is the real run on one of the twelve shared servers, an Ubuntu 24.04 host, with fact gathering and ok details trimmed; your host names will differ.

```bash
ansible-playbook -i inventory.ini site.yml --limit app-ggn-07
```

```plaintext
PLAY [App servers] *************************************************************

TASK [common : Set timezone and base packages] *********************************
ok: [app-ggn-07]

TASK [docker : Install Docker Engine] ******************************************
ok: [app-ggn-07]

TASK [firewall : Render nftables rules] ****************************************
changed: [app-ggn-07]

TASK [payments_api : Start payments container] *********************************
ok: [app-ggn-07]

TASK [firewall : Render nftables rules] ****************************************
changed: [app-ggn-07]

TASK [orders_api : Start orders container] *************************************
ok: [app-ggn-07]

RUNNING HANDLER [firewall : Reload nftables] ***********************************
changed: [app-ggn-07]
```

Read it slowly. `common` and `docker` ran once. `firewall` ran twice. The next section explains exactly why.

---

## 4. Run Once: The Deduplication Rules

Within one play, Ansible runs a role only once if every request for it looks the same. As soon as the parameters differ, it treats the request as a new run.

| Situation | How many times the role runs | Why |
|---|---|---|
| Two roles depend on `docker` with no vars | Once | Same role, same parameters, so it is deduplicated |
| Two roles pass `firewall` identical vars | Once | Parameters match exactly |
| Two roles pass `firewall` different vars | Once per distinct set | Ansible sees two different role calls |
| The dependency's meta sets `allow_duplicates: true` | Every time it is listed | Deduplication is switched off for that role |
| The role is used in a second play | Again in that play | Deduplication only works inside one play |

You might reach for `--list-tasks` to check the order before a run. Be careful. It shows every place a role is pulled in, before deduplication happens.

```bash
ansible-playbook -i inventory.ini site.yml --list-tasks
```

```plaintext
playbook: site.yml

  play #1 (app_servers): App servers	TAGS: []
    tasks:
      common : Set timezone and base packages	TAGS: []
      docker : Install Docker Engine	TAGS: []
      firewall : Render nftables rules	TAGS: []
      payments_api : Start payments container	TAGS: []
      common : Set timezone and base packages	TAGS: []
      docker : Install Docker Engine	TAGS: []
      firewall : Render nftables rules	TAGS: []
      orders_api : Start orders container	TAGS: []
```

*Output from ansible-core 2.21. common and docker appear twice here, yet ran only once in the real run.*

So `--list-tasks` is good for seeing the full tree, but only a real run, or a `--check` run against a test host, shows what was deduplicated and what ran again.

---

## 5. Kartik's Outage, Explained

The firewall role renders one complete nftables file from a list of ports, then a handler reloads it.

```yaml
- name: Render nftables rules
  ansible.builtin.template:
    src: nftables.conf.j2
    dest: /etc/nftables.conf
    owner: root
    group: root
    mode: "0644"
    validate: /usr/sbin/nft -c -f %s
  notify: Reload nftables
```

*roles/firewall/tasks/main.yml*

```plaintext
#!/usr/sbin/nft -f
flush ruleset

table inet filter {
  chain input {
    type filter hook input priority 0; policy drop;
    ct state established,related accept
    iif "lo" accept
    tcp dport { {{ firewall_allowed_ports | join(', ') }} } accept
  }
}
```

*roles/firewall/templates/nftables.conf.j2*

Each run writes the *whole* file. The first run allowed 22 and 8443. The second run, with different vars, rewrote it to allow 22 and 9443. The handler was notified twice but ran once at the end, and it loaded the last version.

![The real run order on a shared server, in two rows. Row one, left to right: common runs once for both app roles. docker also runs once for both, because it is deduplicated. firewall runs with ports 22 and 8443. Row two: payments_api starts its container. firewall runs again, in yellow, because its vars are different, now with ports 22 and 9443. orders_api starts its container. Finally, in black, the handler reloads nftables and port 8443 is now closed.](../images/ansible-role-dependencies/1796032517727-694639060.png)

*Different vars made the firewall run twice, and the last run won.*

> 💡 **The real lesson**
> 
> Dependencies are perfect for roles that do the same thing every time, like `common` and `docker`. A role that owns one shared file, like a firewall ruleset, should run once with the full answer, not once per caller with a piece of it.

---

## 6. Dependencies, an Explicit roles List, or include_role

|  | meta dependencies | Explicit roles list in the play | include_role in tasks |
|---|---|---|---|
| Who decides the order | The role itself | The playbook author | The task position |
| Visible in the playbook | No, hidden in meta | Yes, every role listed | Yes, at that task |
| Best for | Hard requirements like docker | Shared config with one owner | Conditional or looped roles |
| Risk | Surprise reruns with different vars | Someone forgets a role | Harder to read long task lists |

Many teams mix them. Hard, identical requirements go in `meta`. Anything that combines inputs from several roles, such as firewall ports, users or sysctl values, goes in the play once with the merged answer.

---

## 7. Kartik's Fix, Step by Step

1. **Map the tree:** ran `--list-tasks` and found every role pulled in more than once.
2. **Keep identical dependencies:** `docker` and `common` stayed in the app roles' meta, because they never take different vars.
3. **Remove the shared one:** deleted `firewall` from both app roles' `meta/main.yml`.
4. **One firewall call:** listed `firewall` once in the play with every port the group needs.
5. **Test on one host:** ran with `--limit app-ggn-07 --check --diff` and confirmed the rendered file had 22, 8443 and 9443.
6. **Roll out:** ran on all 36 servers; firewall ran once per host and both APIs stayed reachable.

```yaml
dependencies:
  - role: docker
```

*roles/payments_api/meta/main.yml and roles/orders_api/meta/main.yml after the fix*

```yaml
- name: App servers
  hosts: app_servers
  become: true
  roles:
    - role: firewall
      vars:
        firewall_allowed_ports: [22, 8443, 9443]
    - payments_api
    - orders_api
```

*site.yml after the fix*

On app-ggn-07 the next run showed one firewall task, one handler, and a rendered rule of `tcp dport { 22, 8443, 9443 } accept`.

---

## 8. Common Myths

**✅ Pros**

- Reality: a shared dependency runs once per play when its parameters match, even if many roles list it.
- Reality: different vars on the same dependency make it run again, once per distinct set.
- Reality: --list-tasks shows every reference; deduplication happens only during the real run.
- Reality: ansible-playbook never downloads a missing dependency; it must already be in the roles path.

**❌ Cons**

- Myth: if five roles depend on common, common runs five times.
- Myth: a dependency always runs exactly once, whatever you pass it.
- Myth: --list-tasks shows exactly what will run.
- Myth: listing a dependency in meta installs it automatically.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passing different vars to a role that owns one file | Later runs overwrite earlier ones | Run it once in the play with merged input |
| Deep chains five roles long | Nobody can predict the order | Keep chains to one or two levels |
| Trusting --list-tasks for deduplication | You expect reruns that never happen | Check a real or --check run on one host |
| Hiding every role in meta | The playbook no longer shows what runs | Keep shared config roles explicit |
| Setting allow_duplicates everywhere | Slow plays and repeated restarts | Use it only on roles built to repeat |

---

## 10. Interview Questions on This Topic

Role dependency questions are a favourite way to see if someone has run Ansible at scale.

| Question | What a strong answer includes |
|---|---|
| How do you declare a role dependency? | dependencies in meta/main.yml, with optional vars, when and tags |
| In what order do dependencies run? | Deepest first, in listed order, before the role that needs them |
| Does a shared dependency run many times? | Once per play with the same parameters; again with different ones |
| How do you force a role to run each time? | allow_duplicates: true in that role's meta |
| When would you avoid meta dependencies? | For shared config that needs one merged input, or when visibility matters |

#### A weak answer and a strong one

> Dependencies make one role run another role first. You list them in meta.

> Dependencies live in meta/main.yml and run before the role that lists them, deepest first. Within a play Ansible deduplicates: a dependency with the same parameters runs once, but different vars make it run again, and allow_duplicates turns deduplication off. I keep identical requirements like docker in meta, and I run roles that own one shared file, like the firewall, once in the play with merged input. We learned that after two app roles passed different ports to our firewall role and the second run closed port 8443 for 25 minutes.

The strong answer covers order, deduplication and its exceptions, a design rule, and a real incident that shows the candidate has seen it break.

---

## 11. Try This Today

You can reproduce Kartik's outage safely on your laptop in about 20 minutes, using only `localhost` and the free `debug` module.

- **Create five roles:** `common`, `docker`, `firewall`, `payments_api` and `orders_api`, each with one `debug` task that prints its name.
- **Wire the meta files:** copy the three meta files from section 2, without node_exporter.
- **Run it:** use a play with `hosts: localhost` and `connection: local`, and count how many times each role prints.
- **Compare:** run `--list-tasks` on the same play and note what it shows twice.
- **Experiment:** give both app roles identical firewall vars, then add `allow_duplicates: true` to docker's meta, and watch the output change each time.

---

## 12. Key Takeaways

- Role dependencies are listed in meta/main.yml and run before the role that needs them, deepest first.
- Each dependency entry can carry vars, when and tags, just like a role in a play.
- Within one play a role runs once with the same parameters, again with different ones, and every time with allow_duplicates.
- --list-tasks shows every reference; only a real or check run shows what was deduplicated.
- Keep identical requirements in meta and run roles that own shared files once with merged input.
- Next up is **Galaxy Roles (Concept)**, which shows how to find, install and pin roles written by the community instead of building every one yourself.
