# YAML Syntax

*Ansible › Playbooks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-yaml-syntax

Kartik worked on the platform team of a healthtech company in Hyderabad that produced diagnostic reports for about 140 partner labs. The report service ran on 15 Ubuntu servers and was deployed by an Ansible playbook. Every release, someone changed one line, `app_version`, opened a pull request and ran the playbook. Release 2.9 had gone out without trouble.

Release 2.10 did not. A teammate changed `app_version: 2.9` to `app_version: 2.10`, the playbook ran green on all 15 servers, and for 38 minutes about 3,200 patients received PDF reports in an old layout without the QR verification code. The servers were running release 2.1, a build from the previous year. Nobody had typed 2.1. YAML had read `2.10` as the number 2.1, and the download URL quietly pointed to the old release. Kartik spent that evening learning the YAML rules that every playbook depends on.

![Map of this topic. A black header node says YAML Syntax and points to six parts. Three building blocks, mappings, lists and scalars. Quotes and type traps, such as 2.10, NO and 644. Indentation, spaces only and never tabs. Catching errors early with yamllint and ansible-lint. Jinja and multi line strings, covering braces, pipe and fold. And interview questions, what they really ask.](../images/ansible-yaml-syntax/1796031763038-265784484.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What YAML Is

> 💡 **In one line**
> 
> YAML is a plain text data format that uses indentation, dashes and colons to describe lists, key value mappings and values, and every Ansible playbook, inventory in YAML form and variable file is a YAML document.

YAML stands for *YAML Ain't Markup Language*. It holds data, not instructions. Ansible reads your playbook with a YAML parser, turns it into Python lists and dictionaries, and only then decides what to run. So when YAML misreads something, Ansible receives the wrong data and does exactly what that wrong data says.

Ansible's parser follows YAML 1.1 rules, which matters for a few surprising type conversions you will meet in section 4. Kubernetes manifests, GitHub Actions workflows and Docker Compose files are YAML too, so these rules pay off far beyond Ansible.

---

## 2. The Three Building Blocks

All YAML is built from three things: **mappings** (key: value pairs), **lists** (items starting with a dash) and **scalars** (single values such as strings, numbers and booleans).

```yaml
---
server: reports-01
port: 8080
enabled: true
packages:
  - nginx
  - chrony
owner:
  name: kartik
  team: platform
inline_list: [nginx, chrony]
inline_map: {name: kartik, team: platform}
```

*basics.yml: scalars, a list, a nested mapping, and the same list and mapping in inline (flow) style.*

- **Mapping:** `key: value`. The space after the colon is required. `port:8080` is one string, not a key and a value.
- **List:** each item starts with `- ` (dash and space) at the same indentation.
- **Scalar:** `reports-01` is a string, `8080` an integer, `true` a boolean.
- **Flow style:** `[a, b]` and `{k: v}` mean the same as the block style. Fine for short lists, harder to read for long ones.
- **`---`:** starts a document. Optional in Ansible, but a common habit.

Comments start with `#` and run to the end of the line. They are allowed anywhere, but a `#` inside an unquoted value after a space also starts a comment, which is another reason to quote values with special characters.

---

## 3. Indentation: How a Playbook Nests

YAML has no braces. Indentation alone says what belongs to what. The rules are short:

- Use **spaces only**. A tab character is a parse error.
- Items at the same level must start in the same column.
- Any consistent number of spaces works, but 2 is the Ansible community standard.
- In a list of mappings, the keys line up with the first key after the dash, not with the dash.

![How a playbook nests, in two rows. Top row: a black node, the playbook file, is a list of plays. Each play, in yellow, is a mapping with name, hosts and tasks. The tasks key holds a list of tasks. Bottom row: each task, in yellow, is a mapping of a name plus a module. The module arguments are a mapping such as dest, mode and content. Last, in black, the values, which are scalars such as strings, numbers and booleans.](../images/ansible-yaml-syntax/1796031765840-35955957.png)

*A playbook is lists and mappings nested inside each other. Indentation is the only thing that shows the nesting.*

Here is the mistake Kartik's team made most often before the outage: one argument indented a single space less than its neighbour.

```yaml
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
       state: present
```

*state is one space left of name, so YAML no longer knows which mapping it belongs to.*

With ansible-core 2.21, `ansible-playbook --syntax-check` stops with this (the path is shortened here):

```plaintext
[ERROR]: YAML parsing failed: While parsing a block mapping did not find expected key.
Origin: /home/kartik/infra/deploy.yml:8:8

6       ansible.builtin.apt:
7         name: nginx
8        state: present
         ^ column 8
```

The line and column point at the spot where the parser got confused. With a tab instead of spaces, the message reads `Tabs are usually invalid in YAML.` Set your editor to insert spaces and show whitespace, and both errors mostly disappear.

---

## 4. Quotes and Type Traps

Unquoted scalars are guessed. Usually the guess is right. Sometimes it is a production incident. These results come from the same YAML 1.1 parser Ansible uses:

| You write | YAML reads it as | Why it hurts | Write this instead |
|---|---|---|---|
| app_version: 2.10 | the float 2.1 | Wrong release downloaded, as Kartik saw | app_version: "2.10" |
| country: NO | the boolean false | Norway's code becomes false | country: "NO" |
| enabled: yes / on | the boolean true | Fine in Ansible, but linters flag it | enabled: true |
| mode: 644 | the decimal 644 | Odd permissions (octal 01204) | mode: "0644" |
| mode: 0644 | the octal 0644 (decimal 420) | Works, but easy to break by deleting the 0 | mode: "0644" |
| ports: 22:22 | the number 1342 (base 60) | A port mapping becomes nonsense | ports: "22:22" |
| msg: Error: disk full | a parse error | Colon and space inside a value | msg: "Error: disk full" |

The rule of thumb is simple: **quote anything that looks like a number but is not one**, such as versions, file modes, phone numbers, PIN codes and port pairs. Double quotes allow escapes like `\n`. Single quotes keep text exactly as written, and you write two single quotes to include one.

> **Note**
> 
> Plain `true` and `false` are the only booleans you need. They are what yamllint and ansible-lint expect, and they mean the same thing in every YAML version.

---

## 5. Jinja Braces and Multi Line Strings

Ansible variables use Jinja2: `{{ app_version }}`. In YAML, a value that *starts* with `{` looks like an inline mapping, so it must be quoted.

```yaml
      ansible.builtin.debug:
        msg: {{ app_version }}
```

*Wrong: the value starts with a brace and is not quoted.*

```plaintext
[ERROR]: YAML parsing failed: This may be an issue with missing quotes around a template block.
Origin: /home/kartik/infra/deploy.yml:9:14
```

Quote the whole value: `msg: "{{ app_version }}"`. If the braces come later in the value, as in `dest: /opt/reports/{{ app_version }}`, it parses, but quoting every templated value is a safer habit.

#### The literal | and folded > styles

Here is the corrected deploy playbook, which uses both styles for long text:

```yaml
---
- name: Deploy the lab reports service
  hosts: reports
  become: true

  vars:
    app_version: "2.10"
    app_port: 8080
    country_code: "NO"
    release_url: "https://repo.example.in/{{ app_version }}/reports.tar.gz"

  tasks:
    - name: Download the release
      ansible.builtin.get_url:
        url: "{{ release_url }}"
        dest: "/opt/reports/reports-{{ app_version }}.tar.gz"
        mode: "0640"

    - name: Write the app settings
      ansible.builtin.copy:
        dest: /etc/reports/app.env
        mode: "0640"
        content: |
          APP_VERSION={{ app_version }}
          APP_PORT={{ app_port }}
          COUNTRY={{ country_code }}

    - name: Print a short summary
      ansible.builtin.debug:
        msg: >
          Deployed version {{ app_version }}
          on port {{ app_port }}.
```

*deploy.yml: quoted version, quoted modes, a literal block and a folded block.*

- **`content: |`:** literal style keeps every line break, so the file gets three separate lines. Use it for config files and scripts.
- **`msg: >`:** folded style joins lines with spaces, so the message becomes one sentence. Use it for long text.
- **Chomping:** both styles keep one final newline by default. `|-` or `>-` strip it.

---

## 6. Catching YAML Errors Before They Run

![A checking pipeline in two rows. Top row: the editor set to 2 spaces with no tabs, then yamllint in yellow checking indents and truthy values, then ansible-playbook with --syntax-check confirming the file parses cleanly. Bottom row: ansible-lint in yellow catching risky octal modes, then CI on each pull request running the same checks, then merge and run in black for a safe rollout.](../images/ansible-yaml-syntax/1796031767517-439263491.png)

*Cheap checks first, on your laptop and again in CI, before any server is touched.*

```bash
pipx install yamllint
pipx install --include-deps ansible-lint
yamllint deploy.yml
ansible-playbook -i inventory.ini deploy.yml --syntax-check
ansible-lint deploy.yml
```

Kartik ran these against the playbook from before the outage. It still had `become: yes`, `mode: 644` and the unquoted version. The output from yamllint and ansible-lint looked like this:

```plaintext
deploy.yml
  4:11      warning  truthy value should be one of [false, true]  (truthy)

yaml[truthy]: Truthy value should be one of [false, true]
deploy.yml:4

risky-octal: `mode: 644` should have a string value with leading zero `mode: "01204"` or use symbolic mode.
deploy.yml:8 Task/Handler: Write the app settings
```

Notice what is missing: neither tool complained about `app_version: 2.10`. To a linter, a float is a perfectly valid value. Linters catch many traps, but quoting versions is a habit you need yourself, or a guard inside the playbook.

```yaml
    - name: Fail early if the version is not a string
      ansible.builtin.assert:
        that:
          - app_version is string
        fail_msg: "app_version must be quoted, got {{ app_version }}"
```

```plaintext
fatal: [localhost]: FAILED! => {
    "assertion": "app_version is string",
    "changed": false,
    "evaluated_to": false,
    "msg": "app_version must be quoted, got 2.1"
}
```

---

## 7. Kartik's Fix, Done Properly

1. **Roll back:** set `app_version: "2.9"`, run the playbook on all 15 servers and confirm the QR code is back on new reports.
2. **Quote the real release:** `app_version: "2.10"`, then run with `--limit reports-01` and check the app's version endpoint.
3. **Quote every version and mode** in the repository, and replace `yes` and `no` with `true` and `false`.
4. **Add the assert task** as the first task of the deploy play.
5. **Add a CI job** that runs yamllint, `--syntax-check` and ansible-lint on every pull request.
6. **Add a `.editorconfig`** so every editor uses 2 spaces and no tabs for `*.yml`.

Release 2.11 went out three weeks later. The pull request changed one quoted string, CI passed in 40 seconds, and all 15 servers ran 2.11 in under 6 minutes.

> 💡 **The real lesson**
> 
> YAML never told anyone it changed 2.10 into 2.1. It did exactly what the rules say. Being explicit, with quotes and true or false, removes the guessing so the file means what you meant.

---

## 8. Common Myths

**✅ Pros**

- Reality: YAML has a few type rules, and quoting removes most surprises.
- Reality: any consistent indent parses, but 2 spaces is the shared standard.
- Reality: a green run only proves YAML parsed; the values may still be wrong.
- Reality: linters catch tabs, truthy values and risky modes, not every type trap.

**❌ Cons**

- Myth: YAML is just text, so whatever you type is a string.
- Myth: Ansible requires exactly 4 spaces of indentation.
- Myth: if the playbook runs green, the YAML must be right.
- Myth: once you add a linter, you never need to think about quoting.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tabs for indentation | Parse error: tabs are usually invalid | Editor set to insert 2 spaces |
| Unquoted versions like 2.10 | Read as the float 2.1 | Quote it: "2.10" |
| mode: 644 without a leading zero | Wrong permissions on the file | Use mode: "0644" or u=rw,g=r,o=r |
| Value starting with {{ unquoted | Parse error about template blocks | Quote the whole value |
| No space after the colon | key:value becomes one string | Always write key: value |
| Using \| for a long message | Message keeps unwanted line breaks | Use > for prose, \| for files |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the basic YAML structures? | Mappings, lists, scalars; block and flow styles |
| Why are tabs a problem? | YAML indentation must be spaces; tabs cause a parse error |
| When must you quote a value? | Starts with {{, contains colon space, looks like a number but is not |
| Difference between \| and >? | Literal keeps newlines, folded joins lines with spaces |
| How do you catch YAML problems early? | yamllint, --syntax-check, ansible-lint, run in CI |

#### A weak answer and a strong one

> YAML is a format with indentation. You have to be careful with spaces.

> YAML is built from mappings, lists and scalars, and indentation with spaces shows the nesting. Ansible's parser follows YAML 1.1, so unquoted values get typed: 2.10 becomes 2.1 and NO becomes false. I quote versions, modes and any value starting with Jinja braces, use | for files and > for long messages, and run yamllint, --syntax-check and ansible-lint in CI. We once shipped an old release because a version was unquoted, so I also add an assert on critical variables.

The strong answer names the structures, explains why types matter with a real example, and shows a habit that prevents the problem.

---

## 11. Try This Today

About 20 minutes on your own laptop, free and safe.

- **Install:** `pipx install yamllint` and `pipx install --include-deps ansible-lint`.
- **See the types:** save `v: 2.10`, `c: NO` and `m: 644` in a file and run `python3 -c 'import yaml,sys; print(yaml.safe_load(open(sys.argv[1])))' test.yml` (if `import yaml` fails, install PyYAML in a virtual environment first).
- **Break a playbook:** add a tab, an unquoted `{{ var }}` and a misaligned key, then read each `--syntax-check` error and fix it.
- **Lint:** write the deploy playbook from section 5 and run yamllint and ansible-lint until both are clean.
- **Guard:** add the assert task, run it locally with `-i localhost, -c local` and watch it fail on an unquoted version.

---

## 12. Key Takeaways

- YAML is mappings, lists and scalars; indentation with spaces is the only thing that shows nesting.
- Never use tabs; 2 spaces is the Ansible standard.
- Unquoted values get typed: 2.10 becomes 2.1, NO becomes false, 644 is not 0644.
- Quote values that start with {{, contain a colon and space, or only look like numbers.
- Use | for files and > for long text; check with yamllint, --syntax-check and ansible-lint in CI.
- Next up is **Plays**, which shows how one playbook targets different host groups with separate plays and play level settings.
