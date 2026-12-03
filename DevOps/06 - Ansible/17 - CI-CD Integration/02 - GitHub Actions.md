# GitHub Actions

*Ansible › CI/CD Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-github-actions

Kartik was the only DevOps engineer at a direct to consumer skincare brand in Jaipur. The store ran on 10 EC2 instances in the Mumbai region, 3 for staging and 7 for production, all set up by Ansible playbooks kept in a GitHub repository. The playbooks were shared, but the power to run them was not. The SSH key and the vault password lived on exactly one machine: Kartik's laptop.

On the first evening of the Diwali sale, a coupon bug started charging customers full price at checkout. A developer had the fix merged by 8:15 PM. Kartik was on a train to Udaipur for a cousin's wedding, with no network for long stretches. Nobody else could deploy. It took 2 hours and 40 minutes before Kartik reached a station with signal, and the team later estimated about ₹3.1 lakh in abandoned carts.

The founder's message the next morning was short: no single person should be the only key. The code was already on GitHub, so GitHub Actions was the obvious place to run Ansible. This lesson follows how Kartik built it.

![Map of this topic. At the top is GitHub Actions. Below it are six parts: workflows and runners, covering events, jobs and steps. The deploy workflow, staging and then production. A runner in the VPC, self-hosted and labelled. Kartik's Diwali fix, one laptop and one key. Secrets and environments, with reviewers on production. And interview questions, what they really ask.](../images/ansible-github-actions/1796033209186-252912921.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What GitHub Actions Means for Ansible

> 💡 **In one line**
> 
> GitHub Actions runs workflow files from `.github/workflows/` in your repository when events like a pull request or a push happen, so `ansible-playbook` runs on a runner from a reviewed commit, with secrets from GitHub, approvals on production and a log of every run.

If you have done the Jenkins topic, the ideas carry over directly. A **workflow** is the pipeline. It has **jobs**, each job runs on a **runner**, and each job is a list of **steps**. Instead of a credentials store you have **secrets**, and instead of an input step you have **environments** with required reviewers.

Ansible itself does not change. The same command you would type on a laptop runs inside a step.

---

## 2. Choosing Where the Playbook Runs

Ansible needs SSH access to your servers, and that decides which runner you use.

|  | GitHub hosted runner | Self-hosted runner |
|---|---|---|
| Where it runs | A fresh VM managed by GitHub | A machine you manage, for example an EC2 instance |
| Reaches private IPs | No, only public addresses | Yes, if it sits in your VPC |
| Network rules needed | SSH open to changing GitHub IP ranges | Only outbound HTTPS to GitHub |
| Tools installed | Many tools, versions change over time | Exactly what you install |
| Good for | Lint and syntax checks | Dry runs and deployments |
| Public repositories | Safe to use | Avoid; pull requests from forks could run code on it |

Kartik split the work. Lint runs on a GitHub hosted `ubuntu-24.04` runner. Anything that touches servers runs on a small self-hosted runner in a private subnet of the same VPC, registered with the extra label `ansible-vpc`.

![Architecture with a self-hosted runner. The self-hosted runner, highlighted in yellow, is an EC2 instance in a private subnet. It polls GitHub Actions for jobs over HTTPS, and GitHub Actions queues the job and holds the secrets. From the runner, SSH on port 22 goes to the staging servers, 3 EC2 instances, and to the production servers, 7 EC2 instances.](../images/ansible-github-actions/1796033218556-704022725.png)

*The runner makes outbound connections only. No server has SSH open to the internet.*

> **Note**
> 
> A self-hosted runner reuses the same machine for every job. Install Ansible fresh into the job's temporary folder, or bake pinned versions into the runner image, so one job cannot leave surprises for the next.

---

## 3. Secrets and Environments

In the repository settings, Kartik created two **environments**, `staging` and `production`. Each holds its own copy of three secrets with the same names:

- **SSH_PRIVATE_KEY:** the private key of the `deploy` user for that environment.
- **SSH_KNOWN_HOSTS:** the host keys of those servers, collected once with `ssh-keyscan` and checked by hand.
- **VAULT_PASSWORD:** the Ansible Vault password for that environment's encrypted variables.

Because the names match, one workflow file serves both environments. The job's `environment:` line decides which values it receives. On the production environment Kartik added two protection rules: **required reviewers**, so a named person must approve each run, and **deployment branches** limited to `main`.

GitHub masks secret values in logs and does not pass secrets to workflows triggered from forks. Protection rules are free on public repositories; for private ones, check which rules your GitHub plan includes.

---

## 4. The Reusable Ansible Workflow

To avoid copying the same steps three times, Kartik wrote one **reusable workflow** that other workflows call with `workflow_call`.

```yaml
name: ansible-run

on:
  workflow_call:
    inputs:
      environment:
        required: true
        type: string
      check_only:
        required: false
        type: boolean
        default: false

permissions:
  contents: read

jobs:
  run:
    runs-on: [self-hosted, linux, ansible-vpc]
    environment: ${{ inputs.environment }}
    concurrency:
      group: ansible-${{ inputs.environment }}-${{ inputs.check_only && 'check' || 'apply' }}
      cancel-in-progress: false
    steps:
      - uses: actions/checkout@v5

      - name: Install pinned Ansible
        run: |
          python3 -m venv "$RUNNER_TEMP/venv"
          "$RUNNER_TEMP/venv/bin/pip" install -r requirements.txt
          "$RUNNER_TEMP/venv/bin/ansible-galaxy" collection install -r requirements.yml
          echo "$RUNNER_TEMP/venv/bin" >> "$GITHUB_PATH"

      - name: Write SSH key and vault password
        env:
          SSH_KEY: ${{ secrets.SSH_PRIVATE_KEY }}
          KNOWN_HOSTS: ${{ secrets.SSH_KNOWN_HOSTS }}
          VAULT_PASS: ${{ secrets.VAULT_PASSWORD }}
        run: |
          umask 077
          mkdir -p ~/.ssh
          printf '%s\n' "$SSH_KEY" > "$RUNNER_TEMP/deploy_key"
          printf '%s\n' "$KNOWN_HOSTS" > ~/.ssh/known_hosts
          printf '%s' "$VAULT_PASS" > "$RUNNER_TEMP/vault_pass"

      - name: Run the playbook
        env:
          TARGET: ${{ inputs.environment }}
          CHECK_ONLY: ${{ inputs.check_only }}
        run: |
          args=(-i "inventories/$TARGET/hosts.ini" site.yml
            --private-key "$RUNNER_TEMP/deploy_key"
            --vault-password-file "$RUNNER_TEMP/vault_pass"
            -e "app_version=$GITHUB_SHA")
          if [ "$CHECK_ONLY" = "true" ]; then
            args+=(--check --diff)
          fi
          ansible-playbook "${args[@]}"

      - name: Remove secrets from disk
        if: always()
        run: rm -f "$RUNNER_TEMP/deploy_key" "$RUNNER_TEMP/vault_pass"
```

*`.github/workflows/ansible-run.yml`. It takes the environment name and a flag for check mode.*

- **runs-on:** the three labels pick the self-hosted runner inside the VPC.
- **concurrency:** only one apply per environment runs at a time. A second one waits, and if a third arrives, GitHub keeps only the newest waiting run.
- **Install pinned Ansible:** a fresh venv in `$RUNNER_TEMP` from the pinned `requirements.txt`, added to the PATH for later steps through `$GITHUB_PATH`.
- **env for secrets:** secrets go into environment variables and the script reads them. Writing `${{ secrets.X }}` straight into a `run` script pastes the value into the script text, which is how script injection bugs happen.
- **umask 077:** the key and password files are readable only by the runner user.
- **if: always():** the cleanup step runs even when the playbook fails.

---

## 5. Pull Requests and Deploys

Two small workflows call the reusable one. The first runs on every pull request to `main`.

```yaml
name: ansible-check

on:
  pull_request:
    branches: [main]

permissions:
  contents: read

jobs:
  lint:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - run: ansible-galaxy collection install -r requirements.yml
      - run: ansible-lint
      - run: ansible-playbook -i inventories/staging/hosts.ini site.yml --syntax-check

  dry-run:
    needs: lint
    uses: ./.github/workflows/ansible-run.yml
    with:
      environment: staging
      check_only: true
    secrets: inherit
```

*`.github/workflows/ansible-check.yml`. Lint on a GitHub hosted runner, then a staging dry run on the VPC runner.*

The second runs when a change lands on `main`, or when someone starts it by hand from the Actions tab.

```yaml
name: deploy

on:
  push:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: read

jobs:
  staging:
    uses: ./.github/workflows/ansible-run.yml
    with:
      environment: staging
    secrets: inherit

  production:
    needs: staging
    uses: ./.github/workflows/ansible-run.yml
    with:
      environment: production
    secrets: inherit
```

*`.github/workflows/deploy.yml`. `secrets: inherit` passes the caller's secrets on, and each called job reads its environment's secrets.*

All three files pass `actionlint`, which also runs shellcheck on every `run` script. Run it locally before pushing workflow changes.

![Deploy flow in two rows. First row: a push to main after a reviewed pull request starts the staging job with environment staging, and staging is updated with a clean play recap. Second row: the production job waits for required reviewers, highlighted in yellow. A reviewer approves from the web or the mobile app. Production is deployed with the same commit as staging.](../images/ansible-github-actions/1796033222370-797232177.png)

*Staging always goes first, and production runs the exact commit that staging just ran.*

---

## 6. What a Run Looks Like

While the production job waits, the run page shows a banner saying review is required, with a **Review deployments** button for the listed reviewers. After approval, the *Run the playbook* step prints normal Ansible output. Here is the end of that step from one of Kartik's runs, trimmed to three hosts; your hosts and counts will differ.

```plaintext
TASK [app : Restart the storefront service] ************************************
changed: [prod-web-01]
changed: [prod-web-02]
changed: [prod-web-03]

PLAY RECAP *********************************************************************
prod-web-01                : ok=21   changed=4    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0
prod-web-02                : ok=21   changed=4    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0
prod-web-03                : ok=21   changed=4    unreachable=0    failed=0    skipped=3    rescued=0    ignored=0
```

If any host shows `failed` or `unreachable` above zero, `ansible-playbook` exits with a non zero code, the step turns red and the job fails. The cleanup step still runs because of `if: always()`.

---

## 7. Kartik's Diwali Fix, Replayed Properly

At the next big sale, a pricing bug appeared again. This time Kartik was at a family dinner, and it did not matter.

1. **Fix:** a developer opens a pull request with the fix.
2. **Check:** `ansible-check` lints the playbooks and runs a staging dry run; both pass in about 4 minutes.
3. **Review and merge:** a teammate approves and merges to `main`.
4. **Staging:** `deploy` starts on its own and updates the 3 staging servers.
5. **Approve:** the production job waits; Kartik approves from the GitHub mobile app in under a minute.
6. **Production:** the same commit rolls out to all 7 servers, and the checkout works again 22 minutes after the bug was reported.

> 💡 **What changed**
> 
> The playbooks and servers were the same. What changed was where the keys lived. Secrets moved from one laptop into GitHub environments, so the team could deploy without Kartik's machine, while production still needed a named person to say yes.

---

## 8. Common Myths

**✅ Pros**

- Reality: install a pinned Ansible version yourself; do not rely on whatever a runner image happens to include.
- Reality: a self-hosted runner in your VPC needs only outbound HTTPS, so SSH stays private.
- Reality: environments with required reviewers give you a real approval gate.
- Reality: a reusable workflow keeps one copy of the steps for every environment.

**❌ Cons**

- Myth: GitHub hosted runners always come with the right Ansible version.
- Myth: you must open SSH to the internet so GitHub can reach your servers.
- Myth: GitHub Actions cannot do manual approvals like Jenkins can.
- Myth: each environment needs its own copy of the whole workflow.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing ${{ secrets.X }} inside run scripts | Values are pasted into the script text | Pass secrets through env and read the variable |
| Using StrictHostKeyChecking=no | A spoofed server is trusted silently | Store known_hosts as a secret |
| Self-hosted runner on a public repo | Fork pull requests can run code inside your network | Keep self-hosted runners for private repos |
| No concurrency group | Two pushes deploy over each other | Add concurrency per environment |
| Repository secrets for production | Any workflow can read them | Use environment secrets with reviewers |
| Skipping cleanup on failure | Key files stay on a shared runner | Add a cleanup step with if: always() |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it mixes CI basics with security choices.

| Question | What a strong answer includes |
|---|---|
| How do you run Ansible in GitHub Actions? | Workflow in .github/workflows, pinned install, secrets via env, ansible-playbook step |
| How do you reach private servers? | Self-hosted runner in the VPC, outbound HTTPS only |
| How do you gate production? | Environment with required reviewers and branch rules |
| How do you keep secrets safe? | Environment secrets, env variables, umask, cleanup with if: always() |
| How do you stop overlapping deploys? | A concurrency group per environment with cancel-in-progress false |

#### A weak answer and a strong one

> I add a workflow that installs Ansible with pip and runs the playbook with the vault password from secrets.

> Pull requests run ansible-lint on a hosted runner and a check mode dry run on a self-hosted runner in our VPC. A merge to main calls a reusable workflow for staging, then production, which waits for required reviewers. Secrets are environment secrets passed through env, a concurrency group stops overlapping runs, and cleanup runs with if: always(). It removed our single laptop bottleneck during a sale.

The strong answer explains where the runner sits, how secrets flow and how production is protected, then ties it to a real outcome.

---

## 11. Try This Today

Everything here is free on a personal GitHub account and your own machine.

- **Create a repo:** make a private repository with a tiny playbook that targets `localhost` and writes a file under `/tmp`.
- **Lint on pull requests:** add a workflow that runs `ansible-lint` and `--syntax-check` on `ubuntu-24.04`, open a pull request and watch it run.
- **Add a runner:** register your laptop or a free tier VM as a self-hosted runner from **Settings**, **Actions**, **Runners**, and run the playbook there.
- **Use an environment:** create an environment called `lab` with a `VAULT_PASSWORD` secret, encrypt one variable with `ansible-vault`, and read it in the job through `env`.
- **Check your workflows:** install actionlint and run it in the repository before every push.

---

## 12. Key Takeaways

- GitHub Actions runs ansible-playbook from workflow files in .github/workflows, triggered by pull requests and pushes.
- Use hosted runners for lint and a self-hosted runner inside your VPC for anything that touches servers.
- Keep keys and vault passwords in environment secrets, pass them through env and clean up with if: always().
- Environments with required reviewers and a concurrency group make production deploys safe.
- A reusable workflow keeps one set of steps for staging, production and pull request dry runs.
- Next up is **GitLab CI**, which builds the same lint, dry run and manual production flow with .gitlab-ci.yml, runners and CI/CD variables.
