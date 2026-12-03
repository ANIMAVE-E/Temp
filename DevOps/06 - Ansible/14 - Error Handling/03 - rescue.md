# rescue

*Ansible › Error Handling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-rescue

Esha was a DevOps engineer at an e-commerce company in Gurugram, and the cart service ran on 30 EC2 instances behind an Application Load Balancer. Releases went out with an Ansible playbook, five servers at a time. Two days before a big festive sale, a release went out at 9 PM with a new config key missing from production. On the first batch of five servers the new version started, failed its health check and stayed down. The playbook stopped with a red `fatal` line and left those five servers exactly as they were: symlink pointing at the broken release, out of the load balancer.

The other 25 servers took the full evening traffic. p99 latency for adding to cart jumped from 180 ms to 2.4 seconds, and about 1,900 carts were abandoned while Esha logged in to each broken server, pointed the symlink back by hand and restarted the service. That took 22 minutes. Every one of those steps was predictable, and every one could have been written down in advance. That is exactly what `rescue` is for.

![Map of this topic. A black header node reads rescue and points to six parts in a dashed box. Top row from left to right: what rescue is, recovery when a block fails, in yellow; how it runs, block, rescue and always; fail on purpose, keep the pipeline honest. Bottom row: what failed, ansible_failed_task and ansible_failed_result, in yellow; rollback in practice, Esha's sale night release; interview questions, what they really ask, in grey.](../images/ansible-rescue/1796032503828-178225735.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What rescue Actually Is

> 💡 **In one line**
> 
> `rescue` is a section attached to a `block` that holds tasks Ansible runs only when a task inside the block fails, so you can roll back, clean up or alert instead of leaving the host half changed.

If you have written code with `try` and `catch`, this is the same idea. The `block` is the try, `rescue` is the catch, and `always`, the next topic, is the finally. rescue cannot exist on its own; it always sits beside a `block:` key at the same indent.

When rescue finishes without errors, Ansible treats the failure as handled. The host is not marked failed, it carries on with the tasks after the block, and the recap counts it under `rescued`.

> ignore_errors pretends a failure did not matter. rescue admits it happened and does something about it.

---

## 2. How Ansible Runs block and rescue

![Flow from top to bottom. The block runs its tasks one by one, in order. A yellow decision asks whether a task failed. If no, rescue is skipped. If yes, rescue runs and the rest of the block is skipped, in yellow. Both paths lead to always, which runs in both cases. The final black node says the recap shows rescued=1 and the host continues if rescue passed.](../images/ansible-rescue/1796032504840-557680590.png)

*rescue only runs on failure, and it stops the rest of the block.*

- **First failure wins:** the moment any task in the block fails on a host, the remaining block tasks are skipped for that host and rescue starts.
- **Per host:** rescue runs only on the hosts that failed. Healthy hosts move on without it.
- **Handled means continue:** if every rescue task succeeds, the host continues with the next task after the block.
- **A failing rescue fails the host:** if a rescue task fails, the host is marked failed, but the always section still runs.

---

## 3. The Syntax and the Output

```yaml
- name: Rescue demo
  hosts: cart01
  gather_facts: false
  tasks:
    - name: Deploy step
      block:
        - name: Run the pre deploy check
          ansible.builtin.command: /opt/cart/bin/precheck
          changed_when: false

        - name: This is skipped after a failure
          ansible.builtin.debug:
            msg: Never printed when the check fails
      rescue:
        - name: Report the failure
          ansible.builtin.debug:
            msg: "{{ ansible_failed_task.name }} failed with rc {{ ansible_failed_result.rc }}"

    - name: Next task after the block
      ansible.builtin.debug:
        msg: Still running
```

*rescue sits at the same indent as block.*

When `precheck` exits with code 1, ansible-core 2.21 prints this. The `Origin` lines and some result fields are trimmed.

```plaintext
TASK [Run the pre deploy check] ************************************************
[ERROR]: Task failed: Module failed: The command exited with a non-zero return code.
fatal: [cart01]: FAILED! => {"changed": false, "cmd": ["/opt/cart/bin/precheck"], "msg": "The command exited with a non-zero return code.", "rc": 1, "stderr": "config key payment.timeout.ms is missing", "stdout": ""}

TASK [Report the failure] ******************************************************
ok: [cart01] => {
    "msg": "Run the pre deploy check failed with rc 1"
}

TASK [Next task after the block] ***********************************************
ok: [cart01] => {
    "msg": "Still running"
}

PLAY RECAP *********************************************************************
cart01                     : ok=2    changed=0    unreachable=0    failed=0    skipped=0    rescued=1    ignored=0
```

Three things to notice. The second block task never appears. The fatal line still prints, so the failure is visible in logs. And the recap says `failed=0 rescued=1`, because the rescue handled it.

---

## 4. Knowing What Failed

Inside rescue, Ansible gives you two special variables. You do not register them; they simply exist while rescue runs.

| Variable | What it holds | Example use |
|---|---|---|
| ansible_failed_task | The task that failed, including its name and action | Put the failing step name in an alert |
| ansible_failed_result | The full result of that task: msg, rc, stderr, attempts | Log the real error, or branch on rc |

```yaml
- name: Send the failure to the release channel
  ansible.builtin.uri:
    url: "{{ release_webhook_url }}"
    method: POST
    body_format: json
    body:
      text: "cart-service {{ release }} failed on {{ inventory_hostname }} at '{{ ansible_failed_task.name }}': {{ ansible_failed_result.msg | default('no message') }}"
    status_code: 200
  delegate_to: localhost
  become: false
```

*A chat webhook message built from the failure details. delegate_to sends it from the control node.*

Use `default()` filters, because different modules return different keys. A command task has `rc`, a uri task has `status`, and some modules have neither.

---

## 5. Esha's Release, Rebuilt With rescue

The ALB health check hits an nginx location that returns 503 whenever `/etc/cart/maintenance` exists, so touching that file drains a server. The app itself reports health on port 8080. With that, the rollback is a handful of tasks.

![Flow in two rows. Top row from left to right: record the live release by running stat on the symlink; switch the symlink to the new release; the health check fails after 30 tries, 2 seconds apart, in yellow. Second row: rescue points the symlink back to the previous release, in yellow; restart and verify the old version is healthy; fail on purpose so the pipeline goes red, in a black node.](../images/ansible-rescue/1796032505551-969316167.png)

*rescue turns a failed release into an automatic rollback.*

```yaml
- name: Release cart-service
  hosts: cart
  become: true
  serial: 5
  max_fail_percentage: 0
  vars:
    app_root: /opt/cart
    health_url: http://127.0.0.1:8080/actuator/health
  tasks:
    - name: Find the release that is live now
      ansible.builtin.stat:
        path: "{{ app_root }}/current"
      register: current_link

    - name: Deploy with automatic rollback
      block:
        - name: Take the server out of the load balancer
          ansible.builtin.file:
            path: /etc/cart/maintenance
            state: touch
            mode: "0644"

        - name: Create the release folder
          ansible.builtin.file:
            path: "{{ app_root }}/releases/{{ release }}"
            state: directory
            owner: cart
            group: cart
            mode: "0755"

        - name: Download the new build
          ansible.builtin.get_url:
            url: "https://artifacts.internal.example.com/cart-service/{{ release }}/cart-service.jar"
            dest: "{{ app_root }}/releases/{{ release }}/cart-service.jar"
            checksum: "sha256:https://artifacts.internal.example.com/cart-service/{{ release }}/cart-service.jar.sha256"
            owner: cart
            group: cart
            mode: "0644"

        - name: Point current at the new release
          ansible.builtin.file:
            src: "{{ app_root }}/releases/{{ release }}"
            dest: "{{ app_root }}/current"
            state: link

        - name: Restart cart-service
          ansible.builtin.systemd_service:
            name: cart-service
            state: restarted

        - name: Wait for the health check
          ansible.builtin.uri:
            url: "{{ health_url }}"
            status_code: 200
          register: health
          until: health.status == 200
          retries: 30
          delay: 2

      rescue:
        - name: Point current back at the previous release
          ansible.builtin.file:
            src: "{{ current_link.stat.lnk_source }}"
            dest: "{{ app_root }}/current"
            state: link
          when: current_link.stat.islnk | default(false)

        - name: Restart the previous release
          ansible.builtin.systemd_service:
            name: cart-service
            state: restarted

        - name: Wait for the previous release to be healthy
          ansible.builtin.uri:
            url: "{{ health_url }}"
            status_code: 200
          register: old_health
          until: old_health.status == 200
          retries: 30
          delay: 2

        - name: Fail this host after the rollback
          ansible.builtin.fail:
            msg: "Release {{ release }} failed at '{{ ansible_failed_task.name }}' and was rolled back to {{ current_link.stat.lnk_source | default('nothing') | basename }}"

      always:
        - name: Put the server back in the load balancer
          ansible.builtin.file:
            path: /etc/cart/maintenance
            state: absent
```

*`release.yml`, run with `-e release=2026.11.28-1`. The stat runs before the block, so the old target is known even if the switch already happened.*

1. **Record first:** `stat` on the `current` symlink saves the previous release path in `lnk_source` before anything changes.
2. **Deploy in the block:** drain, download with a checksum, switch the symlink, restart, wait up to a minute for health.
3. **Roll back in rescue:** point the symlink back, restart, and confirm the old version is healthy.
4. **Fail on purpose:** the last rescue task marks the host failed with a clear message.
5. **Always rejoin:** the always section removes the maintenance file. If the rollback itself is unhealthy, the ALB health check keeps the server out anyway.

---

## 6. Should the Run Still Fail?

This is the most important design choice with rescue. A rescue that succeeds hides the failure from the recap: `failed=0`. For a cleanup step that is fine. For a release it is dangerous, because the CI job turns green and the next batch deploys the same broken build to five more servers.

That is why Esha's rescue ends with `ansible.builtin.fail`. The host is rolled back *and* marked failed. With `serial: 5` and `max_fail_percentage: 0`, one failed host stops all later batches. On the next real release with a bad build, the first batch looked like this on one server:

```plaintext
TASK [Fail this host after the rollback] ***************************************
[ERROR]: Task failed: Action failed: Release 2026.11.28-1 failed at 'Wait for the health check' and was rolled back to 2026.11.21-2
fatal: [cart01]: FAILED! => {"changed": false, "msg": "Release 2026.11.28-1 failed at 'Wait for the health check' and was rolled back to 2026.11.21-2"}

TASK [Put the server back in the load balancer] ********************************
changed: [cart01]

PLAY RECAP *********************************************************************
cart01                     : ok=11   changed=8    unreachable=0    failed=1    skipped=0    rescued=1    ignored=0
```

*Trimmed output from one host in the first batch; your counts depend on what changed.*

The pipeline went red with a message that named the exact step and the version it fell back to. All five servers in the batch were serving the old release again within about 90 seconds, and the other 25 were never touched. No one logged in to a server. Esha fixed the config key the next morning and the release went out cleanly before the sale.

> 💡 **What changed**
> 
> The recovery steps were the same ones Esha did by hand at 9 PM. The difference is that they were written down, tested in staging and run by Ansible in seconds, on exactly the hosts that failed, followed by an honest red result.

---

## 7. What rescue Does Not Catch

| Situation | Does rescue run? | What to know |
|---|---|---|
| A task in the block returns failed | Yes | The normal case, including failed_when results |
| A host becomes unreachable | No | The host is marked unreachable and dropped |
| Syntax error or unknown module | No | The playbook fails before any task runs |
| A task in rescue itself fails | Rescue stops there | The host is failed; always still runs |
| A task with ignore_errors fails | No | An ignored failure is not a failure for rescue |

> **Note**
> 
> Test rescue paths on purpose. A rollback that has never run is a guess. In staging, force a failure, for example by pointing the health URL at a wrong port, and watch the rescue do its job.

---

## 8. Common Myths

**✅ Pros**

- Reality: a rescued failure still prints its fatal line in the output.
- Reality: rescue runs only on hosts where a block task failed.
- Reality: unreachable hosts skip rescue entirely.
- Reality: add a fail task at the end of rescue when the run should go red.

**❌ Cons**

- Myth: rescue hides errors so nobody sees them.
- Myth: rescue runs on every host once any host fails.
- Myth: rescue covers SSH and connection failures too.
- Myth: a rescued release always means the pipeline should pass.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Recording the old state inside the block | The record is skipped or wrong when an early task fails | Run stat or set_fact before the block |
| Rescue that succeeds after a failed release | CI goes green and later batches deploy the bad build | End rescue with ansible.builtin.fail |
| Reading ansible_failed_result.rc blindly | Undefined variable errors for modules without rc | Use default() or check the key first |
| Putting rescue inside the block list | Ansible reads it as a broken task | Place rescue at the same indent as block |
| Never testing the rollback | It breaks on the one night it matters | Force a failure in staging every release cycle |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does rescue do? | Runs only when a block task fails; rest of block skipped; recap counts rescued |
| How do you know what failed? | ansible_failed_task and ansible_failed_result inside rescue |
| Does rescue catch unreachable hosts? | No; unreachable hosts and syntax errors do not trigger it |
| rescue vs ignore_errors? | rescue reacts with recovery tasks; ignore_errors just continues |
| Should a rescued deploy pass the pipeline? | Usually no; roll back, then fail on purpose with serial limits |

#### A weak answer and a strong one

> rescue is like catch in programming. If something fails it runs the rescue tasks.

> rescue is the catch section of a block. When any block task fails on a host, the rest of the block is skipped for that host and the rescue tasks run, with ansible_failed_task and ansible_failed_result describing the failure. If rescue succeeds the host continues and the recap shows rescued. It does not catch unreachable hosts. For releases I record the live symlink before the block, roll back in rescue, then use the fail module so CI goes red, with serial and max_fail_percentage stopping later batches.

The strong answer explains the flow, names the variables, knows the limit and shows a production pattern. The point about failing on purpose is what interviewers remember.

---

## 11. Try This Today

About 25 minutes on your laptop or a free Ubuntu VM from Multipass or WSL, with Ansible running against `localhost`.

- **Set up:** `pipx install ansible-core`, then create `lab.yml` with `hosts: localhost`, `connection: local` and a block of two tasks.
- **Simulate a release:** make `/tmp/app/releases/v1` and `v2` folders and a `current` symlink to v1 using the file module.
- **Fail on purpose:** switch the symlink to v2, then run `ansible.builtin.command: /usr/bin/false` as the health check.
- **Roll back:** in rescue, point `current` back to v1 using a stat result taken before the block, and print `ansible_failed_task.name`.
- **Compare:** run once with a final fail task in rescue and once without, and compare the recap lines and the exit code from `echo $?`.

---

## 12. Key Takeaways

- rescue runs only when a task in its block fails, and only on the hosts that failed.
- The rest of the block is skipped; if rescue succeeds, the host continues and the recap shows rescued.
- ansible_failed_task and ansible_failed_result tell you what failed and why.
- Record the old state before the block, roll back in rescue, then fail on purpose so pipelines stay honest.
- Unreachable hosts and syntax errors never trigger rescue.
- Next up is **always**, which runs its tasks whether the block succeeded, failed or was rescued.
