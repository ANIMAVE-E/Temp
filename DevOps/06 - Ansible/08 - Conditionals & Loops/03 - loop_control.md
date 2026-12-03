# loop_control

*Ansible › Conditionals & Loops*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-loop-control

Saanvi was an SRE at a logistics company in Gurugram. Six nginx edge servers hosted 48 partner portals, one for each courier and marketplace the company worked with. A single Ansible playbook managed them, looping over a list of partner dictionaries. Each dictionary had a domain, an upstream port, a list of locations and a basic auth entry. It worked, and nobody looked at the output closely.

Then three things went wrong in one month. A security review found every partner's basic auth hash sitting in three months of CI logs, because each loop line printed the whole dictionary. A new nested loop for partner locations failed on all six servers at 7 PM with `'dict object' has no attribute 'domain'`, leaving half the configs written. And a restart loop for three queue workers restarted them so fast that for about 40 seconds nothing consumed the queue, and 2,300 shipment events backed up. Every one of these was a loop that needed a little more control. Ansible has a keyword for exactly that: `loop_control`.

![Map of this topic. A black header node says loop_control and points to six parts. What loop_control is, settings for one loop. label, short and readable output. loop_var, safe nested loops. index_var and extended, where am I in the loop. pause and break_when, pace it and stop it early. And interview questions, what they really ask.](../images/ansible-loop-control/1796032235177-83320194.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What loop_control Is

> 💡 **In one line**
> 
> `loop_control` is a task level dictionary that changes how a `loop` behaves and prints: what each item is called, how it is labelled in output, whether you get its position, how long to wait between items and when to stop early.

It never replaces `loop`. It sits right next to it on the same task and only tunes it. If a task has no loop, `loop_control` does nothing useful. These are the options you will use in ansible-core today.

| Option | What it does | Typical use |
|---|---|---|
| label | Changes what is printed for each item | Show item.domain instead of a whole dictionary |
| loop_var | Renames item to a name you choose | Nested loops through include_tasks |
| index_var | Puts the 0 based position in a variable | Port numbers, ordering, first item logic |
| extended | Adds the ansible_loop variable with index, first, last, length and more | Progress like 3 of 48, previous and next items |
| extended_allitems | When false, leaves the full list out of ansible_loop | Big lists where allitems wastes memory |
| pause | Seconds to wait between items | Restarting workers one at a time |
| break_when | List of conditions checked after each item; stops the loop when true | Stop at the first failed health check |

`break_when` is the newest of these. It arrived in ansible-core 2.18, so check `ansible --version` on your control node before relying on it.

---

## 2. label: Readable Output

By default Ansible prints the full item at the end of every loop line. For a string that is fine. For a dictionary with ten fields, it buries the useful part. `label` lets you choose what is printed instead.

```yaml
- name: Configure partner portals
  hosts: edge
  become: true
  vars_files:
    - vars/partners.yml
  tasks:
    - name: Render one site file per partner
      ansible.builtin.template:
        src: templates/partner.conf.j2
        dest: "/etc/nginx/sites-available/{{ item.domain }}.conf"
        owner: root
        group: root
        mode: "0644"
      loop: "{{ partners }}"
      loop_control:
        label: "{{ item.domain }}"
      notify: Reload nginx

    - name: Write basic auth entries
      ansible.builtin.lineinfile:
        path: /etc/nginx/partners.htpasswd
        regexp: "^{{ item.auth_user }}:"
        line: "{{ item.auth_user }}:{{ item.auth_hash }}"
        create: true
        owner: root
        group: www-data
        mode: "0640"
      loop: "{{ partners }}"
      no_log: true
      notify: Reload nginx

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*portals.yml. label for the normal task, no_log for the task that touches secrets.*

On one edge server running Ubuntu 24.04, the two tasks print this; your domains will differ.

```plaintext
TASK [Render one site file per partner] ****************************************
changed: [edge-01] => (item=acme.partners.example.in)
ok: [edge-01] => (item=zenmart.partners.example.in)

TASK [Write basic auth entries] ************************************************
changed: [edge-01] => (item=(censored due to no_log))
ok: [edge-01] => (item=(censored due to no_log))
```

> **Note**
> 
> `label` only changes the display line. It is not a security feature. Run with `-v` and the full result, item included, still appears. For anything secret, use `no_log: true` on the task. As the output shows, no_log hides the item completely, even if you also set a label.

---

## 3. loop_var: Safe Nested Loops

You cannot put one loop inside another on the same task. The usual pattern is an outer task that loops over `include_tasks`, and an inner file whose task has its own loop. Both loops want to call their element `item`, and the inner one wins.

![How loop_var protects nested loops, top to bottom. The outer task runs include_tasks once per partner. A yellow decision asks whether the outer loop_var is set. If no, both loops use item, the inner item wins, Ansible warns, and item.domain is undefined, shown in grey. If yes, with loop_var set to partner, both stay visible as partner.domain and item.name, and the result is correct snippets, one file per partner location, shown in black.](../images/ansible-loop-control/1796032235939-183959020.png)

*Rename the outer loop variable and both values stay available inside the inner task.*

Saanvi's 7 PM failure came from exactly this. The inner task used `item.domain` for the file name, but inside the inner loop `item` was a location like `{name: tracking}`. Ansible also printed this warning, which is easy to miss in a long run:

```plaintext
[WARNING]: The variable 'item' is already in use.
You should set the `loop_var` value in the `loop_control` option for the task to something else to avoid variable collisions and unexpected behavior.
```

The fix is to rename the outer variable.

```yaml
- name: Partner locations
  hosts: edge
  become: true
  vars_files:
    - vars/partners.yml
  tasks:
    - name: Build locations for each partner site
      ansible.builtin.include_tasks: partner-locations.yml
      loop: "{{ partners }}"
      loop_control:
        loop_var: partner
        label: "{{ partner.domain }}"
```

*nested.yml. The outer element is now called partner.*

```yaml
- name: Render location snippets for {{ partner.domain }}
  ansible.builtin.template:
    src: templates/location.conf.j2
    dest: "/etc/nginx/snippets/{{ partner.domain }}-{{ item.name }}.conf"
    owner: root
    group: root
    mode: "0644"
  loop: "{{ partner.locations }}"
  loop_control:
    label: "{{ item.name }}"
```

*partner-locations.yml. The inner loop keeps item, and partner is still visible.*

```plaintext
TASK [Build locations for each partner site] ***********************************
included: /home/saanvi/edge/partner-locations.yml for edge-01 => (item=acme.partners.example.in)
included: /home/saanvi/edge/partner-locations.yml for edge-01 => (item=zenmart.partners.example.in)

TASK [Render location snippets for acme.partners.example.in] *******************
changed: [edge-01] => (item=tracking)
changed: [edge-01] => (item=invoices)

TASK [Render location snippets for zenmart.partners.example.in] ****************
changed: [edge-01] => (item=tracking)
```

Notice two nice side effects. The task name itself is templated with `partner.domain`, so each included copy has a clear header. And the label on the outer task keeps the `included:` lines short.

---

## 4. index_var and extended: Where Am I in the Loop?

Sometimes a task needs to know the position of the item, not just its value. `index_var` gives you a counter that starts at 0. Saanvi used it to give each queue worker its own metrics port.

```yaml
- name: Shipment workers
  hosts: workers
  become: true
  vars:
    queues:
      - orders
      - returns
      - invoices
  tasks:
    - name: Write one env file per queue
      ansible.builtin.copy:
        dest: "/etc/shipment-worker/{{ item }}.env"
        content: |
          QUEUE={{ item }}
          METRICS_PORT={{ 9100 + idx }}
        owner: root
        group: root
        mode: "0644"
      loop: "{{ queues }}"
      loop_control:
        index_var: idx
        label: "{{ item }} on port {{ 9100 + idx }}"

    - name: Restart workers one at a time
      ansible.builtin.systemd_service:
        name: "shipment-worker@{{ item }}"
        state: restarted
      loop: "{{ queues }}"
      loop_control:
        pause: 15
```

*workers.yml. orders gets port 9100, returns 9101, invoices 9102.*

```plaintext
TASK [Write one env file per queue] ********************************************
changed: [worker-01] => (item=orders on port 9100)
changed: [worker-01] => (item=returns on port 9101)
changed: [worker-01] => (item=invoices on port 9102)
```

`extended: true` goes further and adds a variable called `ansible_loop`. Its most useful fields are `index` (starts at 1), `index0`, `first`, `last`, `length`, `revindex`, `previtem` and `nextitem`. It also includes `allitems`, the whole list, which you can switch off with `extended_allitems: false` when the list is large.

#### Pick index_var or extended

- **index_var:** when all you need is a number, such as a port offset or an order.
- **extended:** when you need first or last item logic, a progress label like 3 of 48, or the previous and next item.

---

## 5. pause and break_when: Pace It, Stop It Early

The worker restart task above has `pause: 15`. Ansible waits 15 seconds after each item before starting the next. With three workers, two are always consuming while one restarts, so the queue never stalls the way it did when all three went down together.

`break_when` is the opposite tool. It takes a list of conditions, checks them after each item, and ends the loop as soon as one is true. In the condition, a registered variable refers to the result of the item that just ran.

```yaml
- name: Check regions in order
  hosts: localhost
  connection: local
  gather_facts: false
  vars:
    regions:
      - mumbai
      - hyderabad
      - delhi
  tasks:
    - name: Probe each region and stop at the first failure
      ansible.builtin.uri:
        url: "https://{{ item }}.api.example.in/healthz"
        status_code: 200
      loop: "{{ regions }}"
      register: health
      failed_when: false
      loop_control:
        extended: true
        extended_allitems: false
        label: "{{ ansible_loop.index }}/{{ ansible_loop.length }} {{ item }}"
        break_when:
          - health.status != 200
```

*health.yml. Runs on the control node and calls the health endpoints over HTTPS.*

If the Hyderabad endpoint returns a 503, the loop stops there and Delhi is never called:

```plaintext
TASK [Probe each region and stop at the first failure] *************************
ok: [localhost] => (item=1/3 mumbai)
ok: [localhost] => (item=2/3 hyderabad)
```

![The order of events for each item, in two rows. First row, left to right: set loop variables, item, idx and ansible_loop. The task runs for this item. The result is printed using label, shown in yellow. Second row: break_when is checked, and true means stop now, shown in yellow. Then pause waits the given seconds before the next item. Then the next item starts, or the loop ends, shown in black.](../images/ansible-loop-control/1796032236692-164179690.png)

*Every option hooks into one of these steps for each item.*

> 💡 **The mental model**
> 
> loop decides *what* to repeat. loop_control decides *how*: the name of each item, how it looks in the log, how it knows its position, how fast it moves and when it gives up. If a loop is correct but painful to read, slow to debug or risky to run, the answer is almost always in loop_control.

---

## 6. Common Myths

**✅ Pros**

- Reality: label only changes the printed line; no_log is what keeps secrets out of logs.
- Reality: loop_var is needed whenever an included file has its own loop, not only in huge playbooks.
- Reality: pause waits between items on each host, while hosts still run in parallel.
- Reality: index_var starts at 0, while ansible_loop.index starts at 1.

**❌ Cons**

- Myth: setting a label hides sensitive data from Ansible output.
- Myth: nested loops are rare, so loop_var can be ignored.
- Myth: pause makes Ansible wait between hosts.
- Myth: index_var and ansible_loop.index give the same number.

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using label to hide passwords | Secrets still appear with -v and in callback output | Add no_log: true to the task |
| Same item name in outer and inner loops | Warning, then wrong values or undefined attributes | Set loop_var on the outer include_tasks |
| Putting loop_control without loop | Nothing happens, the task runs once | Use it only next to loop |
| Forgetting extended: true | ansible_loop is undefined and the task fails | Enable extended before reading ansible_loop |
| Expecting pause to roll across hosts | All hosts still restart in parallel | Use serial on the play for host by host rollouts |
| Assuming break_when on old Ansible | Unsupported option error before 2.18 | Check ansible --version or use until and when |

---

## 8. Interview Questions on This Topic

loop_control questions usually follow straight after a loop question, to see whether you have run loops on real data.

| Question | What a strong answer includes |
|---|---|
| Why use loop_control label? | Readable output for dictionary items; it is display only |
| How do you handle nested loops? | include_tasks with a loop, loop_var on the outer task, item stays for the inner |
| How do you get the item's position? | index_var for a 0 based number, extended for ansible_loop fields |
| How do you slow a loop down? | pause between items; serial for pacing across hosts |
| How do you stop a loop early? | break_when in ansible-core 2.18 and later, checked after each item |
| Does label hide secrets? | No, use no_log, which censors the item completely |

#### A weak answer and a strong one

> loop_control is used to control loops. You can change the label and the variable name.

> loop_control tunes a loop without changing what it does. I use label to print item.domain instead of whole dictionaries, and no_log when an item carries secrets, because label is display only. For nested loops I set loop_var on the outer include_tasks so item stays free for the inner loop. index_var or extended give me the position, pause spaces out restarts on a host, and break_when stops a loop at the first failed check. On my last team that cut our CI logs from thousands of long lines to one short line per item.

The strong answer separates display from security, explains the nested loop problem and connects each option to a real situation.

---

## 9. Saanvi's Fixes, Step by Step

1. **Label every dictionary loop:** each partner task got `label: "{{ item.domain }}"`.
2. **Censor secrets:** the basic auth task got `no_log: true`, and the team rotated all 48 partner credentials because the old hashes had already leaked.
3. **Rename the outer loop:** the include over partners got `loop_var: partner`, which removed the warning and the undefined attribute error.
4. **Give workers stable ports:** `index_var: idx` turned the queue list into ports 9100, 9101 and 9102.
5. **Pace restarts:** `pause: 15` on the restart task kept two workers consuming at all times.
6. **Fail fast on health checks:** a region probe with `break_when` now stops the deploy at the first bad region.

The next full run printed one short line per partner, about 48 lines per task instead of walls of dictionaries, and the CI log dropped from roughly 9 MB to under 400 KB. The nested locations task wrote 112 snippet files across six servers without a warning. During the next worker deploy the queue backlog never went above 60 events. Same loops, same data, just controlled properly.

---

## 10. Try This Today

This lab runs on localhost with only the debug module, so it changes nothing on your machine. Ansible on a laptop, WSL or a free tier VM is enough.

```yaml
- name: loop_control lab
  hosts: localhost
  connection: local
  gather_facts: false
  vars:
    servers:
      - name: web-01
        ip: 10.0.1.11
        secret: not-for-logs
      - name: web-02
        ip: 10.0.1.12
        secret: not-for-logs
      - name: web-03
        ip: 10.0.1.13
        secret: not-for-logs
  tasks:
    - name: Print each server
      ansible.builtin.debug:
        msg: "{{ srv.name }} is server {{ pos + 1 }}"
      loop: "{{ servers }}"
      loop_control:
        loop_var: srv
        index_var: pos
        label: "{{ srv.name }}"
        pause: 2
```

*lab.yml. Run it with ansible-playbook lab.yml.*

- **Step 1:** run it and confirm each line shows only the server name, with two seconds between items.
- **Step 2:** remove `label` and run again. Count how long each line gets.
- **Step 3:** replace `index_var` with `extended: true` and print `ansible_loop.index` of `ansible_loop.length`.
- **Step 4:** add `no_log: true` and see that even the label disappears.

---

## 11. Key Takeaways

- `loop_control` sits next to `loop` and tunes how it runs and prints.
- `label` makes output readable but is display only; use `no_log` for secrets.
- `loop_var` on the outer `include_tasks` keeps nested loops from fighting over `item`.
- `index_var` gives a 0 based position; `extended` adds `ansible_loop` with first, last, length and more.
- `pause` spaces items on a host, and `break_when` stops the loop as soon as a condition is true.
- Next up is **with_items (Concept)**, which shows the older looping keyword you will still find in many playbooks and how it maps to loop.
