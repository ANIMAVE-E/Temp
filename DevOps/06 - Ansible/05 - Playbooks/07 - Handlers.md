# Handlers

*Ansible › Playbooks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-handlers

Aadhya was a platform engineer at a food delivery startup in Hyderabad. Fourteen nginx servers sat in front of the order API, and one Ansible playbook managed all of them. The playbook was simple. It copied the nginx config, copied the site files, and its last task was `service: name=nginx state=restarted`. That last line ran on every server, on every run, whether anything had changed or not.

On a Friday at 8:15 PM, right in the dinner rush, Aadhya ran the playbook to raise one rate limit on two servers. All fourteen servers restarted nginx at the same moment. In about 40 seconds the dashboards showed 1,900 failed checkout requests, and the business team later put the lost orders at roughly ₹3.2 lakh. The change itself was correct. The restart was the problem, and it should never have happened on the twelve servers that had nothing new. Ansible already had a tool for exactly this, and it is called a handler.

![Map of this topic. A black header node says Handlers and points to six parts. What a handler is, a task that waits. notify and handlers, your first pair. How notify works, changed and once per host. Flush points and flush_handlers. listen and reload, test and then reload. And interview questions, what they really ask.](../images/ansible-handlers/1796031636079-655608295.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Handler Is

> 💡 **In one line**
> 
> A handler is a task that sits in a separate `handlers` list and runs only when another task notifies it and that task reports *changed*; even if many tasks notify it, it runs once per host at the next flush point.

Most tasks in a playbook describe a state: this package installed, this file with this content. A few actions are different. Restarting a service, reloading a config or rebuilding a cache only make sense *because* something else changed. Handlers are how Ansible expresses "do this only if that changed".

A handler is written exactly like a normal task. It has a `name`, a module and arguments. The difference is where it lives and how it is triggered. A normal task runs every time. A handler waits quietly until a task points at it with `notify` and actually changes something.

---

## 2. Your First notify and Handler Pair

Here is Aadhya's playbook rewritten the right way. The restart task at the bottom is gone. Instead, the two template tasks notify a handler that reloads nginx.

```yaml
- name: Configure nginx on API edge servers
  hosts: edge
  become: true
  tasks:
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Render nginx.conf
      ansible.builtin.template:
        src: templates/nginx.conf.j2
        dest: /etc/nginx/nginx.conf
        owner: root
        group: root
        mode: "0644"
      notify: Reload nginx

    - name: Render API site
      ansible.builtin.template:
        src: templates/api.conf.j2
        dest: /etc/nginx/sites-available/api.conf
        owner: root
        group: root
        mode: "0644"
      notify: Reload nginx

    - name: Make sure nginx is running and enabled
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*edge.yml. Two tasks notify the same handler by its exact name. The handler lives under the play's handlers key.*

- **notify:** goes on a normal task. Its value is the handler's name, or a list of names.
- **handlers:** a list at the same level as `tasks`. Each entry is a normal task with a unique name.
- **state: reloaded:** asks nginx to re-read its config without dropping connections. More on this in section 5.

```bash
ansible-playbook -i inventory.ini edge.yml --limit edge-01,edge-02
```

On a first run against two Ubuntu 24.04 servers, where edge-02 already had the new site file, the output looks like this; your host names will differ.

```plaintext
PLAY [Configure nginx on API edge servers] *************************************

TASK [Gathering Facts] *********************************************************
ok: [edge-01]
ok: [edge-02]

TASK [Install nginx] ***********************************************************
ok: [edge-01]
ok: [edge-02]

TASK [Render nginx.conf] *******************************************************
changed: [edge-01]
changed: [edge-02]

TASK [Render API site] *********************************************************
changed: [edge-01]
ok: [edge-02]

TASK [Make sure nginx is running and enabled] **********************************
ok: [edge-01]
ok: [edge-02]

RUNNING HANDLER [Reload nginx] *************************************************
changed: [edge-01]
changed: [edge-02]

PLAY RECAP *********************************************************************
edge-01                    : ok=6    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
edge-02                    : ok=6    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

Look at edge-01. Two tasks notified `Reload nginx`, yet `RUNNING HANDLER` appears once for that host. Run the same playbook again with no template changes and the handler section disappears completely, with `changed=0` on both hosts. Nothing changed, so nothing reloads.

---

## 3. How Notification Actually Works

![How a notification flows, top to bottom. A task runs, for example a template renders nginx.conf. A yellow decision asks whether the result changed. If no, the result is ok, nothing is queued and the handler stays asleep. If yes, the handler is queued, once per host, shown in yellow. At the flush point, the end of the tasks section, the handler runs once and nginx reloads, shown in black.](../images/ansible-handlers/1796031638387-172062752.png)

*A notify only counts when its task reports changed. The queue holds each handler once per host.*

- **Only on changed:** a task that reports `ok` notifies nobody. This is why idempotent modules and correct `changed_when` matter so much.
- **Once per host:** five tasks notifying the same handler on one host still give one run on that host.
- **Per host, not per play:** if only edge-01 changed, only edge-01 runs the handler. edge-02 is left alone.
- **Order of definition:** handlers run in the order they appear in the `handlers` list, not the order they were notified.
- **Exact names:** notify matches the handler name exactly, including capital letters.

That last rule bites people in a sneaky way. If `notify: reload nginx` points at a handler called `Reload nginx`, nothing complains while the task reports *ok*. The day the template finally changes, Ansible stops with an error, usually in the middle of a real rollout.

```plaintext
TASK [Render API site] *********************************************************
[ERROR]: The requested handler 'reload nginx' was not found in either the main handlers list nor in the listening handlers list
```

---

## 4. When Handlers Run: Flush Points

Handlers do not run the moment they are notified. They wait for a **flush point**. A play has up to three sections of tasks, and each one ends with a flush.

![Flush points inside one play, in two rows. First row, left to right: pre_tasks, such as draining the server from the load balancer, then Flush 1 in yellow where queued handlers run, then roles and tasks, the main config work. Second row: Flush 2 in yellow where queued handlers run, then post_tasks such as a health check and rejoining the pool, then Flush 3 in black where the play ends.](../images/ansible-handlers/1796031640393-620653162.png)

*Queued handlers run after pre_tasks, after roles and tasks, and after post_tasks.*

Sometimes waiting is wrong. Aadhya wanted a health check through nginx right after the config changed, inside the same section. The answer is `meta: flush_handlers`, which runs every queued handler at that point in the play.

```yaml
    - name: Render API site
      ansible.builtin.template:
        src: templates/api.conf.j2
        dest: /etc/nginx/sites-available/api.conf
        mode: "0644"
      notify: Reload nginx

    - name: Apply pending handlers now
      ansible.builtin.meta: flush_handlers

    - name: Check the API answers through nginx
      ansible.builtin.uri:
        url: http://127.0.0.1/healthz
        status_code: 200
      register: health
      retries: 5
      delay: 3
      until: health.status == 200
```

*Without the flush, the health check would test the old config, because the reload would only happen at the end of the tasks section.*

> **Note**
> 
> A handler can notify another handler too. If the second handler is written below the first in the handlers list, it runs in the same flush. If it is written above, it waits for the next flush point, so keep chained handlers in top to bottom order.

---

## 5. listen, Restart Versus Reload, and Testing First

Aadhya's next worry was a broken config. If someone pushed a site file with a typo, `state: reloaded` would fail on every server. The fix is two handlers that react to one topic using `listen`.

```yaml
  handlers:
    - name: Test nginx config
      ansible.builtin.command: nginx -t
      changed_when: false
      listen: nginx config changed

    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
      listen: nginx config changed
```

*Tasks now use notify: nginx config changed. Both handlers hear it and run in the order written: test first, then reload.*

If `nginx -t` fails on a host, that handler fails, so the reload never runs on that host. The old config keeps serving traffic while you fix the file. Tasks stay clean too, because they notify one topic instead of listing every handler. Roles use the same trick so other roles can trigger them without knowing internal handler names.

| Option | What happens | When to use it |
|---|---|---|
| state: reloaded | nginx re-reads config, old workers finish open requests | Config and site file changes |
| state: restarted | Service stops and starts, open connections drop | Binary upgrades, module changes, settings that need a full restart |
| listen: topic | Several handlers react to one notify | Test then reload, or one change that affects two services |
| meta: flush_handlers | Runs queued handlers right now | A later task depends on the new config being live |
| --force-handlers | Queued handlers still run on a host after a later task fails | Changes that must be applied even if the run breaks later |

> 💡 **Restart is not a reload**
> 
> For nginx, a reload sends SIGHUP to the master process. New workers start with the new config while old workers finish the requests they already have. A restart stops everything first. Aadhya's 1,900 failed checkouts came from that gap, not from the config itself.

---

## 6. When Handlers Do Not Run

Most handler confusion on call comes from a handler that was expected to fire and did not. These are the usual reasons.

| Situation | What you see | What to do |
|---|---|---|
| Task reported ok | No RUNNING HANDLER line at all | Correct behaviour; check the file really changed |
| A later task failed on that host | Handler skipped, change on disk but not live | Fix and rerun, or use --force-handlers |
| Host became unreachable | Handler never runs, even with force | Reconnect and rerun the playbook |
| Name mismatch in notify | Error once the task finally changes | Copy names exactly, or use listen topics |
| Two handlers with the same name | Only the last one loaded runs | Keep every handler name unique |
| Run with --tags on a tagged task | Handler still runs if notified | Nothing to fix; handlers are not filtered by tags |

The second row is the dangerous one. The template already changed the file on disk, so the next run reports `ok` and does not notify again. The new config sits on disk but is not live. Setting `force_handlers: true` on the play, or `force_handlers = True` under `[defaults]` in `ansible.cfg`, avoids that trap.

```bash
ansible-playbook -i inventory.ini edge.yml --force-handlers
```

---

## 7. Aadhya's Friday, Replayed Properly

The following Friday, Aadhya needed the same kind of change during dinner peak. This time the playbook used handlers, listen and a reload. Here is how it went.

1. **Change one variable:** the rate limit in `group_vars/edge.yml` for the two busy servers.
2. **Dry run first:** `ansible-playbook -i inventory.ini edge.yml --check --diff` showed a diff only on edge-03 and edge-07.
3. **Run for real:** the template task reported changed on those two hosts and ok on the other twelve.
4. **Handlers fire only where needed:** `Test nginx config` passed, then `Reload nginx` ran on two hosts.
5. **Health check after flush:** the uri task confirmed `/healthz` returned 200 on both.
6. **Watch the dashboard:** zero failed checkout requests during the change.

```plaintext
PLAY RECAP *********************************************************************
edge-01                    : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
edge-03                    : ok=8    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
edge-07                    : ok=8    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

*A trimmed recap. Hosts without a change show changed=0 and ran no handlers.*

Twelve servers were not touched at all. Two servers reloaded gracefully. The playbook now does what it says: change what is different, react only to real change.

---

## 8. Common Myths

**✅ Pros**

- Reality: a handler runs once per host per flush, however many tasks notify it.
- Reality: handlers wait for a flush point unless you call meta: flush_handlers.
- Reality: a reload is usually enough for config changes and keeps connections alive.
- Reality: a notify with a wrong name fails the run the day that task changes.

**❌ Cons**

- Myth: every notify triggers its own run of the handler.
- Myth: a handler runs immediately after the task that notified it.
- Myth: a service always needs a restart after any config change.
- Myth: a typo in notify is harmless and simply gets ignored.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| A restart task at the end of the play | Services restart on every run, even with no change | Move the restart into a handler and notify it |
| Using restarted for config changes | Open connections drop on every change | Use state: reloaded when the service supports it |
| Using shell or command to write config | Always reports changed, so the handler always fires | Use template or copy, or set changed_when |
| Expecting a handler mid play | Health check tests the old config | Add meta: flush_handlers before the check |
| Reloading without a config test | A typo breaks the reload on every server | listen with a nginx -t handler before the reload |

---

## 10. Interview Questions on This Topic

Handlers come up in almost every Ansible round, usually as "how would you restart a service only when its config changes?"

| Question | What a strong answer includes |
|---|---|
| What is a handler? | A task notified by others, runs only on changed, once per host at a flush point |
| When do handlers run? | After pre_tasks, after roles and tasks, after post_tasks, or at meta: flush_handlers |
| What if a later task fails? | Handlers are skipped on that host unless force_handlers is set |
| What does listen do? | Lets several handlers react to one topic, in definition order |
| Restart or reload? | Reload for config, restart only when a full restart is truly needed |

#### A weak answer and a strong one

> Handlers are used to restart services in Ansible. You write notify and it restarts the service.

> A handler is a task that runs only when a notifying task reports changed, and only once per host at the next flush point, which is the end of pre_tasks, tasks or post_tasks unless I call meta: flush_handlers. In our nginx playbook, template tasks notify a listen topic. One handler runs nginx -t, then a second one reloads, so a bad file never reaches traffic. I also set force_handlers so a later failure cannot leave a changed config sitting on disk unapplied.

The strong answer explains when handlers run, why reload beats restart, and shows a real safety habit. That is what separates someone who has run handlers in production from someone who has read about them.

---

## 11. Try This Today

You can see every handler rule on your own laptop in 15 minutes, with no servers. Install Ansible with `pipx install ansible-core`, save this as `handlers-lab.yml` and run it with `ansible-playbook handlers-lab.yml`.

```yaml
- name: Handler lab on localhost
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: First config change
      ansible.builtin.debug:
        msg: nginx.conf changed
      changed_when: true
      notify: web config changed

    - name: Second config change
      ansible.builtin.debug:
        msg: api.conf changed
      changed_when: true
      notify: web config changed

    - name: A task that changes nothing
      ansible.builtin.debug:
        msg: nothing to do
      notify: web config changed

  handlers:
    - name: Test config
      ansible.builtin.debug:
        msg: running nginx -t
      listen: web config changed

    - name: Reload service
      ansible.builtin.debug:
        msg: reloading nginx
      listen: web config changed
```

*debug tasks with changed_when: true pretend to change something, so you can watch notify work safely.*

- **Check one:** the two handlers run once each, after all three tasks, in the order they are written.
- **Check two:** change both `changed_when: true` lines to `false`; no handler runs.
- **Check three:** add `ansible.builtin.meta: flush_handlers` after the first task and watch the handlers move up.
- **Check four:** add a task with `ansible.builtin.fail` at the end, run with and without `--force-handlers`, and compare.

---

## 12. Key Takeaways

- A handler is a task that runs only when a notifying task reports changed.
- It runs once per host at a flush point, no matter how many tasks notify it.
- Flush points are the end of pre_tasks, roles and tasks, and post_tasks; meta: flush_handlers forces one early.
- listen lets one notify trigger several handlers, such as a config test followed by a reload.
- Prefer state: reloaded for config changes, and use force_handlers so a later failure cannot leave changes unapplied.
- Next up is **Become**, which explains how Ansible runs tasks as root or another user through sudo, like the `become: true` in Aadhya's playbook.
