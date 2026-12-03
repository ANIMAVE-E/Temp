# Extra Variables (-e)

*Ansible › Variables*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-extra-variables-e

Vanya was the release engineer at an online grocery company in Pune. The storefront ran on 36 app servers, and the team shipped about 12 releases a week. Every release followed the same ritual: open `inventory/group_vars/prod.yml`, change `app_version`, raise a pull request, wait for a review, merge, then run the deploy playbook. Each release took about 25 minutes, and most of that was waiting for someone to approve a one line change.

One Friday evening a payment bug needed a hotfix. The pipeline checked out the repository two minutes before the version bump was merged, so it happily deployed `2.4.0` again on all 36 servers. Everyone thought the fix was live. For 40 minutes UPI payments kept failing, about 1,800 orders were stuck, and support handled more than 600 angry calls. The playbook was fine. The problem was that a value which changes on every run was living in a file that should change rarely.

The fix Vanya built that weekend used one small flag, `-e`, and it is the whole subject of this topic.

![Map of this topic. A black header node reads Extra Variables (-e) and points to six parts. What -e does: values at run time. The string trap: key=value is always text. Four ways to write it: text, JSON, YAML and @file. -e in CI: Vanya's release pipeline. Why it always wins: level 22 of 22. Interview questions: what they really ask.](../images/ansible-extra-variables-e/1796032293299-581362017.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Extra Variables Are

> 💡 **In one line**
> 
> Extra variables are values you pass to ansible-playbook on the command line with -e (or --extra-vars), and they sit at the very top of Ansible's variable precedence, so they override every other definition of the same name for that run.

You have already put variables in inventory files, `group_vars`, `host_vars`, play `vars` and roles. All of those live in files, so changing them means editing the repository. Extra variables are different. They exist only for the run you are starting, and the next run forgets them.

That makes `-e` the right home for values that genuinely change per run: the release version, the target environment, a one time switch like `skip_migrations`, or the build number from a CI job. It works with both `ansible-playbook` and the ad hoc `ansible` command.

```bash
ansible-playbook -i inventory/prod.ini deploy.yml -e app_version=2.6.1
```

*The simplest form: one name, one value, for this run only.*

---

## 2. Four Ways to Write -e

The flag accepts several formats, and the format decides what type your values end up with. You can repeat `-e` as many times as you like in one command.

| Form | Example | What you get |
|---|---|---|
| key=value | -e app_version=2.6.1 | One string variable |
| Several pairs | -e "app_version=2.6.1 env=prod" | Two string variables, split on spaces |
| Value with spaces | -e 'banner="Diwali sale live"' | One string, inner quotes keep it together |
| JSON or YAML inline | -e '{"replicas": 4, "canary": false}' | Real types: integer and boolean |
| File with @ | -e @release.yml | Every key in the file, with real types |

Here is a release file Vanya keeps in the pipeline workspace. YAML and JSON files both work after the `@`.

```yaml
app_version: "2.6.1"
replicas: 4
min_free_mb: 500
feature_flags:
  new_checkout: true
  upi_autopay: false
```

*release.yml: quote version strings so YAML never turns 2.10 into the number 2.1.*

```bash
ansible-playbook -i inventory/prod.ini deploy.yml -e @release.yml -e app_version=2.6.2
```

*Load the file, then override one key. When two -e arguments set the same name, the one further right wins.*

If the file after `@` does not exist, the run stops before any task runs with `Unable to retrieve file contents. Could not find or access` followed by the full path. That early failure is a good thing in a pipeline.

---

## 3. Why -e Always Wins

Ansible has 22 precedence levels, and extra variables are level 22, the highest. Nothing in an inventory, a play, a role or even a task can beat them. That includes `set_fact`, which beats almost everything else.

![How Ansible reads one -e argument. A black node, one -e argument read left to right, splits into three paths. Starts with @: load a YAML or JSON file. Starts with a curly brace or square bracket: parsed, types kept. Plain key=value, highlighted in yellow: every value is a string. All three paths flow into the extra vars pool, where a later -e wins per key. That pool flows into a black node: top of precedence, same value on every host.](../images/ansible-extra-variables-e/1796032294106-772322641.png)

*Every -e argument ends up in one pool that sits above all other variable sources.*

You can prove it with a tiny playbook that tries to change the value with `set_fact`.

```yaml
- name: Fact versus extra var
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: Try to change the version
      ansible.builtin.set_fact:
        app_version: "9.9.9"

    - name: Show the version
      ansible.builtin.debug:
        var: app_version
```

*fact-vs-extra.yml*

```bash
ansible-playbook fact-vs-extra.yml -e app_version=2.6.1
```

With ansible-core 2.21 the output of the last task looks like this. The `set_fact` task reports ok, but the value never changes.

```plaintext
TASK [Show the version] ********************************************************
ok: [localhost] => {
    "app_version": "2.6.1"
}
```

Two more effects follow from this. Extra variables are global, so every host in the run sees the same value, and a play with `vars_prompt` skips the prompt for any name you already passed with `-e`. That second point is how interactive playbooks become pipeline friendly without any change.

| Source | Lives in | Best for |
|---|---|---|
| Role defaults | roles/x/defaults/main.yml | Safe fallback values anyone can override |
| group_vars and host_vars | Inventory folders in Git | Settings that describe an environment |
| vars_prompt | The playbook | A human typing a value at the terminal |
| Extra vars (-e) | The command line or a passed file | Values that change on every run |

---

## 4. The String Trap

This is the single most common `-e` bug. In the plain `key=value` form, every value is a string, even if it looks like a number or a boolean. `-e min_free_mb=500` gives you the text "500", not the number 500.

Vanya's deploy playbook had a disk check: `when: ansible_facts.mounts[0].size_available // 1048576 > min_free_mb`. The playbook set `min_free_mb: 500` as a number, and that worked. Then someone added `-e min_free_mb=500` to the pipeline. On ansible-core 2.21 the task now fails like this; older versions word the error differently, but the cause is the same.

```plaintext
fatal: [app01]: FAILED! => {"msg": "Task failed: A 'when' expression failed: Error rendering expression: '>' not supported between instances of 'int' and '_AnsibleTaggedStr'"}
```

Booleans are worse. `-e canary=false` gives the string "false". Older Ansible versions treated any non empty string as true in some conditions, so the canary step ran when it should not. Since ansible-core 2.19, a condition must produce a real boolean, and the run stops instead:

```plaintext
fatal: [app01]: FAILED! => {"msg": "Task failed: A 'when' expression failed: Conditional result (True) was derived from value of type 'str' at \"<CLI option '-e'>\". Conditionals must have a boolean result."}
```

There are two clean fixes. Pass typed values with JSON, YAML or a file, or convert inside the playbook with the `int` and `bool` filters so the playbook works no matter how the value arrives.

```bash
ansible-playbook deploy.yml -e '{"min_free_mb": 500, "canary": false}'
```

*JSON keeps 500 as an integer and false as a boolean. Use single quotes outside so the shell leaves the double quotes alone.*

```yaml
- name: Stop if the disk is nearly full
  ansible.builtin.fail:
    msg: "Less than {{ min_free_mb }} MB free on /"
  when: (ansible_facts.mounts | selectattr('mount', 'equalto', '/') | first).size_available // 1048576 < (min_free_mb | int)

- name: Send canary traffic
  ansible.builtin.include_tasks: canary.yml
  when: canary | default(false) | bool
```

*Casting with int and bool makes the tasks safe for both key=value and JSON input.*

> **Note**
> 
> A quick way to check what type a value really has is `{{ my_var | type_debug }}` in a debug task. Passed as key=value it prints a string type; passed through JSON it prints int, bool, list or dict.

---

## 5. Secrets and Files With @

Never pass passwords as plain `key=value`. Anything on the command line can show up in shell history, in `ps` output on the control node while the run is going, and in CI logs. The safe pattern is a vault encrypted vars file loaded with `@`.

```bash
ansible-vault encrypt vars/prod-secrets.yml
ansible-playbook -i inventory/prod.ini deploy.yml \
  -e app_version=2.6.1 \
  -e @vars/prod-secrets.yml \
  --vault-password-file .vault_pass
```

*Ansible decrypts the file in memory. The password never appears in the command.*

One more rule from the precedence topic applies here too. A dictionary passed with `-e` replaces the whole dictionary, it does not merge. If the play has `app: {version: "2.4.0", port: 8080}` and you pass `-e '{"app": {"version": "2.6.1"}}'`, the result is only `{"version": "2.6.1"}` and `port` is gone. Pass flat names like `app_version` instead of nested dictionaries.

---

## 6. -e in a CI Pipeline

Here is the pipeline Vanya built. A Git tag like `v2.6.1` starts it, the tag name becomes the version, and secrets come from a vault file.

![Release pipeline in two rows. Top row: Git tag v2.6.1 pushed by the team, then a GitHub Actions job that reads RELEASE from the tag, then ansible-playbook with -e app_version=2.6.1, highlighted in yellow. Second row: -e @prod-secrets.yml, a vault encrypted file, highlighted in yellow, then a black final node: 36 app servers, all on 2.6.1.](../images/ansible-extra-variables-e/1796032294849-329795124.png)

*The version comes from the tag on every run, so no file edit can ever be forgotten.*

```yaml
name: deploy
on:
  push:
    tags:
      - "v*"
jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v5
      - name: Install Ansible
        run: pipx install ansible-core
      - name: Write vault password
        env:
          VAULT_PASS: ${{ secrets.ANSIBLE_VAULT_PASSWORD }}
        run: printf '%s' "$VAULT_PASS" > .vault_pass
      - name: Deploy
        env:
          RELEASE: ${{ github.ref_name }}
        run: |
          ansible-playbook -i inventory/prod.ini deploy.yml \
            -e "app_version=${RELEASE#v}" \
            -e @vars/prod-secrets.yml \
            --vault-password-file .vault_pass
```

*.github/workflows/deploy.yml (SSH key setup left out to keep it short)*

- **RELEASE through env:** the tag goes into an environment variable first instead of being pasted straight into the script, which avoids script injection from odd tag names.
- **${RELEASE#v}:** a bash expansion that strips the leading v, so `v2.6.1` becomes `2.6.1`.
- **environment: production:** lets you add required reviewers in GitHub, so the approval moves to the deploy itself instead of a version bump PR.

The playbook protects itself too. Because the version now arrives from outside, the first task checks it.

```yaml
- name: Refuse to run without a proper version
  ansible.builtin.assert:
    that:
      - app_version is defined
      - app_version is match('^[0-9]+\.[0-9]+\.[0-9]+$')
    fail_msg: "Pass the release with -e app_version=X.Y.Z"
```

*If someone runs the playbook without -e, it stops on the first task instead of deploying something random.*

---

## 7. Vanya's Release, Done Properly

1. **Remove the version from Git:** delete `app_version` from `group_vars/prod.yml` so there is exactly one source.
2. **Guard the playbook:** add the `assert` task so a missing or malformed version fails in seconds.
3. **Cast everything from outside:** use `| int` and `| bool` on any value that might arrive through `-e`.
4. **Move secrets to vault:** load them with `-e @vars/prod-secrets.yml`, never as key=value.
5. **Drive it from tags:** the workflow reads the tag and passes `-e app_version`, with an approval on the production environment.
6. **Print what ran:** a final debug task logs the version, so the CI log is the release record.

Release time dropped from about 25 minutes to 7, because nobody waits for a version bump review any more. Two weeks later another hotfix went out on a Saturday night. Vanya pushed tag `v2.6.3`, approved the job, and all 36 servers reported the new version in the CI log within 6 minutes.

> 💡 **What changed**
> 
> The playbook barely changed. What changed was where each value lives: things that describe the environment stay in Git, and the thing that changes on every run comes in through -e at the moment of the run.

---

## 8. Common Myths

**✅ Pros**

- Reality: -e 500 in key=value form is the string "500"; use JSON, a file or the int filter for numbers.
- Reality: extra vars beat even set_fact and include_vars, so a task cannot change them.
- Reality: -e works with files, so long or typed lists belong in a YAML file passed with @.
- Reality: Git still holds the defaults; -e only carries what changes per run.

**❌ Cons**

- Myth: Ansible works out types from key=value input automatically.
- Myth: a set_fact later in the play can correct a wrong -e value.
- Myth: -e is only for one or two short values.
- Myth: using -e means your configuration is no longer in version control.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passing numbers as key=value | Comparisons fail with str versus int errors | Use JSON or cast with \| int |
| Passing booleans as key=value | Conditions error out or behave wrongly | Use JSON false or \| bool in the playbook |
| Putting passwords in -e | They leak into shell history, ps and CI logs | Use a vault file with -e @file |
| Overriding a nested dictionary | Every other key in it disappears | Use flat names or pass the whole dict |
| Using -e for permanent settings | Values live only in someone's terminal | Keep them in group_vars and commit them |
| Forgetting quotes around JSON | The shell eats the double quotes | Wrap JSON in single quotes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where do extra vars sit in precedence? | The top, level 22; they beat set_fact and role vars |
| What type does -e port=8080 produce? | A string; JSON, YAML, a file or \| int gives an integer |
| How do you pass many values? | Repeat -e, use a JSON string, or -e @file.yml |
| How do you pass a secret safely? | Vault encrypted file with -e @file and a vault password file |
| How do -e and vars_prompt interact? | A name passed with -e skips its prompt |

#### A weak answer and a strong one

> Extra vars are variables you pass with -e and they have high priority.

> Extra vars come in with -e or --extra-vars and sit at the top of precedence, so nothing in inventory, roles or set_fact can override them for that run. Plain key=value gives strings, so for numbers and booleans I pass JSON or a file with @, or cast with int and bool. In our pipeline the Git tag becomes -e app_version, secrets come from a vault file with -e @, and the playbook asserts the version format before touching any server.

The second answer covers precedence, the type trap, secrets and a real pipeline. Each of those invites a follow up the candidate can handle.

---

## 11. Try This Today

You need only Python and about 20 minutes. Everything runs against localhost, so no servers or cloud account are needed.

- **Install:** `python3 -m pip install --user ansible-core` on Linux, macOS or WSL.
- **Write:** a playbook on `localhost` with `connection: local` that prints `app_version`, `replicas` and `replicas | type_debug`.
- **Compare types:** run it with `-e replicas=3`, then with `-e '{"replicas": 3}'`, and note the type each time.
- **Test precedence:** add a `set_fact` for `app_version` and confirm that `-e app_version=2.6.1` still wins.
- **Use a file:** put three values in `release.yml`, pass `-e @release.yml -e app_version=9.0.0` and see which version prints.

---

## 12. Key Takeaways

- `-e` or `--extra-vars` passes values for one run only, and they sit at the top of variable precedence.
- Plain key=value always gives strings; use JSON, YAML, `@file` or the `int` and `bool` filters for real types.
- When several `-e` arguments set the same name, the one further right wins.
- Secrets belong in a vault encrypted file passed with `-e @file`, never on the command line.
- In CI, pass the release version with `-e` and guard the playbook with an `assert` task.
- Next up is **Default Variables**, which covers the opposite end of the ladder: the weakest values that make roles work out of the box and are meant to be overridden.
