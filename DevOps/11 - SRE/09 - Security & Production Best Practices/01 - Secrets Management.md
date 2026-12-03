# Secrets Management

*SRE › Security & Production Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-secrets-management

Aarav was one of four SREs at a food delivery startup in Hyderabad, looking after 45 microservices on Amazon EKS. On a Tuesday afternoon, a developer pushed a branch to a public GitHub repo by mistake. Inside it was a `.env` file with the production orders database password and a payment gateway key. GitHub's secret scanning flagged the payment key within six minutes. The database password nobody flagged, because it was just a string.

Changing the password took Aarav 3 hours and 20 minutes. The same password was copied into 11 services across three repos, two cron jobs and one ConfigMap that someone had forgotten about. When Aarav finally changed it on the database, four services still had the old value and started failing. Orders failed for 38 minutes in the evening rush, and the finance team later put the loss at around ₹9 lakh. The leak itself did no damage. The slow, messy rotation did.

That night Aarav wrote one line in the postmortem: *we do not have a secrets problem, we have a secrets management problem.* This lesson follows what Aarav built next.

![Map of this topic. A black header node, Secrets Management, points to six parts. What a secret is: keys, passwords and tokens. External Secrets Operator: from the vault to the pod with nothing in Git. Where secrets live: Vault and Secrets Manager. Rotation and leaks: Aarav's 38 minute outage. Kubernetes Secrets: base64 is not encryption. Interview questions: what they really ask.](../images/sre-secrets-management/1796025386631-986214944.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secrets Management Actually Is

> 💡 **In one line**
> 
> Secrets management is the practice of keeping every password, key, token and certificate in one access controlled, audited store, handing it to workloads at run time instead of copying it into code or config, and being able to rotate or revoke it quickly without an outage.

A **secret** is any value that grants access. Database passwords, cloud access keys, API tokens for payment gateways, TLS private keys, SSH keys, webhook signing keys and OAuth client secrets are all secrets. A database hostname or a feature flag is configuration, not a secret, and it belongs in normal config.

Good secrets management answers four questions: *where is it stored, who can read it, who read it last, and how fast can we change it?* Aarav's team could answer none of them for the orders password.

---

## 2. Why This Is an SRE Problem, Not Just a Security One

Security teams care that secrets do not leak. SREs care about what happens next, because a leak forces a rotation, and a badly designed rotation is an outage. Certificates and tokens also expire on their own, and an expired secret looks exactly like a broken service at 3 AM.

| Where secrets usually hide | Why it hurts | How it shows up in an incident |
|---|---|---|
| Hardcoded in source code | Every clone and fork has a copy forever | Rotation needs a code change and a deploy |
| .env files copied between laptops | No record of who has the value | You cannot tell how far a leak spread |
| ConfigMaps and plain YAML in Git | Anyone with repo access can read them | Forgotten copies keep the old value |
| CI/CD variables in many projects | Each copy must be updated by hand | Pipelines fail after rotation |

The SRE goal is simple: **one source of truth per secret, read at run time, with an audit log**.

---

## 3. Where Secrets Should Live

A real store encrypts values, controls access by identity, logs every read and supports rotation. These are the common choices.

| Tool | Best fit | Rotation support | Audit trail |
|---|---|---|---|
| AWS Secrets Manager | Workloads on AWS, RDS passwords | Built in, with Lambda or managed rotation | AWS CloudTrail |
| AWS Systems Manager Parameter Store | Cheap config plus a few SecureString values | None built in | AWS CloudTrail |
| Azure Key Vault | Workloads on Azure, certificates | Rotation policies for keys and some secrets | Azure Monitor logs |
| Google Cloud Secret Manager | Workloads on Google Cloud | Rotation schedules that notify you through Pub/Sub | Cloud Audit Logs |
| HashiCorp Vault or OpenBao | Multi cloud, on premises, dynamic secrets | Dynamic secrets and leases | Vault audit devices |
| SOPS with age or KMS | Encrypted files kept in Git for GitOps | Manual re encrypt | Git history plus KMS logs |

Aarav's team ran on AWS, so AWS Secrets Manager became the source of truth. Reading a secret with the right IAM role looks like this:

```bash
aws secretsmanager get-secret-value \
  --secret-id prod/orders/db \
  --query SecretString \
  --output text
```

*Reads the current version. IAM controls access and CloudTrail records every call.*

```plaintext
{"username":"orders_app","password":"q7Vt2LmX9pRkW4zN","host":"orders-prod.cluster-c8x2abc.ap-south-1.rds.amazonaws.com","port":5432}
```

The values above are made up. Only the application role and a small break glass group should be allowed to run this.

---

## 4. Kubernetes Secrets: Base64 Is Not Encryption

A Kubernetes `Secret` looks scrambled, but it is only base64 encoded. Anyone with `get` on Secrets in that namespace can read it in one line.

```bash
kubectl get secret orders-db -n orders \
  -o jsonpath='{.data.password}' | base64 -d
```

*Prints the decoded password. No key is needed, only RBAC permission to read the Secret.*

```plaintext
q7Vt2LmX9pRkW4zN
```

Three things make Kubernetes Secrets safe enough to use:

- **Encryption at rest:** the API server should encrypt Secrets in etcd with a KMS provider. Amazon EKS turns on envelope encryption of Kubernetes API data by default on recent versions, and you can bring your own KMS key.
- **Tight RBAC:** very few people and service accounts should have `get`, `list` or `watch` on Secrets. Note that `list` returns full values too.
- **Never commit them to Git:** generate Secrets from a real store instead.

---

## 5. Pulling Secrets Into Kubernetes With External Secrets Operator

The **External Secrets Operator** (ESO) is an open source controller that reads values from a store like AWS Secrets Manager, Vault or Azure Key Vault and writes them into normal Kubernetes Secrets. Git only holds a pointer, never the value.

![Top to bottom flow. AWS Secrets Manager holds prod/orders/db and is the source of truth, in yellow. The External Secrets Operator reads it every hour using IRSA. It writes a Kubernetes Secret called orders-db in namespace orders. The pod reads the file /etc/secrets/password. At the bottom, in black, the orders database login works and nothing is stored in Git.](../images/sre-secrets-management/1796025387576-96019701.png)

*The value flows from the store to the pod at run time.*

```yaml
apiVersion: external-secrets.io/v1
kind: ClusterSecretStore
metadata:
  name: aws-secrets-manager
spec:
  provider:
    aws:
      service: SecretsManager
      region: ap-south-1
      auth:
        jwt:
          serviceAccountRef:
            name: external-secrets
            namespace: external-secrets
---
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: orders-db
  namespace: orders
spec:
  refreshInterval: 1h
  secretStoreRef:
    name: aws-secrets-manager
    kind: ClusterSecretStore
  target:
    name: orders-db
    creationPolicy: Owner
  data:
    - secretKey: password
      remoteRef:
        key: prod/orders/db
        property: password
```

*The ClusterSecretStore says how to reach AWS. The ExternalSecret says which value to copy and how often to refresh it.*

`refreshInterval: 1h` means a rotated password reaches the cluster within an hour, or sooner if you force a sync. ESO uses IRSA, so it gets an IAM role scoped to `prod/orders/*` and no long lived access key exists anywhere.

#### Mount the Secret as a file, not an environment variable

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: orders
spec:
  replicas: 3
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: orders-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/orders-api:2.14.0
          volumeMounts:
            - name: db-secret
              mountPath: /etc/secrets
              readOnly: true
      volumes:
        - name: db-secret
          secret:
            secretName: orders-db
```

*The Secret is mounted as read only files under /etc/secrets.*

This choice matters for rotation. An environment variable keeps the old password until the pod restarts. A mounted file gets the new value within a minute or two, unless you use `subPath`, and the app reloads it on the next connection.

---

## 6. Dynamic Secrets and Rotation Without an Outage

The safest password is one that did not exist an hour ago. Vault's database secrets engine creates a new database user on demand, with a lease, and deletes it when the lease ends.

```bash
vault write database/roles/orders-ro \
  db_name=orders \
  creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}'; GRANT SELECT ON ALL TABLES IN SCHEMA public TO \"{{name}}\";" \
  default_ttl=1h \
  max_ttl=24h

vault read database/creds/orders-ro
```

*Define a read only role on the orders PostgreSQL connection, then ask for fresh credentials.*

```plaintext
Key                Value
---                -----
lease_id           database/creds/orders-ro/Hk3pX9wQz2LmV8tR4yN6bJ1c
lease_duration     1h
lease_renewable    true
password           mB7-xQ2vLp9TzK4wR8sN
username           v-token-orders-ro-Ab3kPq9Xw2Lm7Rt1-1764480123
```

That is the output shape from a Vault server with the database engine set up; your values will differ. If these credentials leak, they die with the lease.

![Lifecycle of a dynamic secret in two rows. First row: the app starts and logs in to Vault, Vault makes a new database user, highlighted in yellow, and the app gets credentials with a 1 hour lease. Second row: the app renews the lease while running, the lease ends when the app is gone or the max TTL is reached, highlighted in yellow, and finally, in black, the user is dropped so leaked credentials are useless.](../images/sre-secrets-management/1796025388368-249515873.png)

*Dynamic secrets are created on demand and deleted on their own. Nothing long lived exists to leak.*

#### Rotating a static secret safely

Not every system supports dynamic secrets. For static ones, AWS Secrets Manager rotates using staging labels: the new value is created as `AWSPENDING`, tested, and then promoted to `AWSCURRENT`, while the old one stays as `AWSPREVIOUS`. For RDS, the *alternating users* strategy keeps two database users and switches between them, so the old login still works while apps pick up the new one.

```bash
aws secretsmanager rotate-secret \
  --secret-id prod/orders/db \
  --rotation-lambda-arn arn:aws:lambda:ap-south-1:123456789012:function:orders-db-rotation \
  --rotation-rules '{"ScheduleExpression": "rate(30 days)"}'
```

*Turns on scheduled rotation every 30 days and starts one rotation now.*

> 💡 **The rule that would have saved Aarav's evening**
> 
> Never change a secret in a way that breaks the old value before every consumer has the new one. Overlap is the whole trick: create the new credential, roll it out, confirm traffic is healthy, and only then revoke the old one.

---

## 7. When a Secret Leaks: Aarav's Runbook

Prevention comes first. Aarav added **gitleaks** as a pre-commit hook on every repo and turned on GitHub push protection, so most secrets are blocked before they ever leave a laptop.

```yaml
repos:
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.24.2
    hooks:
      - id: gitleaks
```

*A .pre-commit-config.yaml entry. After pre-commit install, every commit is scanned.*

```bash
gitleaks git --redact -v .
```

*Scans the whole Git history of the current repo and hides the secret values in the report.*

```plaintext
Finding:     DB_PASSWORD=REDACTED
Secret:      REDACTED
RuleID:      generic-api-key
Entropy:     3.875000
File:        services/orders/.env
Line:        4
Commit:      9f3c2a1e7b5d4c8f0a6e2b1d3c5f7a9e8b4d6c2a
Author:      dev-intern
Date:        2026-09-16T11:42:08Z
Fingerprint: 9f3c2a1e7b5d4c8f0a6e2b1d3c5f7a9e8b4d6c2a:services/orders/.env:generic-api-key:4

11:58AM INF 1482 commits scanned.
11:58AM INF scan completed in 2.41s
11:58AM WRN leaks found: 1
```

When something still slips through, this is the order Aarav's team now follows:

1. **Revoke or rotate first.** Deleting the commit does not help, because bots scrape public GitHub within minutes. The secret is burned the moment it is pushed.
2. **Use the overlap.** Run the rotation in Secrets Manager. ESO picks up the new value, pods read the mounted file, and the old value is revoked only after error rates stay flat.
3. **Check for misuse.** Search CloudTrail and the database logs for logins from unknown IPs between the push time and the revoke time.
4. **Clean the history.** Remove the file with a history rewrite tool such as git filter-repo, and ask GitHub support to clear cached views if the repo was public.
5. **Fix the cause.** Move that service to the store.

Six weeks after the outage, the team ran a planned rotation drill on the orders password during peak hours. With one source of truth, ESO and mounted files, it took 4 minutes from start to the old password being revoked, with zero failed orders. The same job had taken 3 hours and 20 minutes before.

> **Note**
> 
> Plan for break glass access. During a major incident an on call SRE may need a secret fast. Keep a small, named group that can read production secrets in an emergency, make every read go to the audit log, and review each use within 24 hours.

---

## 8. Common Myths

**✅ Pros**

- Reality: base64 is an encoding anyone can reverse; Kubernetes Secrets need encryption at rest and tight RBAC.
- Reality: a private repo is still copied to every laptop, CI runner and backup, so secrets do not belong there.
- Reality: rotation done with overlap causes no downtime, and regular drills keep it that way.
- Reality: deleting a leaked commit hides it, but the secret is already compromised and must be rotated.

**❌ Cons**

- Myth: Kubernetes Secrets are encrypted, so they are safe by default.
- Myth: secrets in a private repo are fine because only our team can see it.
- Myth: rotating passwords is risky, so it is better to change them only when forced.
- Myth: if we delete the commit quickly enough, the leak never happened.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passing secrets as environment variables | Rotated values need a restart, and env vars show up in crash dumps | Mount Secrets as read only files and reload on change |
| Using subPath for a Secret mount | The file never updates after rotation | Mount the whole Secret volume at a directory |
| Revoking the old password first | Every service still using it fails at once | Create new, roll out, verify, then revoke old |
| One shared secret for all environments | A staging leak also opens production | Separate secrets per environment and per service |
| Printing secrets in CI logs | Anyone with log access sees the value | Mask variables and never echo secrets in scripts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Are Kubernetes Secrets secure? | Base64 only, encryption at rest with KMS, RBAC on get and list, keep them out of Git |
| How do you get secrets into pods? | A store like Secrets Manager or Vault plus External Secrets Operator or the CSI driver |
| What are dynamic secrets? | Short lived credentials created on demand with a lease, revoked automatically |
| How do you rotate without downtime? | Overlap: new value, rollout, verify, revoke old; staging labels or alternating users |
| A key was pushed to GitHub. What now? | Rotate first, check logs for misuse, then clean history and fix the cause |

#### A weak answer and a strong one

> We keep our secrets in Kubernetes Secrets, and they are encrypted, so it is secure.

> Kubernetes Secrets are only base64, so we treat AWS Secrets Manager as the source of truth and sync values in with External Secrets Operator using IRSA. Secrets are mounted as files, so rotation needs no restart. We rotate with overlap, and last quarter we cut a password rotation from over three hours to four minutes with zero failed requests.

---

## 11. Try This Today

Practise the whole flow for free on your laptop in about 30 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name secrets-lab`.
- **See the base64 truth:** run `kubectl create secret generic demo --from-literal=password=Hello123`, then read it back with the jsonpath and `base64 -d` command from section 4.
- **Run Vault in dev mode:** start `vault server -dev` in a VM, then try `vault kv put secret/demo password=Hello123` and `vault kv get secret/demo`. Dev mode is for learning only.
- **Scan a repo:** install gitleaks and run `gitleaks git --redact -v .` on one of your own projects. Fix anything it finds by rotating the value first.

---

## 12. Key Takeaways

- A secret is any value that grants access, and every copy of it is one more place to fix during rotation.
- Keep one source of truth per secret in a real store such as AWS Secrets Manager, Azure Key Vault, Google Cloud Secret Manager or Vault.
- Kubernetes Secrets are base64, not encryption; add KMS encryption at rest, tight RBAC and keep them out of Git.
- External Secrets Operator syncs values into the cluster, and mounted files pick up rotations without a restart.
- Rotate with overlap and practise it, so a leak becomes a four minute drill instead of a 38 minute outage.
- Next up is **RBAC**, which shows how roles and bindings decide exactly who and what can read these secrets in the first place.
