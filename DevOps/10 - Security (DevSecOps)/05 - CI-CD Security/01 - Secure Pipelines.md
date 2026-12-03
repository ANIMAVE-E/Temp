# Secure Pipelines

*Security (DevSecOps) › CI/CD Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-secure-pipelines

Arjun ran DevOps for a logistics startup in Pune that shipped a public JavaScript SDK so partner stores could book pickups. The SDK repo lived on GitHub, used GitHub Actions, and anyone on the internet could open a pull request. To make life easy for contributors, someone had switched the test workflow to `pull_request_target` so forked pull requests could post coverage comments. The same workflow had two repository secrets in it: an AWS access key and secret key for a user with `AdministratorAccess`.

On a Saturday night a stranger opened a pull request that changed one line in `package.json`. The `test` script now sent every environment variable to a server abroad before running the real tests. The workflow checked out the pull request code, ran `npm test` with the keys in its environment, and the tests passed. Within 20 minutes the key was launching 48 GPU instances in a region the company had never used. The AWS budget alert fired 11 hours later. The bill was ₹3.8 lakh, and Arjun spent Sunday deleting instances and rotating keys.

No zero day was needed. The pipeline had too much power and trusted code it should not have trusted.

![Map of this topic. A black header node reads Secure Pipelines and points to a dashed box with six parts. Attack paths, how pipelines get abused. Untrusted pull requests, forks and pwn requests. Least privilege token, the permissions block. Gated deploys, environments and reviewers. Pinned actions, commit SHA not tags. Interview questions, what they really ask.](../images/security-devsecops-secure-pipelines/1796026171871-997083312.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Secure Pipeline Means

> 💡 **In one line**
> 
> A secure pipeline is a CI/CD workflow that runs only trusted code with the least access it needs, cannot be quietly changed, and cannot push anything to production without review.

Your pipeline holds the keys to everything. It can read the source code, it has credentials for the cloud account, and it can deploy to production. An attacker who controls a pipeline step does not need to break into a server. The pipeline will deploy their code for them.

That is why security teams now treat CI/CD as production infrastructure. The OWASP Top 10 CI/CD Security Risks list exists for exactly this reason, and supply chain frameworks like SLSA focus on how builds are run and who can change them. The ideas apply to GitLab CI, Jenkins and Azure Pipelines too; the examples use GitHub Actions.

> If your pipeline can deploy to production, then anyone who can change your pipeline can deploy to production.

---

## 2. How Attackers Break Into Pipelines

Most real pipeline incidents follow a handful of patterns.

| Attack path | What happens | Main defence |
|---|---|---|
| Poisoned pipeline execution | Attacker changes a build script, test or Makefile in a pull request, and the pipeline runs it | Never run untrusted code with secrets present |
| Compromised third party action | A tag like v4 is moved to malicious code that steals secrets | Pin actions to a full commit SHA |
| Script injection | A PR title or branch name is pasted into a shell command and executes | Pass untrusted input through environment variables |
| Over privileged token | The job token can push code, edit releases or approve PRs | Set permissions to read by default |
| Long lived cloud keys | A leaked key works for months from anywhere | Use OIDC for short lived credentials |
| Persistent self hosted runner | Malware from one job stays on the machine for the next job | Use ephemeral runners, never self hosted on public repos |

This is not theory. In March 2025 the widely used `tj-actions/changed-files` action was compromised and its version tags were pointed at code that printed CI secrets into build logs. Teams that had pinned the action to a commit SHA were not affected.

---

## 3. The Secure Pipeline Blueprint

A secure pipeline separates the part that tests untrusted code from the part that touches production. Each stage gets only the access its job needs.

![Secure pipeline blueprint from top to bottom. A pull request from a branch or a fork goes to a test job with a read only token and no secrets. Then review and merge, highlighted in yellow, with branch protection and CODEOWNERS. Then the deploy job waits for production environment approval, also yellow. Then a short lived cloud role through OIDC that lasts one hour and can touch one bucket. At the bottom in black is production, where only reviewed code lands.](../images/security-devsecops-secure-pipelines/1796026172903-269430288.png)

*Untrusted code is tested without secrets. Only reviewed code on main reaches the job that holds deploy access.*

- **Test stage:** runs on every pull request, including forks, with a read only token and no secrets at all.
- **Merge gate:** branch protection or rulesets require a review and passing checks before anything reaches `main`.
- **Deploy stage:** runs only on `main`, waits for an approval on a protected environment, and gets cloud access that expires within the hour.

---

## 4. Least Privilege for the Job Token

Every GitHub Actions job gets an automatic `GITHUB_TOKEN`. Older repositories and organisations often still have it set to read and write for everything. Set the default to read only at the top of the workflow and grant extra scopes only to the job that needs them.

```yaml
permissions:
  contents: read

jobs:
  deploy:
    permissions:
      contents: read
      id-token: write
```

*The top level block applies to every job. The deploy job adds `id-token: write` so it can request an OIDC token, and nothing else.*

You can also check the repository default from the command line with the GitHub CLI. This is a read only call.

```bash
gh api repos/shipfast/booking-sdk/actions/permissions/workflow
```

```plaintext
{"default_workflow_permissions":"read","can_approve_pull_request_reviews":false}
```

If you see `write` there, change it under Settings, Actions, General, Workflow permissions, or at the organisation level so every new repo starts safe. Keep `can_approve_pull_request_reviews` false, otherwise a workflow can approve its own pull request.

---

## 5. Pin Third Party Actions to a Commit SHA

A tag like `@v5` is a movable label. Whoever controls that repository can point it at different code tomorrow. A full 40 character commit SHA cannot be moved, so the code you reviewed is the code you run.

```bash
git ls-remote https://github.com/actions/checkout refs/tags/v5.0.0
```

*Look up the commit behind a release tag. This only reads public data from GitHub.*

```plaintext
08c6903cd8c0fde910a37f88322edcfb5dd907a8	refs/tags/v5.0.0
```

```yaml
steps:
  - uses: actions/checkout@08c6903cd8c0fde910a37f88322edcfb5dd907a8
    with:
      persist-credentials: false
```

*Pinned to a SHA. `persist-credentials: false` stops the token from being saved in `.git/config` where later steps could read it.*

Pinning does not mean freezing forever. Turn on Dependabot or Renovate for the `github-actions` ecosystem and they will open pull requests that bump the SHA when a new release comes out, so a human reviews each change. Organisation admins can also require SHA pinning through the allowed actions policy.

---

## 6. Untrusted Pull Requests and Script Injection

The choice of trigger decides whether fork code runs next to your secrets. This is the exact mistake from Arjun's story.

![Decision flow for pull request triggers. A black header asks which trigger runs the job. Left branch, pull_request: fork code runs with no secrets. Right branch in yellow, pull_request_target: runs in the base repository context with secrets present. From there a node asks whether it checks out the PR head. If yes, a black node says pwn request, attacker code sees secrets. If no, a white node says acceptable, label or comment only.](../images/security-devsecops-secure-pipelines/1796026173704-374008761.png)

*pull_request_target is safe only when it never runs code from the pull request.*

| Trigger | Code it runs | Secrets available to forks | Token for forks |
|---|---|---|---|
| pull_request | The pull request's merge commit | No | Read only |
| pull_request_target | The base branch workflow, in the base repo context | Yes | Can be read and write |
| push | The pushed commit | Yes, but only people with write access can push | As configured |

The second trap is script injection. Values such as the pull request title, issue body and branch name are written by outsiders. If you paste them straight into `run:`, the shell executes them. actionlint catches this. Here is real output from running it on Arjun's old workflow on a Mac with actionlint 1.7.

```bash
actionlint .github/workflows/old.yml
```

```plaintext
.github/workflows/old.yml:13:32: "github.event.pull_request.title" is potentially untrusted. avoid using it directly in inline scripts. instead, pass it through an environment variable. see https://docs.github.com/en/actions/reference/security/secure-use#good-practices-for-mitigating-script-injection-attacks for more details [expression]
   |
13 |       - run: echo "Testing ${{ github.event.pull_request.title }}"
   |                                ^~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
```

```yaml
- name: Print PR title safely
  env:
    PR_TITLE: ${{ github.event.pull_request.title }}
  run: echo "Testing $PR_TITLE"
```

*The value now arrives as data in an environment variable, so the shell never parses it as code.*

---

## 7. Gated Deploys and Safe Runners

A GitHub **environment** named `production` can require named reviewers, a wait timer, and allow deploys only from protected branches. Environment secrets are released to a job only after those rules pass. On public repositories this works on every plan; for private repositories, check that your plan includes required reviewers.

- **Branch protection or rulesets:** require one or two approving reviews, passing status checks and no force pushes on `main`.
- **CODEOWNERS:** make the platform team a required reviewer for `.github/workflows/` so nobody can quietly edit the pipeline itself.
- **GitHub hosted runners:** give each job a fresh virtual machine that is destroyed afterwards. This is the safest default.
- **Self hosted runners:** never attach them to public repositories. If you need them, run them as ephemeral runners, for example with Actions Runner Controller on Kubernetes, so each job gets a clean machine.
- **Timeouts:** set `timeout-minutes` so a hijacked job cannot mine crypto on your runner for six hours.

> **Note**
> 
> OIDC lets the deploy job swap a signed GitHub token for a cloud role that expires on its own, so there is no stored cloud key to steal. The next topic, Credential Management, covers the trust policy in detail.

---

## 8. Arjun's Pipeline, Rebuilt

Arjun rewrote the workflow the following week. These were the steps, in order.

1. **Kill the blast radius:** deactivate and delete the leaked access keys, then delete the IAM user that owned them.
2. **Switch the trigger:** replace `pull_request_target` with `pull_request` for tests, so fork code never sees secrets.
3. **Read only by default:** add `permissions: contents: read` at the top and set the org default to read.
4. **Pin every action:** replace tags with commit SHAs and turn on Dependabot for `github-actions`.
5. **Gate the deploy:** create a `production` environment with two required reviewers and deploys from `main` only.
6. **Replace keys with OIDC:** an IAM role that only allows `s3:PutObject`, `s3:DeleteObject` and `s3:ListBucket` on one bucket.
7. **Lint every change:** run actionlint in CI and make the platform team code owners of the workflows folder.

```yaml
name: ci
on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  test:
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@08c6903cd8c0fde910a37f88322edcfb5dd907a8
        with:
          persist-credentials: false
      - uses: actions/setup-node@a0853c24544627f65ddf259abe73b1d18a591444
        with:
          node-version: 22
      - name: Print PR title safely
        if: github.event_name == 'pull_request'
        env:
          PR_TITLE: ${{ github.event.pull_request.title }}
        run: echo "Testing $PR_TITLE"
      - run: npm ci --ignore-scripts
      - run: npm test

  deploy:
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    needs: test
    runs-on: ubuntu-24.04
    environment: production
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: actions/checkout@08c6903cd8c0fde910a37f88322edcfb5dd907a8
        with:
          persist-credentials: false
      - uses: actions/setup-node@a0853c24544627f65ddf259abe73b1d18a591444
        with:
          node-version: 22
      - uses: aws-actions/configure-aws-credentials@a03048d87541d1d9fcf2ecf528a4a65ba9bd7838
        with:
          role-to-assume: arn:aws:iam::111122223333:role/gh-deploy-shipfast-web
          aws-region: ap-south-1
      - run: npm ci --ignore-scripts && npm run build
      - run: aws s3 sync dist s3://shipfast-web --delete
```

*The full hardened workflow. It passes actionlint and yamllint. `--ignore-scripts` stops dependency install hooks from running during install.*

A month later a contributor opened a pull request that tried the same trick on `package.json`. The tests ran in a fresh VM with no secrets and a read only token. The script had nothing to send, and the reviewer closed the pull request in two minutes.

> 💡 **What changed**
> 
> Arjun did not add a fancy security product. The pipeline simply stopped trusting code it had not reviewed, and stopped holding power it did not need. Those two ideas cover most of pipeline security.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a private repo still runs code from every dependency and every action you pull in.
- Reality: tags can be moved at any time; only a full commit SHA is fixed.
- Reality: masking hides a secret in logs, but a malicious step can still send it over the network.
- Reality: a read only default with per job grants costs nothing and removes whole attack paths.

**❌ Cons**

- Myth: our repo is private, so the pipeline is safe.
- Myth: pinning to v4 is the same as pinning a version.
- Myth: GitHub masks secrets, so leaking them is impossible.
- Myth: least privilege tokens will break our builds.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| pull_request_target with a checkout of the PR head | Fork code runs with your secrets | Use pull_request for anything that runs PR code |
| No permissions block | The token may have write access to the repo | Start every workflow with contents: read |
| Referencing actions by tag | A hijacked tag runs new code on your next build | Pin to a full commit SHA and let Dependabot bump it |
| PR title or branch name inside run: | Shell injection from an outsider | Pass it through env and quote the variable |
| Self hosted runner on a public repo | Anyone can run code on your machine | Use GitHub hosted or ephemeral runners |
| Static admin keys as repo secrets | One leak gives full cloud access for months | OIDC with a narrow role per deploy target |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why is a pipeline a high value target? | It holds source access, cloud credentials and deploy rights in one place |
| pull_request vs pull_request_target? | Which context runs, whether secrets are present, and the pwn request pattern |
| How do you secure third party actions? | Pin to commit SHA, allow list in org policy, Dependabot to update, review diffs |
| What is script injection in Actions? | Untrusted event fields expanded inside run, fixed by passing through env |
| How do you stop unreviewed deploys? | Branch protection, CODEOWNERS on workflows, environments with required reviewers |

#### A weak answer and a strong one

> We keep our secrets in GitHub secrets, so our pipeline is secure.

> I treat the pipeline as production. Tests for pull requests run with a read only token and no secrets, and I avoid pull_request_target for anything that runs PR code. Every action is pinned to a commit SHA, and Dependabot proposes updates. Deploys run only from main behind a production environment with required reviewers, using OIDC for a one hour role scoped to one bucket. After the tj-actions incident in 2025 we checked our pins and were not affected.

The strong answer covers untrusted code, supply chain, access and review, and ties them to a real event.

---

## 11. Try This Today

Harden one of your own repositories in about 30 minutes. A free GitHub account is enough.

- **Install actionlint:** with `brew install actionlint` or download a release binary, then run `actionlint` in the repo root and fix every warning.
- **Add a permissions block:** put `permissions: contents: read` at the top of each workflow and push. Note which jobs fail and grant only what they need.
- **Pin one action:** look up its SHA with `git ls-remote` and replace the tag.
- **Enable Dependabot:** add `.github/dependabot.yml` with `package-ecosystem: github-actions` and a weekly schedule.
- **Create an environment:** add a `production` environment with yourself as a required reviewer on a public test repo and watch a deploy job wait for approval.

---

## 12. Key Takeaways

- A pipeline that can deploy to production is production, and deserves the same care.
- Never run pull request code where secrets are present; pull_request_target plus a PR checkout is the classic pwn request.
- Start every workflow with a read only token and grant extra permissions per job.
- Pin third party actions to a full commit SHA and update them through reviewed pull requests.
- Gate deploys with branch protection, CODEOWNERS on workflows and environments with required reviewers.
- Next up is **Credential Management**, which shows how to give that deploy job short lived, narrowly scoped access instead of stored keys.
