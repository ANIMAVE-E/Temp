# Prompt Variables

*Ansible › Variables*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-prompt-variables

Samar was an SRE at a payroll software company in Ahmedabad. Every Monday at 9 AM, someone on the team refreshed the staging MySQL database with last night's 2.3 GB production dump, using an Ansible playbook from the shared jump host. The command looked like this: `ansible-playbook refresh-db.yml -e target=staging_db -e mysql_root_password=...`, with the real password typed in plain text.

One Monday a new teammate pressed the up arrow to reuse an older command from the jump host's history. That older command had `target=prod_db` in it. The playbook dropped and reloaded the live payroll database. Restoring from backups and binary logs took 38 minutes, and 212 HR users at client companies could not run salaries on a pay day. During the review, the team also found the MySQL root password in the shell history of three people and visible in `ps` output to everyone logged into the jump host.

The playbook trusted whatever was on the command line. Samar rebuilt it to ask the person running it, hide the password, and refuse to continue unless the answers made sense. That is what `vars_prompt` is for.

![Map of this topic. A black header node reads Prompt Variables and points to six parts. What vars_prompt does: ask once, at play start. Prompts in CI: no terminal, no question. Every option: private, confirm and encrypt. Asking mid play: the pause module. How a prompt resolves: -e, terminal and default. Interview questions: what they really ask.](../images/ansible-prompt-variables/1796032332670-330202398.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Prompt Variables Are

> 💡 **In one line**
> 
> Prompt variables are play variables whose values Ansible asks the person running the playbook to type in, through the vars_prompt keyword, before the play's first task runs.

You list the questions under `vars_prompt` at the play level. When the play starts, Ansible asks each one in order, and each answer becomes a normal variable for the rest of that play. Nothing is stored in a file and nothing needs to be typed on the command line.

Prompts suit playbooks that a human runs by hand now and then: a database refresh, a one off user creation, a break glass fix. They are a poor fit for anything that runs unattended, and section 5 explains why.

---

## 2. Your First vars_prompt

```yaml
---
- name: Create an application user
  hosts: app_servers
  become: true
  vars_prompt:
    - name: app_user
      prompt: Name of the user to create
      private: false
      default: appsvc
  tasks:
    - name: Create the user
      ansible.builtin.user:
        name: "{{ app_user }}"
        shell: /bin/bash
        state: present
```

*create-user.yml*

```bash
ansible-playbook -i inventory/hosts.ini create-user.yml
```

Ansible shows the default in square brackets. Pressing Enter accepts it. This is what the terminal shows with ansible-core 2.21; the play name and hosts will match your own file.

```plaintext
Name of the user to create [appsvc]: payroll

PLAY [Create an application user] **********************************************

TASK [Create the user] *********************************************************
changed: [app01]
changed: [app02]
```

> **Note**
> 
> `private` defaults to true, which means input is hidden as you type. For a plain value like a user name, set `private: false` so people can see what they typed.

---

## 3. Every Option, With Hidden and Hashed Input

| Option | Default | What it does |
|---|---|---|
| name | required | The variable that receives the answer |
| prompt | input for NAME | The question shown on screen |
| private | true | Hides typed input, like a password field |
| default | none | Used when the person just presses Enter, or when there is no terminal |
| confirm | false | Asks twice and repeats until both answers match |
| encrypt | none | Hashes the answer, for example with sha512_crypt |
| salt_size | scheme default | Length of the random salt used with encrypt |
| unsafe | false | Stops Ansible from templating input that contains {{ or {% |

#### A password that is hashed before use

The `user` module expects a hashed password, never plain text. `encrypt` does the hashing for you, and `confirm` catches a typo before it locks someone out.

```yaml
---
- name: Set the deploy user's password
  hosts: app_servers
  become: true
  vars_prompt:
    - name: deploy_password
      prompt: New password for the deploy user
      private: true
      confirm: true
      encrypt: sha512_crypt
      salt_size: 16
  tasks:
    - name: Apply the hashed password
      ansible.builtin.user:
        name: deploy
        password: "{{ deploy_password }}"
```

*set-password.yml. Install the passlib Python library on the control node for encrypt, because newer Python versions no longer ship the crypt module.*

```plaintext
New password for the deploy user:
confirm New password for the deploy user:
***** VALUES ENTERED DO NOT MATCH ****
New password for the deploy user:
confirm New password for the deploy user:
```

Notice the exact wording: Ansible repeats your prompt text with `confirm` in front of it, and loops until both entries match.

#### Why unsafe matters for passwords

By default Ansible treats the answer as a template. A password such as `Pay{{2026}}!` would be evaluated as Jinja and either change or fail. Set `unsafe: true` on any prompt where people may type special characters.

---

## 4. How a Prompt Gets Its Value

![How a prompt variable gets its value. The play starts and handles only its own prompts. First check, in yellow: was the name passed with -e? If yes, there is no prompt and the -e value is used. If no, second check, also yellow: is a terminal attached, meaning stdin is a TTY? If yes, Ansible asks the person, hiding input unless private is false. If no, Ansible warns and skips the question, using the default or the text None, shown in grey. All three paths end in a black node: the value is set for this play only.](../images/ansible-prompt-variables/1796032333432-248072494.png)

*Three paths, one result: a play variable.*

- **-e skips the prompt:** if the variable is already passed as an extra var, Ansible does not ask at all. That is how one playbook serves both people and pipelines.
- **One play at a time:** each play asks its own prompts when that play starts. In a playbook with three plays, the second play's questions appear only after the first play finishes.
- **Play scope:** the answer lives only in the play that asked. A later play gets an undefined variable error unless it asks again or you copy the value with set_fact.
- **Precedence:** vars_prompt sits at level 13, just above play vars and below vars_files, role vars, set_fact and extra vars.

Prompt values are available early enough to use in the play's `hosts` line, so `hosts: "{{ target_env }}_db"` works. That is powerful and risky, which is why Samar's playbook checks the answer before doing anything.

---

## 5. Prompts in CI and Automation

A pipeline has no person and no terminal. Ansible notices that standard input is not a TTY, prints a warning and does not ask. Here is the same create-user.yml run from a GitHub Actions job with ansible-core 2.21:

```plaintext
[WARNING]: Not prompting as we are not in interactive mode

PLAY [Create an application user] **********************************************
```

> 💡 **The silent None trap**
> 
> When there is no terminal, a prompt with a default quietly takes the default. A prompt without a default does not stop the run. In ansible-core 2.21 the variable becomes the text None, so a task may happily create a user called None or log in with the password None. Always pass prompt variables with -e in automation, and add an assert that rejects empty or None values.

```bash
ansible-playbook -i inventory/hosts.ini create-user.yml -e app_user=payroll
```

*In a pipeline, pass the answer as an extra var and the prompt is skipped. Secrets should come from Ansible Vault or the CI secret store, not from plain -e text.*

AWX and Red Hat Ansible Automation Platform also run playbooks without a terminal, so vars_prompt cannot ask anyone there. The equivalent is a **survey** on the job template. Survey answers reach the playbook as extra vars, which means the prompts are skipped automatically.

---

## 6. Asking in the Middle of a Play: pause

vars_prompt only works at the play level, at the very start. When you need a human decision halfway through, for example after a canary server is updated, use the `pause` module and register its answer.

```yaml
- name: Ask before touching the remaining servers
  ansible.builtin.pause:
    prompt: "Canary looks fine? Type yes to continue"
  register: go_ahead

- name: Stop unless the operator said yes
  ansible.builtin.fail:
    msg: "Stopped by operator"
  when: go_ahead.user_input | lower != "yes"
```

```plaintext
TASK [Ask before touching the remaining servers] *******************************
[Ask before touching the remaining servers]
Canary looks fine? Type yes to continue:
```

- **Runs once:** pause asks one question for the whole batch of hosts, not once per host.
- **user_input:** the typed answer is in the registered result under user_input.
- **echo: false:** hides the typed input, like private in vars_prompt.

---

## 7. Samar's Refresh Playbook, Rebuilt

```yaml
---
- name: Refresh a non production payroll database
  hosts: "{{ target_env }}_db"
  become: true
  gather_facts: false
  vars_prompt:
    - name: target_env
      prompt: Which environment do you want to refresh (staging or qa)
      private: false
    - name: confirm_env
      prompt: Type the environment name again to confirm
      private: false
    - name: mysql_root_password
      prompt: MySQL root password for this environment
      unsafe: true
  tasks:
    - name: Stop unless the target is safe and confirmed
      ansible.builtin.assert:
        that:
          - target_env in ['staging', 'qa']
          - confirm_env == target_env
          - mysql_root_password not in ['', 'None']
        fail_msg: "Refusing to refresh {{ target_env }}"

    - name: Copy last night's dump
      ansible.builtin.copy:
        src: /backups/payroll-latest.sql.gz
        dest: /var/tmp/payroll-latest.sql.gz
        mode: "0600"

    - name: Load the dump into the payroll database
      ansible.mysql.mysql_db:
        name: payroll
        state: import
        target: /var/tmp/payroll-latest.sql.gz
        login_user: root
        login_password: "{{ mysql_root_password }}"
      no_log: true
```

*refresh-db.yml. The mysql_db module comes from the ansible.mysql collection, which replaced community.mysql, and it reads .gz dumps directly.*

1. **Ask, do not accept:** the environment comes from a prompt, so the up arrow can no longer replay a dangerous command.
2. **Type it twice:** the second prompt catches a slip of the finger.
3. **Hide the secret:** the password prompt is private, so it never reaches shell history or `ps`.
4. **Check before acting:** the assert allows only staging or qa, requires matching answers and rejects empty or None passwords.
5. **Keep logs clean:** no_log stops the password from appearing in output if a task fails.

![Samar's rebuilt refresh flow. Top row: an environment prompt, typed twice, then a password prompt with hidden input, then an assert task, highlighted yellow, that allows only staging or qa. From the assert, one path leads to a grey node: prod or a typo, the play stops and nothing is touched. The other path leads to a black node: staging confirmed, dump loaded in 9 minutes.](../images/ansible-prompt-variables/1796032334182-85945068.png)

*The prompts collect answers; the assert decides whether they are allowed.*

Two weeks later, the same new teammate ran the playbook and typed prod out of habit. The run stopped at the first task with `Refusing to refresh prod`, before any file was copied. The person laughed, ran it again with staging, and the 2.3 GB dump loaded in nine minutes. The nightly QA refresh in CI uses the same file with `-e target_env=qa` and a vault encrypted password, so no prompt ever appears there.

---

## 8. Common Myths

**✅ Pros**

- Reality: private only hides typing; use no_log and Vault to protect the value afterwards.
- Reality: without a terminal Ansible skips the question and uses the default or None.
- Reality: an -e value skips the prompt, so one playbook works for people and pipelines.
- Reality: prompts are play level only; use pause for questions mid play.

**❌ Cons**

- Myth: private: true encrypts the value everywhere it is used.
- Myth: a prompt in CI will hang the pipeline forever.
- Myth: a playbook with vars_prompt cannot run in automation.
- Myth: vars_prompt can be placed inside a role or a task file.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passwords typed with -e | They land in shell history and ps output | Prompt with private, or use Vault |
| No check on the answer | A typo or prod runs a destructive play | assert the allowed values first |
| No default and no -e in CI | Variable becomes the text None | Pass -e and reject None in an assert |
| Special characters without unsafe | Jinja evaluates the password | Set unsafe: true on secret prompts |
| Expecting the answer in the next play | Undefined variable error | Ask again or copy it with set_fact |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is vars_prompt? | Play level questions asked at play start; answers become play vars |
| How do you hide and hash input? | private (default true), confirm, encrypt with passlib |
| What happens in CI? | No TTY, warning, default or None; -e skips the prompt |
| How do you ask mid play? | pause module, register, user_input |
| How do you make a prompt safe? | assert allowed values, unsafe for secrets, no_log |

#### A weak answer and a strong one

> vars_prompt asks the user for input when the playbook runs, and you can set private to hide passwords.

> vars_prompt defines play level questions asked when the play starts, and each answer becomes a play variable at precedence level 13. Input is hidden by default; confirm asks twice and encrypt hashes it for the user module. If the same name comes in with -e the prompt is skipped, which is how the same playbook runs in CI or from an AWX survey. Without a terminal Ansible does not ask, so I always assert the answer. That check stopped a teammate from refreshing our production database.

The strong answer covers defaults, automation behaviour and a safety habit, which is what interviewers listen for.

---

## 11. Try This Today

Everything here runs against localhost with Ansible on your laptop and takes about 15 minutes.

- **Step 1:** write a play with `hosts: localhost`, `connection: local`, `gather_facts: false` and two prompts: a visible name with a default and a private secret.
- **Step 2:** print both with debug, using `{{ secret | length }}` for the secret so it is not shown.
- **Step 3:** run it again with `-e` for both names and see that no question appears.
- **Step 4:** run it with `< /dev/null` and read the warning and the values you get.
- **Step 5:** add `confirm: true` to the secret and type two different values on purpose.

---

## 12. Key Takeaways

- vars_prompt asks play level questions when the play starts, and each answer becomes a play variable.
- Input is hidden by default; confirm, encrypt and unsafe handle typos, hashing and special characters.
- An -e value skips the prompt, and without a terminal Ansible uses the default or the text None.
- Always assert prompted answers before a destructive task, and use pause for questions mid play.
- In AWX and Automation Platform, surveys replace prompts and arrive as extra vars.
- Next up is **Extra Variables (-e)**, which covers passing values on the command line, from JSON and YAML files, and why they beat every other source.
