# Secret rotation

*OpenShift › Secrets & Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-secret-rotation

Shanaya was an SRE at a digital lending startup in Hyderabad. The loan API ran as 12 pods on a Red Hat OpenShift Service on AWS (ROSA) cluster in the Mumbai region, talking to an Amazon RDS PostgreSQL database. The database password had not changed in 26 months. Three engineers who had once known it had left the company. An external security audit gave the team 30 days to fix it.

Shanaya's first attempt was on a Saturday afternoon. Change the password in RDS, paste the new one into AWS Secrets Manager, and let the External Secrets Operator sync it. The trouble was timing. The old password stopped working the moment RDS accepted the new one, but ESO only refreshed every hour and the pods only read the password at start. For 18 minutes, every pod that opened a fresh database connection failed. About 2,300 loan applications got stuck at the disbursal step before Shanaya rolled the password back.

Rotation is not just changing a password. It is changing it without anyone noticing, and that needs a plan.

![Map of this topic. A black header node, Secret rotation, points to six parts. What rotation is, a new value with the old one retired. Two credentials, the zero downtime trick. How pods see it, environment variables versus files. Restarting safely, with rollouts and Reloader. Shanaya's 18 minutes, fixed properly. And interview questions, what they really ask.](../images/openshift-secret-rotation/1796024015237-527899525.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secret Rotation Means

> 💡 **In one line**
> 
> Secret rotation is replacing a password, key, token or certificate with a new one on a regular schedule, getting every consumer onto the new value, and only then retiring the old one.

Every secret leaks a little over time. It sits in old laptops, chat messages, CI logs and the memory of people who leave. Rotation limits how long a leaked value stays useful. If a password rotates every 30 days, a copy stolen today is worthless next month.

Rotation has three parts, and outages happen when one is skipped: **create** the new value at the source, **distribute** it to every pod and service, and **revoke** the old value only after nothing uses it.

---

## 2. What Needs Rotating on OpenShift

Some secrets OpenShift rotates for you. Others are your job.

| Secret | Who rotates it | Typical approach |
|---|---|---|
| Database passwords | You | Secrets Manager or Vault on a 30 to 90 day schedule |
| Third party API keys | You | Generate a second key at the vendor, switch, then delete the old one |
| Route and ingress TLS certificates | You, usually automated | cert-manager renews well before expiry |
| Service serving certificates | OpenShift | The service CA operator issues and renews them automatically |
| Service account tokens in pods | OpenShift | Bound tokens are short lived and refreshed by the kubelet |
| etcd encryption keys | OpenShift | Rotated automatically once etcd encryption is turned on |
| Image pull secrets | You | Use robot accounts with expiry and replace them before they lapse |

> **Note**
> 
> A secret you never rotate is not safer because nothing has broken yet. It only means the first rotation will happen during an incident, under pressure, which is exactly what happened to Shanaya.

---

## 3. How a New Value Reaches a Pod

Most rotation outages come from one misunderstanding: updating a Secret object does not update every running process.

![How a rotated value travels. Secrets Manager, in yellow, creates a new AWSCURRENT version. The ESO refresh, every 5 minutes, picks it up and the Secret lending-db is updated in OpenShift. From there two paths split. A mounted file is updated by the kubelet. An environment variable, in grey, stays fixed until restart. Both paths end at the black node, the app uses the new value after a reload or restart.](../images/openshift-secret-rotation/1796024016028-627151553.png)

*The Secret changes quickly. What the process actually uses depends on how it reads the Secret.*

| How the pod reads the Secret | Sees the new value? | What you need to do |
|---|---|---|
| Environment variable (env or envFrom) | Never, until the container restarts | Roll the Deployment |
| Volume mount of the whole Secret | Yes, the file changes, usually within a minute or two | App must re-read the file, or roll the pods |
| Volume mount with subPath | Never | Avoid subPath for secrets that rotate |
| App caches the value at start | Not until the app reloads | Add a reload signal or roll the pods |

So a working rotation needs a step that gets processes onto the new value. For most teams that step is a rolling restart.

---

## 4. The Two Credential Trick

If the old password dies the moment the new one is born, some pod will always be caught in between. The fix is to have two valid credentials for a short overlap.

![The two credential rotation in two rows. First row: create a new user, lending_app_clone. Mark it current with the AWSCURRENT label, in yellow. Sync and roll, ESO first and then new pods. Second row: verify that pods are ready with no errors, then retire the old one on the next rotation, shown in black.](../images/openshift-secret-rotation/1796024016822-461070337.png)

*Both users work during the overlap, so no pod ever holds a dead password.*

- **Alternating users:** AWS Secrets Manager has a rotation template for this. It keeps two database users, such as `lending_app` and `lending_app_clone`, and each rotation changes the password of the user that is not current, then makes it current.
- **Staging labels:** Secrets Manager tracks versions as `AWSPENDING` (being created), `AWSCURRENT` (what readers get) and `AWSPREVIOUS` (the last good one). ESO reads `AWSCURRENT` by default.
- **Rotation steps:** the rotation Lambda runs four steps: createSecret, setSecret, testSecret and finishSecret. The new value is tested against the database before it becomes current.
- **API keys:** most vendors allow two active keys. Add the second, switch everything, then delete the first.

---

## 5. Setting It Up With Secrets Manager and ESO

Shanaya turned on scheduled rotation with the alternating users Lambda. These commands are shown for reference; the account number and ARNs are examples. The output is from the AWS CLI version 2 just after the first rotation.

```bash
aws secretsmanager rotate-secret \
  --secret-id prod/lending/db \
  --rotation-lambda-arn arn:aws:lambda:ap-south-1:111122223333:function:lending-db-rotation \
  --rotation-rules AutomaticallyAfterDays=30
aws secretsmanager describe-secret \
  --secret-id prod/lending/db \
  --query '{Enabled:RotationEnabled,Rules:RotationRules,Stages:VersionIdsToStages}'
```

*rotate-secret enables a 30 day schedule and starts a rotation straight away. describe-secret then shows the schedule and version labels.*

```plaintext
{
    "ARN": "arn:aws:secretsmanager:ap-south-1:111122223333:secret:prod/lending/db-Xc81Qe",
    "Name": "prod/lending/db",
    "VersionId": "4f1c2a9e-7b3d-4c51-9a0e-2d6b8f3c7e12"
}
{
    "Enabled": true,
    "Rules": {
        "AutomaticallyAfterDays": 30
    },
    "Stages": {
        "4f1c2a9e-7b3d-4c51-9a0e-2d6b8f3c7e12": [
            "AWSCURRENT",
            "AWSPENDING"
        ],
        "c93e0b57-1a24-4e8f-b6d2-5f0a7e9c1d34": [
            "AWSPREVIOUS"
        ]
    }
}
```

Notice that for a moment the newest version carries both `AWSCURRENT` and `AWSPENDING`, and the old one is `AWSPREVIOUS`. Once the rotation finishes, the pending label is removed.

On the OpenShift side, ESO reads the whole JSON secret and writes each field as a key. The refresh interval dropped from one hour to five minutes.

```yaml
apiVersion: external-secrets.io/v1
kind: SecretStore
metadata:
  name: aws-sm
  namespace: lending
spec:
  provider:
    aws:
      service: SecretsManager
      region: ap-south-1
      auth:
        jwt:
          serviceAccountRef:
            name: lending-eso
---
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: lending-db
  namespace: lending
spec:
  refreshInterval: 5m
  secretStoreRef:
    name: aws-sm
    kind: SecretStore
  target:
    name: lending-db
    creationPolicy: Owner
  dataFrom:
    - extract:
        key: prod/lending/db
```

*dataFrom.extract turns the JSON fields in prod/lending/db, such as username and password, into keys of the Secret lending-db. The service account lending-eso is linked to an IAM role through ROSA's STS setup.*

---

## 6. Getting Pods Onto the New Value

There are two common ways to restart pods after a Secret changes. Both rely on a rolling update with good readiness probes so capacity never drops.

#### Option one: Reloader

Stakater Reloader is a widely used open source controller. It watches Secrets and ConfigMaps and rolls any Deployment that asks for it in an annotation.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: loan-api
  namespace: lending
  annotations:
    secret.reloader.stakater.com/reload: "lending-db"
spec:
  replicas: 12
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 3
  selector:
    matchLabels:
      app: loan-api
  template:
    metadata:
      labels:
        app: loan-api
    spec:
      containers:
        - name: api
          image: quay.io/example/loan-api:3.2.0
          ports:
            - containerPort: 8080
          envFrom:
            - secretRef:
                name: lending-db
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
            periodSeconds: 5
```

*When lending-db changes, Reloader triggers a rolling restart. maxUnavailable 0 keeps all 12 pods serving while 3 new ones start at a time.*

#### Option two: a scripted rollout

Some teams prefer an explicit step in the runbook or pipeline. This script forces ESO to sync, waits until the Secret actually changes, then rolls the Deployment.

```bash
set -euo pipefail

NS="lending"
SECRET="lending-db"
DEPLOY="loan-api"

before=$(oc get secret "$SECRET" -n "$NS" -o jsonpath='{.metadata.resourceVersion}')
oc annotate externalsecret "$SECRET" -n "$NS" force-sync="$(date +%s)" --overwrite

now="$before"
for _ in $(seq 1 30); do
  now=$(oc get secret "$SECRET" -n "$NS" -o jsonpath='{.metadata.resourceVersion}')
  if [ "$now" != "$before" ]; then
    echo "Secret $SECRET updated"
    break
  fi
  sleep 2
done

if [ "$now" = "$before" ]; then
  echo "Secret $SECRET did not change in 60 seconds" >&2
  exit 1
fi

oc rollout restart deployment/"$DEPLOY" -n "$NS"
oc rollout status deployment/"$DEPLOY" -n "$NS" --timeout=300s
```

*rotate-pods.sh: force a sync, confirm the Secret changed, then restart and wait for the rollout.*

```plaintext
externalsecret.external-secrets.io/lending-db annotated
Secret lending-db updated
deployment.apps/loan-api restarted
Waiting for deployment "loan-api" rollout to finish: 3 out of 12 new replicas have been updated...
Waiting for deployment "loan-api" rollout to finish: 9 out of 12 new replicas have been updated...
Waiting for deployment "loan-api" rollout to finish: 2 old replicas are pending termination...
deployment "loan-api" successfully rolled out
```

> 💡 **Why the overlap matters**
> 
> With two valid users, the order no longer has to be perfect. Old pods keep working with the old user while new pods start with the new one. The old user is only changed at the next rotation, 30 days later, long after every pod has moved on.

---

## 7. Shanaya's Rotation, Replayed Properly

Four weeks later Shanaya ran the rotation again, this time on a Tuesday at 11 AM, during peak traffic, on purpose.

1. **Prepare:** create `lending_app_clone` with the same grants and deploy the alternating users Lambda.
2. **Rotate:** run `aws secretsmanager rotate-secret`; the Lambda tests the new credential before marking it current.
3. **Sync:** within 5 minutes ESO writes the new username and password into `lending-db`.
4. **Roll:** Reloader restarts `loan-api` three pods at a time, and readiness probes gate the traffic.
5. **Verify:** RDS connection metrics show sessions moving to the new user, and the error rate stays flat.
6. **Record:** the audit evidence is the rotation history in Secrets Manager and the rollout events in OpenShift.

Zero failed loan applications. The whole rotation took 9 minutes, and nobody outside the platform team noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: updating the Secret is only half the job; processes must reload or restart.
- Reality: with two valid credentials, rotation can run safely during business hours.
- Reality: OpenShift rotates its own platform certificates and tokens, but not your app secrets.
- Reality: a tested, automated rotation is far less risky than a rare manual one.

**❌ Cons**

- Myth: once the Secret object changes, every pod uses the new password.
- Myth: rotation must always happen at 2 AM in a maintenance window.
- Myth: OpenShift rotates every secret in the cluster automatically.
- Myth: rotating often causes more outages than never rotating.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Revoking the old password first | Every new connection fails until pods restart | Keep two valid credentials during the overlap |
| Mounting secrets with subPath | The file never updates in running pods | Mount the whole Secret as a directory |
| A one hour refreshInterval during rotation | Pods wait an hour for the new value | Use a short interval or force a sync |
| Restarting all pods at once | A burst of downtime and connection storms | Rolling update with maxUnavailable 0 and readiness probes |
| No test step | A typo in the new password reaches production | Test the credential before marking it current |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you rotate a database password with no downtime? | Two credentials or alternating users, sync, rolling restart, retire the old one later |
| Does a pod see an updated Secret? | Env vars no, volume mounts yes after a delay, subPath never |
| What does OpenShift rotate on its own? | Service CA and serving certs, bound SA tokens, etcd encryption keys |
| How do you trigger restarts after a change? | Reloader annotation or oc rollout restart in a pipeline |
| How do you prove rotation happened for an audit? | Rotation history in the secret manager, rollout events, alerts on failures |

#### A weak answer and a strong one

> We change the password in the secret manager every few months and restart the pods.

> We use the alternating users rotation in AWS Secrets Manager on a 30 day schedule. ESO syncs the Secret within 5 minutes, and Reloader rolls the Deployment with maxUnavailable 0, so there is always a valid credential and full capacity. We read secrets as env vars, so the restart is required. The last rotation ran at 11 AM on a weekday with zero failed requests.

The strong answer shows the overlap, explains why the restart is needed and gives a measurable result.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox for OpenShift to see the difference between environment variables and mounted files in about 15 minutes.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: lab-key
stringData:
  API_KEY: first-key
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: rotation-lab
spec:
  replicas: 1
  selector:
    matchLabels:
      app: rotation-lab
  template:
    metadata:
      labels:
        app: rotation-lab
    spec:
      containers:
        - name: shell
          image: registry.access.redhat.com/ubi9/ubi-minimal:latest
          command: ["sleep", "infinity"]
          envFrom:
            - secretRef:
                name: lab-key
          volumeMounts:
            - name: key
              mountPath: /etc/lab
              readOnly: true
      volumes:
        - name: key
          secret:
            secretName: lab-key
```

*A Secret read two ways by the same pod: as an environment variable and as a mounted file.*

- **Step 1:** apply the file with `oc apply -f rotation-lab.yaml` and wait for the pod.
- **Step 2:** run `oc exec deploy/rotation-lab -- sh -c 'echo $API_KEY; cat /etc/lab/API_KEY'`; both show *first-key*.
- **Step 3:** rotate with `oc create secret generic lab-key --from-literal=API_KEY=second-key --dry-run=client -o yaml | oc apply -f -`.
- **Step 4:** wait two minutes and run the same exec. The file shows *second-key*, the variable still shows *first-key*.
- **Step 5:** run `oc rollout restart deploy/rotation-lab` and check again. Now both match.

---

## 12. Key Takeaways

- Rotation has three parts: create the new value, distribute it, and only then revoke the old one.
- Environment variables never change in a running container; mounted files do, after a short delay.
- Two valid credentials during an overlap remove the race that causes rotation outages.
- Reloader or a scripted rolling restart gets pods onto the new value without losing capacity.
- OpenShift rotates its own certificates, tokens and etcd keys, but application secrets are your job.
- Next up is **What are Operators**, which explains the pattern behind ESO, Reloader and almost every add on you install on OpenShift.
