# Secrets

*OpenShift › Configuration & Deployment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-secrets-3

Advik was a DevOps engineer at a digital lending company in Gurugram. The loans API ran on OpenShift, and the team kept every manifest in one GitLab repo that about 60 engineers and an outside vendor could read. During a rushed Friday release, someone needed the production database password in the cluster quickly, so a file called `prod-secret.yaml` went into the repo. It looked harmless, just a Secret with a value like `TGVkZ2VyI1B1bmUyMDI2`.

Three days later a compliance audit ran a secret scanner over the repo and flagged it. Anyone who ran `base64 -d` on that string got the real password. Deleting the file did not help, because it lived on in Git history and in every clone. Advik spent six hours rotating the database password and three partner API keys, and one pod that missed the new password caused a 12 minute outage on loan disbursals. The question after that week was simple: how do we deploy Secrets through Git without ever putting a secret in Git?

![Map of this topic. At the top is a black header node, Secrets, pointing to a dashed box with six parts. Base64 is not safety, why Git leaks happen, in yellow. Three safe patterns, local, sealed and external, in white. secretGenerator, dev only with an untracked file, in white. External Secrets, values from a vault, in yellow. Rotation and rollout, refresh, reload and restart, in white. Interview questions, what they really ask, in grey.](../images/openshift-secrets-3/1796030642464-770387756.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Secrets in a Deployment Workflow

> 💡 **In one line**
> 
> A Secret holds sensitive values like passwords, tokens and keys for pods to use, and in a managed deployment the Git repo describes where each value comes from, while the value itself lives somewhere safer, such as a vault, an encrypted file or an untracked local file.

Earlier lessons covered what a Secret is, its types, and how pods read it as environment variables or files. In this module, Secrets sit next to Deployments, ConfigMaps and overlays as part of the release. That creates a tension: GitOps says everything should be in Git, and security says secrets must never be in Git in plain form.

The way out is to keep a **reference** in Git and the **value** elsewhere. The rest of this lesson shows three ways to do that and how to roll pods when a secret changes.

> If a value can be decoded by anyone who can clone the repo, it is not a secret any more.

---

## 2. Base64 Is Not Protection

The `data` field of a Secret is base64 encoded only so binary values fit in YAML. Anyone can reverse it. This is exactly what the auditor did with Advik's file.

```bash
grep -rn 'DB_PASSWORD' deploy/
echo 'TGVkZ2VyI1B1bmUyMDI2' | base64 -d
```

*The first line finds the committed Secret. The second decodes it in under a second.*

```plaintext
deploy/prod/prod-secret.yaml:7:  DB_PASSWORD: TGVkZ2VyI1B1bmUyMDI2
Ledger#Pune2026
```

The same is true inside the cluster. Anyone with `get` on Secrets in the project can read every value.

```bash
oc extract secret/loans-db -n loans-prod --to=-
oc adm policy who-can get secrets -n loans-prod
```

*`oc extract` prints decoded keys. `who-can` lists every user, group and service account allowed to read them.*

```plaintext
# DB_PASSWORD
Ledger#Pune2026
# DB_USER
loans_app
```

> **Note**
> 
> Once a secret is pushed, assume it is known. Rewriting Git history removes it from the repo, but clones, forks and CI caches may still have it. The only real fix is to rotate the value.

---

## 3. Three Safe Patterns

![A black question node, where does the value live, never as plain YAML in Git, branches into three options. An untracked local file using secretGenerator, dev only, in white. Encrypted in Git using Sealed Secrets, in white. An external vault using the External Secrets Operator, in yellow. All three lead to the same black result: a Secret in the project that pods read as usual.](../images/openshift-secrets-3/1796030644202-140635778.png)

*Pods do not care which pattern you pick. They read a normal Secret either way.*

| Pattern | What is in Git | Where the value lives | Best for |
|---|---|---|---|
| secretGenerator with an untracked file | A kustomization that names db.env | A git ignored file on a laptop or CI variable | Local and dev clusters |
| Sealed Secrets | A SealedSecret encrypted with the cluster's public key | Inside Git, readable only by the controller | Small teams, one or two clusters |
| External Secrets Operator | An ExternalSecret that points at a key path | AWS Secrets Manager, Azure Key Vault, Google Secret Manager, HashiCorp Vault | Production, many clusters, rotation |
| Plain Secret YAML | The value itself, base64 encoded | Everywhere the repo is cloned | Never |

---

## 4. secretGenerator for Dev Only

For a dev cluster, Kustomize can build a Secret from a local file that Git ignores. You get the same hash suffix and automatic rollout you saw with ConfigMaps.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: loans-dev
resources:
  - ../../base
secretGenerator:
  - name: loans-db
    envs:
      - db.env
    type: Opaque
```

*overlays/dev/kustomization.yaml*

```plaintext
overlays/dev/db.env
*.env
```

*Lines in .gitignore so db.env never reaches the repo.*

The base Deployment simply says `envFrom: secretRef: name: loans-db`. Rendering the dev overlay with a local db.env gives this; the hash is real for these dev values.

```bash
oc kustomize overlays/dev
```

```plaintext
apiVersion: v1
data:
  DB_PASSWORD: ZGV2LW9ubHktQ2hhaTQy
  DB_USER: bG9hbnNfYXBw
kind: Secret
metadata:
  name: loans-db-264mbthk59
  namespace: loans-dev
type: Opaque
...
      - envFrom:
        - secretRef:
            name: loans-db-264mbthk59
```

Never commit this rendered output, since it contains the encoded values. In CI, write db.env from protected pipeline variables just before the build and delete it after.

---

## 5. External Secrets Operator for Prod

For production, Advik picked the External Secrets Operator (ESO), installed from OperatorHub. It reads values from a provider and writes a normal Secret into the project. A ClusterSecretStore says how to reach the provider. Here it is AWS Secrets Manager in the Mumbai region, using the operator's service account for short lived credentials instead of stored keys.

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
```

*Applied once per cluster by the platform team.*

```yaml
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: loans-db
spec:
  refreshInterval: 1h
  secretStoreRef:
    kind: ClusterSecretStore
    name: aws-secrets-manager
  target:
    name: loans-db
    creationPolicy: Owner
  data:
    - secretKey: DB_USER
      remoteRef:
        key: prod/loans/db
        property: username
    - secretKey: DB_PASSWORD
      remoteRef:
        key: prod/loans/db
        property: password
```

*overlays/prod/external-secret.yaml. Safe to commit: it holds a path, not a password.*

- **refreshInterval:** how often ESO reads the provider again and updates the Secret.
- **target.name:** the Secret ESO creates. It matches the name the Deployment already uses.
- **creationPolicy: Owner:** ESO owns the Secret, so deleting the ExternalSecret removes it too.
- **remoteRef:** the key path in the provider and the JSON property inside it.

The prod overlay lists `external-secret.yaml` under resources and has no secretGenerator. After a sync, on an OpenShift 4.x cluster with ESO installed, the status looks like this; your times will differ.

```bash
oc get externalsecret loans-db -n loans-prod
```

```plaintext
NAME       STORETYPE            STORE                 REFRESH INTERVAL   STATUS         READY
loans-db   ClusterSecretStore   aws-secrets-manager   1h                 SecretSynced   True
```

---

## 6. Rotation and Rolling Pods

ESO keeps the Secret name fixed, so the hash suffix trick does not apply. Pods that read the password as environment variables still hold the old value. Advik's 12 minute outage came from exactly this. The fix is a small controller that restarts workloads when their Secret changes.

![Flow in two rows. First row: rotate the password in the vault, AWS Secrets Manager, then ESO refreshes on its interval or on force-sync, in yellow, then the Secret is updated with the same name and new data. Second row: Reloader notices the Secret data changed, then a rolling restart starts new pods with no downtime, in yellow, then the black outcome, the new password is used and the old one is revoked.](../images/openshift-secrets-3/1796030646921-6034240.png)

*Rotation is only finished when every pod is using the new value.*

The prod overlay adds the open source Stakater Reloader annotation to the Deployment with a JSON patch. Reloader then does a rolling restart whenever a ConfigMap or Secret the Deployment uses changes.

```yaml
patches:
  - target:
      kind: Deployment
      name: loans-api
    patch: |-
      - op: add
        path: /metadata/annotations
        value:
          reloader.stakater.com/auto: "true"
```

*Part of overlays/prod/kustomization.yaml.*

When the password is rotated, you do not have to wait for the hourly refresh. Ask ESO to sync now and watch the rollout.

```bash
oc annotate externalsecret loans-db -n loans-prod force-sync="$(date +%s)" --overwrite
oc rollout status deployment/loans-api -n loans-prod
```

```plaintext
externalsecret.external-secrets.io/loans-db annotated
Waiting for deployment "loans-api" rollout to finish: 1 out of 2 new replicas have been updated...
Waiting for deployment "loans-api" rollout to finish: 1 old replicas are pending termination...
deployment "loans-api" successfully rolled out
```

Keep the old database password valid until the rollout finishes, then revoke it. That ordering is what turns a rotation into a non event.

---

## 7. Advik's Fix, Step by Step

1. **Rotate first:** change the database password and the three API keys, because the old values must be treated as public.
2. **Clean the repo:** remove prod-secret.yaml, add gitleaks as a pre commit hook and a CI job so the next leak is blocked before push.
3. **Store values in a vault:** put each value under a path like prod/loans/db in AWS Secrets Manager.
4. **Commit references only:** add the ExternalSecret to overlays/prod and keep secretGenerator with an ignored db.env for dev.
5. **Automate rollouts:** add the Reloader annotation and test a rotation in stage with force-sync.
6. **Tighten access:** run `oc adm policy who-can get secrets -n loans-prod` and remove the vendor group from it.

> 💡 **What changed**
> 
> Two months later the security team asked for a quarterly password rotation. Advik changed the value in AWS Secrets Manager, ran one force-sync, and both loans-api pods restarted within a minute. Nobody edited YAML, nothing new went into Git, and the repo now holds only paths, never passwords.

---

## 8. Common Myths

**✅ Pros**

- Reality: base64 is an encoding anyone can reverse in one command.
- Reality: a pushed secret is compromised; rotate it, then clean history.
- Reality: GitOps can manage secrets through references like ExternalSecret.
- Reality: env var Secrets need a rollout; a Secret update alone does nothing.

**❌ Cons**

- Myth: Secrets are encrypted because the values look scrambled.
- Myth: deleting the file and force pushing undoes the leak.
- Myth: GitOps means you must commit every Secret to the repo.
- Myth: once ESO updates the Secret, the app already uses the new password.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing Secret YAML or rendered output | Anyone with repo access can decode it | Commit ExternalSecret or SealedSecret only |
| Revoking the old password before pods restart | Pods still on the old value fail to connect | Roll out first, then revoke |
| Same vault path for every environment | Dev can read prod values | Separate paths and stores per environment |
| Giving view groups get on Secrets | Too many people can read passwords | Check who-can and keep get to the app's service account |
| Forgetting refreshInterval | Rotations take hours to arrive | Pick an interval and use force-sync for urgent changes |
| Printing secrets in CI logs | Values end up in job logs and artifacts | Mask variables and never echo db.env |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Are Kubernetes Secrets encrypted? | Base64 only in YAML; etcd encryption is a separate cluster setting; RBAC decides who can read |
| How do you do GitOps with secrets? | ExternalSecret or SealedSecret in Git, value in a vault or encrypted, never plain YAML |
| A secret was pushed to Git. What now? | Rotate immediately, then clean history, add scanning, review access |
| How do pods get a rotated password? | Volume mounts refresh slowly, env vars need a rollout; Reloader or a hash suffix |
| Sealed Secrets vs External Secrets? | Encrypted in Git with a cluster key vs fetched from a provider; ESO suits many clusters and rotation |

#### A weak answer and a strong one

> We store our Secrets in Git, but it is fine because they are base64 encoded and the repo is private.

> Base64 is only encoding, so Git holds references, not values. In prod we use the External Secrets Operator with AWS Secrets Manager; dev uses secretGenerator with a git ignored file. Reloader restarts pods when a Secret changes, and we revoke old values only after the rollout. When a password once leaked, we rotated it first and added gitleaks in CI.

The first answer describes the setup that caused the leak. The second shows the full chain: storage, delivery, rotation and what to do when things go wrong.

---

## 11. Try This Today

All of this works on a laptop with `kubectl` or `oc`, and the last step on the free Developer Sandbox for Red Hat OpenShift.

- **Decode:** create a Secret with `oc create secret generic demo --from-literal=token=abc123 --dry-run=client -o yaml` and decode the value with base64 -d.
- **Generate:** build an overlay with secretGenerator reading an ignored demo.env and render it with `kubectl kustomize`.
- **Ignore:** add the env file to .gitignore and confirm `git status` does not show it.
- **Scan:** run gitleaks on a test repo where you commit a fake token, and see it flagged.
- **Check access:** on the sandbox, run `oc auth can-i get secrets` in your project.

---

## 12. Key Takeaways

- Base64 is encoding, not encryption; a Secret in Git is a leaked secret.
- Keep references in Git and values in a vault, an encrypted SealedSecret or an ignored local file.
- External Secrets Operator writes a normal Secret from AWS, Azure, Google Cloud or Vault on a refresh interval.
- Env var Secrets need a rollout; use Reloader or hashed names, then revoke old values.
- After a leak, rotate first, then clean history and add scanning.
- Next up is **Deployment manifests**, which brings the Deployment, ConfigMaps, Secrets and overlays together into one release ready set of files.
