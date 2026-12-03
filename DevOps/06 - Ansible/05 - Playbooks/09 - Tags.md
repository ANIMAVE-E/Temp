# Tags

*Ansible › Playbooks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-tags

Esha was an SRE at an insurance company in Chennai. The claims processing API ran on 60 Ubuntu servers, and one playbook, `site.yml`, configured all of them. It had grown to 140 tasks over three years: packages, users, nginx, the app release, log shipping, monitoring agents. A full run took 22 minutes.

One Tuesday at 3 PM, the claims API started returning 504 errors. A new report endpoint took 45 seconds to answer, and nginx gave up after its 30 second `proxy_read_timeout`. The fix was one number in one template. But the only way to push it was the full playbook, so Esha watched 22 minutes of package checks and agent installs scroll by while about 4,000 claims piled up in the queue. Halfway through, an unrelated monitoring agent task also upgraded itself, which nobody had planned for. Esha wanted to run only the nginx part. Ansible can do exactly that with tags.

![Map of this topic. A black header node says Tags and points to six parts. What tags are, labels on tasks. Adding tags to tasks, blocks and plays. Running a slice with --tags and --skip-tags. Inheritance, import versus include. Special tags such as always, never and untagged. And interview questions, what they really ask.](../images/ansible-tags/1796032018052-693852575.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Tags Are

> 💡 **In one line**
> 
> A tag is a label you attach to tasks, blocks, plays, roles or imports, so that at run time `--tags` runs only the labelled parts and `--skip-tags` leaves them out, without editing the playbook.

Without tags, a playbook is all or nothing. With tags, the same file can serve a full server build on Monday and a 60 second config push during an incident on Tuesday. Nothing about the tasks changes. You only choose which slice to run.

A task can carry several tags, and one tag can appear on many tasks across many files. Tags are just strings. Ansible does not check them against any list, so the team agrees on names and sticks to them.

---

## 2. Adding Tags to Tasks

Here is a trimmed version of Esha's playbook with tags added. Every task gets at least one tag that says what kind of work it is, and some get a second tag for the service they touch.

```yaml
- name: Configure claims API servers
  hosts: claims_api
  become: true
  tasks:
    - name: Print the release being configured
      ansible.builtin.debug:
        msg: "claims {{ claims_version }} on {{ inventory_hostname }}"
      tags: [always]

    - name: Install base packages
      ansible.builtin.apt:
        name:
          - nginx
          - chrony
        state: present
        update_cache: true
      tags: [packages]

    - name: Render nginx site for claims
      ansible.builtin.template:
        src: templates/claims.conf.j2
        dest: /etc/nginx/sites-available/claims.conf
        mode: "0644"
      notify: Reload nginx
      tags: [config, nginx]

    - name: Unpack the claims release
      ansible.builtin.unarchive:
        src: "https://artifacts.example.internal/claims/{{ claims_version }}.tar.gz"
        dest: /opt/claims/releases
        remote_src: true
      tags: [deploy]

    - name: Clear the claims cache
      ansible.builtin.command: /opt/claims/bin/cache-clear --all
      changed_when: true
      tags: [never, reset_cache]

  handlers:
    - name: Reload nginx
      ansible.builtin.service:
        name: nginx
        state: reloaded
```

*site.yml. tags takes a single string or a list. The list form keeps things consistent when a second tag is added later.*

- **packages, config, deploy:** broad categories of work, used across the whole playbook.
- **nginx:** a service tag, so one service can be targeted wherever its tasks live.
- **always:** a special tag: this task runs whatever tags you ask for.
- **never plus reset_cache:** a special pair: this task runs only when you ask for `reset_cache` by name.

---

## 3. Running a Slice of the Playbook

Before running anything, ask Ansible what tags exist and which tasks a filter would pick. Both commands only read the playbook; nothing runs on the servers.

```bash
ansible-playbook -i inventory.ini site.yml --list-tags
ansible-playbook -i inventory.ini site.yml --list-tasks --tags nginx
```

With ansible-core 2.21 and the playbook above, the output looks like this.

```plaintext
playbook: site.yml

  play #1 (claims_api): Configure claims API servers	TAGS: []
      TASK TAGS: [always, config, deploy, never, nginx, packages, reset_cache]

playbook: site.yml

  play #1 (claims_api): Configure claims API servers	TAGS: []
    tasks:
      Print the release being configured	TAGS: [always]
      Render nginx site for claims	TAGS: [config, nginx]
```

The second listing is the dry check Esha needed. It shows exactly two tasks will run: the always task and the nginx template. Now the real commands.

```bash
ansible-playbook -i inventory.ini site.yml --tags nginx
ansible-playbook -i inventory.ini site.yml --tags "config,deploy"
ansible-playbook -i inventory.ini site.yml --skip-tags packages
ansible-playbook -i inventory.ini site.yml --tags reset_cache --limit claims-api-07
```

- **--tags nginx:** runs only tasks tagged nginx, plus always tasks.
- **--tags "config,deploy":** a comma separated list means either tag. A task needs only one match.
- **--skip-tags packages:** runs everything except tasks tagged packages.
- **--tags reset_cache:** the only way to run the never tagged cache task, here on one server.

---

## 4. Where Tags Go and How They Inherit

Tags are not only for tasks. You can put them on a play, a block, a role in the `roles` list, or an import. Tags on an outer level flow down to everything inside, but there is one big exception.

![How tags inherit, top to bottom. A black play node has tags web. It has three children in one row: a block with tags config, an import_tasks with tags deploy, and an include_tasks with tags deploy. Below the block, tasks in the block get web and config, shown in yellow. Below the import, every imported task gets web and deploy, shown in yellow. Below the include, shown in grey, included tasks need apply: tags to receive the tag.](../images/ansible-tags/1796032019500-75552131.png)

*Static imports pass tags down. Dynamic includes do not, unless you use apply.*

`import_tasks` and `import_role` are static. Ansible reads the file while parsing the playbook, so every task inside inherits the tag. `include_tasks` and `include_role` are dynamic. The tag applies to the include statement only, so with `--tags deploy` Ansible runs the include and then finds no deploy tasks inside. The fix is `apply`, plus the tag on the include itself:

```yaml
- name: Include the release tasks
  ansible.builtin.include_tasks:
    file: tasks/release.yml
    apply:
      tags: [deploy]
  tags: [deploy]
```

*The outer tags lets the include run. apply passes the tag to every task inside the file.*

> **Note**
> 
> Tags on a role in the roles list apply to every task in that role, just like an import. This is why a play like roles: [{ role: nginx, tags: [nginx] }] works so well for per service runs.

---

## 5. Special Tags and Keywords

Ansible reserves a few names. Two are written on tasks, and three are only used on the command line.

| Name | Where you use it | What it means |
|---|---|---|
| always | On a task or block | Runs whatever --tags you pass, unless you skip it with --skip-tags always |
| never | On a task or block | Never runs unless one of its other tags, or never itself, is requested |
| tagged | --tags or --skip-tags | Every task that has at least one tag |
| untagged | --tags or --skip-tags | Every task with no tags at all |
| all | --tags (the default) | Every task except never tagged ones |

![Decision a task goes through, top to bottom, when the run used --tags nginx. A yellow decision asks whether the task matches --skip-tags. If yes, it is skipped, shown in grey, because skip always wins. If no, a second yellow decision asks whether the task is tagged nginx or always. If yes, the task runs, shown in black. If no, it is not run, filtered out.](../images/ansible-tags/1796032020801-465047339.png)

*--skip-tags is checked first, so it beats both --tags and always.*

The implicit `Gathering Facts` task behaves as if tagged `always`, so facts are still collected during a tagged run. A tagged run on 60 servers still spends a few seconds there, which is fine. Use `--skip-tags always` only when you know none of the remaining tasks need facts or the always tasks.

---

## 6. Esha's Incident, Replayed Properly

A week later the team had tagged every task in `site.yml` and agreed on a short scheme: one category tag (`packages`, `config`, `deploy`, `monitoring`) and one service tag (`nginx`, `claims`, `filebeat`). When a similar timeout problem came back, this is how it went.

1. **Change the value:** `nginx_proxy_read_timeout: 90` in `group_vars/claims_api.yml`.
2. **Preview the slice:** `--list-tasks --tags nginx` showed two tasks, nothing else.
3. **Check on one server:** `--tags nginx --check --diff --limit claims-api-01` showed only the timeout line changing.
4. **Run everywhere:** `ansible-playbook -i inventory.ini site.yml --tags nginx` finished on all 60 servers in 70 seconds.
5. **Let the handler finish the job:** the template reported changed, so `Reload nginx` ran even though the handler has no tags.
6. **Run the full playbook at night:** the scheduled full run confirmed nothing else had drifted.

```plaintext
TASK [Gathering Facts] *********************************************************
ok: [claims-api-01]
...
TASK [Print the release being configured] **************************************
ok: [claims-api-01] => {
    "msg": "claims 4.12.3 on claims-api-01"
}
...
TASK [Render nginx site for claims] ********************************************
changed: [claims-api-01]
...
RUNNING HANDLER [Reload nginx] *************************************************
changed: [claims-api-01]
```

*Trimmed output from the tagged run, showing one host. Packages, deploy and cache tasks never appear.*

> 💡 **Tags filter tasks, not handlers**
> 
> A notified handler runs at the flush point even when it has no tags and the run used --tags. That is why Esha's handler did not need an nginx tag. What tags can break is the notify itself: if the template task is filtered out, nothing changes and nothing is notified.

22 minutes became 70 seconds, and the run touched only what the incident needed. No surprise agent upgrade, no package checks on 60 servers.

---

## 7. Common Myths

**✅ Pros**

- Reality: tags on include_tasks stay on the include unless you use apply.
- Reality: --skip-tags always wins, even over the always tag.
- Reality: notified handlers run during a tagged run whether or not they are tagged.
- Reality: tasks tagged never stay off until one of their tags is named.

**❌ Cons**

- Myth: a tag on any include is passed to every task inside it.
- Myth: a task tagged always can never be skipped.
- Myth: handlers need the same tag as the task that notifies them.
- Myth: running with no --tags runs every task in the playbook.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Random tag names per engineer | Nobody knows which tag runs what | Agree a short category plus service scheme |
| Tagging include_tasks only | --tags runs the include but no tasks inside | Add apply: tags or use import_tasks |
| Tagging a step but not its setup | Tagged task fails because a variable or folder is missing | Tag the setup tasks too, or use always for them |
| Running tagged slices only, for months | Untagged parts drift without anyone noticing | Schedule a regular full run |
| Dangerous tasks with normal tags | A broad --tags deploy wipes a cache by surprise | Put never on risky tasks and give them a specific tag |

---

## 9. Interview Questions on This Topic

Tag questions usually start simple and then test the import versus include detail.

| Question | What a strong answer includes |
|---|---|
| Why use tags? | Run or skip slices of a playbook without editing it |
| --tags vs --skip-tags? | Include versus exclude; skip is checked first and wins |
| What are always and never? | always runs unless skipped by name; never runs only when its tag is requested |
| Tags on import vs include? | Import passes tags down; include needs apply: tags |
| How do you check before running? | --list-tags and --list-tasks with the same filter |

#### A weak answer and a strong one

> Tags let you run some tasks. You use --tags with the tag name.

> Tags label tasks, blocks, roles or imports so I can run or skip parts of a playbook at run time. I check a filter with --list-tasks first. Static imports and roles pass tags down, but include_tasks needs apply: tags, which has caught people out. We tag by category and service, keep destructive tasks behind never, and still run the full playbook nightly so untagged parts do not drift. During an nginx incident that cut a 22 minute run to about a minute.

The strong answer covers the inheritance trap, a safety habit and a real result, which is what interviewers look for after the basics.

---

## 10. Try This Today

Everything here runs on your laptop with free tools and no servers. Install Ansible with `pipx install ansible-core` and save this as `tags-lab.yml`.

```yaml
- name: Tags lab on localhost
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: Always runs
      ansible.builtin.debug:
        msg: always
      tags: [always]

    - name: Package step
      ansible.builtin.debug:
        msg: packages
      tags: [packages]

    - name: Nginx config step
      ansible.builtin.debug:
        msg: nginx config
      tags: [config, nginx]

    - name: Untagged step
      ansible.builtin.debug:
        msg: untagged

    - name: Risky cache reset
      ansible.builtin.debug:
        msg: cache cleared
      tags: [never, reset_cache]
```

*debug tasks only print, so you can try every filter safely.*

- **List first:** run `ansible-playbook tags-lab.yml --list-tags` and `--list-tasks`.
- **Filter:** try `--tags nginx`, `--skip-tags packages` and `--tags untagged`, and predict the output before each run.
- **The special pair:** run `--tags reset_cache` and see the never task appear.
- **Skip wins:** run `--tags nginx --skip-tags always` and confirm the always task disappears.

---

## 11. Key Takeaways

- Tags label tasks, blocks, plays, roles and imports so you can run or skip slices with --tags and --skip-tags.
- Check a filter with --list-tags and --list-tasks before running it.
- Imports and roles pass tags down; include_tasks needs apply: tags.
- always runs unless skipped by name, never runs only when asked for, and --skip-tags wins over everything.
- Use a simple category plus service scheme, keep risky tasks behind never, and still run the full playbook regularly.
- Next up is **command**, which looks at running plain commands with the command module and when that is the right choice.
