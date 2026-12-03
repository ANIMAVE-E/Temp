# Registered Variables

*Ansible › Variables*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-registered-variables

Esha was one of three SREs at a grocery delivery startup in Hyderabad. The checkout service ran on 18 Linux servers behind a load balancer, and every release went out through an Ansible playbook in batches of six. The last task in that playbook ran `curl -s http://localhost:8080/health` on each server. Everyone believed it was a safety check.

On a Friday at 8:40 PM, right in the dinner rush, a release went out with a wrong database URL. The health endpoint on the first six servers returned HTTP 500. But `curl` without `-f` exits with code 0 even on a 500, and nothing in the playbook looked at what curl printed. The task went green, the next batch started, and within four minutes all 18 servers were broken. Checkout failed for 14 minutes and about 2,600 orders were lost, roughly ₹11 lakh of business.

The playbook did run a check. It simply threw the answer away. The fix was to capture that answer with `register` and make the next steps depend on it. That is what this lesson is about.

![Map of this topic. A black header node reads Registered Variables and points to six parts. What register stores: one result per host. Retrying health checks: until, retries and delay. Inside a result: rc, stdout, changed and failed. Results from loops: the results list. Making decisions: when, failed_when and changed_when. Interview questions: what they really ask.](../images/ansible-registered-variables/1796031968146-908504704.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Registered Variable Is

> 💡 **In one line**
> 
> A registered variable is the full result of one task, saved under a name you choose with the register keyword, so that later tasks on the same host can read it and decide what to do.

Every Ansible module sends back a small set of data when it finishes: did it change anything, did it fail, and module specific details such as the command output or the HTTP status. Normally Ansible prints a summary and forgets the rest. Adding `register: name` to a task keeps that whole result as a variable.

```yaml
- name: Check which release is running
  ansible.builtin.command: cat /opt/checkout/VERSION
  register: current_release
  changed_when: false
```

*The result of this task is now available as `current_release` for every later task on that host.*

Two things make register different from a normal variable. It is set at run time, from what really happened on the server. And it is per host: if the play runs on 18 servers, there are 18 separate `current_release` values, one for each server.

---

## 2. What Is Inside a Result

The fastest way to learn what a module returns is to register it and print it with `debug`. Below is the result of a `command` task. This output is from ansible-core 2.21 against an Ubuntu 24.04 server; timestamps and paths on your machine will differ.

```yaml
- name: Print everything that was captured
  ansible.builtin.debug:
    var: current_release
```

```plaintext
ok: [web01] => {
    "current_release": {
        "changed": false,
        "cmd": [
            "cat",
            "/opt/checkout/VERSION"
        ],
        "delta": "0:00:00.003465",
        "end": "2026-11-27 20:31:13.183175",
        "failed": false,
        "msg": "",
        "rc": 0,
        "start": "2026-11-27 20:31:13.179710",
        "stderr": "",
        "stderr_lines": [],
        "stdout": "2026.11.2",
        "stdout_lines": [
            "2026.11.2"
        ]
    }
}
```

| Field | Comes from | What it tells you |
|---|---|---|
| changed | Every module | Whether the task changed something on the host |
| failed | Every module | Whether the task failed (true even when ignore_errors let the play continue) |
| rc | command, shell, script | The exit code. 0 means success |
| stdout and stdout_lines | command, shell, script | Output as one string, and the same output split into a list of lines |
| stderr | command, shell, script | Error output, useful in failure messages |
| status and json | uri | HTTP status code, and the parsed body when the response is JSON |
| stat.exists | stat | Whether a file or folder exists |
| skipped | Any skipped task | true when a when condition stopped the task |
| results | Any task with a loop | A list with one result per loop item |

> **Note**
> 
> Do not memorise fields for every module. Run `ansible-doc ansible.builtin.uri` or any module name and read the RETURN VALUES section, or register and debug once.

---

## 3. Making Decisions With a Result

Once a result is registered, three keywords do most of the work: `when` decides whether a task runs, `changed_when` decides whether a task reports a change, and `failed_when` decides whether it counts as a failure.

```yaml
- name: Check if nginx is active
  ansible.builtin.command: systemctl is-active nginx
  register: nginx_state
  changed_when: false
  failed_when: nginx_state.rc not in [0, 3]

- name: Start nginx only when it is not running
  ansible.builtin.systemd_service:
    name: nginx
    state: started
  when: nginx_state.stdout != "active"
```

*`systemctl is-active` exits with 3 when a unit is inactive, so 3 is treated as a normal answer, not a failure.*

A read only check like this should always carry `changed_when: false`. Without it, every `command` task reports changed, and your play recap lies about what happened.

#### Tests that read better than field checks

Ansible ships tests that work on any registered result. They are easier to read than comparing fields by hand.

```yaml
- name: Copy the new jar
  ansible.builtin.copy:
    src: "checkout-{{ release_version }}.jar"
    dest: /opt/checkout/checkout.jar
    mode: "0644"
  register: jar

- name: Restart only when the jar really changed
  ansible.builtin.systemd_service:
    name: checkout
    state: restarted
  when: jar is changed
```

| Test | True when |
|---|---|
| result is changed | The task changed something |
| result is failed | The task failed, for example with ignore_errors set |
| result is succeeded | The task did not fail |
| result is skipped | A when condition skipped the task |

---

## 4. Health Checks That Retry: until, retries, delay

This is the pattern that would have saved Esha's Friday. The `uri` module calls the health endpoint and fails on any status code outside its `status_code` list, which defaults to 200. With `until`, Ansible runs the task again and again until the condition on the registered result is true, or the retries run out.

```yaml
- name: Wait for a healthy response
  ansible.builtin.uri:
    url: http://127.0.0.1:8080/health
    status_code: 200
  register: health
  until: health.status == 200 and health.json is defined and health.json.status == "UP"
  retries: 10
  delay: 6
```

*Retry every 6 seconds, up to 10 times. When the response is JSON, uri puts the parsed body in `health.json` automatically.*

- **register: health:** must be on the same task, because until reads the result of each attempt.
- **health.json is defined:** guards the last check. A refused connection gives status -1, which the first check already handles. But if the endpoint answers 200 with a plain text body, there is no json key, and without the guard the until expression errors and fails the task at once instead of retrying.
- **retries and delay:** if you set until and leave out retries, Ansible uses 3 retries; delay defaults to 5 seconds.

When the app is broken, the run looks like this. Output from ansible-core 2.21; your host names will differ.

```plaintext
TASK [Wait for a healthy response] *********************************************
FAILED - RETRYING: [web01]: Wait for a healthy response (9 retries left).
FAILED - RETRYING: [web02]: Wait for a healthy response (9 retries left).
FAILED - RETRYING: [web01]: Wait for a healthy response (8 retries left).
...
fatal: [web01]: FAILED! => {"changed": false, "msg": "Status code was 500 and not [200]: HTTP Error 500: Internal Server Error", "status": 500, "url": "http://127.0.0.1:8080/health"}
```

![Release flow with a registered health check. Top row: restart checkout on a batch of 6 servers, then a uri health check with register: health, highlighted in yellow. Below them is the until condition, status 200 and UP, also yellow. If yes, move to the next batch. If no, retry every 6 seconds up to 10 times. If it is still failing, the play stops and 12 servers stay safe, shown as the black final outcome.](../images/ansible-registered-variables/1796031975312-358437448.png)

*The registered result is what turns a check into a gate.*

---

## 5. Registering a Task That Loops

When a task has a `loop`, the registered variable does not hold one result. It holds a `results` list, one entry per item, and each entry includes the `item` it ran for.

```yaml
- name: Check the services checkout depends on
  ansible.builtin.command: "systemctl is-active {{ item }}"
  loop:
    - checkout
    - nginx
    - node_exporter
  register: svc
  changed_when: false
  failed_when: false

- name: List the services that are not running
  ansible.builtin.debug:
    msg: "{{ item.item }} is {{ item.stdout }}"
  loop: "{{ svc.results }}"
  loop_control:
    label: "{{ item.item }}"
  when: item.rc != 0
```

On a server where node_exporter was stopped, the second task prints only the broken service. The `label` keeps the output short instead of dumping the whole result for each item.

```plaintext
TASK [List the services that are not running] *********************************
skipping: [web04] => (item=checkout)
skipping: [web04] => (item=nginx)
ok: [web04] => (item=node_exporter) => {
    "msg": "node_exporter is inactive"
}
```

A common shortcut is to pull one field from every item with a filter: `{{ svc.results | map(attribute='stdout') | list }}` gives `["active", "active", "inactive"]`.

---

## 6. Scope, Lifetime and How It Compares

![How register works. Top row: a task runs on web01, for example command, uri or stat. The module returns data such as rc, stdout and changed. register: health saves it for web01 only, highlighted in yellow. Bottom row: later tasks read it through when, failed_when or until, and the playbook decides to skip, retry or stop, shown as the black outcome.](../images/ansible-registered-variables/1796031969686-554683760.png)

*Each host keeps its own copy of the result.*

- **Per host:** web01 can read `health` directly. Another host must use `hostvars['web01']['health']`.
- **Whole run:** a registered variable lives for the rest of the playbook run on that host, including later plays. It is gone when ansible-playbook exits.
- **High precedence:** registered variables sit at the same level as set_fact, above inventory, play and role vars. Only role params, include params and extra vars beat them.

> 💡 **The skipped task trap**
> 
> If a task with register is skipped by its when condition, Ansible still writes the variable, and it now holds only changed, skipped and skip_reason. A later task that reads .stdout from it fails with an undefined attribute error. Use a different register name on each conditional task, or check `is skipped` first.

```plaintext
ok: [web01] => {
    "current_release": {
        "changed": false,
        "failed": false,
        "false_condition": false,
        "skip_reason": "Conditional result was False",
        "skipped": true
    }
}
```

|  | register | set_fact | Gathered facts |
|---|---|---|---|
| Where the value comes from | The return data of one task | A value or expression you write | The setup module reading the host |
| Shape | A dictionary with module fields | Whatever you assign | ansible_facts dictionary |
| Typical use | Check output, gate a step | Compute a clean value once | OS, IP, memory, disks |
| Can be cached across runs | No | Yes, with cacheable: true and a fact cache | Yes, with a fact cache |

---

## 7. Esha's Release, Rebuilt

Here is the playbook Esha wrote the following Monday. It reads the running version, deploys only when it differs, restarts only on a real change and refuses to move on until the health check passes.

```yaml
---
- name: Release the checkout service
  hosts: checkout
  serial: 6
  max_fail_percentage: 0
  become: true
  vars:
    release_version: "2026.11.3"
  tasks:
    - name: Read the running release
      ansible.builtin.command: cat /opt/checkout/VERSION
      register: current_release
      changed_when: false
      failed_when: false

    - name: Copy the new jar
      ansible.builtin.copy:
        src: "checkout-{{ release_version }}.jar"
        dest: /opt/checkout/checkout.jar
        mode: "0644"
      register: jar
      when: current_release.stdout != release_version

    - name: Restart checkout
      ansible.builtin.systemd_service:
        name: checkout
        state: restarted
      when: jar is changed

    - name: Wait for a healthy response
      ansible.builtin.uri:
        url: http://127.0.0.1:8080/health
        status_code: 200
      register: health
      until: health.status == 200 and health.json is defined and health.json.status == "UP"
      retries: 10
      delay: 6

    - name: Record the release
      ansible.builtin.copy:
        content: "{{ release_version }}\n"
        dest: /opt/checkout/VERSION
        mode: "0644"
```

*release-checkout.yml. `max_fail_percentage: 0` stops the whole play if any host in a batch fails.*

1. **Read before acting:** the version check is registered with `failed_when: false`, so a missing VERSION file just means an empty stdout and a fresh deploy.
2. **Change only when needed:** the copy runs only when the version differs, and its own result gates the restart.
3. **Gate on health:** until keeps checking for up to a minute and fails the host if the app never reports UP.
4. **Stop the rollout:** one failed host in a batch of six aborts the play, so the next 12 servers are never touched.
5. **Record success last:** VERSION is written only after the health check passes.

Three weeks later a build shipped with a missing environment variable. The first batch of six failed its health checks inside a minute, the run printed `NO MORE HOSTS LEFT` and stopped, and the load balancer had already pulled those six servers out of rotation. Twelve servers kept serving dinner orders. Esha rolled the first batch back in four minutes, and customers never noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: a task can run fine and still return bad news; register is how you read that news.
- Reality: every task returns data, so any module can be registered, not only command and shell.
- Reality: each host has its own copy; another host reads it through hostvars.
- Reality: register keeps values only for one ansible-playbook run.

**❌ Cons**

- Myth: if a task shows ok, everything it checked is fine.
- Myth: register only works with command and shell.
- Myth: a registered variable is shared by all hosts in the play.
- Myth: registered values are saved and available in the next run.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a check without register | The answer is printed and thrown away | Register it and gate the next task on it |
| Reading .stdout after a skipped task | Undefined attribute error mid run | Use unique names or test is skipped first |
| Using result.stdout on a looped task | There is no stdout, only results | Loop over result.results or use map |
| No changed_when on read only commands | Recap shows changes that never happened | Add changed_when: false |
| curl in shell instead of uri | HTTP 500 still exits 0 without -f | Use the uri module and check status |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does register do? | Saves a task's full return data per host for later tasks |
| What is inside a command result? | rc, stdout, stdout_lines, stderr, changed, failed |
| How do you retry until a service is healthy? | uri plus register with until, retries and delay |
| What happens when a registered task is skipped? | Variable is overwritten with skipped: true and no stdout |
| How do you use register with a loop? | result.results list, item.item, map(attribute=...) |

#### A weak answer and a strong one

> Register stores the output of a command so you can print it with debug.

> Register saves the full return data of any task, per host, for the rest of the run. For a command that means rc, stdout and stderr; for uri it means status and json. I use it with until, retries and delay to block a rolling release until the health endpoint says UP, and with max_fail_percentage so a bad batch stops the rollout. One trap is that a skipped task still overwrites the variable.

The strong answer covers any module, the per host scope, a real release pattern and a gotcha, which shows hands on use.

---

## 11. Try This Today

You need only a laptop with Ansible installed (`pipx install ansible-core`) and about 15 minutes. Everything runs against localhost.

- **Step 1:** write a play with `hosts: localhost`, `connection: local` and `gather_facts: false`.
- **Step 2:** register `ansible.builtin.command: uname -r` and print it with debug var. Note every field.
- **Step 3:** add a task with `when: false` and the same register name, then print it again and see the skipped result.
- **Step 4:** loop a command over three words, register it, and print `{{ result.results | map(attribute='stdout') | list }}`.
- **Step 5:** call `https://example.com` with uri, register it and print `status`.

---

## 12. Key Takeaways

- register saves the full return data of a task, separately for each host, for the rest of the run.
- Command results carry rc, stdout, stdout_lines and stderr; uri results carry status and json.
- Use when, changed_when, failed_when and tests like is changed to act on a result.
- until with retries and delay turns a health check into a real release gate.
- Looped tasks register a results list, and skipped tasks still overwrite the variable.
- Next up is **Variable Precedence**, which explains which value wins when the same variable is set in many places, and why registered values beat most of them.
