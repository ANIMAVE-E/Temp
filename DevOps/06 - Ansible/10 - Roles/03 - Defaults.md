# Defaults

*Ansible › Roles*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-defaults

Yuvan was a DevOps engineer at a direct to consumer fashion brand in Jaipur. Five services used Redis, and all five Redis servers were built by one shared Ansible role called `redis`. The role had no `defaults` folder. Its settings were scattered as inline fallbacks: the template said `{{ redis_policy | default('noeviction') }}`, a task said `{{ redis_maxmemory_policy | default('allkeys-lru') }}`, and the README told teams to set `redis_maxmemory_policy`.

The cart team followed the README and set `redis_maxmemory_policy: allkeys-lru` in `group_vars`. The template never read that name. On the first morning of the Pink City Sale, about 1.2 lakh shoppers arrived in an hour, the cart cache hit its 4 GB limit, and Redis, still on `noeviction`, started refusing writes with `OOM command not allowed when used memory > 'maxmemory'`. For 25 minutes around 2,100 checkouts failed. Every playbook run had been green. The value the team set simply never reached the server.

![Map of this topic. A black header node says Defaults and points to six parts. What defaults are, the lowest priority values. A good defaults file, prefixed, documented and lazy. Overriding a default, with group_vars, host_vars and -e. Dictionaries, replaced and not merged. argument_specs, to check and document inputs. And interview questions, what they really ask.](../images/ansible-defaults/1796032594674-434250107.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Role Defaults Are

> 💡 **In one line**
> 
> Role defaults are the variables in a role's `defaults/main.yml`: the starting value of every setting a user of the role may change, loaded automatically and placed at the lowest variable precedence so that any other source can override them.

In the role structure topic you saw that `defaults` is one of the fixed folder names. This topic is about using it well. A default answers one question: *if nobody says anything, what value should this role use?* Because defaults sit at the bottom of the precedence order, a value in `group_vars`, `host_vars`, the play or the command line always beats it.

That makes `defaults/main.yml` the public settings page of your role. A person who opens only that one file should see every knob the role offers, with a sensible value for each.

---

## 2. Why Inline Defaults Break a Shared Role

Yuvan's role was not missing default values. It had too many of them, in too many places. Here are the four places a value can live, and what each one means for the people using the role.

| Where the value lives | Can users override it? | Main risk |
|---|---|---|
| Hardcoded in a task or template | No, they must edit the role | Teams fork the role and the copies drift apart |
| Inline `\| default('x')` in each file | Only if they guess the exact name | Two files fall back to different values or names |
| `defaults/main.yml` | Yes, from any higher source | None, if names are clear and documented |
| `vars/main.yml` | Only from a few high sources | group_vars and host_vars are silently ignored |

An inline `default()` filter is fine for an optional value in a one off playbook. In a shared role it hides the real interface. Nobody can list the role's settings without reading every file, and a typo in a variable name never fails, because the filter quietly supplies its own fallback.

---

## 3. Writing a Good defaults/main.yml

Here is the defaults file Yuvan wrote when rebuilding the role. Every setting the template uses is listed once.

```yaml
redis_port: 6379
redis_bind: 127.0.0.1
redis_maxmemory_mb: "{{ (ansible_facts['memtotal_mb'] * 0.6) | int }}"
redis_maxmemory_policy: allkeys-lru
redis_save_snapshots: false
redis_requirepass: ""

redis_config_base:
  timeout: 0
  tcp-keepalive: 300
  databases: 16
redis_config_extra: {}
redis_config: "{{ redis_config_base | combine(redis_config_extra) }}"
```

*roles/redis/defaults/main.yml*

- **Prefix every name:** with the role name. `redis_port` cannot collide with an `nginx` role's port, and in a large inventory you can tell at a glance which role reads it.
- **Pick safe values:** `redis_bind: 127.0.0.1` keeps a fresh install off the network until a team opens it on purpose.
- **Defaults can be expressions:** `redis_maxmemory_mb` is 60% of the server's RAM. Ansible evaluates it lazily, at the moment a task uses it, so it works only when facts were gathered.
- **Empty is a valid default:** `redis_requirepass` is an empty string. The real password comes from Ansible Vault in `group_vars`, never from a shared role.

The template now uses plain names with no fallbacks of its own:

```plaintext
port {{ redis_port }}
bind {{ redis_bind }}
maxmemory {{ redis_maxmemory_mb }}mb
maxmemory-policy {{ redis_maxmemory_policy }}
{% for key, value in redis_config | dictsort %}
{{ key }} {{ value }}
{% endfor %}
```

*roles/redis/templates/redis.conf.j2, the part that reads the defaults.*

---

## 4. How Consumers Override a Default

A team using the role never edits the role. It sets the same variable name somewhere higher in the precedence order.

![Precedence from lowest to highest, in two rows. Row one, left to right: role defaults in defaults/main.yml, the lowest, in yellow. Then group_vars, all first and then the group. Then host_vars for one server only. Row two continues: play vars in the playbook. Then role params, set where the role is called. Then extra vars with -e, which always win, in black.](../images/ansible-defaults/1796032600256-413597106.png)

*Every source above role defaults can replace a default. This is a simplified view of the full list.*

The cart team's file after the fix sets only what differs from the role:

```yaml
redis_bind: 10.40.2.15
redis_maxmemory_mb: 6144
redis_config_extra:
  timeout: 60
```

*inventories/prod/group_vars/cart_cache.yml*

To prove which value wins before touching a server, Yuvan added a debug task at the top of the role and ran it on the controller. This is the output from ansible-core 2.21 against one cart cache server; your numbers will differ.

```bash
ansible-playbook -i inventories/prod site.yml --limit cart-cache-01 --tags redis_debug
```

```plaintext
TASK [redis : Show effective settings] *****************************************
ok: [cart-cache-01] => {
    "msg": "maxmemory=6144mb policy=allkeys-lru config={'timeout': 60, 'tcp-keepalive': 300, 'databases': 16}"
}
```

Then a one time check from the command line, which beats everything:

```bash
ansible-playbook -i inventories/prod site.yml --limit cart-cache-01 --tags redis_debug -e redis_maxmemory_policy=allkeys-lfu
```

```plaintext
ok: [cart-cache-01] => {
    "msg": "maxmemory=6144mb policy=allkeys-lfu config={'timeout': 60, 'tcp-keepalive': 300, 'databases': 16}"
}
```

> **Note**
> 
> `ansible-inventory --host cart-cache-01` shows inventory variables only. Role defaults are not part of the inventory, so they never appear there. A debug task inside the role is the honest way to see the final value.

---

## 5. Dictionaries Are Replaced, Not Merged

This trap catches almost everyone once. Suppose the role had a single dictionary default:

```yaml
redis_config:
  timeout: 0
  tcp-keepalive: 300
  databases: 16
```

A team that wants a different `timeout` writes `redis_config: {timeout: 60}` in `group_vars`. Ansible does not merge the two. The higher value replaces the whole dictionary, so the debug output becomes:

```plaintext
ok: [cart-cache-01] => {
    "msg": "config={'timeout': 60}"
}
```

`tcp-keepalive` and `databases` are gone. Redis then falls back to its own built in values, which may not be what the role intended. The fix is the pattern already in Yuvan's defaults file: keep a base dictionary and an empty extra dictionary, and combine them inside the role. Teams override only `redis_config_extra`, and the `combine` filter merges their keys on top of the base.

---

## 6. Documenting and Checking Defaults

A defaults file says what the values are. `meta/argument_specs.yml` says what they are allowed to be. Ansible checks it automatically before the role's first task.

```yaml
argument_specs:
  main:
    short_description: Install and configure Redis
    options:
      redis_port:
        type: int
        default: 6379
        description: TCP port Redis listens on.
      redis_maxmemory_policy:
        type: str
        default: allkeys-lru
        choices: [noeviction, allkeys-lru, volatile-lru, allkeys-lfu]
        description: What Redis does when maxmemory is reached.
```

*roles/redis/meta/argument_specs.yml, trimmed to two options.*

If someone passes a value outside the list, the play stops at the validation task instead of writing a bad config. On ansible-core 2.21 it looks like this:

```plaintext
TASK [redis : Validating arguments against arg spec 'main' - Install and configure Redis] ***
fatal: [cart-cache-01]: FAILED! => {"argument_errors": ["value of redis_maxmemory_policy must be one of: noeviction, allkeys-lru, volatile-lru, allkeys-lfu, got: lru"], ...}
```

The same file powers built in documentation. Anyone can read the role's settings without opening the code:

```bash
ansible-doc -t role -r roles redis
```

```plaintext
> ROLE: redis (/home/yuvan/infra/roles/redis)

ENTRY POINT: main - Install and configure Redis

Options (red indicates it is required):

   redis_maxmemory_policy  What Redis does when maxmemory is reached.
          choices: [noeviction, allkeys-lru, volatile-lru, allkeys-lfu]
          default: allkeys-lru
          type: str

   redis_port  TCP port Redis listens on.
          default: 6379
          type: int
```

> 💡 **The default key in argument_specs is documentation only**
> 
> Ansible does not set a variable from the `default` in argument_specs. If a name is missing from `defaults/main.yml`, the task fails with `'redis_maxmemory_policy' is undefined` even though argument_specs lists a default. Keep the two files in step: the real value lives in defaults, the spec describes it.

![How a default reaches the server, in two rows. Row one, left to right: load defaults from defaults/main.yml. Apply overrides, where higher sources win. argument_specs checks type and choices, in yellow. Row two continues: the template renders using one plain variable name. Finally redis.conf on the host has the value you expected, in black.](../images/ansible-defaults/1796032601571-263336452.png)

*One name, one starting value, one check, then the template.*

---

## 7. Yuvan's Sale Day, Replayed Properly

Yuvan rebuilt the role over two days and rolled it out a week before the next sale.

1. **List every setting:** `grep -rn "default(" roles/redis` found 11 inline fallbacks across 7 files.
2. **Pick one name each:** `redis_policy` and `redis_maxmemory_policy` became just `redis_maxmemory_policy`.
3. **Move values to defaults:** each setting got one line in `defaults/main.yml` and every inline filter was removed.
4. **Add argument_specs:** types and choices for the six settings teams change most.
5. **Check before rollout:** the debug task and `--check --diff` on all five Redis servers showed the exact config lines that would change.
6. **Onboard teams:** each team's `group_vars` shrank to two to four lines.

On the cart cache server, after the rollout:

```bash
redis-cli CONFIG GET maxmemory-policy
redis-cli INFO memory | grep -E 'maxmemory_human|used_memory_human'
```

```plaintext
1) "maxmemory-policy"
2) "allkeys-lru"
used_memory_human:4.21G
maxmemory_human:6.00G
```

During the next sale, memory peaked at 70% of the limit, older cart keys were evicted instead of writes failing, and not a single checkout failed because of Redis.

---

## 8. Common Myths

**✅ Pros**

- Reality: defaults are the lowest variable source, so almost anything overrides them.
- Reality: argument_specs defaults are documentation; the real value comes from defaults/main.yml.
- Reality: a dictionary in group_vars replaces the whole default dictionary.
- Reality: defaults can hold expressions that are evaluated when a task uses them.

**❌ Cons**

- Myth: a default is a value that cannot be changed without editing the role.
- Myth: a default in argument_specs is enough to define the variable.
- Myth: overriding one key of a dictionary keeps the other keys.
- Myth: defaults must be fixed literal values like 80 or true.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Inline `\| default()` in many files | Two fallbacks disagree and typos never fail | Put one value in defaults/main.yml |
| Names without a role prefix | A `port` from one role changes another | Prefix every name, like `redis_port` |
| Tunables in vars/main.yml | group_vars and host_vars are ignored | Keep anything users change in defaults |
| Overriding one key of a dictionary | The other keys disappear | Use a base and an extra dictionary with combine |
| Fact based defaults with facts off | `ansible_facts` is undefined at run time | Gather facts or use a fixed value |
| Real passwords in a shared role | Secrets end up in Git for every team | Leave it empty and set it from Vault |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where do role defaults sit in precedence? | The lowest variable source, so inventory, play vars and -e all override them |
| defaults or vars for a port number? | defaults, because users may need to change it; vars is for internal constants |
| How do you override one key of a dict default? | Dicts are replaced, so design base plus extra and merge with combine |
| Does argument_specs set a default value? | No, it documents and validates; defaults/main.yml sets the value |
| How do you find what a role lets you change? | Read defaults/main.yml or run ansible-doc -t role on its argument_specs |

#### A weak answer and a strong one

> Defaults are default values for variables in a role. You can override them if you want.

> Defaults in defaults/main.yml are the role's public settings at the lowest precedence, so group_vars, host_vars or -e can change them without touching the role. I prefix every name, keep dictionaries as base plus extra merged with combine, and add argument_specs so wrong values fail early. Last quarter we had a Redis role with inline fallbacks under two different names, and moving everything into one defaults file fixed a sale day outage.

The strong answer explains precedence, shows design habits that prevent real bugs and ends with a story the interviewer can dig into.

---

## 11. Try This Today

This runs entirely on your laptop or a free tier VM with Ansible installed, using a local connection. It takes about 20 minutes.

- **Create a role:** `ansible-galaxy role init roles/demo`, then add `demo_port: 8080` and a `demo_config_base` dictionary to `roles/demo/defaults/main.yml`.
- **Print the values:** add a debug task in `tasks/main.yml` and run the role against `localhost` with `ansible_connection=local`.
- **Override in layers:** set `demo_port` in `group_vars/all.yml`, then in `host_vars/localhost.yml`, then with `-e`, and watch which one wins each time.
- **Break a dictionary:** override one key of `demo_config_base` and see the others vanish, then fix it with an extra dictionary and `combine`.
- **Add a spec:** write `meta/argument_specs.yml` with a `choices` list, pass a bad value, and run `ansible-doc -t role -r roles demo`.

---

## 12. Key Takeaways

- Role defaults live in `defaults/main.yml` and have the lowest variable precedence, so every other source can override them.
- List every setting once, prefixed with the role name, instead of scattering inline `default()` filters.
- Dictionaries are replaced, not merged; a base plus extra dictionary with `combine` lets teams change one key safely.
- argument_specs checks and documents inputs, but the actual value must still come from defaults.
- Teams should override in group_vars or host_vars and never edit a shared role.
- Next up is **Vars**, which covers the role's `vars` folder, the high priority home for internal constants and OS specific values that users should not casually change.
