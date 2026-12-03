# Code Readability

*Ansible › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-code-readability

Aadhya joined a healthtech startup in Chennai as its second SRE. The company ran an appointment booking app for 40 clinics, and every deployment went through one Ansible file called `deploy.yml`. It had grown to 640 lines and 52 tasks over three years. The engineer who wrote most of it had left, and 31 of those tasks had no name at all.

On a Monday at 9:05 AM, the morning booking rush hit and the API started timing out. About 1,800 booking requests piled up in the queue. The fix was known: raise the API workers from 4 to 8 and restart. Aadhya ran the playbook and watched the screen fill with `TASK [shell]`, seven times in a row, with no hint of which one restarted the service. One `sed` line had quietly edited the wrong file. A ten minute change took 70 minutes.

The playbook worked. It just could not be read. This lesson is about writing Ansible that the next person, often you at 9 AM under pressure, can understand at a glance.

![Map of this topic. A black header node reads Code Readability and points to six parts. Names on everything: plays, tasks and handlers. Full module names: FQCN and YAML arguments. Modules over shell: clear intent and safe reruns. Structure that scales: handlers, roles and imports. Lint on every PR: ansible-lint profiles. Interview questions: what they really ask.](../images/ansible-code-readability/1796033108971-359172758.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Code Readability Means in Ansible

> 💡 **In one line**
> 
> Readable Ansible is code where every play and task says what it does in plain words, uses full module names and structured arguments, and prefers real modules over shell, so a teammate can predict what a run will change before pressing Enter.

Ansible is already close to plain English, which makes it easy to write unreadable code without noticing. A task that works is not automatically a task someone else understands. Readability matters most in exactly the moments when people have the least time: incidents, late night rollbacks and reviews before a big release.

Good readability is not about style for its own sake. It shows up in three places: the YAML you review, the output you watch during a run, and the lint report in your pipeline.

---

## 2. What Unreadable Ansible Looks Like

Here is a short piece in the same style as Aadhya's inherited playbook. It works, and that is the trap.

```yaml
- hosts: app
  become: yes
  tasks:
    - copy: src=app.env dest=/opt/clinic/.env mode=0640
    - shell: sed -i 's/^WORKERS=.*/WORKERS=8/' /opt/clinic/.env
    - shell: systemctl restart clinic-api
    - uri:
        url: http://localhost:8080/health
        status_code: 200
      register: r
      retries: 5
      delay: 3
      until: r.status == 200
```

*bad/deploy.yml: no names, short module names, inline key=value arguments and shell for everything.*

Now look at what a teammate sees when listing the tasks before a run. The output below is from ansible-core 2.21.

```bash
ansible-playbook -i hosts.ini deploy.yml --list-tasks
```

*`--list-tasks` prints every task name without running anything.*

```plaintext
playbook: deploy.yml

  play #1 (app): app	TAGS: []
    tasks:
      copy	TAGS: []
      shell	TAGS: []
      shell	TAGS: []
      uri	TAGS: []
```

Two tasks both called `shell`, and nothing says which one restarts production. The same unhelpful names appear in the live run output and in any CI log. The restart also happens every single time, even when nothing changed.

---

## 3. Let ansible-lint Point at the Problems

**ansible-lint** is the standard linter for Ansible content. It checks playbooks and roles against a set of rules grouped into profiles, from `min` through `basic`, `moderate`, `safety` and `shared` up to `production`. Running it on the file above gives 16 violations. A few of them, from ansible-lint run on a laptop:

```bash
ansible-lint deploy.yml
```

```plaintext
name[play]: All plays should be named.
deploy.yml:1:3

yaml[truthy]: Truthy value should be one of [false, true]
deploy.yml:2

fqcn[action-core]: Use FQCN for builtin module actions (copy).
deploy.yml:4:7 Use `ansible.builtin.copy` or `ansible.legacy.copy` instead.

no-free-form: Avoid using free-form when calling module actions. (copy)
deploy.yml:4 copy

command-instead-of-module: sed used in place of template, replace or lineinfile module
deploy.yml:5 Task/Handler: shell sed -i 's/^WORKERS=.*/WORKERS=8/' /opt/clinic/.env

no-changed-when: Commands should not change things if nothing needs doing.
deploy.yml:6 Task/Handler: shell systemctl restart clinic-api
```

Each rule maps to one readability habit. This is the reference Aadhya pinned in the team wiki.

| Rule | What it catches | Readable fix |
|---|---|---|
| name[play], name[missing] | Plays or tasks without a name | Add a short sentence starting with a capital letter |
| fqcn[action-core] | copy instead of ansible.builtin.copy | Use the fully qualified collection name |
| no-free-form | Inline key=value arguments | Write arguments as a YAML dictionary |
| yaml[truthy] | yes, no, True, on | Use only true and false |
| command-instead-of-module | sed, systemctl and similar in shell | Use template, lineinfile or systemd_service |
| no-changed-when | Commands that always report changed | Use a module, or set changed_when |
| var-naming | Unclear or unprefixed variable names | Use snake_case with a role prefix |

---

## 4. The Readable Version

Here is the same job rewritten. It passes ansible-lint with the `production` profile.

```yaml
- name: Deploy the clinic API configuration
  hosts: app
  become: true
  vars:
    clinic_api_workers: 8
    clinic_api_health_url: http://localhost:8080/health

  handlers:
    - name: Restart clinic-api
      ansible.builtin.systemd_service:
        name: clinic-api
        state: restarted

  tasks:
    - name: Render the clinic API environment file
      ansible.builtin.template:
        src: app.env.j2
        dest: /opt/clinic/.env
        owner: clinic
        group: clinic
        mode: "0640"
      notify: Restart clinic-api

    - name: Restart clinic-api now if the config changed
      ansible.builtin.meta: flush_handlers

    - name: Wait until the health check returns 200
      ansible.builtin.uri:
        url: "{{ clinic_api_health_url }}"
        status_code: 200
      register: clinic_api_health
      retries: 5
      delay: 3
      until: clinic_api_health.status == 200
```

*good/deploy.yml: the template templates/app.env.j2 holds WORKERS={{ clinic_api_workers }}.*

- **Names:** every play, task and handler reads like a line in a runbook.
- **FQCN:** `ansible.builtin.template` tells the reader exactly which module runs, even when collections define modules with similar short names.
- **No sed:** the worker count is a variable rendered by a template, so the file is always exactly what the repository says.
- **Handler:** the restart only happens when the file actually changed, and `flush_handlers` makes it happen before the health check.
- **Quoted mode:** `"0640"` is a string, so YAML cannot misread it as a decimal number.
- **Clear register name:** `clinic_api_health` instead of `r` explains itself in the `until` line.

```plaintext
playbook: deploy.yml

  play #1 (app): Deploy the clinic API configuration	TAGS: []
    tasks:
      Render the clinic API environment file	TAGS: []
      Restart clinic-api now if the config changed	TAGS: []
      Wait until the health check returns 200	TAGS: []
```

*The same --list-tasks command on the new file. Anyone can now say what the run will do.*

![Flow of the readable deploy from top to bottom. The template task renders the env file. A yellow question asks: did the file change? If yes, notify queues the Restart clinic-api handler, then flush_handlers runs the restart now. If no, the handler is skipped and there is no needless restart. Both paths end at a black node: the health check, which retries until it gets 200.](../images/ansible-code-readability/1796033110386-190844081.png)

*Handlers make the restart depend on a real change, and the names make each step obvious.*

---

## 5. Habits That Keep Playbooks Readable

Lint catches the mechanical issues. These habits cover the rest.

- **Name tasks by outcome:** "Install nginx 1.24" beats "apt". Start with a capital letter and keep it under about eight words.
- **One task, one job:** if a task name needs the word *and*, split it.
- **Keep plays short:** move long task lists into roles, or into files pulled in with `ansible.builtin.import_tasks`, so the playbook reads like a table of contents.
- **Prefer modules:** use `command` or `shell` only when no module exists, and then add `changed_when` so the output stays honest.
- **Explain the why outside the YAML:** put reasons in the task name, the role README and the commit message, where reviewers already look.
- **Consistent layout:** two space indentation, a blank line between tasks, and the same key order: name, module, then loop, when, notify, register.

#### Let the tool do the boring part

ansible-lint can rewrite some issues itself. Running `ansible-lint --fix deploy.yml` on the bad file changed `yes` to `true`, added full module names and turned the `systemctl` shell line into `ansible.builtin.command`. It still left 9 violations, because no tool can invent a good task name or decide that sed should become a template.

```plaintext
ERROR    Rule specific fix not applied for: name[missing]/task deploy.yml:4
ERROR    Rule specific fix not applied for: name[missing]/task deploy.yml:5
WARNING  Listing 9 violation(s) that are fatal

Modified 1 file.
```

> **Note**
> 
> Commit the --fix changes on their own before making logic changes. Reviewers can then skim the mechanical diff and focus on the part that needs real thought.

---

## 6. Lint on Every Pull Request

Readability decays unless something checks it every time. Aadhya added a config file and a small GitHub Actions workflow.

```yaml
profile: production
exclude_paths:
  - .github/
```

*.ansible-lint in the repository root. The profile sets which rules must pass.*

```yaml
name: ansible-lint
on:
  pull_request:
    paths:
      - "**.yml"
jobs:
  lint:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - name: Install ansible-lint
        run: pip install ansible-core ansible-lint
      - name: Run ansible-lint
        run: ansible-lint
```

*.github/workflows/ansible-lint.yml: every pull request that touches YAML runs the linter.*

```plaintext
Passed: 0 failure(s), 0 warning(s) in 1 files processed of 1 encountered. Profile 'production' was required, and it passed.
```

*What ansible-lint prints for the readable playbook.*

![Lint in the pipeline. Top row from left to right: a pull request pushes a playbook change, GitHub Actions runs ansible-lint, and a yellow node checks the production profile rules. The check leads to two outcomes in the second row: fails, where the author fixes names and FQCN, or passes, a black node where humans review the logic.](../images/ansible-code-readability/1796033109616-352752411.png)

*The linter handles style so reviewers can spend their time on logic.*

Aadhya rolled this out without blocking the whole team on day one.

1. **Measure:** run `ansible-lint` locally and note the count. The old repository had 412 violations.
2. **Auto fix:** run `ansible-lint --fix` and commit the mechanical changes alone.
3. **Start soft:** set `profile: basic` in CI so new code cannot get worse.
4. **Name the tasks:** add names to all unnamed tasks, one role per pull request.
5. **Replace shell:** swap sed and systemctl lines for template, lineinfile and systemd_service.
6. **Tighten:** move to `moderate`, then `production`, once each level passes.

> 💡 **What changed**
> 
> A month later a new intern raised the workers from 8 to 12 by editing one variable. The pull request passed lint, the reviewer read the diff in under five minutes, and during the run every line on screen said what it was doing. On two hosts where the template had already been updated, the restart simply did not run, and the recap showed changed=0 for them.

---

## 7. Common Myths

**✅ Pros**

- Reality: names show up in run output, CI logs and --list-tasks, exactly where people look under pressure.
- Reality: short module names can resolve to a different collection; FQCN removes the guesswork.
- Reality: shell hides intent and always reports changed; modules describe the end state.
- Reality: ansible-lint --fix only handles mechanical issues; humans still name and design tasks.

**❌ Cons**

- Myth: task names are decoration and only matter for beginners.
- Myth: copy and ansible.builtin.copy are always the same, so FQCN is noise.
- Myth: a shell one liner is more readable than a module with five arguments.
- Myth: once lint passes, the playbook is readable.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving tasks unnamed | Output shows shell, shell, shell | Name every task by its outcome |
| Inline key=value arguments | Long lines, hard diffs, quoting bugs | Write arguments as a YAML dictionary |
| Restarting services in a task | Restarts on every run | Use a handler with notify |
| Registering into r or out | Later conditions are cryptic | Use names like clinic_api_health |
| Unquoted file modes | 0640 can be misread as a number | Quote modes, such as "0640" |
| Turning on the strictest profile at once | Hundreds of failures, team ignores CI | Start at basic and tighten step by step |

---

## 9. Interview Questions on This Topic

Senior interviews often show a messy playbook and ask what you would change first.

| Question | What a strong answer includes |
|---|---|
| What makes an Ansible playbook readable? | Named tasks, FQCN, YAML arguments, modules over shell, short plays |
| Why use FQCN? | Removes ambiguity between collections and tells the reader the exact module |
| When is shell acceptable? | Only when no module fits, with changed_when and a clear name |
| How do you enforce style across a team? | ansible-lint with a profile in CI, tightened gradually |
| Why handlers instead of restart tasks? | Restart only on change, and the intent is visible in notify |

#### A weak answer and a strong one

> I write comments and try to keep the code clean so others can understand it.

> I make the run output read like a runbook: every play and task is named by outcome, modules use FQCN and YAML arguments, and shell only appears when no module exists. Restarts go through handlers. ansible-lint runs in CI with a profile that we raised from basic to production over a few weeks. On my last team that took an inherited deploy from 412 violations to zero, and our incident deploys got noticeably faster to follow.

The strong answer is specific, names real tools and shows a measured, gradual rollout.

---

## 10. Try This Today

Everything here is free and runs on your laptop or in WSL without touching any server.

- **Install:** `python3 -m pip install ansible-core ansible-lint` in a virtual environment.
- **Lint:** save the bad playbook from section 2 and run `ansible-lint deploy.yml`. Count the violations.
- **Fix:** run `ansible-lint --fix deploy.yml`, then fix the rest by hand using section 4 as a guide.
- **Compare:** run `ansible-playbook -i hosts.ini deploy.yml --list-tasks` before and after, with a tiny hosts.ini listing two names under [app].

---

## 11. Key Takeaways

- Name every play, task and handler by its outcome; names are what people read during a run.
- Use FQCN and YAML dictionary arguments instead of short names and key=value strings.
- Prefer real modules and handlers over shell lines and restart tasks.
- Run ansible-lint in CI and raise its profile step by step from basic to production.
- --list-tasks is a quick readability test: if the list does not explain the run, fix the names.
- Next up is **Provision EC2 (Concept)**, which starts the Ansible with AWS module by showing how Ansible creates EC2 instances using the amazon.aws collection.
