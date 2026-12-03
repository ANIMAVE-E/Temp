# Secret Management

*CI/CD › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-secret-management

Vihaan was a platform engineer at a digital lending startup in Gurugram. A banking partner asked for a security review before renewing their contract, and one question on the form looked simple: *list every place your production database password is stored*. Vihaan expected to write three or four lines. The search took two full days.

The same Postgres password turned up in 23 places. Nine GitLab project variables across different services, six `.env` files on EC2 servers, four Jenkins credentials left from an old setup, three Slack messages and one file committed to Git in 2023 that was still in the history. A contractor who had left eight months earlier had used it too. Nobody had changed the password in 19 months, because changing it meant editing 23 places and hoping nothing broke on a weekend. Vihaan realised the company did not have a secrets problem in one place. It had no secret management at all.

![Map of this topic. A black header node labelled Secret Management points to six parts. The lifecycle, create to revoke. Central managers, Vault and cloud stores. Secret sprawl, one password in 23 places. Secret scanning, catch leaks early. GitLab variables, masked, protected and scoped. And interview questions, what they really ask.](../images/ci-cd-secret-management/1796025636161-734722228.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secret Management Covers

> 💡 **In one line**
> 
> Secret management is the practice of controlling every password, token, key and certificate across its whole life: who creates it, where it is stored, which jobs and people receive it, how often it changes, and how fast it can be revoked when it leaks.

Earlier in the course you learned how to use a secret inside a pipeline: store it as a variable, mask it, pass it to a step. This topic takes the wider view. A pipeline is only one consumer. The same database password is also used by the running app, by a migration script, by an engineer debugging at night. Managing it means answering, at any moment, three questions: **where is it**, **who can read it**, and **how quickly can we change it**.

The goal is not zero secrets. Some systems still need passwords. The goal is a small number of well known copies, each with an owner, each easy to rotate.

---

## 2. Secret Sprawl: How One Password Ends Up in 23 Places

**Secret sprawl** is what happens when every team copies a credential to wherever it is needed at that moment. Nobody does anything obviously wrong. Each copy solves a real problem on a busy day. Over two years they add up.

| Where Vihaan found copies | How it got there | Why it is risky |
|---|---|---|
| 9 GitLab project variables | Each service added its own copy | Rotation means editing 9 settings pages |
| 6 .env files on servers | Quick fix during an outage | Anyone with SSH can read them; backups copy them |
| 4 Jenkins credentials | Old CI system never cleaned up | Forgotten systems are rarely patched |
| 3 Slack messages | "Can you send me the DB password?" | Searchable by everyone in the workspace for years |
| 1 file in Git history | Committed in 2023, deleted a week later | Deleting a file does not remove it from history |

Sprawl has two costs. The *blast radius* grows, because every copy is another way in. And *rotation becomes scary*, so it stops happening, which means a leaked value stays valid for months.

---

## 3. The Secret Lifecycle

![Secret lifecycle in two rows. First row: Create, random and owned. Store, in one encrypted place, highlighted in yellow. Deliver, only where needed. Second row: Use, never logged. Rotate, on a schedule or after a leak, also yellow. Revoke and audit, the old value is dead, shown as the black final node.](../images/ci-cd-secret-management/1796025636987-709177251.png)

*Every secret goes through these six stages. Most incidents come from skipping one.*

- **Create:** generate values with a tool, for example `openssl rand -base64 32`, never invent them. Record an owner team.
- **Store:** one source of truth that encrypts at rest and logs every read, such as HashiCorp Vault, AWS Secrets Manager, Azure Key Vault or Google Cloud Secret Manager.
- **Deliver:** give the value only to the job, environment and branch that need it, as late as possible.
- **Use:** keep it in memory or a temporary file; never print it, never bake it into an image.
- **Rotate:** replace it on a schedule and immediately after any suspected leak. The rotation topic later in the course covers this in depth.
- **Revoke and audit:** kill old values and keep a log of who or what read the secret and when.

---

## 4. Storing Secrets in GitLab CI Variables

For many teams, GitLab CI/CD variables are the first store. They are fine for a modest number of secrets if you use the protection options properly. In **Settings > CI/CD > Variables**, each variable has these options:

| Option | What it does | Use it for |
|---|---|---|
| Visibility: Masked | Replaces the value with [MASKED] in job logs | Every secret; the value must be at least 8 characters on one line |
| Visibility: Masked and hidden | Also hides the value in the settings UI after saving | Secrets nobody should read back from the UI |
| Protect variable | Only available to pipelines on protected branches and tags | Production credentials |
| Environment scope | Only jobs whose environment matches can read it | production vs staging values with the same key |
| Type: File | Writes the value to a temp file and puts the path in the variable | Kubeconfigs, certificates, JSON keys |

Teams that manage many projects usually create variables through the REST API from a reviewed script, not by hand. The token needs the `api` scope and Maintainer access.

```bash
curl --request POST --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  "https://gitlab.com/api/v4/projects/48213907/variables" \
  --form "key=DATABASE_PASSWORD" \
  --form "value=$NEW_DB_PASSWORD" \
  --form "masked=true" \
  --form "protected=true" \
  --form "environment_scope=production"
```

*Creates a masked, protected variable that only production jobs on protected refs can read.*

> **Note**
> 
> Masking is a safety net, not a wall. A job can still send a secret to an outside server, write it to an artifact, or print it base64 encoded, and the mask will not catch any of those. Protection and environment scope decide who gets the value in the first place, and that matters more.

---

## 5. Fetching From a Central Secrets Manager

Copies in GitLab variables still count as copies. The stronger pattern is to keep the secret in one central manager and let the job fetch it at run time, proving its identity with a short lived token that GitLab signs. No long lived Vault or cloud credential is stored in GitLab at all.

![Flow from top to bottom. The deploy job starts and GitLab issues a signed VAULT_ID_TOKEN. Vault JWT login checks the project, the ref and whether the branch is protected, highlighted in yellow. Vault returns a short lived token valid for 5 minutes. The job reads one secret, the password field at kv production/db. The value is delivered to the job as a temporary file, also yellow. The deploy runs with no stored password in GitLab, shown as the black outcome node.](../images/ci-cd-secret-management/1796025638590-307755741.png)

*The job proves who it is; Vault decides what it may read.*

#### Vault side: trust GitLab, allow one path

```bash
vault auth enable jwt

vault write auth/jwt/config \
  oidc_discovery_url="https://gitlab.com" \
  bound_issuer="https://gitlab.com"

vault policy write lending-api-prod - <<'EOF'
path "kv/data/production/db" {
  capabilities = ["read"]
}
EOF

vault write auth/jwt/role/lending-api-prod - <<'EOF'
{
  "role_type": "jwt",
  "policies": ["lending-api-prod"],
  "token_explicit_max_ttl": 300,
  "user_claim": "user_email",
  "bound_audiences": "https://vault.example.com",
  "bound_claims": {
    "project_id": "48213907",
    "ref": "main",
    "ref_type": "branch",
    "ref_protected": "true"
  }
}
EOF
```

*Run once by a Vault admin. Only protected main branch pipelines of one project can use this role, and the token lasts 5 minutes.*

#### GitLab side: the secrets keyword

```yaml
deploy-production:
  stage: deploy
  image: alpine:3.20
  id_tokens:
    VAULT_ID_TOKEN:
      aud: https://vault.example.com
  secrets:
    DATABASE_PASSWORD:
      vault: production/db/password@kv
      token: $VAULT_ID_TOKEN
  variables:
    VAULT_SERVER_URL: https://vault.example.com
    VAULT_AUTH_ROLE: lending-api-prod
    VAULT_AUTH_PATH: jwt
  environment:
    name: production
  resource_group: production
  script:
    - ./scripts/migrate.sh --password-file "$DATABASE_PASSWORD"
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      when: manual
```

*GitLab Premium and Ultimate fetch the secret before the script runs.*

Three details catch people out. `production/db/password@kv` means the `password` field of the secret at `production/db` in the engine mounted at `kv`. By default GitLab delivers the value as a **file** and puts the file path in `$DATABASE_PASSWORD`; add `file: false` if you need the raw value. And the Vault role's `bound_claims` are what stop a feature branch pipeline from reading production secrets.

On the Free tier, the same flow works with the Vault CLI inside the job, still using the `id_tokens` block:

```bash
export VAULT_ADDR="https://vault.example.com"
VAULT_TOKEN="$(vault write -field=token auth/jwt/login role=lending-api-prod jwt="$VAULT_ID_TOKEN")"
export VAULT_TOKEN
DATABASE_PASSWORD="$(vault kv get -field=password -mount=kv production/db)"
export DATABASE_PASSWORD
```

*Log in with the GitLab ID token, then read one field.*

| Store | Best for | Rotation support | Pipeline access |
|---|---|---|---|
| GitLab CI/CD variables | Small teams, few secrets | Manual or by API | Built in |
| HashiCorp Vault | Many teams, many clouds, dynamic secrets | Built in, including dynamic database users | id_tokens with JWT auth |
| AWS Secrets Manager | Workloads on AWS | Built in with Lambda rotation | OIDC role, then the AWS CLI |
| Azure Key Vault | Workloads on Azure | Built in for keys and certificates | Workload identity federation |
| Google Cloud Secret Manager | Workloads on Google Cloud | Rotation schedules with notifications | Workload Identity Federation |

---

## 6. Secret Scanning: Catch Leaks Before They Spread

Even with a good store, people will paste secrets into code by accident. Scanning catches that early. **Gitleaks** is a popular open source scanner that checks commits against hundreds of patterns for keys and tokens. Start by scanning the whole history once:

```bash
gitleaks git --redact --verbose .
```

*Run from the repository root. --redact hides the actual secret value in the output.*

On Vihaan's repository the output looked like this; commit IDs and counts will differ for you.

```plaintext
Finding:     DB_PASSWORD=REDACTED
Secret:      REDACTED
RuleID:      generic-api-key
Entropy:     4.12
File:        deploy/.env.production
Line:        3
Commit:      9c41d7e2a0b6f3e1d5c8a7b9e0f1a2b3c4d5e6f7
Author:      Rohit
Email:       rohit@example.com
Date:        2023-06-14T11:02:51Z
Fingerprint: 9c41d7e2a0b6f3e1d5c8a7b9e0f1a2b3c4d5e6f7:deploy/.env.production:generic-api-key:3

11:42AM INF 1873 commits scanned.
11:42AM INF scanned ~48210000 bytes (48.21 MB) in 3.2s
11:42AM WRN leaks found: 1
```

Then make it a gate on every merge request, scanning only the new commits:

```yaml
gitleaks:
  stage: test
  image:
    name: zricethezav/gitleaks:v8.28.0
    entrypoint: [""]
  variables:
    GIT_DEPTH: 0
  script:
    - gitleaks git --redact --verbose --log-opts="$CI_MERGE_REQUEST_DIFF_BASE_SHA..$CI_COMMIT_SHA" .
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
```

*Gitleaks exits with code 1 when it finds a leak, which fails the job and blocks the merge.*

GitLab also ships a Secret Detection CI template, added with `include: - template: Jobs/Secret-Detection.gitlab-ci.yml`, which runs on every tier. Showing its findings in the merge request security widget needs Ultimate, and Ultimate also offers **secret push protection**, which rejects a push that contains known secret types before it ever reaches the repository.

---

## 7. When a Secret Leaks

Speed matters more than tidiness. Attackers scan public repositories within minutes of a push. The order of steps is the whole lesson:

1. **Rotate or revoke first:** create a new value in the central store and disable the old one. Assume it is already compromised.
2. **Update consumers:** with a central store this is one change; with sprawl it is a hunt.
3. **Check the logs:** look at database, cloud and Vault audit logs for use of the old value since the leak.
4. **Clean the source:** remove it from code, then from Git history with a tool such as `git filter-repo` if needed. This step comes last, because rewriting history does not undo copies others already cloned.
5. **Write it down:** a short blameless note on how it leaked and which control would have caught it.

> 💡 **What changed**
> 
> Vihaan moved the database password into Vault, deleted all 23 copies and gave every pipeline a Vault role bound to its own project and protected branch. Gitleaks now runs on every merge request and has stopped four accidental commits in three months. The first planned rotation took 20 minutes on a Tuesday afternoon instead of a dreaded weekend, and the answer on the banking partner's form became one line: *one place, Vault, read access logged*.

---

## 8. Common Myths

**✅ Pros**

- Reality: masking only hides values in logs; it does not stop a job from sending them elsewhere.
- Reality: a secret deleted in a later commit is still in Git history and every clone.
- Reality: private repositories leak through forks, laptops, backups and former staff.
- Reality: a central store with short lived job tokens means fewer copies to protect.

**❌ Cons**

- Myth: a masked variable cannot leak.
- Myth: deleting the file removes the leaked secret.
- Myth: secrets are safe in a private repository.
- Myth: a secrets manager is just one more place to protect.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying a secret into every project | Rotation becomes a 23 step hunt | One central store, fetched at run time |
| Production secrets not protected | Any feature branch pipeline can read them | Protect variable plus environment scope, or bound_claims |
| Cleaning Git history before rotating | The leaked value still works meanwhile | Rotate first, clean later |
| Sharing secrets in chat | Searchable copies live for years | Share access to the store, not the value |
| No owner for a secret | Nobody knows if it can be changed | Record an owner team for every secret |
| Scanning only once | New leaks slip in next week | Run gitleaks on every merge request |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is secret sprawl? | Many unmanaged copies, larger blast radius, rotation becomes hard |
| How do you give a pipeline a secret without storing it in CI? | Short lived ID token, JWT or OIDC login to Vault or the cloud, fetch at run time |
| Is masking enough? | No; it hides logs only, so add protection, scope and least privilege |
| A key was pushed to GitHub. What do you do first? | Revoke or rotate immediately, then check logs, then clean history |
| How do you prevent leaks? | gitleaks or Secret Detection on merge requests, push protection, pre-commit hooks |

#### A weak answer and a strong one

> We keep our secrets in GitLab variables and they are masked, so they are safe.

> We treat secrets as having a lifecycle. Each one has an owner and lives in Vault, and pipelines fetch it at run time with a GitLab ID token, so the Vault role is bound to the project and protected branch and the token expires in 5 minutes. Masking is a backup for logs, not the main control. Gitleaks runs on every merge request. When a key leaks we rotate first and clean history later. At my last company that took a password from 23 copies to one, and rotation from a weekend to 20 minutes.

The strong answer shows the whole lifecycle, names the controls that actually limit access and gives a measured result.

---

## 11. Try This Today

All free, in about 30 minutes.

- **Scan:** install gitleaks from its GitHub releases page and run `gitleaks git --redact --verbose .` on a few of your own repositories. You may be surprised.
- **Practise safely:** in a throwaway repository, commit a fake key such as an `AKIA` style string, run the scan, and see the finding.
- **Vault:** run `vault server -dev` locally, then `vault kv put secret/demo password=$(openssl rand -base64 24)` and `vault kv get -field=password secret/demo`. Dev mode keeps everything in memory, so it is only for learning.
- **GitLab:** in a free GitLab.com project, create a variable with Masked and hidden visibility, protect it, and check that a pipeline on an unprotected branch cannot see it.

---

## 12. Key Takeaways

- Secret management covers the whole lifecycle: create, store, deliver, use, rotate, revoke and audit.
- Secret sprawl grows the blast radius and makes rotation so painful that it stops happening.
- Use masked, protected, environment scoped variables at minimum; masking alone is not protection.
- Prefer one central store fetched at run time with short lived job tokens bound to project and branch.
- Scan every merge request for leaks, and when one happens, rotate first and clean history later.
- Next up is **Credentials**, which looks at the identity a pipeline uses to reach clouds, registries and servers, and why short lived federated credentials beat long lived keys.
