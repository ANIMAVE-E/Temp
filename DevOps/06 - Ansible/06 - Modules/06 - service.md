# service

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-service

Aarav worked on the platform team of an NBFC in Gurugram. A worker called `recon-worker` matched loan repayments from banks against customer accounts, and it ran on 26 Ubuntu servers. One Saturday at 2 AM the team applied a kernel security patch and rebooted the whole fleet in batches. The patch play finished green, and Aarav went to sleep.

At 7:40 AM the finance team called. Repayments since 2 AM had not been matched, about 1,80,000 transactions were stuck in the queue, and the morning report for the lenders was already late. Seven of the 26 servers had come back from the reboot with `recon-worker` not running. Months earlier someone had set up those servers with a shell task running `systemctl start recon-worker`. That started the worker, but never *enabled* it, so systemd had no reason to start it after a reboot. Clearing the backlog took three hours. That Monday Aarav rewrote every service task in the repo with the module made for it.

![Map of this topic. At the top is a black header node, service, pointing to a dashed box with six parts. state and enabled, now versus after reboot, highlighted in yellow. Four states: started, stopped and restarted. How it picks systemd, using the service manager fact. Handlers, restart only on change, highlighted in yellow. systemd_service with daemon_reload and masked. And Aarav's patch night, 7 servers came back idle, in grey.](../images/ansible-service/1796032041413-890431636.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the service Module Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.service` makes sure a service on a managed host is running or stopped *right now* with `state`, and starts or does not start *at boot* with `enabled`, using whatever service manager the host has.

Those two options answer two separate questions, and Aarav's incident lived in the gap between them. `state: started` is about this moment. `enabled: true` is about the next boot. A service that is started but not enabled works perfectly until the server reboots.

The module works on systemd hosts, which is almost every modern Linux server, and also on older init systems. That makes a playbook portable without you writing `systemctl` or `service` commands by hand.

#### Seeing the gap by hand

On one of Aarav's seven servers, before the reboot, two quick systemd commands would have shown the problem.

```bash
systemctl is-active recon-worker
systemctl is-enabled recon-worker
```

```plaintext
active
disabled
```

Running now, not enabled for boot. That pair of words is exactly the state the `service` module is built to fix, across every server at once.

---

## 2. The Four States and enabled

| Option | What it does | Idempotent? | Use it for |
|---|---|---|---|
| `state: started` | Starts the service if it is not running | Yes, ok if already running | Normal desired state |
| `state: stopped` | Stops the service if it is running | Yes, ok if already stopped | Retiring or pausing a service |
| `state: restarted` | Stops and starts it every time | No, always changed | Handlers after a config change |
| `state: reloaded` | Asks the service to reload config | No, always changed | nginx, sshd, services that support reload |
| `enabled: true` or `false` | Starts or skips the service at boot | Yes | Surviving reboots |

You must give at least one of `state` or `enabled`. In practice, set both for anything that should be running, and keep `restarted` and `reloaded` inside handlers so they do not fire on every run.

---

## 3. Your First service Tasks

```yaml
---
- name: Keep nginx running on web servers
  hosts: web
  become: true
  tasks:
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: true

    - name: Start nginx now and on every boot
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true

    - name: Stop and disable the old Apache
      ansible.builtin.service:
        name: apache2
        state: stopped
        enabled: false
```

*Install, then make sure nginx runs now and after reboots, and that Apache does neither.*

The same check works as an ad hoc command. On an Ubuntu 24.04 host where nginx was installed but disabled, the result looks like this. It is trimmed; the real output also has a long `status` dictionary from systemd.

```bash
ansible web01 -i inventory.ini -b -m ansible.builtin.service -a "name=nginx state=started enabled=true"
```

```plaintext
web01 | CHANGED => {
    "changed": true,
    "enabled": true,
    "name": "nginx",
    "state": "started",
    "status": {
        "ActiveState": "inactive",
        "UnitFileState": "disabled",
        ...
    }
}
```

The `status` block shows what systemd reported *before* the change: inactive and disabled. Run it again and you get **SUCCESS** with `"changed": false`.

---

## 4. How service Picks the Right Backend

`service` is a thin front door. It reads the `ansible_service_mgr` fact gathered from the host and hands the work to the matching module.

![How the service module picks a backend, top to bottom. A black node: the service task with name, state and enabled. Next it reads a fact, ansible_service_mgr. From there two branches: a yellow node, systemd host, runs systemd_service, and a grey node, older init host, runs sysvinit or the generic service code. Both lead to a yellow node, compare with now: is it active, is it enabled. Finally a black node: run systemctl only if needed and report ok or changed.](../images/ansible-service/1796032042311-204623747.png)

*The fact decides the backend. The comparison makes it idempotent.*

- **Facts matter:** if facts were not gathered, the module first runs a small `setup` call just to read `ansible_service_mgr`. Setting `use: systemd` skips that extra step.
- **Name without .service:** `name: nginx` works; systemd adds the unit suffix.
- **Ignored options:** on systemd hosts, options like `pattern` and `runlevel` are ignored with a warning, because they only apply to older init systems.

---

## 5. Restart Only When Something Changed

A restart in a normal task fires on every run, which means a short outage every time anyone runs the playbook. The fix is a handler: a task that runs only when another task reports **changed** and notifies it.

![Handler flow in two rows. Top row, left to right: the config template's content changed, then a yellow node, notify Restart recon worker, then other tasks run while the handler waits. Bottom row: at the end of the play the handlers flush, then a black node, restart once, even if notified twice.](../images/ansible-service/1796032043043-97865796.png)

*Two config changes in one run still mean one restart, at the end.*

```yaml
- name: Render nginx site
  ansible.builtin.template:
    src: api.conf.j2
    dest: /etc/nginx/conf.d/api.conf
    mode: "0644"
  notify: Reload nginx

handlers:
  - name: Reload nginx
    ansible.builtin.service:
      name: nginx
      state: reloaded
```

*nginx supports reload, so the handler rereads config without dropping open connections.*

If a later task needs the restarted service in the same play, add `- ansible.builtin.meta: flush_handlers` to run pending handlers at that point instead of waiting for the end.

---

## 6. When You Need systemd_service

For custom units you write yourself, there is one systemd detail `service` does not cover: after you change a unit file, systemd must run `daemon-reload` before it sees the new version. `ansible.builtin.systemd_service` (also known by its older name `systemd`) has that option, plus `masked` to block a unit from ever starting.

Here is the unit Aarav deploys with the template module to `/etc/systemd/system/recon-worker.service`:

```plaintext
[Unit]
Description=Loan repayment reconciliation worker
After=network-online.target
Wants=network-online.target

[Service]
User=recon
WorkingDirectory=/opt/recon/current
ExecStart=/opt/recon/current/bin/recon-worker --config /etc/recon/worker.yml
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

*WantedBy=multi-user.target is what enabled: true hooks into at boot.*

And the play that installs and runs it, then proves it is healthy:

```yaml
---
- name: Run the recon worker
  hosts: workers
  become: true
  tasks:
    - name: Install the systemd unit
      ansible.builtin.template:
        src: recon-worker.service.j2
        dest: /etc/systemd/system/recon-worker.service
        owner: root
        group: root
        mode: "0644"
      notify: Restart recon worker

    - name: Render the worker config
      ansible.builtin.template:
        src: worker.yml.j2
        dest: /etc/recon/worker.yml
        owner: root
        group: recon
        mode: "0640"
      notify: Restart recon worker

    - name: Run the worker now and after every reboot
      ansible.builtin.systemd_service:
        name: recon-worker
        state: started
        enabled: true
        daemon_reload: true

    - name: Read service states
      ansible.builtin.service_facts:

    - name: Fail loudly if the worker is not running and enabled
      ansible.builtin.assert:
        that:
          - ansible_facts.services['recon-worker.service'].state == 'running'
          - ansible_facts.services['recon-worker.service'].status == 'enabled'
        fail_msg: "recon-worker is down or disabled on {{ inventory_hostname }}"

  handlers:
    - name: Restart recon worker
      ansible.builtin.systemd_service:
        name: recon-worker
        state: restarted
        daemon_reload: true
```

*daemon_reload runs before the start or restart. service_facts plus assert turn a silent problem into a failed host.*

The other option worth knowing is `masked: true`. Masking links the unit to `/dev/null`, so nothing can start it: not you, not a reboot, not another unit that depends on it. Aarav masks the old `recon-legacy` worker on every host so a stray package update can never bring it back next to the new one.

`service_facts` fills `ansible_facts.services` with every unit on the host. A debug of one entry on a healthy worker prints:

```plaintext
ok: [worker07] => {
    "ansible_facts.services['recon-worker.service']": {
        "name": "recon-worker.service",
        "source": "systemd",
        "state": "running",
        "status": "enabled"
    }
}
```

---

## 7. Aarav's Patch Night, Replayed Properly

The next monthly patch went through the same 26 servers, this time with the new tasks in place.

1. **Fix the drift first:** running the worker play once reported **changed** on exactly seven hosts, the ones that were started but never enabled.
2. **Patch in batches:** the patch play used `serial: 5` and the `reboot` module, so only five servers were down at a time.
3. **Verify after boot:** the same play ran again after each batch; `service_facts` and `assert` checked that the worker was running and enabled.
4. **Read the recap:** every host showed `failed=0`, and the queue never grew past a few hundred transactions.

```plaintext
PLAY RECAP *********************************************************************
worker01                   : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
worker07                   : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
worker26                   : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

> 💡 **What changed**
> 
> The shell command and the module both start the worker. Only the module also states what must be true after the next reboot, and only the assert proves it. Aarav stopped trusting a green run and started checking the result.

---

## 8. Common Myths

**✅ Pros**

- Reality: started is about now; only enabled: true brings it back after a reboot.
- Reality: restarted always reports changed, so keep it in handlers.
- Reality: service hands off to systemd_service on systemd hosts; use systemd_service directly for daemon_reload or masked.
- Reality: a handler runs once per play even if many tasks notify it.

**❌ Cons**

- Myth: state: started also makes the service survive reboots.
- Myth: a restart task is harmless to leave in the main task list.
- Myth: service and systemd_service are two unrelated modules.
- Myth: two notifications mean two restarts.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting only `state: started` | Service is gone after the next reboot | Always set `enabled: true` as well |
| `state: restarted` as a normal task | A restart and short outage on every run | Restart from a handler notified by config tasks |
| Editing a unit file without daemon-reload | systemd keeps running the old unit definition | `systemd_service` with `daemon_reload: true` |
| `state: reloaded` on a unit with no reload | systemd says the reload job is not applicable and the task fails | Check the unit has ExecReload, otherwise use a restart handler |
| Using shell `systemctl start` | Always changed, never enabled, no comparison | Use the service or systemd_service module |

---

## 10. Interview Questions on This Topic

This topic usually comes up as a scenario: a service did not come back after a reboot, what do you check?

| Question | What a strong answer includes |
|---|---|
| state vs enabled? | state is the current run state, enabled is start at boot; set both |
| Why use handlers for restarts? | Restart only on real change, once per play, no needless outages |
| service vs systemd_service? | service is portable and delegates; systemd_service adds daemon_reload, masked, scope |
| How do you verify a service after a reboot? | service_facts plus assert on state running and status enabled |
| What does reloaded do? | Asks the service to reread config without a full restart, if it supports it |

#### A weak answer and a strong one

> I use the service module with state started to start services on servers.

> I set state: started and enabled: true together, because started covers now and enabled covers the next boot. Restarts live in handlers so they run once and only on change. For our own units I use systemd_service with daemon_reload, and after reboots I check service_facts with an assert. That caught seven workers that had been started but never enabled.

The strong answer separates now from boot, explains handlers, knows when to switch modules and ends with how the result is verified.

---

## 11. Try This Today

Use a free Ubuntu VM from Multipass, WSL or a free tier cloud instance. It takes about 30 minutes.

- **Start it:** install nginx, stop and disable it with `sudo systemctl disable --now nginx`, then run a play with `state: started` only. Reboot and see that nginx is down.
- **Fix it:** add `enabled: true`, run again, reboot, and confirm with `systemctl is-enabled nginx`.
- **Handler:** template a small nginx site file that notifies a reload handler. Run twice and see the handler fire only once.
- **Custom unit:** write a unit that runs `/usr/bin/sleep infinity`, deploy it, and start it with `systemd_service` and `daemon_reload: true`.
- **Verify:** add `service_facts` and an `assert` that the unit is running and enabled.

---

## 12. Key Takeaways

- `state` controls whether a service runs now; `enabled` controls whether it starts at boot. Set both.
- `started` and `stopped` are idempotent; `restarted` and `reloaded` always report changed.
- Put restarts in handlers so they run once per play and only on a real change.
- Use `systemd_service` with `daemon_reload: true` when you manage your own unit files.
- Check the outcome with `service_facts` and `assert` instead of trusting a green run.
- Next up is **package**, which installs and removes software in a distribution neutral way, so one task works on both Ubuntu and Red Hat family servers.
