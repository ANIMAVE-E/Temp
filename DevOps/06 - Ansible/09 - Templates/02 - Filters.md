# Filters

*Ansible › Templates*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-filters

Vanya looked after the backend fleet at a quick commerce startup in Bengaluru. On the evening of a cricket final, the team expected four times the usual orders, so Vanya scaled the order service from 40 to 64 EC2 instances an hour before the match. Ansible rendered an env file for each server from one template, and the line for the Gunicorn workers was `WORKERS={{ worker_count * 2 }}`.

The 40 old servers got `WORKERS=16`. The 24 new ones, whose variables came from EC2 tags through the dynamic inventory, got `WORKERS=88`. Tags are always strings, and in Jinja2 the string `"8"` times 2 is `"88"`. Eighty eight workers on 4 GB machines meant the kernel's OOM killer started killing processes within 12 minutes. On top of that, the new hosts were missing the Redis password, and a `default('')` quietly rendered it blank. For 25 minutes, about 9% of checkouts failed while Vanya chased the cause. Both bugs had the same cure: the right filters.

![Map of this topic. A black header node reads Filters and points to six parts in a dashed box. Top row from left to right: what a filter is, the pipe transforms values, in yellow; missing values, default, omit and mandatory; everyday filters, int, bool, join and regex. Bottom row: lists and data, map, selectattr and to_nice_yaml, in yellow; filters at work, Vanya's 88 workers; interview questions, what they really ask, in grey.](../images/ansible-filters/1796032281320-101072578.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Filter Is

> 💡 **In one line**
> 
> A filter is a function you apply to a value with the pipe symbol, as in `{{ worker_count | int }}`, to convert, clean, combine or check it before Ansible uses it in a task or writes it into a template.

Filters come from three places. Jinja2 itself ships basics like `default`, `join`, `lower`, `unique` and `map`. ansible-core adds its own, such as `bool`, `mandatory`, `to_nice_yaml`, `regex_replace` and `b64encode`, under the `ansible.builtin` namespace. Collections add more, for example `ansible.utils.ipaddr` and `community.general.json_query`.

Filters run on the control node while Ansible renders the expression, just like the rest of Jinja2. To see what is available on your install, list them with `ansible-doc`.

```bash
ansible-doc -t filter -l | head -5
ansible-doc -t filter ansible.builtin.mandatory
```

*The first command lists filter plugins with a short description; the second shows full docs and examples for one filter.*

> Never trust the type of a variable you did not create. Filter it into the type you need.

---

## 2. How the Pipe Works

The value on the left of `|` becomes the first input of the filter. Extra arguments go in brackets. You can chain filters, and each one receives the output of the one before it.

![A filter chain in two rows. Top row from left to right: the input list blr-a, blr-b, blr-a, hyd-a; the unique filter, which drops the repeat; the sort filter, which puts items in alphabetical order. Bottom row: join with a comma, which turns the list into one string, leading to a black result node reading blr-a,blr-b,hyd-a.](../images/ansible-filters/1796032281930-229860544.png)

*Each filter hands its output to the next, from left to right.*

```yaml
- name: Show the allowed zones
  ansible.builtin.debug:
    msg: "{{ zones | unique | sort | join(',') }}"
```

*Read it left to right: remove duplicates, sort, then join with commas.*

```plaintext
TASK [Show the allowed zones] **************************************************
ok: [localhost] => {
    "msg": "blr-a,blr-b,hyd-a"
}
```

*Output from a local run on ansible-core 2.21 with zones set to [blr-a, blr-b, blr-a, hyd-a].*

> **Note**
> 
> A filter binds tighter than maths. `{{ worker_count | int * 2 }}` means `(worker_count | int) * 2`, which is what you want. `{{ worker_count * 2 | int }}` applies int only to the 2, so a string `"8"` still becomes `"88"`. Use brackets when in doubt.

---

## 3. Handling Missing Values

Undefined variables stop a play with an error. That is a good thing, and these filters let you decide what should happen instead.

| Filter | What it does | Use it for |
|---|---|---|
| `default(6379)` | Uses 6379 if the variable is undefined | Safe, well known defaults like ports |
| `default('ap-south-1', true)` | Also replaces empty strings and other false values | Variables that exist but are blank |
| `default(omit)` | Leaves the module option out entirely | Optional module parameters |
| `mandatory` | Fails with a clear message if undefined | Secrets and values with no safe default |

```yaml
- name: Defaults in action
  ansible.builtin.debug:
    msg:
      - "{{ redis_port | default(6379) }}"
      - "{{ blank_region | default('ap-south-1') }}"
      - "{{ blank_region | default('ap-south-1', true) }}"
```

*redis_port is not defined; blank_region is defined as an empty string.*

```plaintext
ok: [localhost] => {
    "msg": [
        6379,
        "",
        "ap-south-1"
    ]
}
```

*Local run on ansible-core 2.21. Without the second argument, an empty string counts as defined.*

```yaml
- name: Create the app directory
  ansible.builtin.file:
    path: /opt/quickcart
    state: directory
    mode: "{{ app_dir_mode | default(omit) }}"
```

*If app_dir_mode is not set, the mode option is not sent at all and the module uses its own behaviour.*

When `redis_password` is missing, `mandatory` stops the task with a message that names the variable:

```plaintext
fatal: [localhost]: FAILED! => {"msg": "Task failed: Finalization of task args for 'ansible.builtin.debug' failed: Error while resolving value for 'msg': The filter plugin 'ansible.builtin.mandatory' failed: Mandatory variable 'redis_password' not defined."}
```

---

## 4. Everyday Filters for Text, Numbers and Lists

| Filter | Example | Result |
|---|---|---|
| `int` | `{{ '8' \| int * 2 }}` | 16 |
| `bool` | `{{ 'yes' \| bool }}` | true (also for '1', 'on', 'true') |
| `trim`, `lower` | `{{ '  PROD ' \| trim \| lower }}` | prod |
| `regex_replace` | `{{ url \| regex_replace('^http:', 'https:') }}` | https://orders.internal:8080/v1 |
| `urlsplit` | `{{ url \| urlsplit('hostname') }}` | orders.internal |
| `join` | `{{ [8080, 8081] \| join(',') }}` | 8080,8081 |
| `unique`, `sort` | `{{ zones \| unique \| sort }}` | A sorted list without repeats |
| `length` | `{{ zones \| length }}` | 4 |
| `first`, `last` | `{{ ports \| first }}` | 8080 |
| `min`, `max`, `sum` | `{{ [4096, 8192] \| max }}` | 8192 |

These results come from a local run on ansible-core 2.21, where `url` was `http://orders.internal:8080/v1`. Two of them deserve a closer look. `bool` understands the many ways people write yes and no in inventories. `regex_replace` uses Python regular expressions, so the same patterns you know from Python work here.

---

## 5. Working With Lists of Dictionaries

Inventories and API responses are often lists of dictionaries. Three filters do most of the work: `selectattr` keeps items that pass a test, `rejectattr` drops them, and `map(attribute=...)` pulls out one field from each item.

```yaml
backends:
  - { name: app01, ip: 10.40.1.11, healthy: true, mem_mb: 4096 }
  - { name: app02, ip: 10.40.1.12, healthy: false, mem_mb: 4096 }
  - { name: app03, ip: 10.40.1.13, healthy: true, mem_mb: 8192 }
```

*A variable describing three backends.*

```yaml
- name: Pick healthy backends
  ansible.builtin.debug:
    msg:
      - "{{ backends | selectattr('healthy') | map(attribute='ip') | list }}"
      - "{{ backends | map(attribute='mem_mb') | sum }}"
```

*Ending with `list` makes the result a real list. Recent ansible-core converts it for you, but older versions printed a generator object, so the habit is worth keeping.*

```plaintext
ok: [localhost] => {
    "msg": [
        [
            "10.40.1.11",
            "10.40.1.13"
        ],
        16384
    ]
}
```

*Local run on ansible-core 2.21.*

In a template, the same chain writes an upstream list for only the healthy machines, with no loop logic cluttering the file.

---

## 6. Data Format Filters

| Filter | Converts | Typical use |
|---|---|---|
| `to_nice_yaml` | Variable to readable YAML | Writing an app config file from a dictionary |
| `to_json`, `to_nice_json` | Variable to JSON | Config files and API request bodies |
| `from_json`, `from_yaml` | Text to a data structure | Parsing a command's output |
| `b64encode`, `b64decode` | Text to and from base64 | Kubernetes Secret data fields |
| `password_hash('sha512')` | Plain text to a crypt hash | The password option of the user module |

```yaml
- name: Read the health endpoint
  ansible.builtin.command: curl -s http://localhost:8080/health
  register: health
  changed_when: false

- name: Fail if the database check is not ok
  ansible.builtin.assert:
    that: (health.stdout | from_json).db == 'ok'
    fail_msg: "Database check failed: {{ health.stdout }}"
```

*from_json turns the JSON text into a dictionary you can read with dot notation.*

`to_nice_yaml` sorts keys alphabetically by default. A dictionary with `redis_host` and `cache_ttl` renders as `cache_ttl: 300` first, then `redis_host: 10.40.2.20`. Pass `sort_keys=false` if order matters to a human reader.

---

## 7. Vanya's Fix

After the match, Vanya rewrote the env template so each value was filtered into exactly the shape the app expected.

```plaintext
APP_ENV={{ env_name | trim | lower }}
WORKERS={{ worker_count | int * 2 }}
CACHE_ENABLED={{ cache_enabled | bool | lower }}
REDIS_URL=redis://:{{ redis_password | mandatory }}@{{ redis_host }}:{{ redis_port | default(6379) }}/0
ALLOWED_ZONES={{ zones | unique | sort | join(',') }}
```

*`templates/app.env.j2`. `bool | lower` turns yes, Yes or True into the lowercase true the app parses.*

![Flow from top to bottom. Raw inventory values, where tags arrive as strings, feed three yellow filter nodes side by side: int, which turns the string 8 into the number 8; bool then lower, which turns yes into true; and mandatory, which stops the play if the password is missing. All three feed the rendered app.env with WORKERS=16 and a real password, which leads to a black outcome node: 64 servers healthy, no OOM and no blank secrets.](../images/ansible-filters/1796032282580-668430272.png)

*Each filter guards one assumption the template used to make silently.*

Rendering it for a new host with string tags now gives the right values. This output is from a local test render; the password is masked here.

```plaintext
APP_ENV=prod
WORKERS=16
CACHE_ENABLED=true
REDIS_URL=redis://:********@10.40.2.20:6379/0
ALLOWED_ZONES=blr-a,blr-b,hyd-a
```

1. **Find every maths or comparison** in templates and add `| int` or `| float` to inputs that come from inventory or tags.
2. **Replace `default('')` on secrets** with `mandatory`, so a missing value fails the play instead of shipping blank.
3. **Normalise booleans** with `| bool`, then format them for the app. The same filter is needed in `when`, because ansible-core 2.21 refuses a string like `"no"` as a condition.
4. **Preview** with `ansible-playbook app.yml --check --diff --limit new_hosts` before every scale up.

At the next big match, Vanya scaled to 72 servers. One host was missing its Redis password tag, and the play stopped on that host with the mandatory message before anything was deployed. The fix took two minutes, and checkout errors stayed under 0.1% all evening.

> 💡 **What changed**
> 
> The template did not get more clever. It stopped assuming. Every value that crossed from inventory into a config file now passed through a filter that forced the right type or failed loudly.

---

## 8. Common Myths

**✅ Pros**

- Reality: filters are plain functions; a dozen of them cover most daily work.
- Reality: inventory and tag values are often strings, so explicit int and bool filters prevent real bugs.
- Reality: mandatory is safer than default for secrets because it fails early and clearly.
- Reality: Jinja2, ansible-core and collections each provide filters, and ansible-doc lists them.

**❌ Cons**

- Myth: filters are an advanced feature only for complex playbooks.
- Myth: Ansible always knows the right type of every variable.
- Myth: default('') everywhere is the safest way to avoid errors.
- Myth: every filter you see online ships with ansible-core.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Maths on a string variable | "8" * 2 renders as 88 | Convert first: `worker_count \| int * 2` |
| Filter on the wrong side of an operator | `x * 2 \| int` only converts the 2 | Use brackets: `(x \| int) * 2` |
| default('') on secrets | Blank passwords ship silently | Use `mandatory` for anything without a safe default |
| Using a string flag directly in when | ansible-core 2.21 fails: conditionals must have a boolean result | Write `when: cache_enabled \| bool` |
| Using a collection filter without the collection | No filter named ... error at run time | Install it with `ansible-galaxy collection install` and use its full name |

---

## 10. Interview Questions on This Topic

Filter questions test whether you have debugged real playbooks, not just written them.

| Question | What a strong answer includes |
|---|---|
| What is a Jinja2 filter? | A function applied with the pipe to transform a value, chainable left to right |
| default versus mandatory? | default supplies a fallback; mandatory fails if undefined; use mandatory for secrets |
| What does default(omit) do? | Leaves the module option out entirely when the variable is undefined |
| How do you get IPs of only healthy hosts from a list? | selectattr to filter, then map(attribute='ip') to extract the field |
| Why might 8 * 2 render as 88? | The value is a string from inventory; convert with int first |

#### A weak answer and a strong one

> Filters change variables. For example you can use default to give a default value.

> A filter is a function applied with the pipe, and filters chain left to right. I use default for safe fallbacks like ports, default(omit) for optional module options and mandatory for secrets so a missing value fails early. Values from dynamic inventory tags are strings, so I always use int or bool before maths or comparisons. We once rendered 88 Gunicorn workers because of a string times 2, and adding int plus mandatory on the Redis password fixed that class of bug.

The strong answer shows judgement about which filter to use when, and backs it with a real failure.

---

## 11. Try This Today

About 20 minutes on your laptop with ansible-core installed. Everything runs with `debug` on localhost and changes nothing.

- **Set up:** a playbook on `localhost` with `connection: local` and `gather_facts: false`, and vars: `count: "8"`, `flag: "yes"`, a `zones` list with a duplicate and a `backends` list like the one above.
- **Compare:** `{{ count * 2 }}` with `{{ count | int * 2 }}` in a debug task.
- **Chain:** `zones | unique | sort | join(',')` and `backends | selectattr('healthy') | map(attribute='ip') | list`.
- **Fail on purpose:** print `{{ missing | mandatory }}` and read the error, then try `{{ missing | default('fallback') }}`.
- **Explore:** run `ansible-doc -t filter -l` and read the docs for two filters you have not used yet.

---

## 12. Key Takeaways

- A filter transforms a value with the pipe, and chained filters run left to right.
- Filters bind tighter than maths, so write `x | int * 2` or use brackets.
- Use default for safe fallbacks, default(omit) for optional module options and mandatory for secrets.
- int, bool, trim, lower, join, unique and regex_replace cover most template work.
- selectattr and map(attribute=...) handle lists of dictionaries; to_nice_yaml and from_json handle data formats.
- Next up is **Loops**, which shows how to repeat blocks inside templates to build upstream lists, host entries and config sections from your data.
