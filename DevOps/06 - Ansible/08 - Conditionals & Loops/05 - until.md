# until

*Ansible › Conditionals & Loops*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-until

Aadhya worked on the platform team of an edtech company in Hyderabad. Their main service, `classroom-api`, was a Spring Boot app running on 12 EC2 servers behind a load balancer, and around 40,000 students used it every evening. Deploys ran through an Ansible playbook two servers at a time. After restarting the app on each batch, the playbook had one line that everybody had stopped noticing: `pause: seconds: 90`.

On a normal day the app was healthy in about 40 seconds, so every batch wasted close to a minute doing nothing. Six batches meant about 9 minutes of pure sleeping in every deploy. Then one Thursday night a heap setting change made startup slower. Two servers took nearly 2 minutes to come up. The pause ended at 90 seconds, the smoke test hit a port that was not listening yet, and the play stopped on the third batch. Four servers ran the new version, eight ran the old one, and results day traffic was starting. Aadhya spent 35 tense minutes finishing the rollout by hand. The real fix was not a longer pause. It was the `until` keyword.

![Map of this topic. A black header node reads until and points to six parts in a dashed box. Top row from left to right: what it does, repeat until true, in yellow; why pause fails, fixed sleeps guess wrong; how the loop runs, retries, delay and attempts. Bottom row: real patterns, uri, command and async, in yellow; rolling deploy, Aadhya's 12 servers; interview questions, what they really ask, in grey.](../images/ansible-until/1796032378484-603778244.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What until Actually Is

> 💡 **In one line**
> 
> `until` is a task keyword that runs the same task again and again, sleeping `delay` seconds between tries, until a condition you write becomes true or the `retries` count runs out.

Most Ansible tasks run once per host. That works when the thing you are changing is ready the moment the module finishes. Plenty of real things are not. A service takes time to start, a database takes time to accept connections, a cloud load balancer takes time to mark a target healthy, and a background job takes time to finish.

`until` turns one task into a small polling loop. It works together with three other keywords:

- **register:** saves the task result under a name so the condition can read it.
- **until:** the condition to check after every run, written as a bare Jinja2 expression.
- **retries:** how many extra runs are allowed after the first one. If you leave it out, ansible-core uses 3.
- **delay:** seconds to wait between runs. The default is 5.

> Do not guess how long something takes. Ask it, every few seconds, until it says yes.

---

## 2. Why a Fixed Pause Is the Wrong Tool

A fixed wait is a guess, and a guess is wrong in both directions. When the app is fast, you waste time on every host. When the app is slow, the next task runs too early and fails. Here is the kind of playbook Aadhya inherited.

```yaml
- name: Restart classroom-api
  ansible.builtin.systemd_service:
    name: classroom-api
    state: restarted

- name: Give the app time to start
  ansible.builtin.pause:
    seconds: 90

- name: Smoke test the API
  ansible.builtin.uri:
    url: http://127.0.0.1:8080/api/v1/ping
```

*The pause always costs 90 seconds and still fails when startup takes 100.*

| Startup time | Fixed pause: 90 s | until: retries 36, delay 5 |
|---|---|---|
| 40 seconds (normal day) | Waits 90 s, wastes 50 s | Moves on after about 40 to 45 s |
| 110 seconds (slow day) | Smoke test fails, play stops | Moves on after about 110 to 115 s |
| App never starts | Smoke test fails after 90 s | Fails cleanly after about 180 s with the health result |

`until` wins every row. It is as fast as the app allows, and it gives a clear failure with the last result attached when something is truly broken.

---

## 3. The Syntax: register, until, retries, delay

This is the task that replaced the pause. It calls the Spring Boot health endpoint until the app reports `UP`.

```yaml
- name: Wait until classroom-api reports UP
  ansible.builtin.uri:
    url: http://127.0.0.1:8080/actuator/health
  register: health
  until: health.status == 200 and health.json.status == "UP"
  retries: 36
  delay: 5
```

*36 retries with a 5 second delay gives the app about 3 minutes before the task gives up.*

Line by line:

- **ansible.builtin.uri:** makes an HTTP request from the managed host. While the app is down, the request is refused and the module fails, which is fine inside an `until` loop.
- **register: health:** stores the result. `health.status` is the HTTP code, and because the endpoint returns JSON, the parsed body is in `health.json`.
- **until:** a bare expression with no `{{ }}` braces, just like `when`. Jinja2 stops at the first false part of an `and`, so `health.json` is only read once the status is 200.
- **retries and delay:** 36 extra tries, 5 seconds apart.

On the deploy host, with ansible-core 2.21, a normal batch prints something like this; your host names and counts will differ.

```plaintext
TASK [Wait until classroom-api reports UP] *************************************
FAILED - RETRYING: [cls-api-01]: Wait until classroom-api reports UP (35 retries left).
FAILED - RETRYING: [cls-api-02]: Wait until classroom-api reports UP (35 retries left).
FAILED - RETRYING: [cls-api-01]: Wait until classroom-api reports UP (34 retries left).
FAILED - RETRYING: [cls-api-02]: Wait until classroom-api reports UP (34 retries left).
FAILED - RETRYING: [cls-api-01]: Wait until classroom-api reports UP (33 retries left).
FAILED - RETRYING: [cls-api-02]: Wait until classroom-api reports UP (33 retries left).
ok: [cls-api-02]
ok: [cls-api-01]
```

The `FAILED - RETRYING` lines are normal. They are not errors, they are the loop telling you it is still waiting. Only the final line for each host counts.

---

## 4. How Ansible Runs an until Loop

![Flow from top to bottom. The task runs once and the module returns a result. The result is registered and attempts goes up by one. A yellow decision node asks whether the until condition is true. If yes, a black node says the task finishes as ok or changed. If no, a second yellow decision asks whether any retries are left. If yes, Ansible sleeps for delay and runs the task again, looping back to the top. If no, a grey node says the task fails and the host stops there.](../images/ansible-until/1796032379339-598655504.png)

*The condition is checked after every run, and the sleep only happens when another run is coming.*

1. Ansible runs the module on the host, exactly as it would without `until`.
2. The result is registered, and a key called `attempts` records which run this was.
3. `changed_when` and `failed_when`, if present, are applied to that result first.
4. The `until` condition is evaluated. If it is true, the loop ends and the task reports its normal status.
5. If it is false and runs are left, Ansible prints `FAILED - RETRYING`, sleeps for `delay` seconds and goes back to step 1.
6. If no runs are left, the task is marked failed with the last result attached, and that host stops, like any failed task.

Two numbers are worth remembering. The task runs at most `retries + 1` times, because the first run is not a retry. And the longest wait is roughly `retries x delay` seconds plus the time each run takes. With no `retries` at all, you get 3 retries and a 5 second delay, so about 15 seconds of waiting in total, which is too short for most service starts.

> **Note**
> 
> Do not trust the counter in the RETRYING message too much. In ansible-core 2.21 it reaches 0 one run before the final attempt. The rule that never changes is the one above: first run plus `retries`.

After a successful loop, `attempts` tells you how many runs it took. A small debug task after the wait is handy when you want to track startup time.

```yaml
- name: Show how many polls it took
  ansible.builtin.debug:
    var: health.attempts
```

```plaintext
TASK [Show how many polls it took] *********************************************
ok: [cls-api-01] => {
    "health.attempts": 9
}
```

---

## 5. Patterns You Will Use at Work

#### Wait for a command to succeed

```yaml
- name: Wait for PostgreSQL to accept connections
  ansible.builtin.command: pg_isready -h 127.0.0.1 -p 5432
  register: pg
  until: pg.rc == 0
  retries: 20
  delay: 3
  changed_when: false
```

*`pg_isready` exits 0 once the server accepts connections. changed_when: false keeps this read only check honest.*

#### Wait for a value in the output

```yaml
- name: Wait for the node to join the cluster
  ansible.builtin.command: /usr/share/elasticsearch/bin/cluster-health
  register: es
  until: "'green' in es.stdout"
  retries: 30
  delay: 10
  changed_when: false
```

*Quote the whole expression when it starts with a quote character. The script name here is your own helper.*

#### Wait for a background job

Long jobs can run with `async` and `poll: 0`, so Ansible does not hold the connection open. Then `async_status` with `until` checks on the job.

```yaml
- name: Rebuild the search index in the background
  ansible.builtin.command: /opt/classroom-api/bin/reindex --all
  async: 1800
  poll: 0
  register: reindex

- name: Wait for the reindex to finish
  ansible.builtin.async_status:
    jid: "{{ reindex.ansible_job_id }}"
  register: job
  until: job is finished
  retries: 120
  delay: 15
```

*`is finished` is a built in test for async results. 120 retries of 15 seconds covers the 30 minute async limit.*

#### until inside a loop

With `loop`, every item gets its own retry budget. One slow item does not use up the retries of the others.

```yaml
- name: Wait for each worker unit to be active
  ansible.builtin.command: "systemctl is-active {{ item }}"
  loop:
    - classroom-worker
    - classroom-mailer
  register: unit
  until: unit.stdout == "active"
  retries: 10
  delay: 3
  changed_when: false
```

*A run that exits non zero is simply retried. Inside the loop, unit refers to the current item's result while the condition is checked.*

---

## 6. Aadhya's Deploy, Done Properly

Aadhya rewrote the play around one idea: never move on until the app proves it is ready.

```yaml
- name: Deploy classroom-api
  hosts: classroom_api
  become: true
  serial: 2
  max_fail_percentage: 0
  tasks:
    - name: Install release jar
      ansible.builtin.copy:
        src: "files/classroom-api-{{ app_version }}.jar"
        dest: /opt/classroom-api/classroom-api.jar
        owner: classroom
        group: classroom
        mode: "0644"

    - name: Restart classroom-api
      ansible.builtin.systemd_service:
        name: classroom-api
        state: restarted

    - name: Wait until classroom-api reports UP
      ansible.builtin.uri:
        url: http://127.0.0.1:8080/actuator/health
      register: health
      until: health.status == 200 and health.json.status == "UP"
      retries: 36
      delay: 5

    - name: Smoke test the API
      ansible.builtin.uri:
        url: http://127.0.0.1:8080/api/v1/ping
        status_code: 200
```

*`serial: 2` deploys two servers per batch, and `max_fail_percentage: 0` stops the whole rollout if any server fails.*

![Rolling deploy in two rows. Top row from left to right: a batch of 2 servers with serial 2, then restart the classroom-api service, then a yellow node, until health is UP, checked every 5 seconds. Bottom row: the smoke test passes with a real API call, then the next batch starts with no fixed sleep, ending in a black outcome node, 12 servers in 9 minutes, half the old time.](../images/ansible-until/1796032380100-360402866.png)

*until sits between the restart and the smoke test, so each batch moves on as soon as it is really healthy.*

The first deploy after the change took 9 minutes instead of 18. Two weeks later the slow startup came back on a single server after a bad JVM flag, and that server took 130 seconds. The loop simply waited, the smoke test passed and the rollout finished without anyone touching it. Another time a broken config kept the app down for good. The task failed after about 3 minutes with the last health result in the output, `max_fail_percentage: 0` stopped the rollout after the first batch, and ten servers stayed on the old, working version.

> 💡 **What changed**
> 
> The playbook stopped guessing. Each batch now waits exactly as long as the app needs, and when the app is truly broken, the failure is fast, clear and limited to two servers.

---

## 7. until Compared With Other Ways to Wait

| Option | What it waits for | Good for | Weak spot |
|---|---|---|---|
| `ansible.builtin.pause` | A fixed number of seconds | Rare manual gates, demos | Always too long or too short |
| `ansible.builtin.wait_for` | A port to open or a file or string to appear | Port is listening, a lock file is gone | An open port does not mean the app is healthy |
| `ansible.builtin.wait_for_connection` | Ansible can reach the host again | After a reboot or new VM | Says nothing about your app |
| `until` with any module | Any condition on the task result | Health checks, API states, job status | Needs a sensible retries and delay budget |
| `async_status` with `until` | A background async job to finish | Long jobs over flaky SSH | Only for tasks started with async |

A common combination is `wait_for` on the port first, then `until` on the health endpoint. The first is cheap and the second proves the app works.

---

## 8. Common Myths

**✅ Pros**

- Reality: until reruns the module, so it suits checks and idempotent tasks, not one time actions.
- Reality: without retries you get only 3 retries, about 15 seconds of waiting.
- Reality: if retries run out, the task fails and the host stops, unless you handle it.
- Reality: RETRYING lines are progress messages, not errors.

**❌ Cons**

- Myth: until is safe to add to any task, even ones that send emails or charge cards.
- Myth: until alone waits as long as needed.
- Myth: until quietly moves on when the condition never becomes true.
- Myth: a FAILED - RETRYING line means the deploy is broken.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting register | The condition fails with an undefined variable error | Register the result under the name the condition uses |
| Wrapping the condition in {{ }} | ansible-core 2.21 prints a deprecation warning, and support is due to be removed | Write a bare expression: `pg.rc == 0` |
| Relying on the default 3 retries | The task gives up after about 15 seconds | Set retries and delay from the real worst case |
| Huge retries with delay: 1 | Hammers the service and floods the log | Use 3 to 10 seconds and fewer retries |
| Waiting only for the port | Port opens before the app is ready | Poll a real health endpoint with until |
| until on a task with side effects | Each retry repeats the action | Run the action once, then poll a separate check |

---

## 10. Interview Questions on This Topic

Interviewers ask about `until` to see whether you can make deployments reliable without sleeping blindly.

| Question | What a strong answer includes |
|---|---|
| What does until do? | Reruns a task until a condition on the registered result is true or retries run out |
| What are the defaults? | 3 retries and a 5 second delay when only until is set; first run plus retries in total |
| until or pause for a service start? | until on a health check, because a pause is a guess |
| What happens when retries run out? | The task fails with the last result, and the host stops unless handled |
| How do you wait for a long running job? | async with poll: 0, then async_status with until: job is finished |

#### A weak answer and a strong one

> until is used to repeat a task. You give it retries and it keeps trying.

> until turns a task into a polling loop. I register the result, write a bare condition like health.json.status == 'UP', and size retries and delay from the worst case, for example 36 retries of 5 seconds for a 3 minute budget. It reruns the module, so I use it on checks, not on actions with side effects. On a 12 server Spring Boot rollout we replaced a 90 second pause with an until on the actuator health endpoint and cut deploy time from 18 to 9 minutes.

The strong answer covers register, the condition, the time budget and the side effect warning, then ends with a measurable result.

---

## 11. Try This Today

Everything runs on your own machine with ansible-core and Python. It takes about 15 minutes and costs nothing.

- **Install:** `python3 -m pip install --user ansible-core` or use pipx.
- **Start a slow server:** in one terminal run `sleep 20 && python3 -m http.server 8000`. It starts listening after 20 seconds.
- **Write:** a playbook with `hosts: localhost`, `connection: local` and one `ansible.builtin.uri` task on `http://127.0.0.1:8000/` with `register: web`, `until: web.status == 200`, `retries: 10` and `delay: 3`.
- **Run it:** straight after starting the server and watch the RETRYING lines stop when the server comes up. Add a debug task for `web.attempts`.
- **Break it:** stop the server and run again with `retries: 2`. Count the runs and read the final failed result.

---

## 12. Key Takeaways

- until reruns a task until a condition on its registered result is true, or until retries run out.
- The task runs at most retries + 1 times; without retries you get 3 retries and a 5 second delay.
- Size the budget from the real worst case: retries x delay should cover the slowest healthy start.
- Poll a real health signal, such as an HTTP endpoint or a command exit code, instead of a fixed pause or a bare open port.
- Use until on checks and idempotent tasks, and run one time actions separately before the wait.
- Next up is **retries**, which looks closely at the retry budget, using retries on its own for flaky tasks and knowing what is safe to retry.
