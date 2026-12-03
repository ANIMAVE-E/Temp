# Helm secrets

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-helm-secrets

Esha was a platform engineer at a digital lending startup in Pune. The loans API ran on an OpenShift cluster with three environments, all deployed with one Helm chart. Every Friday the team shipped a release with a single `helm upgrade`, and nobody thought twice about the file called `values-prod.yaml` sitting in the Git repo.

Then an external security audit landed. The auditor opened the repo and found the production database password in plain text in that file, unchanged for 14 months and readable by all 62 people with repo access. Worse, anyone with edit rights on the `loans-prod` project could run `helm get values` and see it too. Rotating that one password across three clusters and two batch jobs took Esha two full days and a 20 minute maintenance window on a Saturday night.

The auditor's report had one line in red: secrets must never be stored in plain text, anywhere. This lesson is how Esha met that line without giving up Helm.

![Map of this topic. At the top is a black header node, Helm secrets. It points to six parts in a dashed box. Where secrets leak: Git, flags and history. SOPS and age: encrypted in Git. Safe Secret template: required and checksum. External Secrets: vault to Secret. Release storage: one Secret per revision. Interview questions: what they really ask.](../images/openshift-helm-secrets/1796030539101-258187030.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Helm Secrets Really Means

> 💡 **In one line**
> 
> Helm secrets is the practice of getting passwords, tokens and keys into the Kubernetes Secrets your chart creates without ever keeping them in plain text in Git, in CI logs or in Helm's own release history.

Helm itself has no secret manager. A chart template can create a `Secret` object, but the value has to come from somewhere, and that somewhere is usually a values file. So the real question is not "how does Helm make a Secret" but "where does the secret value live before Helm sees it".

There are three common answers, and teams usually end up with one of them:

- **Encrypted values in Git:** files encrypted with SOPS, decrypted only at deploy time by the `helm-secrets` plugin.
- **A real vault:** AWS Secrets Manager, HashiCorp Vault or Azure Key Vault, synced into the cluster by the External Secrets Operator. The chart only ships a pointer.
- **Generated in the cluster:** random values created once by the chart and kept stable with the `lookup` function.

---

## 2. Where Secrets Leak in a Helm Workflow

Esha first listed every place the password could escape. Most teams only think of the first row.

| Leak point | How it happens | Who can see it |
|---|---|---|
| values-prod.yaml in Git | Password committed as plain text | Everyone with repo access, forever, in history |
| --set on the command line | helm upgrade --set db.password=... | Shell history and CI job logs |
| Helm release Secrets | Helm stores the values you passed in every revision | Anyone who can read Secrets in the namespace |
| helm template output | Rendered manifests saved as CI artifacts | Anyone who can download build artifacts |
| ConfigMap storage driver | HELM_DRIVER=configmap keeps releases in ConfigMaps | Users with only the view role |

Deleting the password from the latest commit fixes none of these. Git history keeps the old value, and Helm keeps up to 10 old revisions by default. Once a secret has leaked, the only real fix is to rotate it.

#### The file that started it

```yaml
replicaCount: 3
db:
  host: loans-db.prod.internal
  user: loans_app
  password: "Ln@2025Prod!"
```

*The old values-prod.yaml. Everything here is fine except the last line.*

---

## 3. Writing a Safe Secret Template

Whatever the source, the chart still needs a good Secret template. Here is the one Esha's team uses.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: {{ include "loans.fullname" . }}-db
  labels:
    {{- include "loans.labels" . | nindent 4 }}
type: Opaque
stringData:
  DB_USER: {{ .Values.db.user | quote }}
  DB_PASSWORD: {{ required "db.password is required" .Values.db.password | quote }}
```

*templates/secret.yaml. `stringData` lets you write plain strings; the API server encodes them to base64 for you.*

- **stringData:** avoids hand encoding with `b64enc`. Remember that base64 is encoding, not encryption.
- **required:** fails the render if the value is missing, instead of quietly creating an empty password.
- **quote:** keeps values like `0123` or `true` as strings.

Pods do not restart when a Secret changes. Adding a checksum annotation to the Deployment changes the pod template whenever the Secret changes, so Kubernetes rolls the pods.

```yaml
spec:
  template:
    metadata:
      annotations:
        checksum/secret: {{ include (print $.Template.BasePath "/secret.yaml") . | sha256sum }}
    spec:
      containers:
        - name: loans-api
          envFrom:
            - secretRef:
                name: {{ include "loans.fullname" . }}-db
```

*Part of templates/deployment.yaml. The annotation holds a hash, never the secret itself.*

You can check the rendered Secret locally. This output is from Helm 3 on a laptop with the old plain values file; your labels may differ.

```bash
helm template loans ./charts/loans -f values-prod.yaml --show-only templates/secret.yaml
```

```plaintext
---
# Source: loans/templates/secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: loans-db
  labels:
    app.kubernetes.io/name: loans
    app.kubernetes.io/instance: loans
type: Opaque
stringData:
  DB_USER: "loans_app"
  DB_PASSWORD: "Ln@2025Prod!"
```

If the password is missing, the `required` function stops the deploy early:

```plaintext
Error: execution error at (loans/templates/secret.yaml:10:18): db.password is required
```

---

## 4. How Helm Stores Releases

Every `helm install` or `helm upgrade` creates a revision. With the default storage driver, each revision is a Kubernetes Secret of type `helm.sh/release.v1` in the release namespace. It holds the chart, the rendered manifests and the values you supplied, gzipped and base64 encoded.

```bash
oc get secrets -n loans-prod -l owner=helm
oc get secret sh.helm.release.v1.loans.v7 -n loans-prod -o jsonpath='{.data.release}' | base64 -d | base64 -d | gzip -d | jq '.config'
```

*List release revisions, then decode one. The data is base64 twice (once by Kubernetes, once by Helm) and gzipped.*

```plaintext
NAME                          TYPE                 DATA   AGE
sh.helm.release.v1.loans.v5   helm.sh/release.v1   1      4d
sh.helm.release.v1.loans.v6   helm.sh/release.v1   1      3d
sh.helm.release.v1.loans.v7   helm.sh/release.v1   1      2h
{
  "db": {
    "host": "loans-db.prod.internal",
    "password": "Ln@2025Prod!",
    "user": "loans_app"
  },
  "replicaCount": 3
}
```

*Output from the loans-prod project before the fix. The plain password sits inside revision 7.*

This is why `helm get values loans` showed the password to anyone with edit rights. On OpenShift the `view` role cannot read Secrets, but `edit` and `admin` can. Keep the default Secret driver, keep `--history-max` small, and never pass real secrets with `--set`.

> **Note**
> 
> Encrypting values in Git does not stop them appearing in release Secrets, because Helm sees the decrypted values. Lock down who can read Secrets in production projects, and prefer the External Secrets pattern for the most sensitive values.

---

## 5. Encrypting Values With SOPS and age

**SOPS** encrypts only the values in a YAML file and leaves the keys readable, so pull request diffs still make sense. **age** is a small, modern encryption tool that SOPS uses for keys. The **helm-secrets** plugin glues them to Helm: it decrypts the file to a temporary location, runs Helm and deletes the plain copy.

![Flow of a deploy with helm-secrets, in two rows. Top row: secrets.prod.yaml, encrypted and safe in Git, goes to helm secrets, which decrypts it with the age key, highlighted in yellow, producing plain values that are temporary and deleted afterwards. Bottom row: helm upgrade renders the templates and creates the Secret loans-db in the loans-prod project, shown in black.](../images/openshift-helm-secrets/1796030546227-978115828.png)

*The plain password exists only for a few seconds, on the machine that runs the deploy.*

#### One time setup

```bash
age-keygen -o ~/.config/sops/age/keys.txt
helm plugin install https://github.com/jkroepke/helm-secrets
```

*Create an age key pair in the default location SOPS reads, then install the plugin. Pin a release version from the plugin's GitHub page in real pipelines.*

```plaintext
Public key: age1ql3z7hjy54pw3hyww5ayyfg7zqgvc7w3j2elw8zmrj2kg5sfn9aqmcac8p
Installed plugin: secrets
```

#### Tell SOPS which files and keys to encrypt

```yaml
creation_rules:
  - path_regex: secrets\..*\.yaml$
    encrypted_regex: ^(password|apiKey|token)$
    age: >-
      age1ql3z7hjy54pw3hyww5ayyfg7zqgvc7w3j2elw8zmrj2kg5sfn9aqmcac8p,
      age1x9k2c7d4e8mzp0w3rq5tnv6u8yhd2s4f7j9lk3a5c6v8b0n2m4qsq0hd3t
```

*.sops.yaml at the repo root. Two recipients: the platform team's key and the CI key. Either can decrypt.*

```bash
sops --encrypt --in-place secrets.prod.yaml
head -4 secrets.prod.yaml
```

```plaintext
db:
    password: ENC[AES256_GCM,data:x8V1qKc2Lw0pTzA=,iv:3nG0r8pYv0sTqk1mW2a9XcY4bZ7dE6fH5jK8lM0nO1Q=,tag:Q2w9Hs7Kp3Lx5Vz1Bc8Nm4==,type:str]
sops:
    age:
```

*The top of the encrypted file. Only fields matching encrypted_regex are encrypted; the sops block records recipients and a MAC that detects tampering.*

To change a value later, run `sops secrets.prod.yaml`. It opens the decrypted file in your editor and encrypts it again on save.

#### Deploying from CI

```bash
#!/usr/bin/env bash
set -euo pipefail

: "${SOPS_AGE_KEY:?SOPS_AGE_KEY must come from the CI secret store}"
NAMESPACE="loans-prod"

oc whoami
helm secrets upgrade --install loans ./charts/loans \
  --namespace "$NAMESPACE" \
  -f values-prod.yaml \
  -f secrets.prod.yaml \
  --wait --timeout 5m
helm history loans -n "$NAMESPACE" --max 3
```

*deploy-prod.sh. SOPS reads the private key from the SOPS_AGE_KEY environment variable, which the CI system injects from its own secret store.*

```plaintext
system:serviceaccount:loans-ci:deployer
Release "loans" has been upgraded. Happy Helming!
NAME: loans
LAST DEPLOYED: Mon Nov 30 10:15:48 2026
NAMESPACE: loans-prod
STATUS: deployed
REVISION: 8
TEST SUITE: None
REVISION  UPDATED                   STATUS      CHART        APP VERSION  DESCRIPTION
6         Fri Nov 27 18:40:03 2026  superseded  loans-2.3.1  2.3.1        Upgrade complete
7         Mon Nov 30 08:02:11 2026  superseded  loans-2.3.1  2.3.1        Upgrade complete
8         Mon Nov 30 10:15:48 2026  deployed    loans-2.3.2  2.3.2        Upgrade complete
```

*Typical output from an OpenShift 4 pipeline run; revision numbers and dates will differ.*

---

## 6. Keeping Secrets Out of Git With External Secrets

For production, Esha went one step further. The real database password moved into AWS Secrets Manager, and the chart now ships only an `ExternalSecret`. The External Secrets Operator, installed from OperatorHub, reads the value and creates a normal Secret that the pods use.

![Flow in two rows. Top row: the Helm chart ships an ExternalSecret. The ESO controller, in yellow, uses the store to fetch from AWS Secrets the entry prod/loans/db. Bottom row: the Secret loans-db, created by ESO and shown in yellow, is read by the loans-api pods as DB_PASSWORD, shown in black.](../images/openshift-helm-secrets/1796030547570-14829961.png)

*The chart holds a pointer. The value lives in the vault, so Helm release history never contains it.*

```yaml
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: loans-db
spec:
  refreshInterval: 1h
  secretStoreRef:
    name: aws-secrets-manager
    kind: ClusterSecretStore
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

*templates/externalsecret.yaml. Rotating the password in AWS reaches the cluster within the refresh interval, with no Helm deploy.*

#### Generated secrets with lookup

Some secrets nobody needs to know, like a session signing key. The chart can generate one, but a plain `randAlphaNum` would create a new key on every upgrade and log every user out. The `lookup` function reads the existing Secret and reuses it.

```yaml
{{- $existing := lookup "v1" "Secret" .Release.Namespace "loans-session" }}
{{- $key := randAlphaNum 32 }}
{{- if $existing }}
{{- $key = index $existing.data "SESSION_KEY" | b64dec }}
{{- end }}
apiVersion: v1
kind: Secret
metadata:
  name: loans-session
type: Opaque
stringData:
  SESSION_KEY: {{ $key | quote }}
```

*templates/session-secret.yaml. The key is created once and survives upgrades.*

One catch: `lookup` returns nothing during `helm template` and client side dry runs, because Helm does not talk to the cluster then. Tools that only render templates, such as Argo CD, will generate a fresh value on every sync.

---

## 7. Choosing an Approach

| Approach | Where the secret lives | Good for | Watch out for |
|---|---|---|---|
| Plain values file | Git, in clear text | Nothing beyond a local demo | Leaks to everyone with repo access |
| helm-secrets with SOPS | Git, encrypted | Small teams, few secrets | Key distribution and rotation are on you |
| Sealed Secrets | Git, encrypted for one cluster | Pure GitOps setups | Community project, not a Red Hat product |
| External Secrets Operator | A vault such as AWS Secrets Manager | Production and regulated workloads | Needs a vault and a SecretStore set up |
| lookup generated | Only in the cluster | Keys nobody needs to read | Does not work with render only tools |

---

## 8. Esha's Fix, Step by Step

1. **Rotate first:** change the leaked database password, because Git history cannot be trusted any more.
2. **Store the new value in AWS Secrets Manager** under `prod/loans/db` and create a ClusterSecretStore for the cluster.
3. **Replace secret.yaml in the prod path** with the ExternalSecret template, switched on by a values flag.
4. **Encrypt the remaining staging secrets** with SOPS and age, and add a pre commit check that rejects unencrypted `secrets.*.yaml` files.
5. **Set --history-max 5** on upgrades and remove edit rights from people who only need to view production.
6. **Prove it:** decode the newest release Secret and confirm no password appears in `.config`.

> 💡 **What changed**
> 
> The chart barely changed. What changed was where the value lived. In Git it is either encrypted or absent, in CI it is an injected key, and in production it comes from a vault. The next audit took the auditor 15 minutes, and rotation now means editing one entry in AWS.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: base64 is an encoding anyone can reverse with one command.
- Reality: a private repo still exposes the secret to every member and every clone.
- Reality: Helm keeps supplied values in release Secrets unless the value never passes through Helm.
- Reality: once leaked, only rotation fixes it. Rewriting Git history is not enough.

**❌ Cons**

- Myth: Kubernetes Secrets are encrypted because they are base64.
- Myth: a private Git repo is a safe place for passwords.
- Myth: encrypting values in Git keeps them out of the cluster's Helm history.
- Myth: deleting the password from the latest commit solves the leak.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passing secrets with --set | They land in shell history and CI logs | Use an encrypted values file or a vault |
| Committing the age private key | Encryption becomes pointless | Keep it in a password manager and the CI secret store |
| No checksum annotation | Pods keep the old password after an upgrade | Hash the Secret template into a pod annotation |
| randAlphaNum without lookup | A new value on every upgrade breaks sessions | Reuse the existing value with lookup |
| Using the configmap driver | Release values become visible to viewers | Keep the default secret storage driver |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you handle secrets in Helm charts? | SOPS with helm-secrets, or External Secrets, never plain values; mention release Secrets |
| Where does Helm store release data? | Secrets of type helm.sh/release.v1 in the release namespace, one per revision |
| Why might pods ignore a changed Secret? | Env vars load at start; use a checksum annotation to roll pods |
| What is lookup and its limit? | Reads live objects; empty during helm template and in Argo CD |
| A password was committed to Git. What now? | Rotate immediately, then move it to encrypted values or a vault |

#### A weak answer and a strong one

> We base64 encode the password in values.yaml and keep the repo private, so it is secure.

> Base64 is not encryption, so values never go into Git in clear text. In staging we encrypt values with SOPS and age and deploy with the helm-secrets plugin. In production the chart ships an ExternalSecret and the value lives in AWS Secrets Manager, so it never reaches Helm's release Secrets. I also add a checksum annotation so pods roll when the Secret changes, and when we found an old leaked password we rotated it first.

The strong answer knows where the value travels and ends with rotation, the step interviewers listen for.

---

## 11. Try This Today

You can do all of this for free in about 30 minutes on the Developer Sandbox for Red Hat OpenShift, or on a local cluster with kind.

- **Create a tiny chart:** `helm create demo`, then add the Secret template from section 3 with `required`.
- **Install with a fake password:** use `--set` once, then decode the newest `sh.helm.release.v1` Secret and find your password in `.config`.
- **Encrypt properly:** install sops and age, create a key, write a `.sops.yaml` and encrypt a `secrets.yaml`.
- **Deploy again:** run `helm secrets upgrade --install demo ./demo -f secrets.yaml` and confirm the Secret in the cluster has the right value.

---

## 12. Key Takeaways

- Helm has no secret store. The real work is deciding where the value lives before Helm sees it.
- Secrets leak through Git history, --set flags, CI artifacts and Helm's own release Secrets.
- SOPS with age and the helm-secrets plugin keeps values encrypted in Git and decrypts them only at deploy time.
- External Secrets keeps production values in a vault, so they never pass through Helm at all.
- Use required, stringData and a checksum annotation in every Secret template, and rotate anything that has leaked.
- Next up is **Helm with GitOps**, which shows how Argo CD on OpenShift deploys Helm charts straight from Git and why that changes how hooks, lookup and secrets behave.
