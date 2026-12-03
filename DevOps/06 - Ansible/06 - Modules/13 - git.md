# git

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-git

Samar was the only DevOps engineer at a logistics software company in Pune. The main product, an invoicing API used by about 300 transporters, ran on 12 Ubuntu servers on AWS. Deployments were a single Ansible task: `shell: cd /opt/invoice-api && git pull origin main`, followed by a restart. It had worked for a year, so nobody questioned it.

Then one Thursday evening a developer merged two pull requests into `main` about 10 minutes apart, while Samar's rolling deploy was still going through the servers in batches. The first 4 servers pulled the old `main`, the next 8 pulled the new one. For two days the fleet ran two different versions of the code. About 1,800 invoices came out with the old GST rounding and the rest with the new one, and the finance team of one customer spent a weekend reconciling them. On top of that, one server had a hand edited config file inside the repo, so its `git pull` failed with a merge error that the shell task quietly reported as just another change.

The fix was not a new tool. Ansible already had a proper module for this job, and Samar had never used it.

![Map of this topic. A black header node named git points to a dashed box with six parts. Clone or update, one task for any server, in yellow. Pin a release, tags not moving branches, in yellow. Your first task with repo, dest and version. Private repos using deploy keys over SSH. Options that matter: force, depth and update. And interview questions, what they really ask, in grey.](../images/ansible-git/1796032198186-365776262.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the git Module Actually Is

> 💡 **In one line**
> 
> `ansible.builtin.git` makes sure a directory on the managed node holds a checkout of a given Git repository at a given version, cloning it the first time, updating it later, and reporting `changed` only when the checked out commit really moved.

It ships with ansible-core, so there is nothing extra to install on the control node. The managed node does need the `git` command line tool, because the module runs real Git commands there. The repository is cloned *on the target server*, not on your laptop, which means the server itself must be able to reach GitHub, GitLab or your internal Git host.

Compared with `shell: git pull`, the module gives you things you would otherwise have to script yourself: an honest `changed` or `ok` status, the old and new commit SHAs in `before` and `after`, support for `--check` and `--diff`, and a clear failure when someone has edited files in the checkout.

> shell: git pull runs a command. The git module describes a state: this repo, this version, in this folder.

---

## 2. How the git Module Works Inside

![How the git module decides what to do, from top to bottom. First, in yellow: is a repo already in dest, which it checks by looking for a .git folder. If no, it clones with git clone into dest. If yes, it checks for local edits and fails unless force is true, then fetches new remote refs. Both paths lead to the yellow step: check out the version, which can be a branch, a tag or a commit SHA. The final black node compares before and after; the same SHA means the task reports ok.](../images/ansible-git/1796032198914-139741478.png)

*The module compares commit SHAs, which is why it can say ok when nothing moved.*

- **First run:** the destination has no `.git` folder, so the module clones. `before` is null and the task reports `changed`.
- **Later runs:** the module records the current commit as `before`, fetches from the remote, checks out `version`, then records `after`.
- **Local modifications:** if tracked files were edited on the server, the task fails with `Local modifications exist in the destination` unless you set `force: true`, which resets them.
- **Idempotence:** if `before` and `after` are the same SHA and nothing else changed, the task is `ok` and handlers do not fire.

---

## 3. Your First git Task

The three options you will set almost every time are `repo`, `dest` and `version`.

```yaml
- name: Check out invoice-api at a release tag
  ansible.builtin.git:
    repo: https://github.com/example-logistics/invoice-api.git
    dest: /opt/invoice-api
    version: v3.8.2
```

*`version` can be a branch, a tag, a full commit SHA or the literal string HEAD, which is the default.*

Run it with `--diff` so you can see what happened. On the first run against one server, with ansible-core 2.21, the output looks like this; your SHAs will differ.

```bash
ansible-playbook -i inventory.ini deploy.yml --limit app01 --diff
```

```plaintext
TASK [Check out invoice-api at a release tag] **********************************
>> Newly checked out 8d2a7b14c0f3e9a61b5d2c7e4f09a3b6d1e8c572
changed: [app01]

PLAY RECAP *********************************************************************
app01                      : ok=2    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

Run it a second time with nothing new in the repository and the task line simply says `ok: [app01]`. That one word is the difference from the shell version, which reported a change on every single run.

---

## 4. Options You Will Actually Use

| Option | Default | What it does | When to set it |
|---|---|---|---|
| repo | required | HTTPS or SSH address of the repository | Always |
| dest | required unless clone is false | Folder to check out into; it must be empty for the first clone | Always |
| version | HEAD | Branch, tag or commit SHA to check out | Production: a tag or a SHA |
| force | false | Throw away local edits to tracked files | Servers where nobody should edit code by hand |
| depth | none (full history) | Shallow clone with only the last N commits | Large repos where history is not needed |
| single_branch | false | Clone only the history of the chosen version | Big repos with many branches |
| update | true | Fetch new commits on later runs | false to only make sure a checkout exists |
| key_file | none | Private key on the target used for SSH | Private repos with deploy keys |
| accept_newhostkey | false | Trust a host key the first time only | First clone from a new Git host |
| recursive | true | Also clone and update submodules | false if submodules are not needed |
| archive | none | Also create a zip or tar.gz of the checkout | Building release bundles |

There is also `accept_hostkey`, which turns off host key checking completely. The module documentation itself warns that it removes protection against man in the middle attacks, so prefer `accept_newhostkey` or a known_hosts entry you manage yourself.

---

## 5. Private Repositories and Deploy Keys

Almost every real application lives in a private repository. The clean way to give servers access is a **deploy key**: an SSH key pair where the public half is added to one repository with read only access, and the private half sits on the servers. GitHub and GitLab both support deploy keys, and GitLab also offers deploy tokens.

```bash
ssh-keygen -t ed25519 -N '' -C 'invoice-api deploy' -f ./files/invoice_api_deploy_key
```

*Creates a key pair with no passphrase. Paste the .pub file into the repository's deploy key settings with write access left off.*

```yaml
- name: Copy the read only deploy key
  ansible.builtin.copy:
    src: files/invoice_api_deploy_key
    dest: /home/deploy/.ssh/invoice_api_deploy_key
    owner: deploy
    group: deploy
    mode: "0600"

- name: Clone the private repo as the deploy user
  ansible.builtin.git:
    repo: git@github.com:example-logistics/invoice-api.git
    dest: /opt/invoice-api
    version: v3.8.2
    key_file: /home/deploy/.ssh/invoice_api_deploy_key
    accept_newhostkey: true
  become: true
  become_user: deploy
```

*In a real project, encrypt the key file with Ansible Vault before committing it.*

- **key_file is on the target:** the path points to a file on the managed node, not on your laptop. The module adds `IdentitiesOnly=yes` so SSH uses only that key.
- **Run as the owning user:** `become_user: deploy` means the files belong to the deploy user. If root clones and the app user later runs Git there, newer Git versions refuse with a *dubious ownership* error.
- **Never put tokens in the URL:** a URL like `https://user:token@github.com/...` ends up in `.git/config` on every server and possibly in logs. The module docs warn against it.
- **No hanging prompts:** the module forces `BatchMode=yes` for SSH. For HTTPS, set the environment variable `GIT_TERMINAL_PROMPT: 0` so a missing password fails fast instead of hanging.

---

## 6. Pin a Version and React Only to Real Changes

Samar's real problem was `version: main`. A branch is a moving pointer, so two servers deployed ten minutes apart can get two different commits. A tag such as `v3.8.2`, or a full commit SHA, means the same code everywhere no matter when each server is reached.

![A pinned rolling deploy in two rows. Top row from left to right: the release tag, app_version v3.8.2. The git module checks out the tag, in yellow. Then the question changed, meaning before differs from after, in yellow. Bottom row: the handler restarts invoice-api. The health check, GET /healthz returns 200. And finally, in black, the next batch of 4 more servers.](../images/ansible-git/1796032199772-28011497.png)

*Only a real change in the checked out commit leads to a restart.*

Because the module returns `before` and `after`, you can register the result and use it. The usual pattern is `notify` on the git task, so the service restarts only on servers where the commit moved.

> 💡 **Why tags beat branches**
> 
> With a tag, running the same playbook twice, or on a new server added next month, gives the same code. With a branch, the result depends on what someone merged in the last ten minutes. Pinning turns a deployment from a moment in time into a repeatable fact.

> **Note**
> 
> Tags can be moved with a force push, so some teams pin the full commit SHA instead. If you pin a SHA that is not on any branch, you may need the `refspec` option so the module fetches it.

---

## 7. Samar's Deploy, Replayed Properly

Here is how Samar rebuilt the deployment the following week. It took about an hour, and the next release went out to all 12 servers in under 9 minutes.

1. **Create a tag:** developers tag each release, for example `git tag v3.8.2 && git push origin v3.8.2`.
2. **Pass the tag in:** the playbook takes `app_version` as a variable, so nobody edits YAML to deploy.
3. **Check out as the app user:** a read only deploy key, `force: true` so hand edits are wiped instead of blocking.
4. **Restart only on change:** `notify` on the git task, then flush handlers inside each batch.
5. **Verify before moving on:** a health check, and `serial: 4` so a bad release stops after one batch.
6. **Move config out of the repo:** the hand edited file became a template managed by Ansible.

```yaml
- name: Deploy invoice-api
  hosts: app
  become: true
  serial: 4
  vars:
    app_dir: /opt/invoice-api
  tasks:
    - name: Install git
      ansible.builtin.package:
        name: git
        state: present

    - name: Create the app directory
      ansible.builtin.file:
        path: "{{ app_dir }}"
        state: directory
        owner: deploy
        group: deploy
        mode: "0755"

    - name: Check out the release tag
      ansible.builtin.git:
        repo: git@github.com:example-logistics/invoice-api.git
        dest: "{{ app_dir }}"
        version: "{{ app_version }}"
        key_file: /home/deploy/.ssh/invoice_api_deploy_key
        accept_newhostkey: true
        force: true
      become: true
      become_user: deploy
      register: checkout
      notify: Restart invoice-api

    - name: Show which commit moved
      ansible.builtin.debug:
        msg: "{{ checkout.before }} to {{ checkout.after }}"
      when: checkout.changed

    - name: Restart now if needed
      ansible.builtin.meta: flush_handlers

    - name: Wait for the health check
      ansible.builtin.uri:
        url: http://127.0.0.1:8080/healthz
        status_code: 200
      register: health
      retries: 10
      delay: 3
      until: health.status == 200

  handlers:
    - name: Restart invoice-api
      ansible.builtin.systemd_service:
        name: invoice-api
        state: restarted
```

*deploy.yml. The tag is passed on the command line, so the YAML never changes between releases.*

```bash
ansible-playbook -i inventory.ini deploy.yml -e app_version=v3.8.3
```

The end of a run against all 12 servers looks like this. Every host changed exactly once, and the recap shows no failures.

```plaintext
PLAY RECAP *********************************************************************
app01                      : ok=7    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
app02                      : ok=7    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
...
app12                      : ok=7    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```

`changed=2` is the checkout plus the handler restart. Running the same command again gives `changed=0` on every host and no restarts, which is exactly what Samar's old shell task could never do.

---

## 8. Common Myths

**✅ Pros**

- Reality: the module reports ok when the commit did not move, so handlers and restarts fire only on real changes.
- Reality: a branch moves; a tag or SHA gives the same code on every server at any time.
- Reality: the clone runs on the managed node, so that server needs git and network access to the Git host.
- Reality: a read only deploy key per repository is safer than a personal token or password.

**❌ Cons**

- Myth: git pull in a shell task is just as good as the git module.
- Myth: version: main is fine for production deploys.
- Myth: Ansible clones on the control node and copies the files over.
- Myth: putting a personal access token in the repo URL is a normal practice.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying a branch like main | Servers in different batches get different commits | Pin a tag or a full commit SHA |
| Cloning as root, running as the app user | Wrong file owner and dubious ownership errors | Use become_user with the app user |
| Using accept_hostkey: true | Host key checking is switched off completely | Use accept_newhostkey or manage known_hosts |
| Editing files inside the checkout | Next run fails with Local modifications exist | Move config to templates, set force: true |
| Forgetting git on a minimal image | Task fails because the git binary is missing | Install git with the package module first |
| Restarting the app on every run | Needless restarts and dropped requests | Notify a handler from the git task |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use the git module instead of shell git pull? | Idempotent changed status, before and after SHAs, check and diff support, local edit detection |
| Where does the clone actually happen? | On the managed node; it needs the git binary and network access to the Git host |
| How do you deploy from a private repo? | Read only deploy key, key_file on the target, become_user, accept_newhostkey |
| What does force: true do? | Discards local changes to tracked files so the checkout matches the version |
| How do you restart the app only when code changes? | notify a handler from the git task, or register and check changed |

#### A weak answer and a strong one

> I use the git module to pull the latest code from main and then restart the service.

> I use ansible.builtin.git with version pinned to a release tag passed as a variable, so every server gets the same commit. The clone runs on each target as the app user with a read only deploy key. The task notifies a restart handler, so only servers whose commit actually moved restart, and serial with a health check stops a bad release after the first batch. We moved to this after a branch based deploy left our fleet on two versions for two days.

The strong answer explains why pinning matters, shows how private access is handled safely, and ties restarts to real changes. The incident at the end gives the interviewer something concrete to dig into.

---

## 11. Try This Today

You can try the module for free on your own machine in about 15 minutes, using Ansible's local connection and a small public repository.

```yaml
- name: Practise the git module
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: Clone Hello-World
      ansible.builtin.git:
        repo: https://github.com/octocat/Hello-World.git
        dest: /tmp/hello-world
        version: master
        depth: 1
      register: hello

    - name: Show the commit
      ansible.builtin.debug:
        var: hello.after
```

*try-git.yml. Needs only ansible-core and git, and writes nothing outside /tmp/hello-world.*

- **Run it twice:** `ansible-playbook try-git.yml --diff`. The first run says changed, the second says ok.
- **Break it:** edit the README in `/tmp/hello-world` and run again. Read the Local modifications error.
- **Fix it:** add `force: true`, run again and check that your edit is gone.
- **Preview:** run with `--check` and notice nothing is written to disk.

---

## 12. Key Takeaways

- `ansible.builtin.git` clones or updates a repository on the managed node and reports changed only when the commit moves.
- Pin `version` to a tag or SHA in production; branches move under you.
- Use a read only deploy key with `key_file`, run as the app user, and prefer `accept_newhostkey`.
- `force: true` wipes local edits, so keep configuration out of the checkout.
- Notify a handler from the git task so restarts happen only on real code changes.
- Next up is **cron**, which shows how to create, update and remove scheduled jobs on servers with Ansible instead of editing crontabs by hand.
