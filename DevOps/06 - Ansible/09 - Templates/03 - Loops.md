# Loops

*Ansible › Templates*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-loops

Kartik was the DevOps engineer at a bus ticketing startup in Jaipur. Bookings flowed through two HAProxy load balancers into a pool of app servers, and both `haproxy.cfg` files were edited by hand. Each file had one `server` line per app server, typed out with its IP, port and weight.

On Diwali eve the team scaled from 8 to 12 app servers at 6:40 PM. Kartik added the four new lines on the first load balancer. On the second one, in a hurry, only two lines went in, and one of them had `10.20.1.21` instead of `10.20.1.12`. Half the traffic now landed on 10 healthy servers instead of 12, and those ran at 92% CPU. For 35 minutes about 2,700 bookings timed out before anyone compared the two files line by line.

The problem was never HAProxy. The problem was a list of servers kept in two places by hand. Kartik already had that list in the Ansible inventory. What was missing was a way for the config file to repeat a line for every server in it. That is exactly what a Jinja2 loop inside a template does.

![Map of this topic. A black header node reads Loops and points to six parts. The for tag, one line per item. Dicts and inventory, dictsort, groups and hostvars. The loop variable, index, first, last and length. Filters and else, skip items and handle empty lists. Kartik's HAProxy fix, one template for two load balancers. Interview questions, what they really ask.](../images/ansible-loops/1796032371832-327402945.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Template Loop Is

> 💡 **In one line**
> 
> A Jinja2 loop is a `{% for %}` block inside a template that repeats a piece of text once for every item in a list or dictionary, so one template can produce one line, five lines or fifty, depending on the data.

You met the task level `loop` keyword earlier in the course. That one repeats a whole **task**, so a module runs several times. A template loop is different. The `template` module runs once and writes one file, and the repetition happens **inside the text** of that file.

|  | Task loop (loop:) | Template loop ({% for %}) |
|---|---|---|
| What repeats | A whole task and its module call | A block of text inside one file |
| Where you write it | In the playbook YAML | In a .j2 template file |
| Output | Many module results, one per item | One rendered file |
| Item variable | item, or a name set by loop_var | Any name you choose in the for tag |
| Typical use | Create 10 users, install 5 packages | One server line per backend in a config |

Rule of thumb: if you want many *files* or many *actions*, use a task loop. If you want many *lines* in one file, use a template loop.

---

## 2. Your First Template Loop

A loop starts with `{% for name in list %}` and ends with `{% endfor %}`. Everything between the two tags is rendered once per item, with `name` holding the current item. Here is a firewall allowlist for an internal API, written as JSON.

```json
{
  "allowed_cidrs": [
{% for cidr in office_cidrs %}
    "{{ cidr }}"{{ "," if not loop.last }}
{% endfor %}
  ]
}
```

*templates/allowlist.json.j2. The comma is printed after every item except the last one.*

```yaml
office_cidrs:
  - 10.10.0.0/16
  - 172.16.40.0/24
  - 203.0.113.25/32
```

*group_vars/lb.yml*

Rendered with ansible-core 2.21, the file that lands on the server looks like this:

```plaintext
{
  "allowed_cidrs": [
    "10.10.0.0/16",
    "172.16.40.0/24",
    "203.0.113.25/32"
  ]
}
```

Notice there are no blank lines where the `{% for %}` and `{% endfor %}` tags were. The template module turns on `trim_blocks` by default, which removes the newline right after a block tag. Add a fourth CIDR to the list and the next run writes four lines, with the comma logic still correct.

---

## 3. How Ansible Renders a Loop

All of this happens on the **control node**, the machine where you run `ansible-playbook`. Ansible reads the inventory and variables for the target host, Jinja2 walks the list and renders the loop body once per item, and only the finished text is copied to the server. The managed host never sees a `{% for %}` tag.

![Top to bottom flow. Inventory and vars, such as groups app and hostvars, feed into the template on the control node, which runs for host in groups app, highlighted in yellow. Next the body is rendered once per item, producing one server line each. At the bottom in black, the finished haproxy.cfg is copied to the load balancer over SSH.](../images/ansible-loops/1796032372423-543150678.png)

*Loops are expanded on the control node. The server only receives the final file.*

Because rendering happens before anything is copied, the template module can compare the result with the file already on the server. If nothing changed, the task reports `ok` and handlers do not fire. That is what makes a loop driven config safe to run every hour.

---

## 4. The Special loop Variable

Inside every `{% for %}` block, Jinja2 gives you a helper called `loop`. It tells you where you are in the list, which is how you handle first lines, last lines, numbering and alternating values.

| Attribute | Value for the 2nd of 3 items | Common use |
|---|---|---|
| loop.index | 2 | Numbering from 1, like s1, s2, s3 |
| loop.index0 | 1 | Numbering from 0, like array positions |
| loop.first | False | Print a header only once |
| loop.last | False | Skip the trailing comma or separator |
| loop.length | 3 | Show totals such as 2/3 |
| loop.revindex | 2 | Count down to the end |
| loop.cycle('a', 'b') | b | Alternate values such as zones |

```plaintext
{% for city in cities %}
{{ loop.index }}/{{ loop.length }} {{ city }} first={{ loop.first }} last={{ loop.last }} zone={{ loop.cycle('a', 'b') }}
{% endfor %}
```

*A small test template. cities is a list of Jaipur, Indore and Surat.*

```plaintext
1/3 Jaipur first=True last=False zone=a
2/3 Indore first=False last=False zone=b
3/3 Surat first=False last=True zone=a
```

> **Note**
> 
> For a simple comma separated line you often do not need a loop at all. `{{ office_cidrs | join(', ') }}` prints the whole list in one expression. Use a loop when each item needs its own line or extra text around it.

---

## 5. Looping Over Dictionaries

Some data is naturally a dictionary: URL paths mapped to backends, kernel settings mapped to values, users mapped to roles. Jinja2 can unpack each key and value pair in the for tag itself.

```yaml
route_map:
  /payments: payments_api
  /bookings: bookings_api
  /auth: auth_api
```

*group_vars/lb.yml*

```plaintext
{% for path, backend in route_map | dictsort %}
    use_backend {{ backend }} if { path_beg {{ path }} }
{% endfor %}
```

*`dictsort` returns the pairs sorted by key. `route_map.items()` also works but keeps the order the keys were defined in.*

```plaintext
    use_backend auth_api if { path_beg /auth }
    use_backend bookings_api if { path_beg /bookings }
    use_backend payments_api if { path_beg /payments }
```

Sorting matters more than it looks. If the order of lines can change between runs, the file changes, the task reports `changed` and HAProxy reloads for no reason. Sorted input gives the same file every time.

#### Nested loops

A loop body can contain another loop. This is common when each item has its own list, such as a frontend with several ports.

```plaintext
{% for site in sites %}
frontend {{ site.name }}
{% for port in site.ports %}
    bind *:{{ port }}
{% endfor %}
{% endfor %}
```

```plaintext
frontend web
    bind *:80
    bind *:443
frontend admin
    bind *:8443
```

---

## 6. Building Config From the Inventory

This is the pattern that fixed Kartik's problem. Ansible gives every template two magic variables: `groups`, a dictionary of group name to host names, and `hostvars`, every host's variables. Loop over a group and look each host up in `hostvars`.

```plaintext
[lb]
lb01 ansible_host=10.20.0.5
lb02 ansible_host=10.20.0.6

[app]
app01 ansible_host=10.20.1.11 weight=100
app02 ansible_host=10.20.1.12 weight=100
app03 ansible_host=10.20.1.13 weight=50 drain=true
```

*inventory.ini*

```plaintext
# {{ ansible_managed }}
backend bookings_api
    balance roundrobin
    option httpchk GET /health
{% for host in groups['app'] | sort %}
    server {{ host }} {{ hostvars[host]['ansible_host'] }}:8080 check weight {{ hostvars[host]['weight'] | default(100) }}{{ ' disabled' if hostvars[host]['drain'] | default(false) | bool else '' }}
{% endfor %}
```

*templates/haproxy.cfg.j2. Each app server becomes one server line with its IP and weight. A host marked drain gets the disabled keyword.*

Rendered for `lb01`, the backend section looks like this:

```plaintext
# Ansible managed
backend bookings_api
    balance roundrobin
    option httpchk GET /health
    server app01 10.20.1.11:8080 check weight 100
    server app02 10.20.1.12:8080 check weight 100
    server app03 10.20.1.13:8080 check weight 50 disabled
```

Three details make this robust. `| sort` keeps the order stable. `| default(100)` protects against a host with no weight set. And `| bool` turns the INI string `true` into a real boolean, because values in an INI inventory line are not typed the way YAML values are.

![Two rows. First row from left to right: a new VM joins with one inventory line, groups app now lists 4 hosts, then the hostvars lookup gets the IP and weight per host, highlighted in yellow. Second row: the for loop renders 4 server lines, highlighted in yellow, then haproxy -c checks the temporary file first, and finally in black HAProxy reloads with the handler running once.](../images/ansible-loops/1796032373035-208093753.png)

*Scaling becomes an inventory change. The loop, the validation and the reload follow on their own.*

---

## 7. Filtering Items, Empty Lists and Scope

Jinja2 lets you put a condition straight into the for tag. Items that fail it are skipped and do not count towards `loop.index` or `loop.length`. An optional `{% else %}` block renders when nothing is left to loop over.

```plaintext
{% for u in upstreams if u.enabled %}
server {{ u.ip }}:{{ u.port }};
{% else %}
# no enabled upstreams, serving maintenance page
{% endfor %}
```

With two of three upstreams enabled the output is two `server` lines. With all of them disabled, the file holds only the comment line, which is much easier to debug than an empty block.

#### Variables set inside a loop do not leak out

A classic surprise: `{% set total = total + 1 %}` inside a loop changes a copy that disappears when the loop ends. Jinja2 offers `namespace()` for counters that must survive the loop.

```plaintext
{% set ns = namespace(enabled=0) %}
{% for u in upstreams %}
{% if u.enabled %}{% set ns.enabled = ns.enabled + 1 %}{% endif %}
{% endfor %}
enabled backends: {{ ns.enabled }}
```

*Prints enabled backends: 2 for the sample data. A plain set variable would still print 0.*

#### Indented tags and lstrip_blocks

If you indent a `{% for %}` tag to line it up with the config, the spaces before the tag stay in the output by default and lines end up indented twice. Either keep block tags at the start of the line, or set `lstrip_blocks: true` on the template task to strip that leading whitespace.

---

## 8. Kartik's Fix, Done Properly

After Diwali, Kartik deleted both hand edited files and rebuilt the setup in one afternoon.

1. **One source of truth:** every app server lives only in the `[app]` group of the inventory, with its IP and weight.
2. **One template:** `haproxy.cfg.j2` loops over `groups['app'] | sort`, so both load balancers get identical backend lists.
3. **Validate before writing:** the template task runs `haproxy -c -f %s` against the rendered temp file, so a broken file never replaces the live one.
4. **Reload once:** a handler reloads HAProxy only when the file actually changed.
5. **Preview every change:** run with `--check --diff` before the real run.

```yaml
---
- name: Configure HAProxy load balancers
  hosts: lb
  become: true
  tasks:
    - name: Render haproxy.cfg from the inventory
      ansible.builtin.template:
        src: haproxy.cfg.j2
        dest: /etc/haproxy/haproxy.cfg
        owner: root
        group: root
        mode: "0644"
        validate: haproxy -c -f %s
      notify: Reload haproxy

  handlers:
    - name: Reload haproxy
      ansible.builtin.service:
        name: haproxy
        state: reloaded
```

*site.yml*

For the New Year sale, a teammate added `app04` with one inventory line and ran `ansible-playbook -i inventory.ini site.yml --check --diff`. The diff for each load balancer looked like this; your temporary paths will differ.

```plaintext
--- before: /etc/haproxy/haproxy.cfg
+++ after: /home/kartik/.ansible/tmp/ansible-local-39986rm15syws/tmpvilkp5kx/haproxy.cfg.j2
@@ -5,3 +5,4 @@
     server app01 10.20.1.11:8080 check weight 100
     server app02 10.20.1.12:8080 check weight 100
     server app03 10.20.1.13:8080 check weight 50 disabled
+    server app04 10.20.1.14:8080 check weight 100
```

One added line, on both load balancers, with the right IP. That night the team went from 12 to 18 servers in under ten minutes, and the two HAProxy configs were identical to the byte. Not a single booking failed because of a missing backend.

> 💡 **What changed**
> 
> Kartik stopped editing config files and started editing data. The loop turns the inventory into config, so the inventory is the only place a server can be forgotten, and the diff shows it before it goes live.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a template loop runs inside one task and writes one file, so it is usually faster than many tasks.
- Reality: Jinja2 loops render on the control node; the server does not need Jinja2 installed.
- Reality: sorted input and stable data give the same file every run, so loops stay idempotent.
- Reality: the inline if and else blocks cover most filtering needs without extra tasks.

**❌ Cons**

- Myth: you need a task loop with lineinfile to add one line per server.
- Myth: the managed host runs the for loop when the file arrives.
- Myth: loop generated files change on every run.
- Myth: to skip some items you must build a separate filtered list first.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting {% endfor %} | The task fails with an unexpected end of template error | Write the closing tag as soon as you open the loop |
| Looping over a dict without sorting | Line order can differ, causing needless changes and reloads | Use dictsort or sort on the list |
| Trailing comma after the last JSON item | The app refuses to start with a parse error | Use loop.last or the to_nice_json filter |
| Counting with set inside the loop | The counter is still 0 after the loop | Use namespace() for values that must survive |
| Treating INI values as booleans | The string false is truthy and the host is disabled anyway | Add the bool filter |

---

## 10. Interview Questions on This Topic

Template loops usually come up right after a question about the template module or about managing load balancer configs.

| Question | What a strong answer includes |
|---|---|
| Task loop vs Jinja2 for loop? | Task loop repeats a module call; for loop repeats text inside one rendered file |
| How do you list all web servers in an nginx or HAProxy config? | Loop over groups with hostvars, sort the list, validate the file |
| How do you avoid a trailing comma? | loop.last, join, or generate JSON with a filter |
| Where does the loop run? | On the control node, before the file is copied |
| Why might a counter inside a loop stay at zero? | Loop scope; use namespace() |

#### A weak answer and a strong one

> We use for loops in templates to print lists of servers. It works like a normal for loop in Python.

> A Jinja2 for loop repeats text inside one rendered file, unlike the task loop keyword which repeats a module. For load balancers I loop over groups['app'] | sort and read each IP from hostvars, use loop.last or join for separators, and validate the file with haproxy -c before it replaces the live one. After moving to this, adding a server became one inventory line and a check diff showed exactly one new backend line on both load balancers.

The strong answer separates the two kinds of loops, names the real variables, mentions stability and validation, and ends with a concrete result.

---

## 11. Try This Today

This takes about 20 minutes on any laptop, WSL or free tier VM with ansible-core installed. It only writes into a folder you create.

- **Set up:** make a folder with an `inventory.ini` that has `localhost ansible_connection=local` under `[lb]` and three fake hosts with IPs and weights under `[app]`.
- **Write the template:** copy the `haproxy.cfg.j2` from Section 6 into a `templates` folder.
- **Render it:** run `ansible -i inventory.ini lb -m ansible.builtin.template -a "src=templates/haproxy.cfg.j2 dest=/tmp/haproxy.cfg"` and open the file.
- **Scale:** add a fourth host, then run the same command with `--check --diff` and confirm only one line is added.
- **Stretch:** add `drain=true` to one host and an inline `if` filter to the loop so drained hosts are left out completely.

---

## 12. Key Takeaways

- A template loop repeats text inside one file; the task loop keyword repeats a whole task.
- The loop helper gives index, first, last, length and cycle for numbering and separators.
- Loop over dictionaries with dictsort or items, and sort lists so the output stays stable.
- groups plus hostvars turns the inventory into config, so new servers appear with one inventory line.
- Inline if filters, the else block and namespace() cover filtering, empty lists and counters.
- Next up is **Conditions**, which shows how if, elif and else inside a template include or drop whole blocks of config per host.
