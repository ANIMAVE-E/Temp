# Manage Services

*Ansible › Ad-Hoc Commands*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-manage-services

Yuvan worked on the platform team of a food delivery company in Bengaluru. The order API ran as a custom systemd service called `order-api` on 16 Ubuntu servers behind a load balancer. Over six months, different people had built those servers. Some had run `systemctl enable --now order-api`. Some had only run `systemctl start order-api`, and nobody noticed, because the service was running either way.

Then came a planned kernel patch with a reboot at 3 AM on a Tuesday. Every server came back, but on 4 of them `order-api` did not. The other 12 carried the full breakfast rush on their own, response times crossed 4 seconds, and about 1,800 orders failed before someone spotted it at 7:25 AM. The fix that morning was a manual `systemctl start` on four servers. The real fix, which Yuvan wrote that afternoon, was one Ansible command that makes every server both running *and* enabled, and that is this lesson.

![Map of this topic. At the top is a black header node, Manage Services, pointing to a dashed box with six parts. The service module, with state and enabled. Restart or reload, and when to use each. Start and enable, now and after reboot. systemd extras, daemon_reload and masked. Checking state with is-active and is-enabled. And Yuvan's 3 AM reboot, where four servers stayed down.](../images/ansible-manage-services/1796031845872-665928200.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Managing Services with Ansible Means

> 💡 **In one line**
> 
> To manage services with Ansible you call `ansible.builtin.service` (or `ansible.builtin.systemd_service`) with a `state` for what the service should be doing now and an `enabled` flag for whether it starts at boot, and Ansible changes only what is different.

A **service** is a long running program the init system looks after: nginx, sshd, chrony, docker, or your own app. On almost every modern Linux server, that init system is **systemd**, and you normally talk to it with `systemctl`.

Ansible gives you two separate controls, and mixing them up is the most common service bug in production. `state` is about *right now*: started, stopped, restarted or reloaded. `enabled` is about *the next boot*. A service can be running but not enabled, which is exactly the trap Yuvan's four servers fell into.

---

## 2. Start and Enable in One Command

This is the command Yuvan ran across the api group from the control node.

```bash
ansible api -i inventory.ini -b -m ansible.builtin.service \
  -a "name=order-api state=started enabled=true"
```

*Make sure order-api is running now and starts on every boot.*

On one of the four broken Ubuntu 24.04 servers the result looked like this. It is trimmed; the real output also includes a long `status` block copied from `systemctl show`.

```plaintext
api03 | CHANGED => {
    "changed": true,
    "enabled": true,
    "name": "order-api",
    "state": "started"
}
```

On the 12 healthy servers, the same command returned **SUCCESS** for the 8 that were already enabled, and CHANGED for the ones that were running but not enabled. Ansible started nothing twice. It only flipped the boot setting where it was missing.

![Two controls in one request, from top to bottom. A black box shows the request state=started enabled=true. It splits into two yellow boxes. state, right now, starts the service if it is not running. enabled, at boot, links the unit to the boot target. Below them, running today is checked with systemctl is-active, and back after a reboot is checked with systemctl is-enabled. Both lead to a black box: a service you can trust, today and after patching.](../images/ansible-manage-services/1796031849589-400695714.png)

*state and enabled are independent. You need both for a service that survives a reboot.*

---

## 3. The Four States and the enabled Flag

| Setting | What Ansible does | Idempotent? |
|---|---|---|
| `state=started` | Starts the service only if it is not running | Yes, SUCCESS if already running |
| `state=stopped` | Stops the service only if it is running | Yes, SUCCESS if already stopped |
| `state=restarted` | Stops and starts it every time | No, always CHANGED |
| `state=reloaded` | Asks the service to reread its config every time | No, always CHANGED |
| `enabled=true` | Makes the service start at boot | Yes |
| `enabled=false` | Stops it starting at boot, leaves it running | Yes |

Notice the split. `started` and `stopped` describe an end state, so you can run them as often as you like. `restarted` and `reloaded` are actions. They bounce the service on every run, which is fine when you mean it and harmful when you run them by habit.

#### Stopping and disabling something you do not want

```bash
ansible web -i inventory.ini -b -m ansible.builtin.service \
  -a "name=apache2 state=stopped enabled=false"
```

*Stop Apache now and keep it from starting at the next boot, for example when nginx should own port 80.*

---

## 4. Restart or Reload?

When a config file changes, the service has to pick it up. You have two choices, and the difference matters for users.

|  | restarted | reloaded |
|---|---|---|
| What happens | Process stops and a new one starts | Running process rereads its config |
| Open connections | Dropped during the restart | Kept; nginx finishes them on old workers |
| Works for | Every service | Only services that support reload, like nginx and sshd |
| Use when | Binary upgraded, or reload not supported | Config change on a service that supports it |

Before you reload nginx on 20 servers, test the config on all of them. A bad file plus a reload can take the whole group down.

```bash
ansible web -i inventory.ini -b -m ansible.builtin.command -a "nginx -t"
ansible web -i inventory.ini -b -m ansible.builtin.service -a "name=nginx state=reloaded"
```

*Test the config first, then reload only when every host passes.*

```plaintext
web01 | CHANGED | rc=0 >>
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

*Output of nginx -t on one host. The command module always shows CHANGED.*

> **Note**
> 
> If a host fails `nginx -t`, it shows as FAILED with a non-zero return code. Fix that host before you reload anything. Later, in the playbooks module, handlers will do this ordering for you automatically.

---

## 5. How the service Module Picks Its Backend

`ansible.builtin.service` is a front door. It looks at the `ansible_service_mgr` fact on each host and hands the work to the right module.

![How the service module picks a backend, from top to bottom. A black box shows ansible.builtin.service with name=order-api state=started. A yellow box reads the ansible_service_mgr fact to learn which init system the host uses. It branches to three backends: systemd_service for Ubuntu, RHEL and Debian, sysvinit for older systems, and other backends such as openrc in grey. The systemd path ends in a black box where systemctl does the work: start, enable and reload.](../images/ansible-manage-services/1796031847871-542388079.png)

*On almost every server you will meet today, the path goes through systemd.*

So on Ubuntu, RHEL, Rocky, Debian and Amazon Linux, `service` and `systemd_service` do the same job. Use `service` for everyday work, and reach for `systemd_service` when you need a systemd only feature. You will also see `ansible.builtin.systemd` in older examples; it is the same module under its older name.

---

## 6. systemd Only Extras: daemon_reload and masked

#### After changing a unit file

When you edit `/etc/systemd/system/order-api.service`, systemd keeps using the old copy until you run a daemon reload. Forget it and your restart uses stale settings.

```bash
ansible api -i inventory.ini -b -m ansible.builtin.systemd_service \
  -a "name=order-api daemon_reload=true state=restarted"
```

*Reread unit files, then restart order-api with the new definition.*

#### Making sure something can never start

`enabled=false` only stops a service starting at boot. Someone can still start it by hand, or another unit can pull it in. Masking blocks it completely.

```bash
ansible web -i inventory.ini -b -m ansible.builtin.systemd_service \
  -a "name=apache2 masked=true state=stopped"
```

*Stop Apache and mask it, so nothing can start it again while nginx owns port 80.*

---

## 7. Checking Services Across the Fleet

After a change, ask systemd directly. `is-active` answers "running now?" and `is-enabled` answers "will it start at boot?". Both return a non-zero exit code when the answer is no, so Ansible marks those hosts as FAILED, which makes problems easy to spot.

```bash
ansible api -i inventory.ini -m ansible.builtin.command -a "systemctl is-enabled order-api"
```

This is what Yuvan saw on the morning of the incident, before the fix. Trimmed to two hosts:

```plaintext
api01 | CHANGED | rc=0 >>
enabled
api03 | FAILED | rc=1 >>
disablednon-zero return code
```

One command, 16 answers. Four red lines told Yuvan exactly which servers would not survive a reboot.

#### Restarting gently

An ad-hoc command has no rolling update setting, but you can limit how many hosts run at once with forks. With `-f 2`, only two servers restart at a time, so the load balancer always has the rest.

```bash
ansible web -i inventory.ini -b -f 2 -m ansible.builtin.service -a "name=nginx state=restarted"
```

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting state=started without enabled | Service is gone after the next reboot | Always pair started with enabled=true |
| Expecting started to apply new config | A running service is left alone, config is not reread | Use reloaded or restarted after a config change |
| Running restarted by habit | Every run drops connections for no reason | Use started for checks, restart only on change |
| Reloading without testing the config | A typo takes down every server at once | Run nginx -t or the service's own check first |
| Editing a unit file and only restarting | systemd keeps using the old unit | Use systemd_service with daemon_reload=true |
| Restarting all hosts at default forks | Five servers drop out together behind the load balancer | Use -f 1 or -f 2, or --limit in batches |

---

## 9. Common Myths

**✅ Pros**

- Reality: enabled only affects boot; a running service can still be disabled.
- Reality: state=started on a running service does nothing, so new config is not loaded.
- Reality: on systemd hosts, service and systemd_service end up running the same systemctl commands.
- Reality: reload keeps connections open, but only on services that support it.

**❌ Cons**

- Myth: if a service is running, it will come back after a reboot.
- Myth: state=started also restarts the service to apply changes.
- Myth: you must always use systemd_service on modern Linux.
- Myth: reload and restart are the same thing with different names.

---

## 10. Yuvan's Next Patch Night

A month later the next kernel patch came around. This time Yuvan ran a short checklist before and after the reboot window.

1. **Before:** ran `systemctl is-enabled order-api` across the group; all 16 hosts answered enabled.
2. **Fix drift:** ran the service module with `state=started enabled=true`; all 16 returned SUCCESS, nothing to change.
3. **Reboot:** patched and rebooted in batches of four with `--limit`.
4. **After:** ran `systemctl is-active order-api`; all 16 hosts answered active.

> 💡 **What changed**
> 
> The servers and the reboot were the same. The difference was treating "running" and "starts at boot" as two separate promises, setting both in one command, and checking both before trusting a reboot.

The breakfast rush that Tuesday went by without a single alert.

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you make sure nginx runs and survives a reboot? | service module, state=started, enabled=true, -b |
| Difference between started and restarted? | started is idempotent; restarted bounces the service on every run |
| Restart or reload after a config change? | Reload when supported to keep connections, test the config first |
| When do you need systemd_service? | daemon_reload after unit file edits, masked, other systemd only options |
| How do you restart a service on 20 servers without an outage? | Small forks or --limit batches, health checks, playbooks with serial later |

#### A weak answer and a strong one

> I would use the service module with state=restarted so the service is definitely running.

> I would use the service module with state=started and enabled=true, so it runs now and after a reboot, and reruns report SUCCESS. For a config change I test first, like nginx -t, then reload, and restart only when reload is not supported. If I edit a unit file I use systemd_service with daemon_reload. We once lost about 1,800 orders because four servers were running but never enabled.

---

## 12. Try This Today and Key Takeaways

Use one free tier Ubuntu instance or a local VM with nginx installed.

- **Enable:** run the service module with `name=nginx state=started enabled=true`, then run it again and note SUCCESS.
- **Break it:** on the host run `sudo systemctl disable nginx`, then check with `systemctl is-enabled nginx` through the command module.
- **Fix it:** rerun the first command and watch only the boot setting change.
- **Compare:** run `state=reloaded` twice and see that it reports CHANGED both times.

#### Key Takeaways

- `state` controls now, `enabled` controls the next boot; set both.
- started and stopped are idempotent; restarted and reloaded act on every run.
- Test the config before a reload, and restart a few hosts at a time with small forks.
- Use systemd_service for daemon_reload after unit file changes and for masking units.
- Check the fleet with systemctl is-active and is-enabled through the command module.
- Next up is **Reboot Systems**, which shows how to reboot servers safely with the reboot module and wait for them to come back.
