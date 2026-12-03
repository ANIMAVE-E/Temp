# Restart Services

*Ansible › Handlers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-restart-services

Aadhya was the SRE at a logistics company in Pune. Six Ubuntu servers ran the shipment tracker, a Spring Boot API that delivery partner apps called about 40 times a second to update parcel locations. The service had started crashing with out of memory errors at peak hours, so the fix looked simple: raise the Java heap from 2 GB to 3 GB in the systemd unit file, and let the playbook's handler restart the service.

At 11:40 AM Aadhya ran the playbook. All six servers restarted at the same moment. The JVM takes about 50 seconds to warm up, so for nearly a minute nothing answered, and the partner apps logged about 2,400 failed location updates. Worse, the out of memory crash came back that evening. When Aadhya checked, the service was still running with `-Xmx2g`. The restart had happened, the new unit file was on disk, and systemd had quietly ignored it. Two separate mistakes, one in how the restart ran and one in what it restarted.

![Map of this topic. A black header node says Restart Services and points to six parts. Restart from a handler, the core pattern. service versus systemd_service, states and options. Unit file changes and daemon_reload. Validate first, never restart a typo. Rolling restarts with serial and health checks. And interview questions, what they really ask.](../images/ansible-restart-services/1796032206569-87259426.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Restarting a Service From a Handler

> 💡 **In one line**
> 
> Restarting a service from a handler means a config or unit file task notifies a handler that uses `service` or `systemd_service` to restart or reload the service, so it picks up the change only when something actually changed, and then you prove the service is healthy before moving on.

A config file on disk does nothing by itself. nginx, sshd, PostgreSQL and your Java app read their config when they start, or when they are told to reload. That is why almost every handler you will ever write restarts or reloads a service.

The pattern has four parts: a task that changes a file, a `notify`, a handler that restarts or reloads, and a check that the service came back. Most outages around restarts come from skipping one of these, or from restarting every server at once.

---

## 2. service and systemd_service

Ansible gives you two modules for this. `ansible.builtin.service` is generic and works with systemd, SysV init and others. `ansible.builtin.systemd_service`, also available under the older name `ansible.builtin.systemd`, only works with systemd but understands systemd features like reloading unit files.

| Option | What it does | Reports changed? |
|---|---|---|
| state: started | Starts the service if it is stopped | Only if it was stopped |
| state: stopped | Stops the service if it is running | Only if it was running |
| state: restarted | Stops and starts, open connections drop | Always |
| state: reloaded | Asks the service to reread its config | Always |
| enabled: true | Starts the service at boot | Only if it was disabled |
| daemon_reload: true | Runs systemctl daemon-reload first (systemd_service only) | Yes when it runs |

Notice that `restarted` and `reloaded` always report changed. That is exactly why they belong in handlers and never in normal tasks. A normal task with `state: restarted` restarts on every single run, which is the mistake handlers were invented to fix.

---

## 3. Unit File Changes Need daemon_reload

Here is Aadhya's unit file template. The heap size comes from a variable.

```plaintext
[Unit]
Description=Shipment tracker API
After=network-online.target
Wants=network-online.target

[Service]
User=tracker
Environment="JAVA_OPTS=-Xms{{ tracker_heap }} -Xmx{{ tracker_heap }}"
ExecStart=/usr/bin/java $JAVA_OPTS -jar /opt/tracker/shipment-tracker.jar
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

*templates/shipment-tracker.service.j2. $JAVA_OPTS without braces is split into separate arguments by systemd.*

systemd keeps a parsed copy of every unit in memory. Changing the file on disk does not change that copy. Until someone runs `systemctl daemon-reload`, a restart starts the service with the old definition. On one of Aadhya's servers, the evening after the rollout, `systemctl status` said so plainly.

```bash
systemctl status shipment-tracker --no-pager | head -4
systemctl show shipment-tracker -p Environment
```

```plaintext
Warning: The unit file, source configuration file or drop-ins of shipment-tracker.service changed on disk. Run 'systemctl daemon-reload' to reload units.
● shipment-tracker.service - Shipment tracker API
     Loaded: loaded (/etc/systemd/system/shipment-tracker.service; enabled; preset: enabled)
     Active: active (running) since Tue 2026-11-24 11:40:12 IST; 7h ago
Environment=JAVA_OPTS=-Xms2g -Xmx2g
```

*On Ubuntu 24.04. The file says 3g, but the loaded unit still says 2g.*

The fix is one line in the handler. With `daemon_reload: true`, the module runs the reload before it restarts.

```yaml
  handlers:
    - name: Restart shipment tracker
      ansible.builtin.systemd_service:
        name: shipment-tracker
        state: restarted
        daemon_reload: true
```

*daemon_reload happens first, then the restart uses the new unit definition.*

> **Note**
> 
> You only need daemon_reload when a unit file or a drop-in under /etc/systemd/system changed. A change to the app's own config file, like application.yml, just needs the restart.

---

## 4. Validate Before You Restart

A restart with a broken config is worse than no restart. nginx or sshd will refuse to start, and now the service is down instead of running the old config. Many file modules, including `template`, `copy` and `lineinfile`, take a `validate` option. Ansible writes the new content to a temporary file, runs your command against it with `%s` replaced by that path, and only puts the file in place if the command succeeds.

```yaml
    - name: Disable password logins for SSH
      ansible.builtin.lineinfile:
        path: /etc/ssh/sshd_config
        regexp: "^#?PasswordAuthentication"
        line: "PasswordAuthentication no"
        validate: /usr/sbin/sshd -t -f %s
      notify: Reload ssh
```

*sshd -t tests a config file. If the test fails, the real file is never touched and nothing is notified.*

```yaml
  handlers:
    - name: Reload ssh
      ansible.builtin.service:
        name: "{{ 'ssh' if ansible_facts['os_family'] == 'Debian' else 'sshd' }}"
        state: reloaded
```

*Ubuntu and Debian call the unit ssh; RHEL, Rocky and Amazon Linux call it sshd.*

Reload or restart depends on the service. Use the gentlest one that actually applies your change.

| Service | Reload is enough for | Needs a full restart for |
|---|---|---|
| nginx | Server blocks, upstreams, TLS certificates | Binary upgrades, some module changes |
| sshd | sshd_config changes | Package upgrades |
| PostgreSQL | pg_hba.conf and most settings | shared_buffers, max_connections, listen_addresses |
| HAProxy | Backends and most config | Rarely, mostly upgrades |
| Spring Boot or Node app | Usually nothing | Any config or heap change |

---

## 5. One Host: Restart, Then Prove It

A handler that reports *changed* only proves systemd accepted the command. It does not prove the app is serving. A Java service can start, crash 30 seconds later on a bad database password, and the handler will still look green.

![Restart sequence on one host, top to bottom. The handler is notified because the unit or config changed. daemon_reload makes systemd reread unit files, shown in yellow. The restart stops and starts the service with the new unit, shown in yellow. wait_for port 8080 confirms the JVM is listening. A uri health check confirms actuator health returns 200. Finally, in black, the host is healthy and it is safe to move on.](../images/ansible-restart-services/1796032207302-170913379.png)

*Restarted is not the same as working. Check the port and the health endpoint.*

```yaml
    - name: Apply restarts for this batch now
      ansible.builtin.meta: flush_handlers

    - name: Wait for the tracker port
      ansible.builtin.wait_for:
        host: 127.0.0.1
        port: 8080
        timeout: 120

    - name: Check the health endpoint
      ansible.builtin.uri:
        url: http://127.0.0.1:8080/actuator/health
        status_code: 200
      register: health
      retries: 12
      delay: 5
      until: health.status == 200
```

*flush_handlers makes the restart happen here, so the checks test the new process and not the old one.*

- **wait_for:** waits until something listens on the port, up to `timeout` seconds.
- **uri with until:** retries the health URL every 5 seconds, 12 times, so the app gets a full minute to warm up.
- **Why flush first:** without the flush, the restart would wait for the end of the play and the checks would pass against the old process.

---

## 6. Many Hosts: Rolling Restarts

The bigger mistake was restarting all six servers together. The play keyword `serial` runs the whole play on a few hosts at a time. Each batch gets its own flush, its own restart and its own health check before the next batch starts.

```yaml
- name: Roll out shipment tracker config
  hosts: tracker
  become: true
  serial: 2
  max_fail_percentage: 0
  force_handlers: true
  vars:
    tracker_heap: 3g
  tasks:
    - name: Install systemd unit
      ansible.builtin.template:
        src: templates/shipment-tracker.service.j2
        dest: /etc/systemd/system/shipment-tracker.service
        owner: root
        group: root
        mode: "0644"
      notify: Restart shipment tracker

    - name: Apply restarts for this batch now
      ansible.builtin.meta: flush_handlers

    - name: Wait for the tracker port
      ansible.builtin.wait_for:
        host: 127.0.0.1
        port: 8080
        timeout: 120

    - name: Check the health endpoint
      ansible.builtin.uri:
        url: http://127.0.0.1:8080/actuator/health
        status_code: 200
      register: health
      retries: 12
      delay: 5
      until: health.status == 200

  handlers:
    - name: Restart shipment tracker
      ansible.builtin.systemd_service:
        name: shipment-tracker
        state: restarted
        daemon_reload: true
```

*tracker.yml. Two servers at a time, stop the whole rollout on the first failure.*

![Rolling restart across six servers, top to bottom. Batch 1 is tracker-01 and tracker-02. Then flush and check, which restarts, waits and runs the health check, shown in yellow. A yellow decision asks if all are healthy. If no, the play stops because max_fail_percentage is 0, shown in grey. If yes, batches 2 and 3, tracker-03 to tracker-06, go through the same steps two at a time. Finally, in black, the rollout is done with four servers always serving.](../images/ansible-restart-services/1796032207972-647332977.png)

*With serial: 2, four of six servers keep serving while two restart.*

- **serial: 2:** batches of two hosts. You can also write `serial: "30%"` or a list like `[1, 2, 3]` to start with a single canary.
- **max_fail_percentage: 0:** if any host in a batch fails, Ansible stops before touching the next batch.
- **throttle: 1:** a task or handler keyword that limits how many hosts run it at the same time, useful inside a bigger batch.

With `serial`, the output shows the play header once per batch. Trimmed, the first two batches look like this.

```plaintext
PLAY [Roll out shipment tracker config] ****************************************

TASK [Install systemd unit] ****************************************************
changed: [tracker-01]
changed: [tracker-02]

RUNNING HANDLER [Restart shipment tracker] *************************************
changed: [tracker-01]
changed: [tracker-02]

TASK [Check the health endpoint] ***********************************************
FAILED - RETRYING: [tracker-01]: Check the health endpoint (11 retries left).
ok: [tracker-01]
ok: [tracker-02]

PLAY [Roll out shipment tracker config] ****************************************

TASK [Install systemd unit] ****************************************************
changed: [tracker-03]
changed: [tracker-04]
```

*The retry line is normal; the JVM needed a few extra seconds on tracker-01.*

> 💡 **Capacity decides the batch size**
> 
> Pick serial so the servers left serving can carry peak load. Aadhya's six servers ran at about 45% CPU at peak, so four could carry it. With serial: 3, the remaining three would have run near 90%, which is too close for comfort.

---

## 7. Aadhya's Rollout, Done Properly

The next morning, Aadhya rolled out the 3 GB heap again with the fixed playbook.

1. **Dry run:** `ansible-playbook -i inventory.ini tracker.yml --check --diff` showed only the Xmx line changing.
2. **Canary first:** ran with `--limit tracker-01`, then confirmed `systemctl show shipment-tracker -p Environment` said 3g.
3. **Roll the rest:** ran the full play with `serial: 2`, so four servers always served traffic.
4. **Health gated:** each batch waited for port 8080 and a 200 from the health endpoint before the next batch started.
5. **Confirm the fix:** heap graphs showed the new 3 GB ceiling and no out of memory crash at the evening peak.

```plaintext
PLAY RECAP *********************************************************************
tracker-01                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
tracker-02                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
tracker-03                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

*A trimmed recap. Each host changed the unit file and ran the handler once.*

The partner apps logged zero failed location updates during the rollout, and the evening crashes stopped.

---

## 8. Common Myths

**✅ Pros**

- Reality: after a unit file change, systemd needs daemon-reload before a restart uses it.
- Reality: a changed restart handler only means systemd accepted the command.
- Reality: many services apply config with a reload and keep connections open.
- Reality: serial makes each batch restart and pass checks before the next one starts.

**❌ Cons**

- Myth: restarting a service always picks up the new unit file.
- Myth: a green handler means the app is up and serving.
- Myth: every config change needs a full restart.
- Myth: handlers restart hosts one by one on their own.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| state: restarted in a normal task | Service restarts on every run | Move it to a handler and notify it |
| No daemon_reload after a unit change | Service restarts with the old unit | daemon_reload: true in the handler |
| Restarting every host at once | Full outage while the app warms up | serial with max_fail_percentage |
| No config test before restart | A typo stops the service completely | validate on the file task |
| Health check without flush_handlers | Check passes against the old process | Flush, then wait_for and uri |

---

## 10. Interview Questions on This Topic

"How do you restart a service safely with Ansible?" is one of the most common configuration management questions.

| Question | What a strong answer includes |
|---|---|
| Restart or reload? | Reload when the service supports it for that change, restart only when needed |
| Changed the unit file, nothing changed. Why? | systemd needs daemon-reload; daemon_reload: true in systemd_service |
| How do you avoid restarting all servers at once? | serial batches, max_fail_percentage, health checks per batch |
| How do you stop a bad config reaching a restart? | validate option with a config test like sshd -t |
| How do you know the restart worked? | flush_handlers, then wait_for the port and uri the health endpoint |

#### A weak answer and a strong one

> I use the service module with state restarted to restart the service after changing the config.

> The config task notifies a handler, so the restart happens only when the file really changed. Files get a validate command first, so a typo never reaches the restart. For systemd unit changes the handler uses systemd_service with daemon_reload, because otherwise systemd restarts the old definition. I run with serial so only a third of the fleet restarts at once, flush handlers per batch, and gate on wait_for plus a health check with max_fail_percentage 0. We moved to this after a restart of all six API servers cost us about a minute of failed requests.

The strong answer covers when to restart, how to restart safely, and how to prove it worked, with a real reason behind each habit.

---

## 11. Try This Today

Use a free Multipass VM or a free tier Ubuntu instance on AWS. You will create a tiny systemd service around Python's built in web server, then change its unit file and watch daemon_reload matter.

```yaml
- name: Restart lab
  hosts: lab
  become: true
  vars:
    lab_port: 8000
  tasks:
    - name: Install the hello unit
      ansible.builtin.copy:
        dest: /etc/systemd/system/hello.service
        owner: root
        group: root
        mode: "0644"
        content: |
          [Unit]
          Description=Hello lab web server

          [Service]
          ExecStart=/usr/bin/python3 -m http.server {{ lab_port }} --directory /tmp
          Restart=on-failure

          [Install]
          WantedBy=multi-user.target
      notify: Restart hello

    - name: Apply restarts now
      ansible.builtin.meta: flush_handlers

    - name: Wait for the port
      ansible.builtin.wait_for:
        port: "{{ lab_port }}"
        timeout: 30

  handlers:
    - name: Restart hello
      ansible.builtin.systemd_service:
        name: hello
        state: restarted
        enabled: true
        daemon_reload: true
```

*restart-lab.yml. Run it, then run it again with -e lab_port=8001.*

- **Check one:** the first run starts the service; a second identical run shows no RUNNING HANDLER line.
- **Check two:** run with `-e lab_port=8001` and confirm `curl -s localhost:8001` answers on the VM.
- **Check three:** remove `daemon_reload: true`, change the port again, and read the warning in `systemctl status hello`.

---

## 12. Key Takeaways

- Restart and reload belong in handlers, because both always report changed.
- Prefer reload when the service supports it for your change; restart only when you must.
- A unit file change needs daemon_reload: true, or systemd restarts the old definition.
- Use validate on file tasks so a broken config never reaches a restart.
- Roll restarts with serial, flush per batch, and gate on wait_for and a health check.
- Next up is **Multiple Notifications**, which shows how one task can notify several handlers and many tasks can share one, without extra restarts.
