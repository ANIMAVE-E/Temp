# ConfigMaps

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-configmaps

Ved was the platform engineer at a health insurance startup in Chennai. Twenty two services ran on an OpenShift cluster with 12 worker nodes, and the claims service was the busiest of them. To help with a big testing push, the company had given 35 QA contractors from an outside vendor the `view` role on the `claims-prod` project so they could read logs and check pod status. Nobody thought much about it, because view is read only.

Then a quarterly security review found two problems in the same week. First, the ConfigMap `claims-config` held the SMS gateway API key and a database password in plain text, and every one of those 35 contractors could read them with a single `oc get configmap -o yaml`. Second, a developer with edit rights had changed `FRAUD_SCORE_THRESHOLD` from 0.85 to 0.5 directly in production while testing something. The next rollout picked it up, and in three hours 1,900 genuine claims landed in the manual review queue. Ved had one week to fix both, and the fix taught the team that ConfigMaps are a security topic, not just a convenience.

![Map of this topic. A black header node reads ConfigMaps. It points to six parts in two rows. Config, not secrets, what belongs inside. Immutable ConfigMaps, versioned and never edited. Who can read and edit, the view, edit and admin roles. CA bundles and audit, covering injection, encryption and logs. Finding leaked secrets with one scan script. And Ved's fix, 35 contractors and one key.](../images/openshift-configmaps/1796024400197-324552220.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. ConfigMaps Through a Security Lens

> 💡 **In one line**
> 
> A ConfigMap is a Kubernetes object that stores non secret configuration as plain key and value pairs, and in OpenShift anyone who can view a project can read every ConfigMap in it.

You already know ConfigMaps as the way to keep settings out of the container image: log levels, feature flags, URLs and whole properties files. From a security point of view, three facts matter more than how to mount one.

- **They are readable by many people:** the built in `view` role allows `get`, `list` and `watch` on ConfigMaps. It does not allow reading Secrets. That single difference is the whole reason Secrets exist as a separate type.
- **They are plain text:** values are stored and returned as is. There is not even base64 encoding to slow someone down.
- **Changing one changes behaviour:** a ConfigMap edit in production is a production change. Without control, it skips code review, testing and the change process.

So the security questions are simple: what goes in a ConfigMap, who can read it, who can change it, and how do you know when it changed.

---

## 2. What Belongs in a ConfigMap and What Does Not

A useful test: if this value appeared in a screenshot posted in a public Slack channel, would anyone need to rotate anything? If yes, it is a Secret.

| Value | ConfigMap or Secret | Why |
|---|---|---|
| LOG_LEVEL, feature flags, timeouts | ConfigMap | Harmless if seen, useful for debugging |
| Service URLs and hostnames | ConfigMap | Not credentials on their own |
| Database password, API keys | Secret | Anyone holding them can act as your app |
| TLS private keys | Secret (type kubernetes.io/tls) | Leaking one lets attackers impersonate you |
| Public CA certificates | ConfigMap | Public by design, needed for trust |
| JDBC URL with password inside | Secret, or split the password out | The URL hides a credential |
| Whole application.properties | ConfigMap, after removing secrets | Mixed files are where leaks hide |

The last row is the one that catches teams. It sneaks in inside a properties file copied from a laptop.

---

## 3. Who Can Read and Change ConfigMaps

OpenShift ships default cluster roles that project admins hand out with `oc adm policy`. Their ConfigMap rights are what matter here.

| Role | ConfigMaps | Secrets | Typical holder |
|---|---|---|---|
| view | Read | No access | QA, support, contractors |
| edit | Read and change | Read and change | Developers in dev projects, pipeline accounts |
| admin | Read and change | Read and change | Project owners, also manages role bindings |

![Diagram of what a view user can reach. A white node, user with view role, a QA contractor in claims-prod, has two arrows. One goes to a yellow node, ConfigMaps, allowed get, list and watch, which leads to a black node, any key inside is readable in plain text. The other goes to a grey node, Secrets, denied by the view role, which leads to a white node, passwords and API keys stay hidden.](../images/openshift-configmaps/1796024401029-615283201.png)

*The view role stops at Secrets. Anything you put in a ConfigMap is visible to every viewer.*

Check what a specific person can do before you trust the theory. `oc auth can-i` with `--as` impersonates them, which needs cluster admin or impersonation rights.

```bash
oc auth can-i get configmaps -n claims-prod --as=qa.vendor07@example.in
oc auth can-i get secrets -n claims-prod --as=qa.vendor07@example.in
oc auth can-i patch configmaps -n claims-prod --as=dev.rohit@example.in
```

*Three quick checks: can a contractor read ConfigMaps, read Secrets, and can a developer change ConfigMaps in production.*

```plaintext
yes
no
yes
```

The third answer was the second problem. Ved moved developers to `view` in production and gave `edit` only to the pipeline's service account. The `-z` flag means a service account in the current project.

```bash
oc adm policy remove-role-from-group edit claims-devs -n claims-prod
oc adm policy add-role-to-group view claims-devs -n claims-prod
oc adm policy add-role-to-user edit -z claims-pipeline -n claims-prod
oc adm policy who-can patch configmaps -n claims-prod
```

*`who-can` lists every user, group and service account that can patch ConfigMaps in the project.*

---

## 4. Finding Secrets Hiding in ConfigMaps

Before fixing one ConfigMap, find all of them. This script lists every ConfigMap key, outside the OpenShift system namespaces, whose name or value looks like a credential. It prints only the location, never the value, so the output itself is safe to share.

```bash
#!/usr/bin/env bash
set -euo pipefail

pattern='password|passwd|secret|token|api[_-]?key|private[_-]?key'

oc get configmaps --all-namespaces -o json \
  | jq -r --arg p "$pattern" '
      .items[]
      | select(.metadata.namespace | test("^(openshift|kube)") | not)
      | .metadata.namespace as $ns
      | .metadata.name as $name
      | (.data // {}) | to_entries[]
      | select((.key | test($p; "i")) or (.value | test($p; "i")))
      | "\($ns)/\($name) -> \(.key)"'
```

*Needs `oc`, `jq` and permission to list ConfigMaps across namespaces. The pattern is case insensitive.*

Run against Ved's cluster, it found more than the one ConfigMap the review had flagged.

```plaintext
claims-prod/claims-config -> SMS_API_KEY
claims-prod/claims-config -> application.properties
claims-uat/claims-config -> SMS_API_KEY
policy-prod/policy-batch-config -> REPORTS_S3_SECRET
```

> **Note**
> 
> A match is a lead, not proof. A key called TOKEN_EXPIRY_SECONDS will match and is harmless. A properties file matches if any line mentions password, so open it and look. Treat every real hit as leaked: move it to a Secret and rotate the value, because you cannot know who already read it.

---

## 5. Immutable ConfigMaps

Setting `immutable: true` locks the data of a ConfigMap. Nobody can edit it, not even a cluster admin. To change config you create a new ConfigMap with a new name and roll the Deployment to it. That is exactly what stops a quiet edit in production.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: claims-config-v8
  namespace: claims-prod
  labels:
    app: claims-api
    config-version: "8"
immutable: true
data:
  FRAUD_SCORE_THRESHOLD: "0.85"
  LOG_LEVEL: info
  SMS_PROVIDER_URL: https://sms.example.in/v2/send
```

*A versioned, immutable ConfigMap. The version in the name makes every change visible in the Deployment spec.*

If someone tries to change it anyway, the API server refuses.

```bash
oc patch configmap claims-config-v8 -n claims-prod --type=merge -p '{"data":{"FRAUD_SCORE_THRESHOLD":"0.5"}}'
```

```plaintext
The ConfigMap "claims-config-v8" is invalid: data: Forbidden: field is immutable when `immutable` is set
```

- **Safer changes:** every config change is a new object, reviewed in Git and visible in the rollout history.
- **Easy rollback:** point the Deployment back at `claims-config-v7`, which still exists unchanged.
- **Less load:** the kubelet stops watching immutable ConfigMaps for updates, which helps on clusters with thousands of pods.
- **One catch:** you cannot flip `immutable` back to false. You delete and recreate, so clean up old versions on a schedule.

---

## 6. Trusted CA Bundles Without Copying Certificates

Many teams paste the company's internal CA certificate into a ConfigMap by hand, then forget to update it when the certificate is renewed. OpenShift can fill the bundle for you.

Create an empty ConfigMap with the label `config.openshift.io/inject-trusted-cabundle`. The Cluster Network Operator injects a key named `ca-bundle.crt` that merges the Red Hat system trust store with any custom CA set in the cluster proxy configuration, and keeps it updated.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: trusted-ca
  namespace: claims-prod
  labels:
    config.openshift.io/inject-trusted-cabundle: "true"
```

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims-prod
spec:
  replicas: 4
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      containers:
        - name: claims-api
          image: quay.example.in/claims/claims-api:3.12.0
          envFrom:
            - configMapRef:
                name: claims-config-v8
            - secretRef:
                name: claims-sms
          volumeMounts:
            - name: trusted-ca
              mountPath: /etc/pki/ca-trust/extracted/pem
              readOnly: true
      volumes:
        - name: trusted-ca
          configMap:
            name: trusted-ca
            items:
              - key: ca-bundle.crt
                path: tls-ca-bundle.pem
```

*The Deployment reads plain settings from the immutable ConfigMap, the SMS key from a Secret, and mounts the injected CA bundle where Red Hat based images look for trusted certificates.*

For calls between services inside the cluster there is a second option. The annotation `service.beta.openshift.io/inject-cabundle: "true"` on a ConfigMap makes the service CA operator inject `service-ca.crt`, the CA that signs OpenShift's serving certificates. Both remove hand copied certificates, a common cause of late night TLS errors.

---

## 7. Encryption at Rest and Audit Logs

ConfigMaps live in etcd. When you turn on etcd encryption in OpenShift, Secrets, ConfigMaps, Routes and OAuth tokens are encrypted on disk. It protects against someone stealing an etcd backup or a control plane disk, not against someone with `view` rights.

```bash
oc patch apiserver cluster --type=merge -p '{"spec":{"encryption":{"type":"aesgcm"}}}'
oc get kubeapiserver -o=jsonpath='{range .items[0].status.conditions[?(@.type=="Encrypted")]}{.reason}{"\n"}{.message}{"\n"}{end}'
```

*Turn on AES GCM encryption, then check progress. Encrypting existing data can take 20 minutes or more on a big cluster.*

```plaintext
EncryptionCompleted
All resources encrypted: secrets, configmaps
```

The second question was who changed the fraud threshold. The kube API server audit log records every write with the user, verb, object and time. With the default audit profile you get this metadata, not the request body.

```bash
oc adm node-logs master-0 --path=kube-apiserver/audit.log \
  | jq -c 'select(.objectRef.resource=="configmaps" and .objectRef.namespace=="claims-prod" and (.verb=="patch" or .verb=="update")) | {time: .requestReceivedTimestamp, user: .user.username, verb, name: .objectRef.name}'
```

*Run it for each control plane node, because every API server writes its own audit log. Replace master-0 with your node names from `oc get nodes`.*

```plaintext
{"time":"2026-11-18T10:42:07.118204Z","user":"dev.rohit@example.in","verb":"patch","name":"claims-config"}
```

---

## 8. Ved's Fix, Step by Step

With the facts in hand, Ved planned the fix as a normal change, not a panic edit.

1. **Rotate first:** the SMS vendor issued a new API key and the database team changed the password, because the old values had been readable for months.
2. **Move credentials:** the new values went into a Secret named `claims-sms`, created by the pipeline from the company vault, never typed into Git.
3. **Version the config:** the remaining settings went into the immutable `claims-config-v8`, and the Deployment switched to it.
4. **Tighten roles:** developers moved to `view` in production, and only the `claims-pipeline` service account kept `edit`.
5. **Use injected trust:** the hand copied CA certificate was replaced by the injected `trusted-ca` ConfigMap.
6. **Scan weekly:** the scan script ran as a scheduled pipeline task and posted any hits to the platform channel.

![The safe config change flow in two rows. First row, left to right: a white node, pull request, change reviewed. Then a yellow node, pipeline, the only edit holder. Then a white node, new ConfigMap v9, immutable. Second row: a white node, rollout, pods read v9. Then a black node, audit log, who, what and when.](../images/openshift-configmaps/1796024401733-265579289.png)

*Every config change now goes through review, lands as a new immutable version and leaves an audit trail.*

> 💡 **What changed**
> 
> The contractors kept their view access and still did their testing. What changed was that nothing worth stealing sat in a ConfigMap anymore, and nobody could change production behaviour without a pull request. Two weeks later a request to lower the fraud threshold went through review, testing caught the queue spike, and it never reached a customer.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: view users can read every ConfigMap in the project, so only put public information there.
- Reality: etcd encryption protects disks and backups, not access through the API.
- Reality: an immutable ConfigMap plus a new name per version is easier to roll back than edits in place.
- Reality: once a secret has sat in a ConfigMap, assume it is known and rotate it.

**❌ Cons**

- Myth: view is read only, so it is safe to give anyone.
- Myth: turning on encryption makes ConfigMaps safe for passwords.
- Myth: immutable ConfigMaps make changes slow and painful.
- Myth: moving the key to a Secret is enough to close the leak.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Password inside application.properties | Every viewer can read it | Split it out into a Secret and reference it |
| Editing ConfigMaps directly in prod | Unreviewed behaviour change, hard to trace | Change Git, create a new immutable version |
| Giving developers edit in prod | Anyone can change config or Secrets | Give view, let the pipeline account apply |
| Hand copying the corporate CA | Trust breaks when the CA is renewed | Use the inject-trusted-cabundle label |
| Using subPath for config files | File never updates after a change | Mount the whole volume or roll new pods |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| ConfigMap or Secret, how do you decide? | Would leaking it need a rotation; view role reads ConfigMaps but not Secrets |
| Why use immutable ConfigMaps? | Blocks in place edits, versioned rollback, less kubelet watch load |
| Who changed this ConfigMap? | API server audit log, user and verb and object, default profile gives metadata |
| Is etcd encryption enough? | Protects data at rest only, RBAC still decides API access |
| How do pods trust a corporate CA? | Label for trusted CA bundle injection, mount ca-bundle.crt |

#### A weak answer and a strong one

> ConfigMaps are for normal config and Secrets are for passwords. Secrets are encrypted so they are safer.

> The real line is RBAC. The default view role can read ConfigMaps but not Secrets, so anything that would need rotating if leaked goes in a Secret. Neither is protected by base64, and etcd encryption only protects data at rest. In production I keep ConfigMaps immutable and versioned, so changes come from Git through a pipeline account, and the audit log shows who touched what. In my last team a scan found an API key in a properties file, and we rotated it before moving it.

The strong answer corrects the encryption myth and shows a working process instead of a definition.

---

## 11. Try This Today

You can do all of this free on the Developer Sandbox for Red Hat OpenShift or on OpenShift Local.

- **Create:** a ConfigMap with a fake `DB_PASSWORD` key, then run `oc get rolebindings -o wide` and list everyone who holds view, edit or admin and could read it.
- **Scan:** adapt the scan script to your own project with `oc get configmaps -o json` and confirm it finds the fake key.
- **Lock:** create an immutable ConfigMap, try `oc patch` on it and read the error.
- **Trust:** create an empty ConfigMap with the inject-trusted-cabundle label, wait a few seconds and run `oc get cm trusted-ca -o yaml | head` to see the bundle appear.

---

## 12. Key Takeaways

- Anyone with view on a project can read every ConfigMap in it, so ConfigMaps hold only information that is safe to show.
- Anything that would need rotating if leaked belongs in a Secret, and anything already leaked must be rotated, not just moved.
- Immutable, versioned ConfigMaps stop quiet production edits and make rollback a one line change.
- OpenShift can inject the trusted CA bundle and the service CA into ConfigMaps, so nobody copies certificates by hand.
- etcd encryption protects data at rest, and the API server audit log tells you who changed what.
- Next up is **Service Accounts**, which covers the identities your pods and pipelines use to talk to the OpenShift API, and how to keep their power small.
