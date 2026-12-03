# Reboot Systems

*Ansible › Ad-Hoc Commands*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-reboot-systems

Esha was the only DevOps engineer at a logistics startup in Pune. The company ran 24 Ubuntu servers on AWS behind an Application Load Balancer, and about 3,000 delivery riders used the app all day to update parcel status. One Thursday a kernel security update landed, and the security team wanted every server rebooted the same night.

At 11:40 PM Esha ran what looked like the obvious command: `ansible all -b -a "reboot"`. The terminal filled with red **UNREACHABLE** lines within seconds. All 24 servers had gone down together. The load balancer had nowhere to send traffic, the rider app showed errors for 9 minutes, and about 1,400 status updates failed. Worse, Ansible could not even say whether the reboots had worked, because it lost the connection on every host. The next morning Esha rewrote the whole process using the `reboot` module, and this lesson walks through that version.

![Map of this topic. At the top is a black header node, Reboot Systems, pointing to a dashed box with six parts. The reboot module, which reboots, waits and reconnects. Safe batches with forks, serial and limit. Is a reboot needed, using reboot-required and needs-restarting. Health after boot with test_command and uri. Key options such as timeouts, delays and msg. And Esha's patch night, when 24 servers went down at once.](../images/ansible-reboot-systems/1796031987299-851848551.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the reboot Module Does

> 💡 **In one line**
> 
> `ansible.builtin.reboot` restarts a managed Linux or Unix host, waits for it to go down and come back, proves it really rebooted, and only reports success once a test command works again.

Rebooting sounds simple, but it is awkward for Ansible. Ansible talks to hosts over SSH, and a reboot kills that SSH session. If you just run `reboot` through the `command` module, the connection dies mid task and Ansible marks the host as unreachable, even when the reboot itself worked fine.

The `reboot` module solves this with an action plugin that runs partly on the control node. It starts the reboot, expects the disconnect, keeps trying to reconnect, and confirms the machine actually restarted. For Windows hosts there is a separate module, `ansible.windows.win_reboot`.

> A shell reboot tells you the connection broke. The reboot module tells you the server is back.

---

## 2. How It Works Under the Hood

The module follows a fixed sequence on every host. Knowing it helps you read errors when a reboot goes wrong.

![Three rows showing how the reboot module works. First row: read boot_id before the reboot, then run shutdown -r with the msg text. Second row: the connection drops while the host is booting, shown in grey, then reconnect over SSH until reboot_timeout. Third row: check whether boot_id changed, which proves a real reboot, highlighted in yellow, and finally test_command passes and the task returns rebooted true, shown in black.](../images/ansible-reboot-systems/1796031988252-477029072.png)

*The boot_id check is what separates a real reboot from a blip in the network.*

1. **Record the boot ID:** it runs `cat /proc/sys/kernel/random/boot_id`, a value Linux generates fresh on every boot.
2. **Trigger the reboot:** on Linux it calls `shutdown -r` with your message, searching only the paths in `search_paths`.
3. **Wait for the disconnect:** the SSH session drops while the host goes down.
4. **Reconnect:** it keeps retrying the connection until it succeeds or `reboot_timeout` runs out.
5. **Compare the boot ID:** a new value proves the machine really restarted.
6. **Run the test command:** `whoami` by default, retried until it succeeds.

The `reboot_timeout` is counted separately for the reboot check and for the test command, so a single task can in the worst case take twice that value.

---

## 3. Your First Reboot from the Command Line

Always try one host first. `--limit` narrows the inventory group to a single server.

```bash
ansible web -i inventory.ini -b --limit web01 \
  -m ansible.builtin.reboot -a "msg='Kernel patch reboot'"
```

*`-b` runs it with sudo, because only root can reboot a server.*

On an Ubuntu 24.04 EC2 instance the result looks like this; the elapsed seconds will differ on your machines.

```plaintext
web01 | CHANGED => {
    "changed": true,
    "elapsed": 47,
    "rebooted": true
}
```

Two return values matter. `rebooted` confirms the boot ID changed, and `elapsed` is the number of seconds the whole cycle took. Compare that with what Esha saw on the first night with the `command` module:

```bash
ansible web -i inventory.ini -b -a "reboot"
```

```plaintext
web01 | UNREACHABLE! => {
    "changed": false,
    "msg": "Failed to connect to the host via ssh: Shared connection to 10.0.1.11 closed.",
    "unreachable": true
}
```

The server did reboot, but Ansible has no idea. You cannot tell a successful reboot from a server that is stuck at boot.

---

## 4. Checking Whether a Reboot Is Needed

Rebooting servers that do not need it wastes a maintenance window. Both major Linux families tell you when a reboot is required.

#### Ubuntu and Debian

After a kernel or core library update, apt creates `/var/run/reboot-required` and lists the packages in `/var/run/reboot-required.pkgs`.

```bash
ansible web -i inventory.ini -m ansible.builtin.shell \
  -a "test -f /var/run/reboot-required && cat /var/run/reboot-required.pkgs || echo no reboot needed"
```

```plaintext
web01 | CHANGED | rc=0 >>
linux-image-6.8.0-1024-aws
linux-base
web02 | CHANGED | rc=0 >>
no reboot needed
```

#### RHEL, Rocky Linux and AlmaLinux

On RHEL 8 and 9 family systems, `dnf needs-restarting -r` from the dnf plugins package exits with code 1 when a reboot is needed.

```bash
ansible db -i inventory.ini -b -a "dnf needs-restarting -r"
```

```plaintext
db01 | FAILED | rc=1 >>
Core libraries or services have been updated since boot-up:
  * kernel

Reboot is required to fully utilize these updates.
More information: https://access.redhat.com/solutions/27943non-zero return code
```

Do not panic at the word FAILED. Ad hoc commands treat any non zero exit code as a failure, and here exit code 1 simply means "yes, reboot me".

---

## 5. The Options You Will Actually Use

| Option | Default | What it controls |
|---|---|---|
| reboot_timeout | 600 seconds | How long to wait for the host to return and for test_command to pass |
| msg | Reboot initiated by Ansible | The broadcast message logged in users see before shutdown |
| pre_reboot_delay | 0 | Delay before reboot; on Linux converted to whole minutes, so under 60 becomes 0 |
| post_reboot_delay | 0 | Seconds to wait after reconnecting before running test_command |
| test_command | whoami | Command that must succeed before the task counts as done |
| connect_timeout | Connection plugin default | Seconds per connection attempt before trying again |
| boot_time_command | cat /proc/sys/kernel/random/boot_id | How the module proves the boot really changed |
| reboot_command | Chosen per target OS | Your own reboot command; it makes msg and both delays ignored |

Physical servers with RAID controllers can take 5 to 10 minutes just to pass firmware checks, so raise `reboot_timeout` to 1200 or more there. Cloud VMs usually come back in under a minute.

---

## 6. Rebooting a Fleet Safely

Here is the part that would have saved Esha's night. With the `command` module, `reboot` returns almost instantly, so Ansible's default of 5 forks gets through 24 hosts in a few seconds and they all go down together. The `reboot` module is different: each worker waits until its host is back. That makes `-f` a real limit on how many servers are down at once.

```bash
ansible web -i inventory.ini -b -f 4 \
  -m ansible.builtin.reboot -a "reboot_timeout=900 msg='Kernel patch reboot'"
```

*At most 4 of the 24 servers are rebooting at any moment.*

> 💡 **Why forks matter here**
> 
> Forks are the number of hosts Ansible works on in parallel. With a module that returns instantly, forks only set speed. With a module that waits, like reboot, forks become a safety limit on how much of your fleet is offline at the same time.

For production, a playbook gives you more control than an ad hoc command. `serial` splits the hosts into batches, and each batch finishes every task before the next one starts. This playbook checks for the reboot flag, reboots only where needed and waits for the application to be healthy.

```yaml
---
- name: Rolling reboot after kernel patching
  hosts: web
  become: true
  serial: "25%"
  max_fail_percentage: 0
  tasks:
    - name: Check whether Ubuntu asks for a reboot
      ansible.builtin.stat:
        path: /var/run/reboot-required
      register: reboot_flag

    - name: Reboot only the servers that need it
      ansible.builtin.reboot:
        msg: "Kernel patch reboot by Ansible"
        reboot_timeout: 900
        post_reboot_delay: 10
        test_command: systemctl is-active nginx
      when: reboot_flag.stat.exists

    - name: Wait until the app answers its health check
      ansible.builtin.uri:
        url: http://localhost:8080/healthz
        status_code: 200
      register: health
      retries: 12
      delay: 5
      until: health.status == 200
```

*rolling-reboot.yml*

- **serial: "25%":** with 24 hosts, Ansible works on 6 at a time and the other 18 keep serving traffic.
- **max_fail_percentage: 0:** if any host in a batch fails, the play stops before touching the next batch.
- **test_command:** the reboot only counts as done once nginx is active, not just when SSH answers.
- **uri with until:** checks the app itself every 5 seconds for up to a minute.

![Flow of one rolling reboot batch. A black node, batch of 6 servers with serial 25 percent, leads to a yellow check: does the reboot-required file exist, checked with stat. If no, a grey node says skip the reboot, nothing to do. If yes, a white node reboots and waits using ansible.builtin.reboot. That leads to a yellow app health check using uri on /healthz. If it fails, a grey node says the play stops because max_fail_percentage is 0. If it passes, a black node says the next batch starts while 18 servers kept serving.](../images/ansible-reboot-systems/1796031989263-53124270.png)

*A failed batch stops the rollout before it can spread.*

---

## 7. Esha's Patch Night, Done Properly

The following week another kernel update arrived. This time the whole rollout took 22 minutes and the rider app saw zero errors.

1. **Check who needs it:** the `reboot-required` ad hoc check showed 20 of 24 servers with a new kernel waiting.
2. **Test one server:** `--limit web01` rebooted in 47 seconds and came back healthy.
3. **Run the playbook:** `ansible-playbook -i inventory.ini rolling-reboot.yml` rebooted four batches of 6, with 4 servers skipped.
4. **Confirm the kernel:** `ansible web -i inventory.ini -a "uname -r"` showed the new version everywhere.
5. **Record it:** the playbook went into Git so the next patch night is one command.

```plaintext
PLAY RECAP *********************************************************************
web01                      : ok=3    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
web02                      : ok=2    changed=0    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
```

The recap shows the first two hosts; web02 was one of the four that skipped the reboot because it had no pending kernel.

> **Note**
> 
> A load balancer can still send requests to a server for a few seconds after it starts shutting down, until the health check notices. For zero dropped requests, deregister the instance from the target group first and register it again after the health check passes.

---

## 8. Common Myths

**✅ Pros**

- Reality: the reboot module waits, reconnects and proves the boot changed.
- Reality: SSH coming back only proves the OS is up; check your app separately.
- Reality: forks with the reboot module, or serial in a playbook, keep most servers online.
- Reality: Ubuntu and RHEL both tell you when a reboot is needed, so you can skip the rest.

**❌ Cons**

- Myth: running reboot with the command module is the same thing.
- Myth: rebooted: true means the application is healthy again.
- Myth: rolling reboots need a fancy orchestration tool.
- Myth: every patch run should reboot every server.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using command or shell to run reboot | Hosts show UNREACHABLE and you cannot tell success from failure | Use ansible.builtin.reboot |
| Rebooting all hosts at once | The whole service goes down together | Use -f in ad hoc runs or serial in a playbook |
| Forgetting -b or become | The task fails with a permission error | Reboots always need root |
| Keeping the 600 second default on slow hardware | Physical servers time out while still booting | Raise reboot_timeout for bare metal |
| Setting pre_reboot_delay to 30 | On Linux it rounds down to 0 minutes | Use 60 or more, or post_reboot_delay instead |
| Trusting SSH as the health check | The OS is up but the app failed to start | Set test_command or add a uri health check |

---

## 10. Interview Questions on This Topic

Reboots come up in Ansible interviews as a patching or zero downtime question.

| Question | What a strong answer includes |
|---|---|
| Why not reboot with the shell module? | SSH drops, the task shows unreachable, and nothing confirms the host came back |
| How does the reboot module know a reboot happened? | It compares the boot ID from /proc before and after |
| How do you reboot 50 servers without downtime? | serial batches, max_fail_percentage, health checks, load balancer draining |
| How do you know a reboot is needed? | /var/run/reboot-required on Ubuntu, dnf needs-restarting -r on RHEL |
| What does reboot_timeout control? | Seconds to wait for the host and test command, counted separately for each |

#### A weak answer and a strong one

> I would run ansible all -a reboot with become, and then check the servers later.

> I use ansible.builtin.reboot, because it waits, reconnects and checks the boot ID changed. In a playbook I first stat /var/run/reboot-required so only servers that need it reboot, use serial 25% with max_fail_percentage 0, and set test_command plus a uri health check. Last month that let me patch 24 servers with zero errors for users.

The strong answer explains the mechanism, protects availability and ends with a real result the interviewer can ask about.

---

## 11. Try This Today

You can practise this for free in about 30 minutes.

- **Make two hosts:** on a Mac, run `multipass launch --name node1` and `multipass launch --name node2`, or use two free tier Ubuntu instances on AWS.
- **Write an inventory:** put both IP addresses under a `[lab]` group and confirm with `ansible lab -i inventory.ini -m ansible.builtin.ping`.
- **Try the wrong way once:** run `ansible lab -i inventory.ini -b -a "reboot"` and read the UNREACHABLE output.
- **Then the right way:** run the reboot module with `-f 1` and watch the hosts reboot one after another.
- **Verify:** run `ansible lab -i inventory.ini -a "uptime -s"` to see the new boot time on each host.

---

## 12. Key Takeaways

- `ansible.builtin.reboot` reboots a host, waits for it, compares the boot ID and runs a test command before reporting success.
- Running `reboot` through command or shell breaks the SSH session and leaves you guessing.
- Check `/var/run/reboot-required` or `dnf needs-restarting -r` so only servers that need it reboot.
- With the reboot module, `-f` limits how many servers are down at once; in playbooks use `serial` and `max_fail_percentage`.
- SSH coming back is not app health; use `test_command` and a health check.
- Next up is **Gather Facts**, which shows how Ansible collects details like the OS, kernel, IP addresses and memory of every host, so your commands can act on them.
