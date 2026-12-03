# Playbook Variables

*Ansible › Variables*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-playbook-variables

Yuvan was a DevOps engineer at a travel booking company in Jaipur. The booking API ran on six production servers and two staging servers, and it was deployed with Ansible. Or rather, with three Ansible playbooks: `deploy-dev.yml`, `deploy-staging.yml` and `deploy-prod.yml`. Someone had copied the first one twice and changed the values by hand. In the production copy, the release version appeared in nine different places: the download URL, the jar path, the systemd unit, a health check and a few log lines.

On the first evening of the Diwali sale, a hotfix had to go out. Yuvan changed the version in eight places and missed the one inside the systemd unit. The new jar was downloaded, but the service kept starting the old path, which no longer matched the new config. It crashed and restarted in a loop for 25 minutes, and about 1,800 bookings failed before anyone traced it.

Nothing was wrong with Ansible. The playbook simply had no single place for a value that changed every release. That single place is a playbook variable, and this module starts there.

![Map of this topic. A black header node reads Playbook Variables and points to six parts. The vars section: strings, lists and dictionaries. Scope: play, block and task. Using them safely: quotes, dots and default. Yuvan's sale night: one version, nine copies. vars_files and vars_prompt: values outside the play. Interview questions: what they really ask.](../images/ansible-playbook-variables/1796032616122-809852246.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Playbook Variables Are

> 💡 **In one line**
> 
> Playbook variables are named values you define inside a playbook, with `vars`, `vars_files` or `vars_prompt`, and then use in tasks and templates through Jinja2 syntax like `{{ app_version }}`.

Ansible can get variables from many places: the inventory, group_vars, roles, facts, registered results and the command line. Playbook variables are the ones written in the playbook itself, right next to the tasks that use them. That makes them the easiest to find and the best home for values that belong to one deployment, like a release version or a port.

A variable name must start with a letter or underscore and can contain only letters, numbers and underscores. `app_port` works. `app-port` makes ansible-core stop with *Invalid variable name 'app-port'* before any task runs.

---

## 2. Defining Variables With vars

The `vars` keyword sits at play level, beside `hosts` and `tasks`. Values can be any YAML type.

```yaml
- name: Deploy the booking API
  hosts: booking_api
  gather_facts: false
  vars:
    app_name: booking-api
    app_version: "2026.11.7"
    app_port: 8080
    enable_metrics: true
    artifact_url: "https://artifacts.bookings.example/{{ app_name }}/{{ app_version }}.jar"
    jvm_flags:
      - "-Xms2g"
      - "-Xmx2g"
    database:
      host: db.internal
      port: 5432
  tasks:
    - name: Show what will be deployed
      ansible.builtin.debug:
        msg:
          - "{{ app_name }} {{ app_version }} on port {{ app_port }}"
          - "{{ artifact_url }}"
          - "{{ jvm_flags | join(' ') }}"
          - "DB {{ database.host }}:{{ database['port'] }}"
```

*One version string, used everywhere through `{{ app_version }}`.*

Running it against one production server gives this output with ansible-core 2.21; the host name is from this example.

```plaintext
TASK [Show what will be deployed] **********************
ok: [bk-prod-01] => {
    "msg": [
        "booking-api 2026.11.7 on port 8080",
        "https://artifacts.bookings.example/booking-api/2026.11.7.jar",
        "-Xms2g -Xmx2g",
        "DB db.internal:5432"
    ]
}
```

| YAML type | Example in vars | How you use it |
|---|---|---|
| String | app_version: "2026.11.7" | {{ app_version }} |
| Number | app_port: 8080 | {{ app_port }}, or app_port + 1 inside a condition |
| Boolean | enable_metrics: true | when: enable_metrics |
| List | jvm_flags: ["-Xms2g", "-Xmx2g"] | {{ jvm_flags[0] }} or loop: "{{ jvm_flags }}" |
| Dictionary | database: {host: db.internal, port: 5432} | {{ database.host }} or {{ database['port'] }} |

> **Note**
> 
> Quote versions like `"2026.11.7"` and `"1.10"`. Without quotes YAML may read `1.10` as the number 1.1, and your download URL quietly changes.

Notice that `artifact_url` is built from two other variables. Ansible templates variables lazily, when a task uses them, so the order inside `vars` does not matter.

---

## 3. Referencing Variables Safely

Three habits prevent most variable errors.

#### Quote a value that starts with {{

In YAML, a value starting with `{` means a dictionary. So `msg: {{ app_port }}` is not valid, and the play fails before it starts.

```plaintext
[ERROR]: YAML parsing failed: This may be an issue with missing quotes around a template block.

9         msg: {{ app_port }}
               ^ column 14

For example:

    raw: {{ some_var }}

Should be:

    raw: "{{ some_var }}"
```

*The message from ansible-core 2.21, shortened. Older versions word it differently but say the same thing.*

Write `msg: "{{ app_port }}"`. If the value only contains a variable in the middle, like `port {{ app_port }}`, quotes are not required, but quoting every templated value is a simple rule to follow.

#### Dots or brackets for dictionaries

`database.host` and `database['host']` give the same result. Use brackets when a key has a hyphen, starts with a number, or clashes with a Python method name such as `items` or `keys`.

#### Give optional values a default

```yaml
- name: Use a custom heap only if one was set
  ansible.builtin.debug:
    msg: "Heap is {{ java_heap | default('1g') }}"
```

Without `default`, an undefined variable fails the task. That is usually what you want for required values like `app_version`, so use `default` only for genuinely optional ones.

---

## 4. Keeping Values in vars_files

When the list of values grows, or the same values are needed by several playbooks, move them into separate YAML files and load them with `vars_files`.

```yaml
app_port: 8080
java_heap: 2g
public_domain: api.bookings.example
replicas: 6
```

*vars/prod.yml. vars/staging.yml has the same keys with a 512m heap, a staging domain and 2 replicas.*

```yaml
- name: Deploy the booking API
  hosts: booking_api
  gather_facts: false
  vars:
    app_version: "2026.11.7"
  vars_files:
    - vars/common.yml
    - "vars/{{ env_name }}.yml"
  tasks:
    - name: Show the target
      ansible.builtin.debug:
        msg: "{{ app_name }} {{ app_version }} for {{ public_domain }} with heap {{ java_heap }}"
```

*The second file name is itself a variable, chosen at run time.*

```bash
ansible-playbook -i inventory.ini deploy.yml -e env_name=prod
```

```plaintext
TASK [Show the target] *********************************
ok: [bk-prod-01] => {
    "msg": "booking-api 2026.11.7 for api.bookings.example with heap 2g"
}
```

A vars file is plain YAML with keys at the top level, with no `vars:` heading inside. Paths are relative to the playbook. A templated path like `vars/{{ env_name }}.yml` can use variables known when the play starts, such as extra vars, inventory variables and play vars. It cannot use registered results, because no task has run yet.

---

## 5. Asking at Run Time With vars_prompt

Sometimes a value should be typed by the person running the playbook, such as a release version during a manual hotfix.

```yaml
- name: Release with a confirmed version
  hosts: booking_api
  gather_facts: false
  vars_prompt:
    - name: app_version
      prompt: Which version should go out?
      default: "2026.11.7"
      private: false
  tasks:
    - name: Show the chosen version
      ansible.builtin.debug:
        var: app_version
```

*`private: false` shows what you type. The default is true, which hides input, useful for passwords.*

```plaintext
Which version should go out? [2026.11.7]: 2026.11.8

TASK [Show the chosen version] *************************
ok: [bk-prod-01] => {
    "app_version": "2026.11.8"
}
```

- **With -e:** if you pass `-e app_version=2026.11.8`, Ansible skips the prompt and uses that value.
- **In CI:** with no terminal, Ansible prints *Not prompting as we are not in interactive mode* and uses the default. Pipelines should pass values with -e instead.

---

## 6. Scope: Play, Block and Task

Where you define a variable decides which tasks can see it.

![Variable scope inside one playbook. A black node, deploy.yml, one playbook file, points to two plays. Play 1 in yellow holds vars and vars_files, visible to every task in play 1. Play 2 in grey cannot see play 1 vars. Under play 1 are two white nodes: block vars, visible only to tasks in that block, and task vars, visible only to that one task.](../images/ansible-playbook-variables/1796032616958-960470366.png)

*The narrower the definition, the fewer tasks can see it.*

```yaml
- name: First play
  hosts: booking_api
  gather_facts: false
  vars:
    release_tag: "2026.11.7"
  tasks:
    - name: Inside a block
      vars:
        maintenance_page: true
      block:
        - name: Show block value
          ansible.builtin.debug:
            msg: "{{ release_tag }} maintenance={{ maintenance_page }}"

    - name: Task with its own variable
      ansible.builtin.debug:
        msg: "{{ backup_dir }}"
      vars:
        backup_dir: /srv/backups/{{ release_tag }}

    - name: Outside the task
      ansible.builtin.debug:
        msg: "{{ backup_dir | default('backup_dir is not set here') }}"

- name: Second play
  hosts: booking_api
  gather_facts: false
  tasks:
    - name: Try the first play's variable
      ansible.builtin.debug:
        msg: "{{ release_tag | default('release_tag is not set here') }}"
```

```plaintext
TASK [Show block value] ********************************
ok: [bk-prod-01] => {
    "msg": "2026.11.7 maintenance=True"
}

TASK [Task with its own variable] **********************
ok: [bk-prod-01] => {
    "msg": "/srv/backups/2026.11.7"
}

TASK [Outside the task] ********************************
ok: [bk-prod-01] => {
    "msg": "backup_dir is not set here"
}

PLAY [Second play] *************************************

TASK [Try the first play's variable] *******************
ok: [bk-prod-01] => {
    "msg": "release_tag is not set here"
}
```

| Where defined | Visible to | Typical use |
|---|---|---|
| Play vars | All tasks, handlers and roles in that play | Release version, ports, paths for this deployment |
| vars_files | Same as play vars | Per environment values, shared settings |
| vars_prompt | Same as play vars | Values typed by a person at run time |
| Block vars | Tasks inside that block | Settings for one group of steps |
| Task vars | Only that task | A value one task needs, like a temporary path |
| -e extra vars | Every play in the run, and they win over all of the above | Overrides from CI or the command line |

A value that must survive into the next play belongs in the inventory, group_vars or a fact set with `set_fact`, not in play vars.

---

## 7. Yuvan's Release, Replayed Properly

After the sale night, Yuvan merged the three playbooks into one. The next hotfix went out like this.

![Release flow in two rows. First row: -e env_name=prod, picked at run time. Then a yellow node, vars_files loads common.yml and prod.yml. Then a yellow node, play vars, app_version set once. Second row: tasks render the config and the systemd unit. The black final node: 6 servers, 1 version, no missed copies.](../images/ansible-playbook-variables/1796032617713-637866807.png)

*The version lives in one place, and every task reads it from there.*

1. **Collect the differences:** list every value that changed between the three copies and move them into `vars/dev.yml`, `vars/staging.yml` and `vars/prod.yml`.
2. **Keep shared values together:** the app name, user and log folder go into `vars/common.yml`.
3. **Define the version once:** `app_version` sits in the play's `vars`, and every task, template and the systemd unit use `{{ app_version }}`.
4. **Pick the environment at run time:** `ansible-playbook deploy.yml -e env_name=prod`.
5. **Check before changing:** a debug task prints the version, domain and heap, and a first run with `--check` confirms the plan.
6. **Delete the copies:** the old per environment playbooks are removed so nobody edits the wrong one.

> 💡 **What changed**
> 
> The hotfix took one line: the version in vars. All six servers got the new jar, the new unit and the new health check URL together, in under four minutes. When a value lives in exactly one place, you cannot forget one of its copies.

---

## 8. Common Myths

**✅ Pros**

- Reality: play vars are visible only inside their play; the next play does not see them.
- Reality: Ansible templates variables when they are used, so order inside vars does not matter.
- Reality: one playbook with per environment vars files is easier to keep correct than copies.
- Reality: vars_prompt is skipped when the value comes from -e, so it works with automation too.

**❌ Cons**

- Myth: a variable defined in a playbook is global to the whole run.
- Myth: a variable must be defined above every variable that uses it.
- Myth: each environment needs its own playbook.
- Myth: vars_prompt makes a playbook impossible to run in CI.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving {{ }} unquoted at the start of a value | YAML parsing fails before the play runs | Write "{{ var }}" with quotes |
| Hyphens in variable names | Invalid variable name error | Use underscores, like app_port |
| Unquoted versions like 1.10 | YAML reads a number, giving 1.1 | Quote version strings |
| Copying a playbook per environment | Values drift and one copy gets missed | One playbook plus vars files per environment |
| Expecting play vars in the next play | The value is undefined there | Use inventory vars, group_vars or set_fact |
| Putting secrets in plain vars files | Passwords end up in Git | Encrypt them with Ansible Vault |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where can you define variables in a playbook? | vars, vars_files, vars_prompt, and block or task level vars |
| What is the scope of play vars? | All tasks in that play only, not the next play |
| Why quote "{{ var }}"? | A value starting with { is a YAML dictionary, so parsing fails |
| How do you deploy the same app to dev and prod? | One playbook, vars files per environment, chosen with -e or inventory |
| What happens to vars_prompt in a pipeline? | Skipped if the value is passed with -e; otherwise the default is used in non interactive mode |

#### A weak answer and a strong one

> Variables are defined with vars and used with double curly braces.

> Inside a playbook I define variables with vars at play level, vars_files for per environment files and vars_prompt for values a person types. Play vars are visible to every task in that play but not the next one, while block and task vars are narrower. After a release where a version was missed in one of nine places, I moved to one playbook with app_version defined once and vars/prod.yml chosen with -e env_name=prod.

The strong answer covers every playbook level source, explains scope correctly and shows why it matters with a real failure and its fix.

---

## 11. Try This Today

About 20 minutes on any machine with ansible-core installed. Use `-i localhost, -c local` so no server is needed.

- **Play vars:** write a play with a string, a number, a list and a dictionary in vars and print each with debug.
- **vars_files:** create `vars/dev.yml` and `vars/prod.yml` with different ports and load them with `vars/{{ env_name }}.yml`.
- **Switch:** run once with `-e env_name=dev` and once with `-e env_name=prod` and compare.
- **Scope:** add a second play and confirm it cannot see the first play's vars.
- **Break it:** remove the quotes from a `"{{ }}"` value and read the error message.

---

## 12. Key Takeaways

- Playbook variables are defined with vars, vars_files and vars_prompt, plus block and task vars.
- Play vars reach every task in that play only; block and task vars are narrower.
- Quote any value that starts with {{ and quote version strings.
- One playbook with per environment vars files beats copied playbooks.
- Define a value that changes every release in exactly one place.
- Next up is **Registered Variables**, which shows how to capture the result of a task and use it to decide what happens next.
