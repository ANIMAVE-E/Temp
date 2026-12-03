# notify

*Ansible › Handlers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-notify

Saanvi was an SRE at an insurance company in Gurugram that sold policies online. Renewing the TLS certificate for the checkout site was an Ansible job: a playbook copied the new certificate and key to 60 nginx servers. Three weeks before the old certificate expired, Saanvi ran the playbook, saw `changed=2` on every host and closed the ticket.

At 12:00 AM on the expiry date, browsers started showing certificate warnings. In the first 40 minutes about 2,300 customers abandoned checkout. The new files were on every server, exactly where they should be. But the copy task had no `notify`, so nginx had never reloaded, and it was still serving the old certificate it had loaded into memory weeks earlier. One missing line had cost the company a night of sales.

![Map of this topic. A black header node, notify, points to six parts. What notify does, sends a name on change. One name or a list, the two basic forms. Matching rules, names and listen topics. Loops, blocks and roles, where notify can sit. When it does nothing, ok status, typos and failures. Interview questions, what they really ask.](../images/ansible-notify/1796032772302-583531796.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What notify Does

> 💡 **In one line**
> 
> `notify` is a task keyword that names one or more handlers or listen topics; when that task reports *changed* on a host, Ansible queues those handlers for that host so they run later, once.

In the last topic you saw handlers as tasks that wait. `notify` is the wire that connects a normal task to them. Without it, a handler never runs. With it, the handler runs exactly when the task actually changed something, which is what Saanvi's certificate task needed.

Remember three facts. The value is matched against handler names and `listen` topics. The trigger is the changed status, nothing else. And the notification is per host, so a change on one server never reloads another.

---

## 2. One Name or a List

The simplest form is a single string. The task below is the fixed certificate copy from Saanvi's playbook.

```yaml
- name: Install TLS certificates
  hosts: web
  become: true
  tasks:
    - name: Copy certificate and key
      ansible.builtin.copy:
        src: "files/{{ item.src }}"
        dest: "/etc/nginx/tls/{{ item.src }}"
        owner: root
        group: root
        mode: "{{ item.mode }}"
      loop:
        - { src: shop.crt, mode: "0644" }
        - { src: shop.key, mode: "0600" }
      notify: Reload nginx

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*certs.yml: one task, one handler, connected by the exact name.*

When one change needs several actions, give `notify` a list. Each entry is matched on its own.

```yaml
    - name: Update PHP settings
      ansible.builtin.template:
        src: php.ini.j2
        dest: /etc/php/8.3/fpm/php.ini
        mode: "0644"
      notify:
        - Restart php-fpm
        - Reload nginx
```

*A list notifies both handlers. They still run in the order the handlers section defines them.*

> **Note**
> 
> Writing the list in the order you want them to run does nothing. Handler order always comes from the handlers section, so put `Restart php-fpm` above `Reload nginx` there if that order matters.

---

## 3. Matching Rules: Names and listen Topics

Ansible looks up every notify value in two places: the `name` of each handler and the `listen` value of each handler. A handler matched both ways in the same task still runs only once.

![How a notify value is resolved, from top to bottom. A task reports changed with notify: reload web. Ansible looks up the value among handler names and listen topics, highlighted in yellow. Three branches follow. Name: one handler with that exact name. Listen: every handler listening on the topic. No match: the play fails with handler not found, shown in grey. The name and listen branches both lead to a black node: queued once per host, runs at the flush point.](../images/ansible-notify/1796032773796-245343463.png)

*A topic lets one notify wake several handlers without listing them all.*

| notify value | What it matches | When to use it |
|---|---|---|
| `Reload nginx` | The handler with that exact name | One task, one obvious action |
| A list of names | Each named handler | One change needs two or three actions |
| `reload web` topic | Every handler with `listen: reload web` | A group of actions many tasks share |
| `"nginx : Reload nginx"` | The Reload nginx handler from the nginx role | Avoiding clashes when two roles use the same handler name |

```yaml
  handlers:
    - name: Test nginx config
      ansible.builtin.command: nginx -t
      changed_when: false
      listen: reload web

    - name: Reload nginx service
      ansible.builtin.service:
        name: nginx
        state: reloaded
      listen: reload web
```

*Tasks notify reload web. nginx -t runs first, and if it fails the host fails and the reload never happens.*

Names are case sensitive and must match character for character. `Reload Nginx` and `Reload nginx` are two different handlers.

---

## 4. notify With Loops and Blocks

#### Loops

In Saanvi's task the loop copies two files. If either item changes, the handler is queued, and it still runs once. The output below is from a run against two of the Ubuntu 24.04 web servers; your host names will differ.

```bash
ansible-playbook -i inventory.ini certs.yml --limit web-01,web-02
```

```plaintext
TASK [Copy certificate and key] ************************************************
changed: [web-01] => (item={'src': 'shop.crt', 'mode': '0644'})
changed: [web-02] => (item={'src': 'shop.crt', 'mode': '0644'})
changed: [web-01] => (item={'src': 'shop.key', 'mode': '0600'})
changed: [web-02] => (item={'src': 'shop.key', 'mode': '0600'})

RUNNING HANDLER [Reload nginx] *************************************************
changed: [web-01]
changed: [web-02]

PLAY RECAP *********************************************************************
web-01                     : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
web-02                     : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

#### Blocks

`notify` is also a block keyword. Put it on the block and every task inside inherits it, which saves repeating the same line.

```yaml
    - name: TLS files
      notify: reload web
      block:
        - name: Copy certificate
          ansible.builtin.copy:
            src: files/shop.crt
            dest: /etc/nginx/tls/shop.crt
            mode: "0644"

        - name: Copy private key
          ansible.builtin.copy:
            src: files/shop.key
            dest: /etc/nginx/tls/shop.key
            mode: "0600"
```

---

## 5. Notifying a Handler That Lives in a Role

Handlers from roles are visible to the whole play, so a plain name works. When two roles both define `Reload nginx`, you can name the role too, in the form `role_name : handler_name`. The output then shows the role prefix, like `RUNNING HANDLER [nginx : Reload nginx]`.

```yaml
    - name: Add maintenance page
      ansible.builtin.copy:
        src: files/maintenance.html
        dest: /var/www/html/maintenance.html
        mode: "0644"
      notify: "nginx : Reload nginx"
```

*Quote the value. An unquoted colon followed by a space breaks YAML parsing.*

Use the role prefix only when you need it. For most playbooks a clear, unique handler name such as `Reload nginx` is easier to read, and a shared `listen` topic is easier still when several roles should react to the same event.

---

## 6. When notify Does Nothing

Most notify bugs are not about syntax. They are about the task status, because the status is the only trigger.

![What happens to a notify after a task finishes on one host. A black node, task finishes on a host, has three outcomes in one row. ok: nothing is sent. changed, highlighted in yellow: the handler is queued, which leads to a black flush point node where the handler runs once. failed, in grey: the host stops here, which leads to queued handlers dropped unless force_handlers is set.](../images/ansible-notify/1796032775812-236249875.png)

*Only changed sends a notification.*

| Situation | What happens to the notify |
|---|---|
| Task reports ok | Nothing is sent, the handler stays asleep |
| Task uses `changed_when: false` | Never changed, so it never notifies |
| Typo in the handler name | Error, but only on a run where the task reports changed |
| A later task fails on the host | Queued handlers for that host are dropped unless `force_handlers` is on |
| Run with `--check` | Notifications happen and handlers run in check mode, so nothing really reloads |

The typo case is nasty because it hides. In a quick test on ansible-core 2.21, a task notifying `Reload ngnix` passed quietly on every ok run and only failed once the task really changed. That error reads:

```plaintext
[ERROR]: The requested handler 'Reload ngnix' was not found in either the main handlers list nor in the listening handlers list
```

> 💡 **Why the missing notify hid for weeks**
> 
> Saanvi's playbook did report changed=2, so the files really were new. Nothing in the output said that nginx still had the old certificate in memory. A notify is a promise that a change will take effect. Without it, a change can sit on disk doing nothing until the day it matters.

---

## 7. Saanvi's Certificates, Fixed Properly

1. **Stop the bleeding:** ran an ad hoc reload across the group with `ansible web -b -m ansible.builtin.service -a "name=nginx state=reloaded"` and checkout recovered in minutes.
2. **Add the wire:** put `notify: reload web` on the block that copies the certificate and key.
3. **Test before reload:** added the `Test nginx config` handler on the same topic, defined above the reload handler.
4. **Guard failures:** set `force_handlers: true` on the play so a later failing task cannot drop the reload.
5. **Prove it:** renewed a staging certificate, ran the play, and checked the served expiry date with `openssl s_client`.
6. **Search for gaps:** grepped every playbook for copy and template tasks under `/etc/` that had no notify and fixed four more.

```bash
echo | openssl s_client -connect checkout.example.in:443 -servername checkout.example.in 2>/dev/null | openssl x509 -noout -enddate
```

*Shows the expiry date of the certificate nginx is actually serving, not the file on disk.*

```plaintext
notAfter=Feb 27 23:59:59 2027 GMT
```

The next renewal went out on a Tuesday afternoon. The play showed the copy as changed, then `RUNNING HANDLER [Test nginx config]` and `RUNNING HANDLER [Reload nginx service]` on all 60 hosts, and the served expiry date moved forward right away.

---

## 8. Common Myths

**✅ Pros**

- Reality: notify sends nothing unless the task reports changed.
- Reality: handlers run in the order of the handlers section, whatever order you notify them in.
- Reality: a loop task notifying a handler still queues it once per host.
- Reality: notify can sit on a block and every task inside inherits it.

**❌ Cons**

- Myth: notify runs the handler every time the task runs.
- Myth: a notify list sets the run order of handlers.
- Myth: a loop with five changed items runs the handler five times.
- Myth: you must repeat notify on every single task.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No notify on a config or cert task | Files change on disk but the service keeps old settings | Notify a reload on every task that writes service config |
| Typo in the handler name | Fails only on the day the task changes | Copy names exactly, or use a listen topic |
| Unquoted role : handler value | YAML parse error before the play starts | Quote it: "nginx : Reload nginx" |
| changed_when: false on a notifying task | The handler can never run | Let the task report its real status |
| Expecting notify order to be run order | nginx reloads before php-fpm restarts | Order the handlers section itself |

---

## 10. Interview Questions on This Topic

Interviewers like notify questions because the answers reveal whether you have debugged handlers in real playbooks.

| Question | What a strong answer includes |
|---|---|
| What does notify do? | Names handlers or topics, queued per host only on changed |
| Can one task notify several handlers? | Yes, with a list or a listen topic; order comes from the handlers section |
| What happens with a loop? | Any changed item queues the handler, which still runs once |
| How do you notify a role's handler? | Plain name, or quoted role_name : handler_name |
| Why did my handler not run? | Task was ok, changed_when false, host failed later, or a name mismatch |

#### A weak answer and a strong one

> notify is used to call a handler from a task.

> notify names handlers or listen topics. When the task reports changed on a host, Ansible queues them for that host and runs them once at the flush point, in the order of the handlers section. I once traced an expired certificate outage to a copy task with no notify, then added a reload web topic with an nginx -t handler before the reload, plus force_handlers on the play.

The strong answer covers the trigger, the per host behaviour, the ordering rule and a real failure. Most candidates only give the first sentence of it.

---

## 11. Try This Today

This takes about 15 minutes on a free tier Ubuntu instance, a Multipass VM or WSL with nginx installed.

- **Build it:** write a play with a copy task that notifies `reload web`, and two handlers that listen on that topic.
- **Run twice:** check that the handlers run on the first run and not on the second.
- **Try a loop:** copy three files in a loop, change two of them and confirm the handlers still run once.
- **Plant a typo:** misspell the notify value, run, then change a file and run again to see when the error appears.

---

## 12. Key Takeaways

- notify connects a task to handlers by exact name or by listen topic.
- Only a changed status sends a notification, and it is queued per host.
- A list or a topic can wake several handlers; their run order comes from the handlers section.
- notify works on loops and blocks, and role handlers can be named as "role : handler".
- A task that writes service config without notify leaves the change sitting on disk.
- Next up is **Trigger Conditions**, which looks at exactly what makes a task report changed, and how changed_when and when on handlers control whether a handler fires.
