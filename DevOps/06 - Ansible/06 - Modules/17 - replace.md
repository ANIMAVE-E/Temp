# replace

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-replace

Aarav worked on the platform team of an edtech startup in Hyderabad that streams live classes to about 40,000 students every evening. The company was moving its videos from a self hosted MinIO box at `media01.internal:9000` to Amazon S3 behind CloudFront at `media.example.in`. The old address appeared in `proxy_pass` lines on 36 nginx servers, and the change had to go out before the 7 PM batch.

Aarav wrote a quick Ansible task with the shell module: `sed -i 's|http://media01.*/|https://media.example.in/|'`. The `.*` was greedy, so it swallowed everything up to the last slash. `http://media01.internal:9000/videos/` became just `https://media.example.in/`, the `/videos/` path vanished, and the backup line pointing at `media01-backup.internal` got rewritten too. The shell task said `changed` on every server and showed no diff, so nobody saw the damage until students got 404s. The live class was broken for 22 minutes.

Later that week Aarav rebuilt the change with Ansible's own `replace` module: a precise pattern, a diff before anything was written, and a config test before nginx reloaded.

![Map of this topic. A black header node named replace points to a dashed box with six parts. Every match, a regex across the file, in yellow. The idempotence trap, www.www.example.in, in yellow. Your first task, swap an old endpoint. Scoped edits with before and after. Regex that behaves, escapes, groups and anchors. And interview questions, what they really ask, in grey.](../images/ansible-replace/1796031985247-551724495.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What replace Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.replace` finds every match of a Python regular expression in a file and replaces it with your text, optionally only inside a part of the file, and reports exactly what changed.

It is the Ansible version of `sed -i 's/old/new/g'`, but with things sed through the shell module does not give you: a real `changed` or `ok` status, `--diff` output, `--check` support, a `backup` option and a `validate` command.

It ships with ansible-core, so no extra collection is needed. One important difference from `lineinfile`: `replace` never adds a line. If nothing matches, nothing happens.

> lineinfile makes sure one line exists. replace changes every place a pattern already exists.

---

## 2. How replace Works Inside

![How the replace module runs, from top to bottom. Read the file, the whole content as one string. Cut the scope using after and before if they are set. Apply the regexp everywhere in MULTILINE mode, every match, in yellow. It splits into two outcomes. Content unchanged, because nothing matched or the result is identical: nothing is written and the task reports ok. Content changed: validate, then write. The final black node is the result, changed, with the message N replacements made.](../images/ansible-replace/1796031986716-521778159.png)

*replace works on the whole file at once, not line by line.*

- **Whole file, every match:** the module reads the entire file and replaces all matches, not only the first one.
- **MULTILINE mode:** `^` and `$` match the start and end of each line, which is what you usually want.
- **No DOTALL in regexp:** `.` does not match a newline, so a pattern does not spill into the next line by accident. A negated set like `[^#]` still can, unless you write `[^#\n]`.
- **Change detection:** if the new content equals the old content, the file is not touched and the task is `ok`.

---

## 3. Your First replace Task

This is the task that should have gone out first. The dots are escaped, the port and trailing slash are part of the pattern, and the replacement keeps the rest of the path untouched.

```yaml
- name: Swap the old media host in nginx
  ansible.builtin.replace:
    path: /etc/nginx/conf.d/media.conf
    regexp: 'http://media01\.internal:9000/'
    replace: 'https://media.example.in/'
    backup: true
  register: swap
```

*Single quotes in YAML keep backslashes exactly as written, so the regex reaches Python unchanged.*

Run it with `--diff`. This output is from ansible-core 2.21 against one server; file paths and line numbers will differ on yours.

```plaintext
TASK [Swap the old media host in nginx] ****************************************
--- before: /etc/nginx/conf.d/media.conf
+++ after: /etc/nginx/conf.d/media.conf
@@ -3,11 +3,11 @@
     server_name learn.example.in;
 
     location /videos/ {
-        proxy_pass http://media01.internal:9000/videos/;
+        proxy_pass https://media.example.in/videos/;
     }
 
     location /thumbs/ {
-        proxy_pass http://media01.internal:9000/thumbs/;
+        proxy_pass https://media.example.in/thumbs/;
     }
 
     location /backup/ {

changed: [web01]
```

The backup line with `media01-backup.internal` is untouched because the pattern needs `media01\.internal` exactly. The registered result has `swap.msg` set to `2 replacements made`. A second run reports `ok` with an empty message, because the old address no longer exists.

---

## 4. Parameters and Close Relatives

| Parameter | Default | What it does |
|---|---|---|
| path | required | File to edit. Aliases dest, destfile and name |
| regexp | required | Python regex, MULTILINE on, matched everywhere in scope |
| replace | empty | Replacement text with backreferences. Left out means matches are deleted |
| after | none | Only edit content after this match |
| before | none | Only edit content before this match |
| backup | false | Keep a timestamped copy before writing |
| validate | none | Command run on a temp copy first, must contain %s |
| owner, group, mode | unchanged | Set ownership and permissions of the file |

There is no `create` option. If the file is missing, the task fails with `Path ... does not exist !`. Here is how replace compares with its neighbours.

| Need | Module | Reason |
|---|---|---|
| Change every occurrence of a pattern | replace | All matches, no lines added |
| Make sure one specific line exists | lineinfile | Adds the line if it is missing |
| Own a group of related lines | blockinfile | Marker lines keep one copy |
| Own the whole file | template | Full content from Jinja2 |

---

## 5. Writing Regex That Behaves

Almost every replace bug is a regex bug. These habits prevent most of them.

- **Escape dots:** `media01.internal` also matches `media01xinternal`. Write `media01\.internal`.
- **Avoid greedy .*:** it runs to the last possible match on the line, which is exactly what broke Aarav's sed. Prefer specific sets like `\S+` or `[^/]+`.
- **Anchor lines:** use `^` and `$` to match whole settings, so a comment that mentions the setting is not rewritten.
- **Use groups:** capture what you want to keep and put it back with `\1`.
- **Use \g before digits:** `\10` would mean group 10, so write `\g0.0.0.0` when a digit follows.

```yaml
- name: Raise SSH retry limit if it was commented out
  ansible.builtin.replace:
    path: /etc/ssh/sshd_config
    regexp: '^#?(MaxAuthTries)\s+\d+$'
    replace: '\1 3'
    validate: /usr/sbin/sshd -t -f %s

- name: Change the listen address
  ansible.builtin.replace:
    path: /etc/ssh/sshd_config
    regexp: '^(ListenAddress\s+)\S+$'
    replace: '\g<1>0.0.0.0'
    validate: /usr/sbin/sshd -t -f %s
```

*Both are idempotent: after the first run, the pattern still matches but the result is identical, so nothing is written.*

```plaintext
Before:
#MaxAuthTries 6
ListenAddress 10.0.0.5

After:
MaxAuthTries 3
ListenAddress 0.0.0.0
```

---

## 6. The Idempotence Trap

The Ansible docs say it plainly: keeping replace idempotent is your job. If the replacement text still matches the pattern, every run changes the file again. A real example is renaming `example.in` to `www.example.in`.

```yaml
- name: Naive rename
  ansible.builtin.replace:
    path: /opt/app/app.env
    regexp: 'example\.in'
    replace: 'www.example.in'
```

After three runs, this is what the file looked like in a local test:

```plaintext
APP_URL=https://www.www.www.example.in
CDN_URL=https://www.www.www.example.in/static
```

The fix is a pattern that cannot match its own output. A negative lookbehind says "example.in, but not when `www.` is right before it".

```yaml
- name: Safe rename
  ansible.builtin.replace:
    path: /opt/app/app.env
    regexp: '(?<!www\.)example\.in'
    replace: 'www.example.in'
```

```plaintext
APP_URL=https://www.example.in
CDN_URL=https://www.example.in/static
```

> 💡 **The test to run in your head**
> 
> Take your replacement text and ask: would my regexp match this? If the answer is yes, the task will change the file on every run. Run the play twice in a lab and make sure the second run shows changed=0.

---

## 7. Scoped Edits With before and after

Sometimes a setting appears more than once and you only want to change one part of the file. In `sshd_config`, settings above the first `Match` line are global, while those below apply only to matched users. To turn off password login globally but leave a `Match` block alone, limit the scope with `before`.

```yaml
- name: Turn off password login in the global section only
  ansible.builtin.replace:
    path: /etc/ssh/sshd_config
    before: '\nMatch '
    regexp: '^PasswordAuthentication\s+yes$'
    replace: 'PasswordAuthentication no'
    validate: /usr/sbin/sshd -t -f %s
```

![How the before option limits scope, from top to bottom. Start of sshd_config with Port and other global settings. The global section, where the regexp is applied, in yellow. The first Match line, which is the before pattern. Then, in black, the Match blocks, left exactly as they were.](../images/ansible-replace/1796031987488-288507372.png)

*Everything from the before pattern onwards is out of scope.*

```plaintext
@@ -1,4 +1,4 @@
 Port 22
-PasswordAuthentication yes
+PasswordAuthentication no
 Match User deploy
     PasswordAuthentication yes
```

> **Note**
> 
> `before` and `after` do not use MULTILINE, so `^` means start of file there. Anchor with `\n` as above. Inline flags such as `(?m)` inside before can fail on recent Python versions with a "global flags not at the start of the expression" error, which we hit in testing.

---

## 8. Aarav's Migration, Replayed Safely

nginx cannot test a single `conf.d` file on its own, so `validate` does not fit here. Aarav used handlers instead: test the full config, then reload only if the test passes.

```yaml
- name: Move media traffic to CloudFront
  hosts: web
  become: true
  serial: 6
  tasks:
    - name: Swap the old media host in nginx
      ansible.builtin.replace:
        path: /etc/nginx/conf.d/media.conf
        regexp: 'http://media01\.internal:9000/'
        replace: 'https://media.example.in/'
        backup: true
      notify: Reload nginx

  handlers:
    - name: Test nginx config
      ansible.builtin.command: nginx -t
      changed_when: false
      listen: Reload nginx

    - name: Reload nginx service
      ansible.builtin.systemd_service:
        name: nginx
        state: reloaded
      listen: Reload nginx
```

*Handlers on the same listen topic run in the order they are written, so the test always comes before the reload.*

1. **Preview:** `ansible-playbook media.yml --check --diff --limit web01` showed exactly two changed lines.
2. **Canary:** run on `web01` only and open a video through that server.
3. **Roll out in batches:** `serial: 6` updates 6 servers at a time, so a failure stops the play early.
4. **Fail safe:** if `nginx -t` fails on a host, that host never reloads and the old config keeps serving.
5. **Roll back if needed:** the backup file sits next to the original with a timestamp.
6. **Prove it:** a second run reports `changed=0` on all 36 servers.

The rollout finished in 9 minutes at 3 PM, four hours before the evening batch, and not a single student saw an error.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: replace changes every match in the file, not just the first.
- Reality: replace never adds a line. Use lineinfile when a line must exist.
- Reality: idempotence depends on your pattern, so test with a second run.
- Reality: replace reports changed or ok honestly and shows a diff; sed in shell does not.

**❌ Cons**

- Myth: replace only edits the first match it finds.
- Myth: replace adds the text if the pattern is missing.
- Myth: every Ansible module is idempotent automatically.
- Myth: shell with sed -i is just as good as the replace module.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unescaped dots | Pattern matches far more than intended | Escape with \. in single quoted YAML |
| Greedy .* in the pattern | Eats paths and extra text on the line | Use \S+ or [^/]+ and anchor the line |
| Replacement matches the regexp | File changes on every run | Use a lookbehind or a stricter pattern |
| Double quoted YAML with backslashes | \d and \s get mangled or rejected | Use single quotes for regexp and replace |
| Writing \10 for group 1 then 0 | Python reads it as group 10 | Write \g0 |
| No diff before rollout | Mistakes reach every server at once | Run --check --diff on one host first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| replace vs lineinfile? | Every match of a pattern versus one line that must exist; replace never adds lines |
| Is replace always idempotent? | Only if the replacement cannot match the regexp again; example of www.www |
| How do you limit a change to part of a file? | before and after, which do not use MULTILINE, anchored with \n |
| Why not just shell with sed? | No real changed status, no diff, no check mode, BSD versus GNU flags |
| How do you roll out a risky regex edit? | check and diff on a canary, backup, validate or a test handler, serial batches |

#### A weak answer and a strong one

> The replace module is like sed. It replaces text in a file.

> replace applies a Python regex in MULTILINE mode to the whole file and changes every match. It is only idempotent if the replacement cannot match again, so for a domain rename I use a lookbehind. I limit scope with before and after, preview with --check --diff on one host, keep backup on, and use validate or an nginx -t handler. That approach replaced a greedy sed that once broke video paths on 36 servers.

The strong answer explains how the module behaves, names the idempotence trap and shows a safe rollout habit.

---

## 11. Try This Today

This runs on your laptop with only ansible-core installed and touches test files only. Give it 15 minutes.

- **Make a test file:** write a small `app.env` with two lines that contain `example.in`.
- **Write the naive task:** a play on `localhost` with `connection: local` that renames it to `www.example.in`, and run it three times.
- **Watch it break:** open the file and count the extra `www.` prefixes.
- **Fix it:** reset the file, switch to the lookbehind pattern, run three times and confirm `changed=0` after the first run.
- **Bonus:** copy a sample `sshd_config` with a `Match` block and practise the `before` option with `--diff`.

---

## 12. Key Takeaways

- replace changes every match of a Python regex in a file and never adds new lines.
- regexp runs in MULTILINE mode; before and after do not, so anchor them with \n.
- Escape dots, avoid greedy .* and use single quotes in YAML for regex.
- Idempotence is your job: the replacement must not match the pattern again.
- Preview with --check --diff, keep backup on and test configs before reloading.
- Next up is **stat**, which reads facts about a file such as whether it exists, its size, owner and checksum, so your plays can decide what to do before changing anything.
