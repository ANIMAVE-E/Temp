# always

*Ansible › Error Handling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-always

Harsh worked on the platform team of a logistics startup in Pune. The order service ran on 12 EC2 instances behind an Application Load Balancer, and every night at 11 PM an Ansible playbook released the day's build four servers at a time. Each server got a lock file so two releases could never overlap, and a maintenance file that made the health check return 503 so the load balancer drained it before the restart. At the end of the playbook, two tasks removed both files.

One night the second batch failed its health check. The playbook stopped with a red `fatal` line and never reached the two cleanup tasks. Four healthy servers from that batch stayed drained, so 8 servers carried all the traffic. CPU sat at 88% and p95 latency rose from 220 ms to 1.3 seconds until 1:30 AM, when a delivery partner app started timing out and someone finally looked. At 9 AM the next release refused to start on those four servers because the lock files were still there. Two hours of slow orders and a blocked morning, all because the cleanup lived in the wrong place.

![Map of this topic. A black header node reads always and points to six parts in a dashed box. Top row from left to right: what always is, cleanup that runs regardless, in yellow; how it runs, after block and rescue; patterns at work, locks, flags and secrets. Bottom row: when it does not run, unreachable hosts and more, in yellow; cleanup in practice, Harsh's stuck release; interview questions, what they really ask, in grey.](../images/ansible-always/1796032816148-363724347.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What always Actually Is

> 💡 **In one line**
> 
> `always` is a section attached to a `block` whose tasks Ansible runs after the block finishes, whether the block succeeded, failed or was recovered by `rescue`, so cleanup never depends on things going well.

If you know `try`, `catch` and `finally` from Java or Python, you already know the shape. The `block` is the try, `rescue` is the catch and `always` is the finally. It sits at the same indent as `block:`, and `rescue` is optional. A block with only an always section is common and perfectly valid.

always does not fix anything and does not hide failures. If the block fails and there is no rescue, the always tasks run first and then the host is still marked failed. Its only job is to make sure certain steps happen no matter what.

> Anything you undo at the end of a playbook should live in always, not at the bottom of the task list.

---

## 2. How Ansible Runs block, rescue and always

![Flow from top to bottom. The block runs its tasks one by one, in order. A yellow decision asks whether a task failed. If no, rescue is skipped. If yes, rescue runs if the block has one. Both paths lead to always, in yellow, which runs on success, failure or rescue. The final black node says the host result is decided: ok, rescued or failed.](../images/ansible-always/1796032816879-605713666.png)

*always sits after both paths, so it runs on every host that got into the block.*

- **Per host:** each host follows its own path. A host whose block passed runs always straight away; a host that failed runs rescue first, then always.
- **After the first failure:** the remaining block tasks are skipped for that host, then rescue (if present), then always.
- **Result comes last:** the host's final state is decided after always. A block failure with no rescue still ends as failed.
- **always can fail too:** if an always task fails, the host is marked failed even when the block passed.

---

## 3. The Syntax and the Output

```yaml
- name: always demo
  hosts: order01
  gather_facts: false
  tasks:
    - name: Deploy with cleanup
      block:
        - name: Take the deploy lock
          ansible.builtin.debug:
            msg: lock taken

        - name: Run the smoke test
          ansible.builtin.command: /opt/order/bin/smoke-test
          changed_when: false

        - name: Never reached after a failure
          ansible.builtin.debug:
            msg: smoke test passed
      always:
        - name: Release the deploy lock
          ansible.builtin.debug:
            msg: lock released

    - name: After the block
      ansible.builtin.debug:
        msg: still running
```

*always sits at the same indent as block. There is no rescue here.*

When the smoke test exits with code 1, ansible-core 2.21 prints the following. The `Origin` lines and some result fields are trimmed.

```plaintext
TASK [Take the deploy lock] ****************************************************
ok: [order01] => {
    "msg": "lock taken"
}

TASK [Run the smoke test] ******************************************************
[ERROR]: Task failed: Module failed: The command exited with a non-zero return code.
fatal: [order01]: FAILED! => {"changed": false, "cmd": ["/opt/order/bin/smoke-test"], "msg": "The command exited with a non-zero return code.", "rc": 1, "stderr": "orders API returned 502", "stdout": ""}

TASK [Release the deploy lock] *************************************************
ok: [order01] => {
    "msg": "lock released"
}

PLAY RECAP *********************************************************************
order01                    : ok=2    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
```

Read it carefully. The third block task never appears. The always task runs right after the failure. But `After the block` is missing, and the recap shows `failed=1`. Without a rescue, always cleans up and then the host stops, exactly like `finally` followed by an exception.

---

## 4. When always Runs and When It Does Not

These are the cases that come up in real work. Each row was checked on ansible-core 2.21 against a local host.

| Situation | Does always run? | Final host result |
|---|---|---|
| Block succeeds | Yes | ok, play continues |
| Block fails, no rescue | Yes | failed, host stops |
| Block fails, rescue succeeds | Yes | rescued, play continues |
| Block fails, rescue fails | Yes | failed, host stops |
| A task inside always fails | It stops at that task | failed, even if the block passed |
| Another host fails with any_errors_fatal: true | Yes, on every host in the batch | Play ends after always |
| Host becomes unreachable | No | unreachable, dropped from the play |
| Syntax error or unknown module | No | Nothing runs at all |

The unreachable row matters most. If SSH to a server drops halfway through the block, Ansible removes that host from the play and its always tasks never run. Any cleanup on that host has to happen on a later run or from outside it.

Another detail people miss: `ansible_failed_task` and `ansible_failed_result` are set for rescue. In an always section without rescue they are not defined. If always needs to know how the block ended, set your own fact as the last task of the block, as Harsh does in section 6.

---

## 5. Patterns You Will Use at Work

| Put in always | Why | Typical module |
|---|---|---|
| Remove a release lock | A stale lock blocks the next release | ansible.builtin.file with state: absent |
| Remove a maintenance or drain flag | A drained server wastes capacity | ansible.builtin.file |
| Delete temporary credentials | Secrets left on disk fail audits | ansible.builtin.file |
| Stop a temporary container or service | Leftover test containers eat memory | community.docker.docker_container |
| Post the result to a chat channel | People learn about every outcome | ansible.builtin.uri |
| Write a line to a release log | History of who released what and when | ansible.builtin.lineinfile |

The temporary credentials pattern is worth seeing in full. A nightly report needs database credentials in a file for the `mysql` client. The file must not outlive the task, even if the query fails.

```yaml
- name: Run a database task with a temporary credentials file
  hosts: order01
  become: true
  tasks:
    - name: Use credentials only for as long as needed
      block:
        - name: Write the temporary client config
          ansible.builtin.copy:
            content: |
              [client]
              user={{ report_db_user }}
              password={{ report_db_password }}
            dest: /root/.report.cnf
            mode: "0600"
          no_log: true

        - name: Export yesterday's orders
          ansible.builtin.command:
            cmd: mysql --defaults-extra-file=/root/.report.cnf -e "source /opt/order/sql/daily_export.sql"
          changed_when: true
      always:
        - name: Remove the credentials file
          ansible.builtin.file:
            path: /root/.report.cnf
            state: absent
```

*no_log keeps the password out of the output. always makes sure the file is deleted even when the export fails.*

> **Note**
> 
> Keep always tasks boring. A cleanup step that can itself fail, such as a call to a flaky API, can turn a clean success into a failed host. For best effort steps like a chat message, add `ignore_errors: true` to that one task so a slow webhook never fails a good release.

---

## 6. Harsh's Release, Rebuilt With always

Harsh moved the two cleanup tasks into always and added two more guards: a lock check before the block, and a fact that records success. The lock check sits outside the block on purpose. If it were inside, a release that found someone else's lock would fail, and always would then delete a lock it never took.

![Flow in two rows. Top row from left to right: check the lock and stop if it is already held; the block takes the lock, drains, deploys and restarts; the health check fails after 20 tries, 3 seconds apart, in yellow. Second row: always undrains by removing the maintenance file, in yellow; release the lock and log the result; the black final node says the host is failed but clean, and later batches stop.](../images/ansible-always/1796032817547-934986729.png)

*always turns a failed release into a failed but clean server.*

```yaml
- name: Release order-service
  hosts: orders
  become: true
  serial: 4
  max_fail_percentage: 0
  vars:
    app_root: /opt/order
    lock_file: /var/lock/order-release.lock
    health_url: http://127.0.0.1:8080/health
  tasks:
    - name: Check for another release on this server
      ansible.builtin.stat:
        path: "{{ lock_file }}"
      register: existing_lock

    - name: Stop if the lock is already held
      ansible.builtin.fail:
        msg: "{{ lock_file }} exists, another release may be running"
      when: existing_lock.stat.exists

    - name: Release with guaranteed cleanup
      block:
        - name: Take the release lock
          ansible.builtin.copy:
            content: "{{ release }}\n"
            dest: "{{ lock_file }}"
            mode: "0644"

        - name: Drain the server from the load balancer
          ansible.builtin.file:
            path: /etc/order/maintenance
            state: touch
            mode: "0644"

        - name: Create the release folder
          ansible.builtin.file:
            path: "{{ app_root }}/releases/{{ release }}"
            state: directory
            owner: order
            group: order
            mode: "0755"

        - name: Download the new build
          ansible.builtin.get_url:
            url: "https://artifacts.internal.example.com/order-service/{{ release }}/order-service.jar"
            dest: "{{ app_root }}/releases/{{ release }}/order-service.jar"
            owner: order
            group: order
            mode: "0644"

        - name: Point current at the new release
          ansible.builtin.file:
            src: "{{ app_root }}/releases/{{ release }}"
            dest: "{{ app_root }}/current"
            state: link

        - name: Restart order-service
          ansible.builtin.systemd_service:
            name: order-service
            state: restarted

        - name: Wait for the health check
          ansible.builtin.uri:
            url: "{{ health_url }}"
            status_code: 200
          register: health
          until: health.status == 200
          retries: 20
          delay: 3

        - name: Mark the release as good
          ansible.builtin.set_fact:
            release_ok: true

      always:
        - name: Put the server back in the load balancer
          ansible.builtin.file:
            path: /etc/order/maintenance
            state: absent

        - name: Release the lock
          ansible.builtin.file:
            path: "{{ lock_file }}"
            state: absent

        - name: Record the result
          ansible.builtin.lineinfile:
            path: /var/log/order-releases.log
            line: "{{ now(utc=true).isoformat() }} {{ release }} {{ 'ok' if release_ok | default(false) else 'failed' }}"
            create: true
            mode: "0644"
```

*`release.yml`, run with `ansible-playbook -i inventory/prod.ini release.yml -e release=2026.11.28-1`.*

1. **Guard first:** the stat and fail tasks stop the run before the block if a lock already exists, so always never removes a lock it did not create.
2. **Do the risky work in the block:** lock, drain, download, switch the symlink, restart and wait up to a minute for health.
3. **Record success last:** `release_ok` is set only if every block task passed.
4. **Undo in always:** remove the maintenance file and the lock, then log ok or failed. If the new build is unhealthy, the ALB health check still keeps that server out of rotation.
5. **Stop the rollout:** with `serial: 4` and `max_fail_percentage: 0`, one failed host ends the play before the next batch starts.

Two weeks later a build with a broken config went out again. This time the output on one server in the second batch ended like this:

```plaintext
TASK [Wait for the health check] ***********************************************
FAILED - RETRYING: [order06]: Wait for the health check (19 retries left).
...
[ERROR]: Task failed: Module failed: Status code was -1 and not [200]: Request failed: <urlopen error [Errno 111] Connection refused>
fatal: [order06]: FAILED! => {"attempts": 20, "changed": false, "status": -1, "url": "http://127.0.0.1:8080/health"}

TASK [Put the server back in the load balancer] ********************************
changed: [order06]

TASK [Release the lock] ********************************************************
changed: [order06]

TASK [Record the result] *******************************************************
changed: [order06]

PLAY RECAP *********************************************************************
order06                    : ok=10   changed=9    unreachable=0    failed=1    skipped=1    rescued=0    ignored=0
```

*Trimmed output for one host; retry lines and other hosts are cut, and your counts depend on what changed.*

The pipeline went red, no later batch was touched, and every server in the failed batch had its maintenance file and lock removed within seconds. The healthy servers went straight back into rotation, the broken one stayed out because its health check failed, and the release log said `failed` next to the version. Harsh fixed the config, and the 9 AM release started without anyone deleting a lock by hand.

> 💡 **What changed**
> 
> The cleanup tasks were the same two tasks as before. Harsh only moved them from the bottom of the playbook into an always section, and added a guard so always only undoes what this run did. Placement, not new code, fixed the night.

---

## 7. always Compared With Other Tools

| Tool | Runs when | Changes the host result? | Use it for |
|---|---|---|---|
| always | After the block, on every reachable host | Only if an always task fails | Cleanup that must happen |
| rescue | Only when a block task fails | Yes, failure becomes rescued if it passes | Rollback and recovery |
| ignore_errors | On the one task it is set on | Yes, the failure is counted as ignored | Steps whose failure truly does not matter |
| Handlers | At the end of the play if notified | No | Restarts after config changes |
| force_handlers: true | Notified handlers run even after a failure | No | Restarts that must follow a change |

A frequent interview follow up: handlers notified inside a block do not run if the host later fails, unless you set `force_handlers: true` on the play or pass `--force-handlers`. always is the better tool when the step is cleanup rather than a reaction to a change.

---

## 8. Common Myths

**✅ Pros**

- Reality: a failed block with no rescue still fails the host after always runs.
- Reality: always runs on success too, so cleanup must be safe to run every time.
- Reality: an unreachable host never runs its always tasks.
- Reality: always works with or without a rescue section.

**❌ Cons**

- Myth: always swallows errors like rescue does.
- Myth: always only runs when something went wrong.
- Myth: always is guaranteed to run on every host in the inventory.
- Myth: you need rescue before you can use always.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Cleanup tasks at the end of the task list | A failure skips them and leaves locks or flags behind | Move them into an always section |
| Checking a lock inside the block | always deletes another run's lock | Check the lock before the block |
| Reading ansible_failed_task in always | Undefined variable when there is no rescue | Set a success fact as the last block task |
| Fragile steps in always | A flaky webhook fails a good release | Use ignore_errors on best effort steps |
| Cleanup that assumes the block finished | Removing a file that was never created errors out | Use idempotent modules like file with state: absent |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does always do? | Runs after the block on success, failure or rescue; does not change a failure into a success |
| always vs rescue? | rescue reacts to failure and can recover; always is unconditional cleanup |
| Does always run on unreachable hosts? | No, unreachable hosts are dropped before always |
| How does always know the block failed? | Set a fact at the end of the block; failed task variables belong to rescue |
| What if an always task fails? | The host is marked failed even when the block passed |

#### A weak answer and a strong one

> always is like finally. It always runs no matter what.

> always is the finally section of a block. Its tasks run after the block on every host that reached it, whether the block passed, failed or was rescued, and after that a failure without rescue still fails the host. It does not run on unreachable hosts, and an always task that fails fails the host. I use it to remove drain flags, release locks and delete temporary credentials, and I check the lock before the block so always never removes a lock another run holds.

The strong answer says what always does not do, knows the unreachable case and gives a real pattern with a subtle guard. That guard is the kind of detail interviewers follow up on.

---

## 11. Try This Today

About 20 minutes on your laptop or a free Ubuntu VM from Multipass or WSL. Install Ansible with `pipx install ansible-core` and run everything against `localhost` with `connection: local`.

- **Build the block:** a task that creates `/tmp/lab/deploy.lock` with the file module and `state: touch`, then `ansible.builtin.command: /usr/bin/false`.
- **Add always:** a task that removes `/tmp/lab/deploy.lock` with `state: absent`. Run it and confirm the lock is gone with `ls /tmp/lab`.
- **Change the outcome:** replace `/usr/bin/false` with `/usr/bin/true` and run again. Note that always still runs.
- **Add rescue:** put a debug task in rescue and compare the recap: failed=1 without rescue, rescued=1 with it.
- **Break always:** make the always task run `/usr/bin/false` while the block passes, and check the recap and `echo $?`.

---

## 12. Key Takeaways

- always runs its tasks after the block, whether the block passed, failed or was rescued.
- It does not hide failures: without rescue, the host still fails once always finishes.
- Unreachable hosts and syntax errors never reach always.
- Check locks before the block and set a success fact at its end, so always only undoes this run's work.
- Keep always tasks idempotent and boring, and mark best effort steps with ignore_errors.
- Next up is **Retry Mechanism**, which covers retrying tasks, SSH connections and whole hosts when failures are temporary.
