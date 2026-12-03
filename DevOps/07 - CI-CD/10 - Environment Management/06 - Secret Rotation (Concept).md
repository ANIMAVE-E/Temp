# Secret Rotation (Concept)

*CI/CD › Environment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-secret-rotation-concept

Aanya was the only SRE at an edtech company in Pune that served about 1.8 lakh students. One Monday morning the security team found the main PostgreSQL password inside a `.env` file that a former contractor had pushed to a public GitHub fork. The password had not changed in three years. The instruction was simple: rotate it within 24 hours.

Aanya changed the password at 11 PM, expecting a five minute job. Within seconds, 7 of the 11 services started throwing `password authentication failed`. The old value was copied into 26 places: GitHub Actions secrets, Kubernetes Secrets, two cron jobs on an EC2 box and one developer's laptop config that someone had quietly reused in production. Students saw login errors for 52 minutes while Aanya hunted down every copy. The lesson was clear: rotation must be designed, not improvised.

![Map of this topic. A black header node called Secret Rotation points to six parts. What rotation means, replace before it leaks. Rotation in pipelines, fetch and never copy. Why secrets must rotate, leaks, leavers and audits. Aanya's rotation fix, zero failed logins. The rotation lifecycle, create, switch and revoke. Interview questions, what they really ask.](../images/ci-cd-secret-rotation-concept/1796024569058-783067534.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secret Rotation Means

> 💡 **In one line**
> 
> Secret rotation is the planned, repeatable process of replacing a password, key, token or certificate with a new value and retiring the old one, without breaking the systems that depend on it.

A secret is anything that proves identity or unlocks data: database passwords, cloud access keys, API tokens, SSH keys, TLS certificates and signing keys. Rotation does not mean "change it when something goes wrong". It means every secret has an owner, a schedule and a tested way to swap it.

Good rotation has two properties. It is **routine**, so it happens on a schedule like every 30 or 90 days. And it is **non disruptive**, so users never notice. Aanya's midnight change was neither. It was a one time emergency with no plan for the consumers.

---

## 2. Why Secrets Must Rotate

A secret that never changes keeps every past leak alive forever. Rotation limits how long a leaked value stays useful.

- **Leaks you never noticed:** secrets end up in Git history, build logs, screenshots, chat messages and laptop backups. Rotation quietly kills those copies.
- **People leave:** contractors and employees who once saw a password still know it. Rotating after offboarding removes that access.
- **Smaller blast radius:** if an attacker steals a key that expires in 30 days or one hour, the window for damage is small.
- **Audits and compliance:** auditors for standards such as PCI DSS, SOC 2 and ISO 27001 routinely ask how secrets are rotated and expect evidence.
- **Practice for emergencies:** a team that rotates every month can rotate in ten minutes during an incident. Aanya's team needed 52 minutes of outage.

---

## 3. What Gets Rotated and How Often

Different secrets carry different risk, so they get different schedules. These are common starting points, not laws. Your security team or auditor may set stricter ones.

| Secret type | Typical example | Common rotation approach | Better long term option |
|---|---|---|---|
| Database password | PostgreSQL app user | Every 30 to 90 days with a secrets manager | Dynamic credentials or IAM database authentication |
| Cloud access keys | AWS IAM user key in CI | Every 90 days at most | OIDC federation with temporary credentials |
| Third party API token | Payment gateway or SMS API key | When the provider allows, plus on any leak | Scoped keys with expiry dates |
| TLS certificate | Website certificate | Before expiry, often automated | ACME clients like cert-manager or Certbot |
| SSH keys | Deploy key for servers | Yearly or on staff change | Short lived SSH certificates |
| Personal access token | GitHub PAT used by a bot | Set an expiry date and renew | GitHub App installation tokens |

The best secret to rotate is one that already expires by itself.

---

## 4. The Rotation Lifecycle

Every safe rotation follows the same shape: the new secret works *before* the old one stops working. That overlap is what keeps users from seeing errors.

![Rotation lifecycle in two rows. First row from left to right: Create, the new value is stored as pending. Set, the database takes the new value. Test, a login with the new value works. The Test step leads down to the second row: Promote, the new value becomes current. Refresh, apps and pipelines pick up the new value. Revoke old, the old value dies, shown as the final outcome.](../images/ci-cd-secret-rotation-concept/1796024569877-858755833.png)

*The new secret is proven to work before anyone switches to it, and the old one is revoked last.*

The labels in the diagram come from **AWS Secrets Manager**, which tracks versions of a secret with staging labels. `AWSCURRENT` is the version apps should use, `AWSPENDING` is the one being prepared and `AWSPREVIOUS` is the last good one, kept so you can roll back. Its rotation Lambda runs four steps named `createSecret`, `setSecret`, `testSecret` and `finishSecret`, which match the boxes above.

#### Single user versus alternating users

- **Single user:** the same database user gets a new password. Simple, but connections opened with the old password may fail briefly during the switch.
- **Alternating users:** two users, such as `app_user` and `app_user_clone`, take turns. One is changed while the other keeps serving traffic, so there is no gap. AWS offers both strategies for its database rotation functions.

> **Note**
> 
> Azure Key Vault and Google Cloud Secret Manager follow the same idea with versions: you add a new version, move consumers to it and then disable the old version.

---

## 5. Rotation in a CI/CD Pipeline

Pipelines are where rotation usually breaks, because CI tools encourage you to paste a secret into settings once and forget it. That pasted value is a **copy**, and copies go stale the moment the real secret rotates.

![Decision flow for a pipeline secret. A pipeline job starts to deploy to production. The key question in yellow: where does the secret come from? If it was copied into CI settings, the path ends at a grey box, a stale copy that breaks after rotation. If it is fetched at runtime, the job asks the secrets manager, which returns the current version, and the deploy works after every rotation, shown as the final outcome.](../images/ci-cd-secret-rotation-concept/1796024570700-277619758.png)

*Fetch secrets when the job runs. A stored copy is one more place you must remember to update.*

The fix has two parts. First, the pipeline should prove its identity with a short lived token instead of a stored cloud key. Second, it should read the real secret from the secrets manager at the moment it needs it. This GitHub Actions workflow does both.

```yaml
name: deploy
on:
  push:
    branches: [main]
  workflow_dispatch:
permissions:
  id-token: write
  contents: read
jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-deploy-web
          aws-region: ap-south-1
      - name: Read database secret at deploy time
        run: |
          aws secretsmanager get-secret-value \
            --secret-id prod/web/db \
            --query SecretString --output text > /dev/null
          echo "Fetched the current version of prod/web/db"
```

*`id-token: write` lets the job request an OIDC token. The AWS action swaps it for temporary keys, so there is no stored AWS key to rotate at all.*

`get-secret-value` returns the `AWSCURRENT` version by default, so the job always gets the latest rotated value.

---

## 6. Hands On: Turning On Automatic Rotation

For a secret that lives in AWS Secrets Manager, you attach a rotation function and a schedule. AWS publishes ready made rotation functions for RDS, Aurora, Redshift and DocumentDB.

```bash
aws secretsmanager rotate-secret \
  --secret-id prod/web/db \
  --rotation-lambda-arn arn:aws:lambda:ap-south-1:123456789012:function:web-db-rotation \
  --rotation-rules AutomaticallyAfterDays=30
```

*Turns on rotation every 30 days and also starts the first rotation right away.*

```bash
aws secretsmanager describe-secret --secret-id prod/web/db
```

*Shows whether rotation is on and which version holds which label.*

On a test account the output looks like this. Your ARNs, IDs and dates will differ.

```plaintext
{
    "ARN": "arn:aws:secretsmanager:ap-south-1:123456789012:secret:prod/web/db-Xr4k2T",
    "Name": "prod/web/db",
    "RotationEnabled": true,
    "RotationLambdaARN": "arn:aws:lambda:ap-south-1:123456789012:function:web-db-rotation",
    "RotationRules": {
        "AutomaticallyAfterDays": 30
    },
    "LastRotatedDate": "2026-11-30T03:00:12.418000+05:30",
    "NextRotationDate": "2026-12-30T05:29:59+05:30",
    "VersionIdsToStages": {
        "6d2c1f0e-8a41-4c7b-9f3e-2b7a5d9e1c44": [
            "AWSCURRENT"
        ],
        "b91e7a35-0c2d-4f68-a1b4-7e5f3c8d2a10": [
            "AWSPREVIOUS"
        ]
    }
}
```

#### When you still have a stored key

Some tools cannot use OIDC yet, so a machine user key lives in CI settings. You can still rotate it safely, because an IAM user can hold two access keys at once. This script creates the second key, updates GitHub and triggers a test deploy.

```bash
#!/usr/bin/env bash
set -euo pipefail

USER_NAME="ci-deployer"
REPO="acme-learn/web-app"

KEY_COUNT=$(aws iam list-access-keys --user-name "$USER_NAME" \
  --query 'length(AccessKeyMetadata)' --output text)
if [ "$KEY_COUNT" -ge 2 ]; then
  echo "User already has two keys. Delete the inactive one first." >&2
  exit 1
fi

read -r NEW_KEY_ID NEW_SECRET < <(aws iam create-access-key --user-name "$USER_NAME" \
  --query 'AccessKey.[AccessKeyId,SecretAccessKey]' --output text)

gh secret set AWS_ACCESS_KEY_ID --repo "$REPO" --env production --body "$NEW_KEY_ID"
gh secret set AWS_SECRET_ACCESS_KEY --repo "$REPO" --env production --body "$NEW_SECRET"
gh workflow run deploy.yml --repo "$REPO" --ref main

echo "New key $NEW_KEY_ID is live in GitHub. Watch the test deploy before retiring the old key."
```

*rotate-ci-key.sh: the new key goes live first and the old key keeps working until you retire it.*

Once the test deploy is green, retire the old key in two steps. Deactivating first gives you an undo button for a day or two.

```bash
aws iam update-access-key --user-name ci-deployer --access-key-id AKIAEXAMPLEOLDKEY123 --status Inactive
aws iam delete-access-key --user-name ci-deployer --access-key-id AKIAEXAMPLEOLDKEY123
```

---

## 7. Manual, Scheduled and Dynamic Secrets Compared

|  | Manual rotation | Scheduled rotation | Dynamic short lived secrets |
|---|---|---|---|
| How it works | A person changes the value and updates every copy | A secrets manager rotates on a timer | A fresh credential is created per job or per app and expires itself |
| Typical lifetime | Months or years in practice | 30 to 90 days | Minutes to hours |
| Risk of outage | High, copies are missed | Low if apps fetch at runtime | Very low, nothing is shared |
| Example tools | Spreadsheet and a reminder | AWS Secrets Manager, Azure Key Vault | HashiCorp Vault database secrets engine, OIDC |
| Effort to set up | None up front, painful later | Moderate | Higher, but pays off fastest |

With Vault's database secrets engine, an app asks for credentials and Vault creates a brand new database user with a lease. On a lab Vault server the response looks like this.

```bash
vault read database/creds/web-app
```

```plaintext
Key                Value
---                -----
lease_id           database/creds/web-app/2f6a614c-4aa2-7b19-24b9-ad944a8d4de6
lease_duration     1h
lease_renewable    true
password           A1a-9kVq2xR7mTz3pLw0
username           v-token-web-app-x3k2b9QpLm7Tz-1764480012
```

When the one hour lease ends, Vault drops that user. There is nothing left to rotate because nothing lives long enough to matter.

---

## 8. Aanya's Rotation, Done Properly

Three weeks after the incident, Aanya rebuilt how the company handled the database password. The next scheduled rotation ran at 3 AM on a weekday, and nobody noticed. That was the whole point.

1. **Find every copy:** searched all repos, CI settings and Kubernetes namespaces for the old value and listed 26 consumers.
2. **One source of truth:** moved the password into AWS Secrets Manager as `prod/web/db` and deleted the 26 copies.
3. **Fetch, do not copy:** services read the secret at startup and again on an authentication error. Pipelines used OIDC and read it at deploy time.
4. **Alternating users:** set up `app_user` and `app_user_clone` so one always works during a switch.
5. **Schedule it:** turned on rotation every 30 days with `rotate-secret`.
6. **Watch it:** added an alarm on failed rotation events and on login failures, so a broken rotation pages someone in minutes.

> 💡 **What changed**
> 
> The password still changes every month. What changed is that no system holds its own copy, the new value is tested before it goes live and the old value stays valid during the overlap. Rotation went from a scary midnight job to a background task.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: a secret nobody has leaked yet may already be sitting in an old log or fork.
- Reality: a well designed rotation causes zero downtime because the old and new values overlap.
- Reality: OIDC removes the stored cloud key, but database passwords and API tokens still need a plan.
- Reality: changing the value is the easy part; updating every consumer is the real work.

**❌ Cons**

- Myth: if a secret has never leaked, there is no reason to rotate it.
- Myth: rotation always means a maintenance window.
- Myth: once you use OIDC, rotation is no longer your problem.
- Myth: rotation just means typing a new password into the console.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Revoking the old secret first | Every consumer fails until updated | Create and test the new one, then revoke the old |
| Copying secrets into many CI settings | Copies go stale and break after rotation | Fetch from one secrets manager at runtime |
| Caching a secret forever in the app | App keeps the old password until restart | Refresh on auth failure or on a short timer |
| Rotating without monitoring | A failed rotation goes unnoticed for weeks | Alert on rotation failures and login errors |
| Deleting the old key at once | No quick rollback if something breaks | Deactivate first, delete after a day or two |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is secret rotation and why do it? | Replace and retire secrets on a schedule; limits leak lifetime, handles leavers, satisfies audits |
| How do you rotate without downtime? | Overlap: create, test, switch consumers, then revoke; alternating users or two keys |
| How do pipelines stay in sync after rotation? | Fetch from a secrets manager at runtime instead of storing copies; OIDC for cloud access |
| A key leaked on GitHub. What do you do? | Revoke or rotate immediately, check access logs for misuse, remove it from history, add secret scanning |
| What is better than rotation? | Short lived dynamic credentials that expire by themselves |

#### A weak answer and a strong one

> We change our passwords every few months and update them in Jenkins.

> Rotation is replacing a secret on a schedule without breaking consumers. I keep one source of truth in Secrets Manager, apps and pipelines fetch the current version at runtime, and the new value is tested before the old one is revoked, using alternating users for the database. For cloud access in CI we use OIDC, so there is no stored key at all. After a password leaked at my last company, this cut our rotation from a 52 minute outage to a silent 3 AM job.

---

## 11. Try This Today

You can practise versioned secrets for free with HashiCorp Vault in dev mode on your own laptop. Dev mode keeps data in memory and is only for learning.

- **Start Vault:** install Vault, run `vault server -dev` in one terminal and keep it open.
- **Point the CLI at it:** in a second terminal run `export VAULT_ADDR='http://127.0.0.1:8200'`.
- **Store version 1:** `vault kv put secret/web api_key=v1-old`.
- **Rotate to version 2:** `vault kv put secret/web api_key=v2-new`.
- **Compare:** `vault kv get -field=api_key secret/web` returns the new value, while `vault kv get -version=1 -field=api_key secret/web` still shows the old one for rollback.

---

## 12. Key Takeaways

- Secret rotation replaces and retires secrets on a schedule, so a leaked value stops being useful.
- Safe rotation always overlaps: create, test, switch consumers, then revoke the old value.
- Keep one source of truth and fetch secrets at runtime; every stored copy is a future outage.
- Prefer secrets that expire by themselves, such as OIDC tokens and Vault dynamic credentials.
- Monitor rotations, because a failed one is as dangerous as no rotation at all.
- Next up is **Pipeline Stages**, which shows how a pipeline is split into ordered stages like build, test and deploy, and why that order matters.
