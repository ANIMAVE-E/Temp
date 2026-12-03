# GitLab CI

*Ansible › CI/CD Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-gitlab-ci

Charvi was the only DevOps engineer at an edtech startup in Pune that runs live coding classes every evening. The platform sat on 12 Ubuntu VMs in the AWS Mumbai region, 4 for staging and 8 for production, all configured by Ansible. The playbooks lived in GitLab, but deployments did not. Whoever was free simply ran `ansible-playbook` from their own laptop, using a vault password that had been pasted into the team chat months ago.

One Thursday at 7:40 PM, with 2,300 students inside a live class, a developer deployed a small fix from a branch that was three weeks old. That branch still had an old nginx template, and Ansible faithfully pushed it to all 8 production servers. The site returned 502 errors for 35 minutes. Nobody knew who had run what until people started checking shell history on their laptops.

The next morning the CTO gave Charvi one clear goal: every deploy must come from `main`, every run must be logged, and production should need a deliberate click. The code was already in GitLab, so the answer was sitting right there. This lesson follows how Charvi built it.

![Map of this topic. At the top is GitLab CI. Below it are six parts: pipelines and runners, covering stages, jobs and executors. The full pipeline, with lint, check and deploy. The runner image, with Ansible baked in. Charvi's first run, moving from a laptop to a pipeline. Secrets, using file variables that are protected. And interview questions, what they really ask.](../images/ansible-gitlab-ci/1796032411659-351208532.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What GitLab CI Means for Ansible

> 💡 **In one line**
> 
> GitLab CI is the pipeline engine built into GitLab that reads a `.gitlab-ci.yml` file from your repository and runs its jobs on runners, so `ansible-playbook` runs from a known commit, with managed secrets and a full log, instead of from someone's laptop.

If you have done the Jenkins and GitHub Actions topics, the pattern is the same: a trigger starts a pipeline, a machine you control installs or already has Ansible, secrets are injected at run time, and the playbook runs. GitLab just has its own words for each part.

The big win is that the repository, the merge request, the pipeline and the deployment history all live in one place. When someone asks "what is running in production right now?", the answer is on the **Operate > Environments** page, with the commit, the pipeline and the person who clicked deploy.

---

## 2. How a Pipeline Runs: Runners, Stages and Jobs

A **pipeline** is one run of your `.gitlab-ci.yml`. It is split into **stages** that run in order, and each stage holds **jobs**. A job is a list of shell commands. A **runner** is the agent that picks up jobs and runs them, usually inside a fresh Docker container.

| Keyword | What it does | How Charvi used it |
|---|---|---|
| `stages` | Order of stages in the pipeline | lint, then check, then deploy |
| `image` | Docker image the job runs inside | A custom image with Ansible already installed |
| `tags` | Picks which runner may take the job | `ansible-vpc`, the runner inside AWS |
| `rules` | Decides if a job is added to a pipeline | Check on merge requests, deploy only on main |
| `environment` | Records the job as a deployment | staging and production show up on the Environments page |
| `when: manual` | Job waits for someone to click run | Production needs a human click |
| `resource_group` | Only one job in the group runs at a time | Two production deploys can never overlap |
| `needs` | Starts a job as soon as another finishes | Production waits for staging to succeed |

Here is the flow Charvi wanted. Merge requests get checked but never change production. Only a merge to `main` can deploy, and production still waits for a click.

![Pipeline flow in two rows. First row: a merge request from a pushed feature branch runs the lint job, doing ansible-lint and a syntax check, then the check_staging job does a dry run with diff against staging, using --check --diff. After review, the merge request merges to main, a protected branch. Second row: merge to main starts deploy_staging, which is automatic, then deploy_production, which is manual and runs one at a time.](../images/ansible-gitlab-ci/1796032412571-277176383.png)

*Merge requests only preview changes. Deploys happen only from main.*

---

## 3. Building the Ansible Runner Image

Installing Ansible with `pip install` at the start of every job works, but it adds a minute or two to each run and pulls whatever version is newest that day. Charvi built one small image, pushed it to the project's container registry and pinned everything.

```dockerfile
FROM python:3.12
COPY requirements.txt requirements.yml /tmp/
RUN pip install --no-cache-dir -r /tmp/requirements.txt \
    && ansible-galaxy collection install -r /tmp/requirements.yml -p /usr/share/ansible/collections
WORKDIR /work
```

*The full `python:3.12` image already ships git and an SSH client, so no apt step is needed.*

```plaintext
ansible-core==2.21.6
ansible-lint==26.11.1
```

*requirements.txt pins Ansible and the linter, so every job runs the same versions.*

```yaml
collections:
  - name: ansible.posix
  - name: community.general
```

*requirements.yml lists the collections the playbooks use.*

Charvi tagged the image with the Ansible version, `ansible-image:2.21.6`. Upgrading Ansible now means a new tag and a one line change in `.gitlab-ci.yml`, reviewed in a merge request like any other change.

---

## 4. Secrets: CI/CD Variables for SSH Keys and Vault

Secrets go into **Settings > CI/CD > Variables** in the project, never into the repository. Two settings matter most for Ansible.

- **Type: File:** GitLab writes the value to a temporary file on the runner and puts the *file path* in the variable. That is exactly what `--private-key` and `--vault-password-file` expect.
- **Protect variable:** the value is only passed to pipelines on protected branches or tags, such as `main`. A feature branch cannot read the production key.
- **Masked:** GitLab hides the value in job logs. A value must be a single line to be masked, so a multi line SSH key cannot be masked. Keep it as a protected File variable instead.

| Variable | Type | Protected | Used by |
|---|---|---|---|
| STAGING_SSH_KEY | File | No | check_staging, deploy_staging |
| STAGING_VAULT_PASS | File | No | check_staging, deploy_staging |
| PROD_SSH_KEY | File | Yes | deploy_production |
| PROD_VAULT_PASS | File | Yes | deploy_production |
| KNOWN_HOSTS | File | No | Every job that uses SSH |

![How a secret reaches the servers, top to bottom. CI/CD variables PROD_SSH_KEY and PROD_VAULT_PASS are highlighted. The runner starts the job and writes each File variable to a temporary path. ansible-playbook reads the key and vault files, passed through --private-key and --vault-password-file. It connects to the production servers over SSH from inside the VPC. When the job ends, the temporary files are cleaned up.](../images/ansible-gitlab-ci/1796032413246-504805876.png)

*Secrets exist on the runner only while the job runs.*

> **Note**
> 
> Paste the SSH key with its final newline. A private key file without the trailing newline is a common reason for the error `Load key ... error in libcrypto` in CI jobs.

---

## 5. The Full .gitlab-ci.yml

This is the file Charvi committed to the root of the playbook repository.

```yaml
stages:
  - lint
  - check
  - deploy

default:
  image: registry.gitlab.com/edtech-infra/ansible-image:2.21.6
  tags:
    - ansible-vpc

variables:
  ANSIBLE_CONFIG: "$CI_PROJECT_DIR/ansible.cfg"
  ANSIBLE_FORCE_COLOR: "true"

.ssh_setup:
  before_script:
    - mkdir -p ~/.ssh
    - cp "$KNOWN_HOSTS" ~/.ssh/known_hosts

lint:
  stage: lint
  script:
    - ansible-lint
    - ansible-playbook -i inventories/staging/hosts.ini site.yml --syntax-check
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

check_staging:
  stage: check
  extends: .ssh_setup
  script:
    - chmod 600 "$STAGING_SSH_KEY"
    - >
      ansible-playbook -i inventories/staging/hosts.ini site.yml
      --check --diff
      --private-key "$STAGING_SSH_KEY"
      --vault-password-file "$STAGING_VAULT_PASS"
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"

deploy_staging:
  stage: deploy
  extends: .ssh_setup
  script:
    - chmod 600 "$STAGING_SSH_KEY"
    - >
      ansible-playbook -i inventories/staging/hosts.ini site.yml
      --private-key "$STAGING_SSH_KEY"
      --vault-password-file "$STAGING_VAULT_PASS"
      -e "app_version=$CI_COMMIT_SHORT_SHA"
  environment:
    name: staging
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

deploy_production:
  stage: deploy
  extends: .ssh_setup
  needs: [deploy_staging]
  script:
    - chmod 600 "$PROD_SSH_KEY"
    - >
      ansible-playbook -i inventories/production/hosts.ini site.yml
      --private-key "$PROD_SSH_KEY"
      --vault-password-file "$PROD_VAULT_PASS"
      -e "app_version=$CI_COMMIT_SHORT_SHA"
  environment:
    name: production
  resource_group: production
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      when: manual
```

*Four jobs across three stages. Production is manual, waits for staging and never runs twice at once.*

- **default:** every job uses the Ansible image and the `ansible-vpc` runner tag.
- **ANSIBLE_CONFIG:** points Ansible at the repository's `ansible.cfg` explicitly. Ansible ignores an `ansible.cfg` in a world writable directory, which can happen with some runner setups, so naming it avoids a confusing surprise.
- **.ssh_setup:** a hidden job (the dot hides it) that other jobs reuse with `extends`. It installs the known hosts file so SSH host key checking stays on.
- **check_staging:** runs only for merge requests. `--check --diff` shows what would change without changing anything.
- **$CI_COMMIT_SHORT_SHA:** a predefined GitLab variable, passed in as `app_version`, so every server knows exactly which commit it runs.
- **resource_group: production:** if two people click deploy, the second job waits until the first finishes.

Before committing, Charvi pasted the file into **Build > Pipeline editor**, which validates the syntax and shows the stages visually.

---

## 6. Registering a Runner Inside Your Network

GitLab hosted runners on GitLab.com run on the public internet, so they cannot reach servers on private IPs. Charvi's VMs only had private addresses, so Charvi installed GitLab Runner on a small EC2 instance in the same VPC, with the Docker executor.

In current GitLab, you first create the runner in the UI (**Settings > CI/CD > Runners > New project runner**), set its tags there, and copy the authentication token, which starts with `glrt-`. Then you register it on the machine.

```bash
sudo gitlab-runner register \
  --non-interactive \
  --url "https://gitlab.com" \
  --token "$RUNNER_TOKEN" \
  --executor "docker" \
  --docker-image "python:3.12"
```

*The token comes from the UI. Tags are set in the UI, not on this command.*

```plaintext
Verifying runner... is valid                        runner=Xy7kQ2pLm
Runner registered successfully. Feel free to start it, but if it's running already the config should be automatically reloaded!

Configuration (with the authentication token) was saved in "/etc/gitlab-runner/config.toml"
```

*Typical output on an Ubuntu 24.04 EC2 instance. Your runner ID will differ.*

The runner's security group allows outbound SSH on port 22 to the app servers and HTTPS to GitLab. Nothing needs to reach the runner from outside, because runners poll GitLab for jobs.

---

## 7. Charvi's First Real Pipeline Run

1. **Protect main:** only maintainers can push or merge, so protected variables are safe there.
2. **Add variables:** the five File variables from the table, with production ones protected.
3. **Rotate the old vault password:** the one in team chat was treated as leaked, and every vault file was rekeyed with `ansible-vault rekey`.
4. **Commit the pipeline:** on a merge request, so lint and check_staging ran first.
5. **Merge:** deploy_staging ran on its own and passed in 3 minutes.
6. **Click deploy_production:** the job log showed every task and the recap for all 8 servers.

```plaintext
Preparing the "docker" executor
Using Docker executor with image registry.gitlab.com/edtech-infra/ansible-image:2.21.6 ...
Executing "step_script" stage of the job script
$ ansible-playbook -i inventories/production/hosts.ini site.yml --private-key "$PROD_SSH_KEY" --vault-password-file "$PROD_VAULT_PASS" -e "app_version=$CI_COMMIT_SHORT_SHA"

PLAY [Configure LMS web servers] ***********************************************

TASK [Gathering Facts] *********************************************************
ok: [web-01]
ok: [web-02]
...
PLAY RECAP *********************************************************************
web-01                     : ok=14   changed=2    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
web-02                     : ok=14   changed=2    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
...
Cleaning up project directory and file based variables
Job succeeded
```

*A trimmed production job log. GitLab prints variable names in the command line, not their values.*

Two weeks later a merge request again touched the nginx template. This time the `check_staging` job printed a `--diff` that removed the upstream block, and the reviewer spotted it before merging. The bad change never left the merge request.

> 💡 **What changed**
> 
> Ansible did not change at all. What changed was where it runs: from one known commit on main, on a runner inside the VPC, with secrets the laptops never see, and a log that shows who deployed what and when.

---

## 8. Common Myths

**✅ Pros**

- Reality: the Free tier includes pipelines, protected variables, manual jobs and resource groups.
- Reality: a self managed runner inside your VPC reaches private servers without opening any inbound port.
- Reality: a File variable keeps multi line keys intact, and protection keeps them off feature branches.
- Reality: running from CI makes deploys slower by seconds and safer by a lot.

**❌ Cons**

- Myth: you need a paid GitLab plan to deploy with Ansible.
- Myth: you must expose your servers publicly so GitLab can reach them.
- Myth: masking is enough to protect an SSH private key.
- Myth: CI deploys are slower than running the playbook from a laptop.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Storing the key as a normal Variable | Ansible gets key text where it expects a path | Use the File type and pass the path |
| Protecting a variable a feature branch needs | The MR job sees an empty value and fails | Protect production values only; give MRs staging values |
| pip install ansible in every job | Slow jobs and surprise version changes | Build a pinned runner image |
| Disabling host key checking | SSH would trust any machine pretending to be your server | Ship a known_hosts File variable |
| No resource_group on production | Two deploys overlap and fight over the same servers | Add `resource_group: production` |
| Using GitLab hosted runners for private IPs | Jobs time out trying to connect | Run a self managed runner inside the VPC |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you run Ansible from GitLab CI? | A .gitlab-ci.yml job on a runner with Ansible in its image, inventory from the repo, secrets from CI/CD variables |
| How do you pass an SSH key safely? | Protected File variable, path passed to --private-key, known_hosts kept on |
| How do you stop deploys from feature branches? | rules on $CI_DEFAULT_BRANCH, protected branch, protected variables |
| How do you add approval for production? | when: manual on the job, plus protected environments on higher tiers |
| What if two people deploy at once? | resource_group serialises jobs for that environment |

#### A weak answer and a strong one

> I put ansible-playbook in the script section and add the password as a variable.

> Our .gitlab-ci.yml has lint, check and deploy stages. Merge requests run ansible-lint and a --check --diff against staging. Merges to main deploy staging automatically, and production is a manual job with a resource_group. The SSH key and vault password are protected File variables, so feature branches never see them, and the runner sits inside our VPC so servers stay private.

The strong answer explains the flow, the secret handling and the network design, and each part invites a follow up the candidate can handle.

---

## 11. Try This Today

You can do this on the GitLab.com Free tier in about 30 minutes using a hosted runner.

- **Create a project:** with an `inventory.ini` containing `localhost ansible_connection=local` and a playbook that uses `ansible.builtin.debug` to print a message.
- **Add .gitlab-ci.yml:** with `image: python:3.12`, a lint job that runs `pip install ansible-core ansible-lint` then `ansible-lint`, and a run job that runs the playbook.
- **Add a File variable:** named `VAULT_PASS`, encrypt one variable with `ansible-vault encrypt_string`, and pass `--vault-password-file "$VAULT_PASS"`.
- **Then experiment:** make the run job `when: manual`, add `environment: name: lab`, and watch it appear under Operate > Environments.

---

## 12. Key Takeaways

- GitLab CI reads .gitlab-ci.yml and runs jobs on runners, so playbooks run from a known commit with a full log.
- Bake Ansible and collections into a pinned image instead of installing them in every job.
- Store SSH keys and vault passwords as File variables, and protect the production ones.
- Run --check --diff on merge requests, deploy from main only, and make production manual with a resource_group.
- Use a self managed runner inside your network when servers have private IPs.
- Next up is **Running Playbooks in Pipelines**, which covers the rules every CI platform shares: non interactive runs, exit codes, pinned versions and safe flags.
