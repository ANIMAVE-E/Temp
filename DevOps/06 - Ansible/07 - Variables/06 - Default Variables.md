# Default Variables

*Ansible › Variables*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-default-variables

Kartik was the platform engineer at a B2B SaaS company in Hyderabad. Nine product teams ran their APIs behind nginx, and Kartik maintained the shared Ansible role that set it up. The role worked, but every setting lived in `roles/nginx/vars/main.yml`, including `client_max_body_size 1m`.

Then the payments team started accepting GST invoice uploads of up to 15 MB. Every upload above 1 MB failed with `413 Request Entity Too Large`. The team set `nginx_client_max_body_size: 20m` in their `group_vars`, ran the playbook, and nothing changed, because role vars beat group vars. Under deadline pressure they copied the whole role into their own repository and edited it. Within six months there were seven forks. When security asked everyone to disable TLS 1.0 and 1.1, the change took three weeks and 11 pull requests to reach all 140 servers.

The role did not need more features. It needed its settings in the right folder, and that is what default variables are about.

![Map of this topic. A black header node reads Default Variables and points to six parts. What a default is: the weakest value. The default filter: fallbacks inside a task. defaults versus vars: level 2 against level 15. argument_specs: check what callers pass. Overriding a default: Kartik's shared nginx role. Interview questions: what they really ask.](../images/ansible-default-variables/1796032451793-767968226.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Default Variables Are

> 💡 **In one line**
> 
> Default variables are fallback values, usually kept in a role's defaults/main.yml, that sit at the lowest variable precedence so any inventory, play or command line value with the same name replaces them.

A default answers one question: what should happen if nobody says otherwise? A good role works out of the box with its defaults, and anyone who needs something different overrides only that one value from their own inventory or play.

In daily work "default variables" means two related things. The first is the `defaults/` folder in a role, which is level 2 out of 22 in the precedence order, just above command line options like `-u`. The second is the `default` Jinja filter, which gives a fallback inside a single expression. You need both, and this topic covers both.

---

## 2. defaults/ Versus vars/ in a Role

A role has two folders that hold variables, and they look almost identical. The difference is precedence, and it decides whether your role is reusable.

```plaintext
roles/nginx/
  defaults/main.yml     settings callers may change
  vars/main.yml         internal constants callers should not change
  tasks/main.yml
  templates/nginx.conf.j2
  meta/argument_specs.yml
```

*A typical role layout. Ansible loads both main.yml files automatically when the role runs.*

|  | defaults/main.yml | vars/main.yml |
|---|---|---|
| Precedence level | 2, the weakest | 15, above inventory and play vars |
| Who should change it | Anyone using the role | Only the role author |
| Overridden by group_vars | Yes | No |
| Good examples | Ports, sizes, versions, feature switches | Package names per OS, internal paths |
| Typical mistake | Leaving a setting out entirely | Putting user settings here |

A simple test helps: if a different team might reasonably want a different value, it goes in `defaults/`. If changing it would break the role, it goes in `vars/`. Kartik's `client_max_body_size` was clearly the first kind sitting in the second folder.

---

## 3. Writing a Good defaults/main.yml

Here is the defaults file Kartik rewrote. Every value is safe for a typical small API, and every name starts with the role name.

```yaml
nginx_listen_port: 80
nginx_worker_connections: 1024
nginx_client_max_body_size: 1m
nginx_ssl_protocols:
  - TLSv1.2
  - TLSv1.3
nginx_access_log: /var/log/nginx/access.log
```

*roles/nginx/defaults/main.yml*

- **Prefix every name:** variables are shared across the whole play, so `port` in one role can clash with `port` in another. `nginx_listen_port` cannot.
- **Pick safe values:** a default should be secure and boring. TLS 1.2 and 1.3 only, a modest body size, standard log paths.
- **Define everything the role uses:** every variable the templates and tasks read should have a default, unless you deliberately want the caller to supply it.
- **Keep it flat:** `nginx_client_max_body_size` is easier to override than a key deep inside an `nginx` dictionary, because a dictionary override replaces the whole dictionary.

The template simply uses the names. It does not care where the value came from.

```plaintext
server {
    listen {{ nginx_listen_port }};
    client_max_body_size {{ nginx_client_max_body_size }};
    ssl_protocols {{ nginx_ssl_protocols | join(' ') }};
    access_log {{ nginx_access_log }};
}
```

*Part of roles/nginx/templates/nginx.conf.j2*

---

## 4. Overriding a Default

Because defaults are the weakest level, nearly every other place can override them. No special syntax is needed: define the same name somewhere higher and it wins.

![How a default is resolved for one host. A black node, the template asks for nginx_client_max_body_size, flows to a white node: search every higher level, group_vars, play, role params and -e. If found, a yellow node: use that value, 20m for payments. If not found, a white node: use the role default, 1m from defaults/main.yml. Both paths end in a black node: nginx.conf rendered, one result per host.](../images/ansible-default-variables/1796032452601-869520171.png)

*The default is only used when no higher level sets the same name for that host.*

```yaml
nginx_client_max_body_size: 20m
```

*inventory/group_vars/payments.yml: only the payments servers get 20m.*

```yaml
- name: Web tier for reports
  hosts: reports
  become: true
  roles:
    - role: nginx
      vars:
        nginx_worker_connections: 4096
```

*Role parameters: a value passed right where the role is called, for this play only.*

To prove what a host will get, Kartik used a small test play on localhost with the role and one play variable.

```yaml
- name: Web tier
  hosts: localhost
  connection: local
  gather_facts: false
  vars:
    nginx_client_max_body_size: 20m
  roles:
    - nginx
```

*site.yml for a quick local check. The role's only task prints the three settings.*

```bash
ansible-playbook site.yml
ansible-playbook site.yml -e nginx_listen_port=8080
```

With ansible-core 2.21 the two runs print this. The body size comes from the play, the port from the default in the first run and from `-e` in the second, and TLS stays on the default both times.

```plaintext
TASK [nginx : Show the settings this host will get] ****************************
ok: [localhost] => {
    "msg": "port=80 body=20m tls=TLSv1.2,TLSv1.3"
}

TASK [nginx : Show the settings this host will get] ****************************
ok: [localhost] => {
    "msg": "port=8080 body=20m tls=TLSv1.2,TLSv1.3"
}
```

> **Note**
> 
> group_vars/all is sometimes called inventory defaults. It sits at level 4, above role defaults, so it is a good place for company wide values like an NTP server that every role should see.

---

## 5. The default Filter

Not every fallback belongs in a role. Inside any task or template you can give a single expression its own fallback with the `default` filter, which is also written as `d`.

```yaml
- name: Undefined variable
  ansible.builtin.debug:
    msg: "timeout={{ app_timeout | default(30) }}"

- name: Empty string, plain default
  ansible.builtin.debug:
    msg: "env=[{{ app_env | default('staging') }}]"

- name: Empty string, second argument true
  ansible.builtin.debug:
    msg: "env=[{{ app_env | default('staging', true) }}]"
```

*app_timeout is never defined. app_env is set to an empty string in the play.*

```plaintext
TASK [Undefined variable] ******************************************************
ok: [localhost] => {
    "msg": "timeout=30"
}

TASK [Empty string, plain default] *********************************************
ok: [localhost] => {
    "msg": "env=[]"
}

TASK [Empty string, second argument true] **************************************
ok: [localhost] => {
    "msg": "env=[staging]"
}
```

The middle result surprises many people. A plain `default` only kicks in when the variable is *undefined*. An empty string is defined, so it stays empty. Add `true` as the second argument when empty values should also fall back.

#### default(omit)

Sometimes the right default is to not send a parameter at all, so the module uses its own default. The special value `omit` does exactly that.

```yaml
- name: Create the upload folder
  ansible.builtin.file:
    path: /srv/uploads
    state: directory
    owner: "{{ upload_owner | default(omit) }}"
    mode: "{{ upload_mode | default('0750') }}"
```

*If upload_owner is not set, the owner parameter is left out entirely.*

Without any default, an undefined variable stops the task. On ansible-core 2.21 the message reads `'app_region' is undefined`, which is often what you want for values that must be supplied.

---

## 6. Checking Inputs With argument_specs

Defaults say what happens when nobody passes a value. `meta/argument_specs.yml` says what a valid value looks like. Ansible runs this check automatically as the first task of the role.

```yaml
argument_specs:
  main:
    short_description: Install and configure nginx
    options:
      nginx_listen_port:
        type: int
        default: 80
        description: Port nginx listens on.
      nginx_client_max_body_size:
        type: str
        default: 1m
        description: Largest request body nginx accepts.
      nginx_ssl_protocols:
        type: list
        elements: str
        default: [TLSv1.2, TLSv1.3]
        description: TLS versions to allow.
```

*roles/nginx/meta/argument_specs.yml*

```bash
ansible-playbook site.yml -e nginx_listen_port=abc
```

```plaintext
TASK [nginx : Validating arguments against arg spec 'main' - Install and configure nginx] ***
fatal: [localhost]: FAILED! => {"argument_errors": ["argument 'nginx_listen_port' is of type str and we were unable to convert to int: \"'abc'\" cannot be converted to an int"], "changed": false, "msg": "Validation of arguments failed: ..."}
```

*Output shortened. The role stops before touching any server.*

> 💡 **A detail worth testing**
> 
> The default key inside argument_specs documents the default, but in ansible-core 2.21 it does not create the variable. Kartik tested this by removing nginx_listen_port from defaults/main.yml, and the template failed with 'nginx_listen_port' is undefined. Keep real values in defaults/main.yml and repeat them in the spec.

A bonus: `ansible-doc -t role -r ./roles nginx` prints the spec as readable documentation, so teams can see every setting and its default without opening the role.

---

## 7. Kartik's Role, Fixed Properly

![Before and after in two rows. Top row, before: 7 forked roles, each team its own copy, in grey. Then vars/main.yml locks body size at 1m. Then the TLS fix took 3 weeks to reach all. Second row, after: one role with settings in defaults/, in yellow. Then 9 teams override in their group_vars. Then a black final node: TLS fix live in one afternoon.](../images/ansible-default-variables/1796032453526-824046705.png)

*Moving settings from vars/ to defaults/ removed the reason to fork.*

1. **Sort the variables:** anything a team might change moves from `vars/main.yml` to `defaults/main.yml`. Only OS package names stay in `vars/`.
2. **Prefix and flatten:** every name starts with `nginx_`, with no nested dictionaries.
3. **Add argument_specs:** types and descriptions for every option, so a typo like `20 MB` for a port fails early.
4. **Move overrides to inventory:** each team's differences go into its own `group_vars` file, usually two or three lines.
5. **Retire the forks:** one team at a time switches back to the shared role, with `--check --diff` showing no unexpected changes.
6. **Change safe defaults centrally:** the TLS rule now lives in one default that nobody overrides.

The payments team's whole customisation became one line, `nginx_client_max_body_size: 20m`, and invoice uploads worked. When security later asked to remove an old cipher, Kartik changed one default, opened one pull request and rolled it to all 140 servers in an afternoon.

---

## 8. Common Myths

**✅ Pros**

- Reality: role vars/main.yml sits at level 15 and beats group_vars, so user settings there cannot be changed from inventory.
- Reality: a plain default filter ignores empty strings; add true as the second argument for those.
- Reality: the default in argument_specs only documents and validates; the value still has to be in defaults/main.yml.
- Reality: defaults are visible to the rest of the play, so prefixing names matters.

**❌ Cons**

- Myth: vars/ and defaults/ are two names for the same thing.
- Myth: default('x') replaces any empty or missing value.
- Myth: argument_specs defaults set the variables for you.
- Myth: role defaults are private to the role, so short names are fine.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| User settings in vars/main.yml | group_vars overrides are silently ignored | Put them in defaults/main.yml |
| Short names like port or user | Two roles fight over one variable | Prefix with the role name |
| Nested dictionary defaults | Overriding one key wipes the rest | Use flat variable names |
| Unsafe defaults such as TLS 1.0 | Every lazy user inherits the risk | Make the default the safe choice |
| Using default everywhere | Required values are guessed instead of supplied | Let required values fail, or mark them required |
| Expecting default to catch empty strings | Empty values reach the config file | Use default(value, true) |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| defaults/ versus vars/ in a role? | Level 2 versus 15; defaults are for callers to override, vars for internal constants |
| Why can't my group_vars override a role setting? | It is in role vars, which beat inventory; move it to defaults |
| What does default(omit) do? | Leaves the module parameter out so the module uses its own default |
| default('x') versus default('x', true)? | The second also replaces empty or false values, not only undefined ones |
| How do you validate role inputs? | meta/argument_specs.yml with types, required and choices, checked automatically |

#### A weak answer and a strong one

> Default variables are the variables in the defaults folder of a role and they have low priority.

> Role defaults live in defaults/main.yml and sit at level 2, so inventory, play vars, role parameters and -e all override them. I put anything a user may change there, prefixed with the role name, and keep only internal constants in vars/main.yml. Inside tasks I use the default filter, default(omit) to skip a parameter, and argument_specs to validate types. We once had seven forks of an nginx role because its settings sat in vars/; moving them to defaults removed every fork.

The strong answer gives the precedence numbers, the design rule, the filter details and a real story about what went wrong.

---

## 11. Try This Today

This takes about 25 minutes on any Linux, macOS or WSL machine with `ansible-core` installed. It runs only on localhost.

- **Create a role:** `ansible-galaxy role init roles/demo` builds the folder layout for you.
- **Add defaults:** put `demo_port: 80` and `demo_env: staging` in `defaults/main.yml` and a debug task that prints both.
- **Override three ways:** set `demo_port` in play vars, then as a role parameter, then with `-e`, and watch which wins.
- **Break it on purpose:** move `demo_port` to `vars/main.yml` and see the play vars override stop working.
- **Add a spec:** write `meta/argument_specs.yml` with `type: int` and run with `-e demo_port=abc`.

---

## 12. Key Takeaways

- Role defaults in `defaults/main.yml` are level 2, the weakest, so almost anything overrides them.
- Settings users may change go in `defaults/`; internal constants go in `vars/`, which is level 15.
- Prefix default names with the role name and keep them flat.
- `default(x)` covers undefined values, `default(x, true)` also covers empty ones, and `default(omit)` drops the parameter.
- `argument_specs` validates inputs and documents defaults, but the values must still live in `defaults/main.yml`.
- Next up is **when**, which opens the conditionals module and shows how to run a task only on the hosts and in the situations where it makes sense.
