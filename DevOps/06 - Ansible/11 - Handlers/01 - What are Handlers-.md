# What are Handlers?

*Ansible › Handlers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-what-are-handlers

Aarav worked on the platform team of a food delivery startup in Hyderabad. Every 30 minutes a Jenkins job ran an Ansible playbook against 25 nginx servers to keep their configuration in shape. The last task in that playbook was simple: restart nginx. It looked harmless, and it had been there since the first week.

Then the support team noticed something odd. About every half hour, a small burst of customers saw a 502 error while placing an order. Aarav pulled the nginx logs and matched the timestamps. Each burst lined up exactly with the playbook run. A restart drops open connections, so on 25 servers, 48 times a day, the playbook was cutting off live orders, around 1,800 failed requests a day, while changing nothing at all in 47 of those 48 runs. The config had not changed. The restart happened anyway.

![Map of this topic. A black header node, What are Handlers?, points to six parts. What a handler is, a task that waits. The problem it solves, restarts on every run. Your first handler, notify plus handlers. When it runs, once at the end. Handlers in roles, handlers/main.yml. Interview questions, what they really ask.](../images/ansible-what-are-handlers/1796032608255-491392324.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Handler Is

> 💡 **In one line**
> 
> A handler is a task that does not run on its own; it runs only when another task reports *changed* and notifies it by name, and then it runs once per host, after the normal tasks finish.

Most Ansible tasks run every time the play runs. A handler is different. It sits in a separate `handlers:` section and waits. A normal task points at it with `notify:`. If that task actually changes something on a host, such as a config file, the handler is queued for that host. If the task reports *ok* because nothing changed, the handler stays asleep.

The classic use is a service action after a config change: reload nginx after its site file changes, restart sshd after `sshd_config` changes, run `systemctl daemon-reload` after a unit file changes. The service is touched only when there is a reason to touch it.

A handler is still an ordinary task underneath. It can use any module, take `become`, `when` or `tags`, and it shows up in the output with its own name. The only difference is who decides when it runs: a change on the host, not its place in the file.

---

## 2. The Problem Handlers Solve

Aarav's playbook is the most common version of the problem. A plain task with `state: restarted` is not idempotent. It restarts the service on every run and always reports changed.

|  | Restart as a normal task | Restart as a handler |
|---|---|---|
| When the service restarts | Every single run | Only when a notifying task changed |
| Runs with nothing changed | Still restarts, drops connections | Does nothing |
| Three config files change | One restart after the task, wherever it sits | One restart after all tasks finish |
| Changed count in the recap | Never zero, so drift is hard to spot | Zero when the server already matches |
| Order of operations | Depends on where you placed the task | Always after the tasks that caused it |

That last point about the recap matters more than it looks. When a healthy server shows `changed=0`, any non zero number is a real signal that something drifted. A playbook that restarts on every run hides that signal forever.

---

## 3. Your First Handler

Here is the nginx part of Aarav's playbook rewritten with a handler. The template task notifies the handler by its exact name.

```yaml
- name: Configure nginx
  hosts: web
  become: true
  tasks:
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: true

    - name: Deploy site config
      ansible.builtin.template:
        src: templates/app.conf.j2
        dest: /etc/nginx/conf.d/app.conf
        owner: root
        group: root
        mode: "0644"
      notify: Reload nginx

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*nginx.yml: the handler lives under handlers, at the same level as tasks.*

- **notify: Reload nginx:** the name must match the handler's `name` exactly, including case.
- **state: reloaded:** asks nginx to reread its config without dropping connections. A restart would stop and start the process.
- **handlers::** a list of tasks with the same syntax as normal tasks. Only the trigger is different.

#### First run, after the template changed

The output below is from two Ubuntu 24.04 web servers; your host names and counts will differ.

```bash
ansible-playbook -i inventory.ini nginx.yml
```

```plaintext
TASK [Install nginx] ***********************************************************
ok: [web-01]
ok: [web-02]

TASK [Deploy site config] ******************************************************
changed: [web-01]
changed: [web-02]

RUNNING HANDLER [Reload nginx] *************************************************
changed: [web-01]
changed: [web-02]

PLAY RECAP *********************************************************************
web-01                     : ok=4    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
web-02                     : ok=4    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

#### Second run, nothing changed

```plaintext
TASK [Deploy site config] ******************************************************
ok: [web-01]
ok: [web-02]

PLAY RECAP *********************************************************************
web-01                     : ok=3    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
web-02                     : ok=3    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

There is no `RUNNING HANDLER` line at all in the second run. Nginx was never touched, and no customer connection was dropped.

---

## 4. How a Handler Gets Triggered

Under the hood the flow is short. Ansible keeps a list of pending handlers for each host and works through it at fixed points in the play.

![How a handler is triggered, from top to bottom. A task runs, here a template writing app.conf. Next, a yellow check: status changed, meaning the file content differs. If yes, the handler is queued for this host only. If no, status ok, nothing is queued and the service is left alone, shown in grey. From the queue, the end of tasks arrives and pending handlers are flushed. Finally the black node: the handler runs once, Reload nginx.](../images/ansible-what-are-handlers/1796032609553-225225012.png)

*The changed status of the notifying task is the only trigger.*

- **Per host:** if the config changed on web-01 but not on web-02, only web-01 reloads.
- **Once per flush:** five tasks can notify the same handler; it still runs once.
- **At the end:** pending handlers run after the `tasks` section, and also after `pre_tasks`, roles and `post_tasks`, each at the end of its own section.

![Timeline for one host in two rows. First row: task 1 changed and notifies Reload nginx, task 2 changed and notifies Reload nginx again, task 3 is ok and sends no notify. Second row: the queue for web-01 holds Reload nginx once, highlighted in yellow, and then a black node shows RUNNING HANDLER, one reload in total.](../images/ansible-what-are-handlers/1796032611767-683801760.png)

*Two notifications, one reload.*

---

## 5. Handlers Inside Roles

In a role, handlers live in their own file, `handlers/main.yml`. Tasks in `tasks/main.yml` notify them by name in exactly the same way.

```yaml
- name: Reload nginx
  ansible.builtin.service:
    name: nginx
    state: reloaded

- name: Restart nginx
  ansible.builtin.service:
    name: nginx
    state: restarted
```

*roles/nginx/handlers/main.yml: a reload for config changes, a restart for package upgrades.*

```yaml
- name: Deploy site config
  ansible.builtin.template:
    src: app.conf.j2
    dest: /etc/nginx/conf.d/app.conf
    mode: "0644"
  notify: Reload nginx
```

*roles/nginx/tasks/main.yml: the task part of the same role.*

Handlers from roles are visible to the whole play, so a task outside the role can notify them too. To avoid clashes between roles, give handlers clear names such as `Reload nginx` rather than just `restart`.

---

## 6. Rules That Surprise People

| Rule | What it means in practice |
|---|---|
| Run order follows the handlers list | Handlers run in the order they are defined, not the order tasks notified them |
| A failed host skips its handlers | If a later task fails on a host, its pending handlers do not run unless you use `--force-handlers` or `force_handlers: true` |
| Unknown names fail the play | Notifying a handler that does not exist stops the run with a not found error |
| meta: flush_handlers runs them now | Use it when a later task needs the service already reloaded |
| Handlers respect check mode | With `--check` they report what would happen and change nothing |

```yaml
    - name: Run pending handlers now
      ansible.builtin.meta: flush_handlers

    - name: Check the site responds
      ansible.builtin.uri:
        url: http://localhost/health
        status_code: 200
```

*Flush first, then test the reloaded service in the same play.*

> 💡 **The failed host trap**
> 
> Imagine the config task changes the file, then a later task fails on that host. The handler is dropped, and the next run sees the file already correct, so it never notifies again. The new config sits on disk but nginx never loaded it. `force_handlers: true` on the play, or a flush right after the config task, closes that gap.

---

## 7. Aarav's Playbook, Fixed Properly

1. **Find the culprit:** searched the playbook for `state: restarted` and found the plain restart task at the end.
2. **Move it:** turned it into a `Reload nginx` handler, using reload because only site config changed.
3. **Wire it up:** added `notify: Reload nginx` to the two template tasks that write nginx files.
4. **Guard failures:** set `force_handlers: true` on the play so a later failure cannot leave new config unloaded.
5. **Prove it:** ran the playbook twice on staging; the second run showed `changed=0` and no handler line.
6. **Roll out:** enabled the Jenkins job again for all 25 servers.

The next week the 502 bursts were gone. Nginx now reloaded perhaps twice a week, only when someone actually changed a site file, and the recap turned into a useful drift alarm instead of noise.

---

## 8. Common Myths

**✅ Pros**

- Reality: a handler runs once per host per flush, however many tasks notify it.
- Reality: handlers run only when a notifying task reports changed.
- Reality: run order comes from the handlers section, not from the notify order.
- Reality: any module can be a handler, from service to command to uri.

**❌ Cons**

- Myth: a handler runs right after the task that notified it.
- Myth: handlers always run at the end of every play.
- Myth: handlers run in the order they were notified.
- Myth: handlers are only for restarting services.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting in a normal task | Service restarts on every run and drops traffic | Move it to a handler and notify it |
| Name mismatch in notify | Play fails with a handler not found error | Copy the handler name exactly, including case |
| Restart when reload is enough | Connections are cut for no reason | Use state: reloaded for config only changes |
| Testing the service before handlers run | Health check sees the old config | Add meta: flush_handlers before the check |
| Ignoring failed hosts | New config stays on disk but never loads | Use force_handlers or flush early |

---

## 10. Interview Questions on This Topic

Handlers come up in nearly every Ansible interview because they test whether you understand idempotence.

| Question | What a strong answer includes |
|---|---|
| What is a handler? | Task triggered by notify, only on changed, runs once per host at the end |
| Why not just restart in a task? | Not idempotent, drops traffic, hides drift in the recap |
| When exactly do handlers run? | At the end of each section, or at meta: flush_handlers |
| What if a later task fails? | Pending handlers are skipped for that host unless force_handlers |
| In what order do handlers run? | The order they are defined in the handlers section |

#### A weak answer and a strong one

> Handlers are used to restart services in Ansible.

> A handler is a task that runs only when a notifying task reports changed, once per host, after the tasks section or at a flush_handlers point. I replaced a plain restart task with a reload handler on 25 nginx servers, which stopped 502 errors on every run, and I set force_handlers so a later failure could not leave new config unloaded.

The strong answer explains the trigger, the timing and the failure case, then backs it up with a real result. That is what separates someone who has read about handlers from someone who has been paged because of them.

---

## 11. Try This Today

This takes about 20 minutes on a free tier Ubuntu instance, a Multipass VM or WSL with nginx installed locally.

- **Write the playbook:** copy the `nginx.yml` above and a small `templates/app.conf.j2` with one server block.
- **Run it twice:** note that the handler runs on the first run and not on the second.
- **Change the template:** edit one line, run again and watch `RUNNING HANDLER` come back.
- **Break it on purpose:** add a failing task after the template, change the template and run. Then add `--force-handlers` and compare.

---

## 12. Key Takeaways

- A handler is a task that runs only when a notifying task reports changed.
- It runs once per host at the end of the section, however many tasks notified it.
- Restarting in a normal task is not idempotent and can drop live traffic.
- Handlers run in the order they are defined, and failed hosts skip them unless forced.
- In roles, handlers live in handlers/main.yml and are notified by name.
- Next up is **notify**, which looks closely at the keyword that wires tasks to handlers, including notifying several handlers and using listen topics.
