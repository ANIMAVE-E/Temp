# Multiple Notifications

*Ansible › Handlers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-multiple-notifications

Yuvan ran the edge layer at a payments startup in Chennai. Ten nginx servers terminated TLS for the UPI payment status API, and an Ansible role called `edge` managed them. Over two years, five different engineers had added tasks to that role, and each one had added a handler of their own: `Restart nginx after main config`, `Restart nginx for site`, `Restart nginx after cert`. Three handlers, all doing the same thing.

Every 60 days the TLS certificate renewed, and the renewal playbook usually changed the certificate, the key and the site config together. Each change fired its own handler, so nginx restarted three times on every server within about ten seconds. Each restart dropped around 150 in flight requests, so one renewal cost roughly 4,500 failed status checks, and the support team got a burst of "payment stuck" tickets every two months. Then a renewal with a mismatched key went out, the restart handler ran before anything tested the config, and nginx refused to start on all ten servers for six minutes. Yuvan decided to learn exactly how Ansible handles more than one notification.

![Map of this topic. A black header node says Multiple Notifications and points to six parts. Many tasks, one handler, which runs once per host. One task, many handlers, the notify list. Run order, by definition and not by notify. listen topics, one name for many handlers. Across roles and flushes, when a handler runs twice. And interview questions, what they really ask.](../images/ansible-multiple-notifications/1796032353936-877294093.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multiple Notifications Means

> 💡 **In one line**
> 
> Multiple notifications covers both directions of the link between tasks and handlers: many tasks can notify one handler, which still runs once per host per flush, and one task can notify many handlers, which then run in the order they are defined, not the order they were notified.

Handlers are matched by name. A notification is just a request: "please run the handler called X on this host at the next flush". Ansible keeps a set of these requests per host. A set cannot hold the same entry twice, which is the whole reason a handler notified five times runs once.

Yuvan's three restart handlers broke that protection. They had different names, so Ansible saw three different handlers and ran all three. The fix is not clever code. It is one shared handler, one name, and a deliberate order.

---

## 2. Many Tasks, One Handler

The simplest form is several tasks pointing at the same handler name.

```yaml
- name: Render nginx.conf
  ansible.builtin.template:
    src: nginx.conf.j2
    dest: /etc/nginx/nginx.conf
    owner: root
    group: root
    mode: "0644"
  notify: Reload nginx

- name: Render the payments site
  ansible.builtin.template:
    src: payments.conf.j2
    dest: /etc/nginx/sites-available/payments.conf
    owner: root
    group: root
    mode: "0644"
  notify: Reload nginx
```

*roles/edge/tasks/main.yml, first part. Two tasks, one handler name.*

On a run where both files changed on edge-01, the output from Ansible looks like this; your host names will differ.

```plaintext
TASK [edge : Render nginx.conf] ************************************************
changed: [edge-01]

TASK [edge : Render the payments site] *****************************************
changed: [edge-01]

RUNNING HANDLER [edge : Reload nginx] ******************************************
changed: [edge-01]
```

Two notifications, one reload. The rule is once per host per flush. If edge-02 had changed only one file, it would also get exactly one reload. If edge-03 changed nothing, it gets none.

---

## 3. One Task, Many Handlers

Sometimes one change needs several reactions. Yuvan's host certificate is used by nginx for the public API and also by Fluent Bit, which ships logs to the central log cluster over mutual TLS. A new certificate needs both services to pick it up. `notify` accepts a list.

```yaml
- name: Install the host TLS certificate
  ansible.builtin.copy:
    src: "certs/{{ inventory_hostname }}.pem"
    dest: /etc/ssl/edge/host.pem
    owner: root
    group: root
    mode: "0644"
  notify:
    - Reload nginx
    - Restart fluent-bit
```

*One task, two handlers. Both are queued if this task reports changed.*

| Form | Example | Best used for |
|---|---|---|
| Single name | notify: Reload nginx | One task, one reaction |
| List of names | notify: [Reload nginx, Restart fluent-bit] | One change that affects two services |
| listen topic | notify: nginx config changed | Several handlers that always go together |
| Role prefixed name | notify: "edge : Reload nginx" | Calling one specific handler in another role |
| Same name from many tasks | Three tasks with notify: Reload nginx | Many files feeding one service |

---

## 4. Run Order Comes From the Handlers List

This rule catches almost everyone once. Handlers run in the order they are **written** in the handlers section, not the order tasks notified them, and not the order inside a notify list.

![Run order of handlers on one host. Top row, three task boxes: the nginx.conf task changed, the site config task changed, and the certificate task changed. All three arrows point into a yellow box, the queue for edge-01, where each handler is stored once. From the queue, handlers run top to bottom in the order of the handlers list: first Test nginx config, then Reload nginx, then Restart fluent-bit in black.](../images/ansible-multiple-notifications/1796032354543-94794900.png)

*Notify order does not matter. The handlers list decides the order.*

Yuvan proved it with a tiny playbook on a laptop. The task notified `H c` first and `H a` second, but the handlers list defined `H a` first. On ansible-core 2.21 the output was this.

```plaintext
TASK [Notify in reverse order] *************************************************
changed: [localhost]

RUNNING HANDLER [H a] **********************************************************
ok: [localhost]

RUNNING HANDLER [H c] **********************************************************
ok: [localhost]
```

*H a ran first because it is written first, even though it was notified second.*

That is why the mismatched key took down all ten servers. The restart handler was written above any check, so nothing stood between a bad file and a dead nginx. Order your handlers file deliberately: tests first, reloads next, anything slow or risky last.

---

## 5. listen: One Name, Many Handlers

A notify list works, but every task has to remember the full list. If a new handler is added later, every task needs editing. `listen` flips this around. Handlers subscribe to a topic, and tasks notify the topic.

```yaml
- name: Test nginx config
  ansible.builtin.command: nginx -t
  changed_when: false
  listen: nginx config changed

- name: Reload nginx
  ansible.builtin.service:
    name: nginx
    state: reloaded
  listen: nginx config changed

- name: Restart fluent-bit
  ansible.builtin.service:
    name: fluent-bit
    state: restarted
  listen: host certificate changed
```

*roles/edge/handlers/main.yml. Two topics. The test runs before the reload because it is written first.*

```yaml
- name: Render nginx.conf
  ansible.builtin.template:
    src: nginx.conf.j2
    dest: /etc/nginx/nginx.conf
    owner: root
    group: root
    mode: "0644"
  notify: nginx config changed

- name: Install the host TLS certificate
  ansible.builtin.copy:
    src: "certs/{{ inventory_hostname }}.pem"
    dest: /etc/ssl/edge/host.pem
    owner: root
    group: root
    mode: "0644"
  notify:
    - nginx config changed
    - host certificate changed
```

*Tasks name the event, not the handler. Adding a new handler to a topic needs no task changes.*

- **Test handler:** `nginx -t` with `changed_when: false`. If it fails on a host, that host fails and the reload below it never runs there.
- **Topics are global:** a task in another role, say the `app` role, can notify `nginx config changed` and reach the edge role's handlers.
- **Role prefixed names:** you can also target one handler with `notify: "edge : Reload nginx"`. Quote it, because the colon and space break plain YAML.

> **Note**
> 
> Keep every handler name unique across the play. If two handlers share a name, only one of them runs, and which one wins is not something to rely on. Use listen topics when you want several handlers to answer one call.

---

## 6. When a Handler Runs More Than Once

"Once per host" really means once per host *per flush*. After a flush, the queue is empty again. A notification after that queues the handler again, and it runs again at the next flush.

![A handler running twice in one play, in two rows. First row, left to right: task A changes and notifies Reload nginx, then a yellow flush_handlers where Reload nginx runs, then task B changes and notifies it again. Second row: a yellow box, at the end of tasks Reload nginx runs again, then a black box, two reloads, one per flush.](../images/ansible-multiple-notifications/1796032355180-106671320.png)

*The queue resets at every flush, so a later notify runs the handler again.*

That is usually what you want, because the second change also needs applying. If it is not, move the flush below both tasks. The same applies to plays with `pre_tasks` and `post_tasks`, since each section ends with its own flush.

Handlers can also notify other handlers. A handler that reports *changed* can carry its own `notify`. On current ansible-core, the notified handler runs later in the same flush. Older releases were stricter about order, so writing chains top to bottom is still the safe habit, and a topic is often simpler than a chain.

> 💡 **Think in events, not actions**
> 
> A task should say what happened, such as nginx config changed or host certificate changed. The handlers file decides what to do about it and in what order. That split is what lets five engineers add tasks to one role without adding five restarts.

---

## 7. Yuvan's Renewal, Done Properly

Yuvan rebuilt the edge role in an afternoon and tested it on two staging servers before the next renewal.

1. **Delete duplicates:** the three restart handlers became one `Reload nginx`, since a certificate change only needs a reload.
2. **Add a gate:** a `Test nginx config` handler written above the reload, both listening on `nginx config changed`.
3. **Name events:** tasks notify `nginx config changed` and `host certificate changed` instead of handler names.
4. **Run on staging:** change the certificate, key and site together and confirm one test and one reload per host.
5. **Break it on purpose:** push a mismatched key to staging; `nginx -t` fails and the old config keeps serving.
6. **Roll out:** run the renewal on all ten servers with `serial: 5`.

```plaintext
TASK [edge : Install the host TLS certificate] *********************************
changed: [edge-01]

TASK [edge : Install the host TLS key] *****************************************
changed: [edge-01]

TASK [edge : Render the payments site] *****************************************
changed: [edge-01]

RUNNING HANDLER [edge : Test nginx config] *************************************
ok: [edge-01]

RUNNING HANDLER [edge : Reload nginx] ******************************************
changed: [edge-01]

RUNNING HANDLER [edge : Restart fluent-bit] ************************************
changed: [edge-01]
```

*Three changes, one test, one reload, one Fluent Bit restart.*

The next renewal produced zero failed status checks and zero "payment stuck" tickets. Nginx reloaded once per server and never dropped a connection.

---

## 8. Common Myths

**✅ Pros**

- Reality: a handler runs once per host per flush, however many tasks notify it.
- Reality: handlers run in the order written in the handlers list.
- Reality: after a flush the queue resets, so a later notify runs the handler again.
- Reality: tasks in other roles can reach a handler through a listen topic.

**❌ Cons**

- Myth: three notifications mean three runs of the handler.
- Myth: handlers run in the order they were notified.
- Myth: a handler can never run twice in one play.
- Myth: a role's handlers are private to that role.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Separate handlers that do the same restart | Service restarts several times per run | One shared handler, one name |
| Reload written above the config test | Broken config reaches the reload first | Write the test handler first |
| Duplicate handler names | Only one runs, the other is silently ignored | Keep names unique, use listen |
| Long notify lists copied into every task | A new handler means editing every task | Notify a listen topic instead |
| Unquoted role prefixed notify | YAML parse error on the colon | Quote it: "edge : Reload nginx" |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you have maintained a role that several people changed.

| Question | What a strong answer includes |
|---|---|
| Three tasks notify one handler. How many runs? | Once per host per flush, only on hosts where a task changed |
| In what order do handlers run? | Order written in the handlers list, not notify order |
| What is listen for? | Several handlers answer one topic; tasks name events, not handlers |
| Can a handler run twice in a play? | Yes, once per flush, for example after meta: flush_handlers |
| How do you notify a handler in another role? | A listen topic, or a quoted role prefixed name |

#### A weak answer and a strong one

> You can notify many handlers by giving a list, and they will run one after another after the task.

> Notifications are deduplicated per host, so many tasks notifying one handler give one run per flush. One task can notify a list or a listen topic, and the handlers then run in the order they are written, not the order notified. In our edge role, tasks notify nginx config changed, and two handlers listen: nginx -t first, then reload. That stopped triple restarts during certificate renewals and stopped a bad key from taking nginx down.

The strong answer states the dedupe rule, the order rule and listen, and ties them to a real outage that the design prevents.

---

## 11. Try This Today

This lab runs on your laptop with no servers. Install Ansible with `pipx install ansible-core`, save this as `multi-lab.yml` and run `ansible-playbook multi-lab.yml`.

```yaml
- name: Multiple notification lab
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: First file changed
      ansible.builtin.debug:
        msg: nginx.conf changed
      changed_when: true
      notify: web config changed

    - name: Second file changed
      ansible.builtin.debug:
        msg: site changed
      changed_when: true
      notify:
        - Restart log shipper
        - web config changed

  handlers:
    - name: Test config
      ansible.builtin.debug:
        msg: running nginx -t
      listen: web config changed

    - name: Reload web server
      ansible.builtin.debug:
        msg: reloading nginx
      listen: web config changed

    - name: Restart log shipper
      ansible.builtin.debug:
        msg: restarting fluent-bit
```

*debug tasks only print, so this is safe anywhere.*

- **Check one:** each handler runs once, in the order written, even though the log shipper was notified before the topic.
- **Check two:** move `Restart log shipper` to the top of the handlers list and watch it run first.
- **Check three:** add `ansible.builtin.meta: flush_handlers` between the two tasks and count how often the web handlers run.

---

## 12. Key Takeaways

- Many tasks can notify one handler; it runs once per host per flush, only where something changed.
- One task can notify a list of handlers or a listen topic.
- Handlers run in the order written in the handlers list, so put config tests before reloads.
- listen lets tasks name events and lets handlers in any role answer them.
- After a flush the queue resets, so a later notification runs the handler again.
- Next up is **setup Module**, which shows how Ansible gathers facts about each host, the data behind variables like `ansible_facts['os_family']`.
