# Environment variables

*OpenShift › Secrets & Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-environment-variables-2

Rohan was a platform engineer at a health insurance company in Pune. The claims API ran on OpenShift in three projects: dev, UAT and prod. The problem was that every setting lived inside an `application.properties` file baked into the container image. The database host, the SMTP server, the log level, even a feature flag for auto approving small claims. Changing any one of them meant a new build, which took 22 minutes, and a new image for each environment.

One Thursday a tester asked for the log level in UAT to be raised to DEBUG. A developer rebuilt the UAT image in a hurry and copied the properties file from the prod branch by mistake. For 35 minutes UAT talked to the real mail server, and 3,200 actual policy holders got a test email that said their claim of ₹1 had been approved. The support team spent the whole Friday answering calls.

In the review meeting Rohan said one sentence that everyone agreed with: one image, many environments, and the settings come from outside. On OpenShift, the simplest way to do that is environment variables. This lesson covers how Rohan moved those settings out of the image and why it never happened again.

![Map of this topic. At the top is Environment variables. Below it six parts: what they are, settings outside the image. oc set env, add, list and remove. Four sources: value, ConfigMap, Secret and pod information. Changes and rollouts, when pods see new values. Writing them in YAML with env and envFrom. And interview questions, what they really ask.](../images/openshift-environment-variables-2/1796023809175-340647021.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Variables Are in OpenShift

> 💡 **In one line**
> 
> An environment variable in OpenShift is a name and value pair that the platform puts into a container's process environment when the container starts, defined in the pod template of a Deployment, so the same image can run with different settings in every project.

Every Linux process has an environment: a list of `KEY=value` strings it gets from whoever started it. On your laptop the shell sets them. In OpenShift the **kubelet** on the worker node sets them, using the `env` and `envFrom` fields you write in the container spec.

Your app does not need anything special to read them. Java uses `System.getenv("DB_HOST")`, Spring Boot maps `SPRING_DATASOURCE_URL` to `spring.datasource.url` on its own, Python uses `os.environ`, and Node.js uses `process.env`. This is the third factor of the Twelve Factor App idea: store config in the environment, not in the code.

> Build the image once. Let each OpenShift project tell it where it is running.

---

## 2. Where the Values Come From

A variable can get its value from four places. You can mix them freely in one container.

![Four sources in a dashed box: a plain value written in the pod spec, a ConfigMap through configMapKeyRef or envFrom, a Secret through secretKeyRef or envFrom, and the Downward API for the pod name, IP and resource limits. All four flow to the kubelet on the node, highlighted in yellow, which builds the variable list at container start. The kubelet passes it to your app process, which reads it with System.getenv or os.environ.](../images/openshift-environment-variables-2/1796023811522-449251449.png)

*The kubelet collects every source and hands one final list to the process when the container starts.*

| Source | YAML field | Good for | Example |
|---|---|---|---|
| Plain value | env[].value | Small, non secret, rarely changing settings | LOG_LEVEL=INFO |
| ConfigMap key | env[].valueFrom.configMapKeyRef | One setting shared by many apps | DB_HOST from claims-config |
| Whole ConfigMap | envFrom[].configMapRef | Loading every key at once | All keys of claims-config |
| Secret key | env[].valueFrom.secretKeyRef | Passwords, tokens, API keys | DB_PASSWORD from claims-db |
| Downward API field | env[].valueFrom.fieldRef | Pod name, namespace, pod IP, node name | POD_NAME=claims-api-7d9f... |
| Resource limit | env[].valueFrom.resourceFieldRef | Sizing heaps and thread pools | MEMORY_LIMIT_MB=1024 |

---

## 3. Writing Them in YAML

Rohan first put the settings that differ per environment into a ConfigMap in each project. Here is the UAT one.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: claims-config
  namespace: claims-uat
data:
  APP_ENV: uat
  DB_HOST: claims-db.claims-uat.svc
  DB_PORT: "5432"
  SMTP_HOST: mailtrap.internal
  FEATURE_AUTO_APPROVE: "false"
```

*ConfigMap values are always strings, so numbers and booleans need quotes.*

Then the Deployment pulls those keys in and adds a few more variables of its own.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims-uat
spec:
  replicas: 3
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      enableServiceLinks: false
      containers:
        - name: claims-api
          image: image-registry.openshift-image-registry.svc:5000/claims-uat/claims-api:2.4.1
          ports:
            - containerPort: 8080
          envFrom:
            - configMapRef:
                name: claims-config
          env:
            - name: LOG_LEVEL
              value: INFO
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: claims-db
                  key: password
            - name: DB_URL
              value: jdbc:postgresql://$(DB_HOST):$(DB_PORT)/claims
            - name: POD_NAME
              valueFrom:
                fieldRef:
                  fieldPath: metadata.name
            - name: MEMORY_LIMIT_MB
              valueFrom:
                resourceFieldRef:
                  containerName: claims-api
                  resource: limits.memory
                  divisor: 1Mi
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*One Deployment, four kinds of source. The same file works in prod with a different ConfigMap and Secret.*

- **envFrom:** loads every key of `claims-config` as a variable with the same name.
- **secretKeyRef:** reads one key from the `claims-db` Secret. The password never appears in the Deployment YAML.
- **$(DB_HOST):** is dependent expansion. The kubelet replaces it with a variable defined earlier, including ones loaded by `envFrom`. If the name does not exist, the text stays as it is. Write `$$(NAME)` when you need the literal text.
- **fieldRef and resourceFieldRef:** are the Downward API. With `divisor: 1Mi` a 1Gi limit becomes the number 1024.
- **enableServiceLinks: false:** stops the old Docker link style variables such as `CLAIMS_DB_SERVICE_HOST` being injected for every Service in the project. In a project with 80 Services that can be hundreds of extra variables.

> **Note**
> 
> When the same name appears twice, the rule is simple: a key in `env` always wins over one from `envFrom`, and among several `envFrom` sources the last one listed wins. Values set by the pod spec also override any `ENV` default written in the Dockerfile.

---

## 4. The oc set env Command

For quick changes you do not need to edit YAML at all. `oc set env` edits the pod template for you.

#### Add or change a variable

```bash
oc set env deployment/claims-api LOG_LEVEL=DEBUG -n claims-uat
```

*This is exactly what the tester asked for, without a 22 minute build.*

```plaintext
deployment.apps/claims-api updated
```

#### See what is set

```bash
oc set env deployment/claims-api --list -n claims-uat
```

*`--list` prints plain values and shows references without revealing them.*

```plaintext
# deployments claims-api, container claims-api
LOG_LEVEL=DEBUG
# DB_PASSWORD from secret claims-db, key password
DB_URL=jdbc:postgresql://$(DB_HOST):$(DB_PORT)/claims
# POD_NAME from field path metadata.name
# MEMORY_LIMIT_MB from resource field claims-api/limits.memory
```

Notice that keys loaded with `envFrom` are not printed by `--list`. To see the final list a running container really got, ask the container itself. The output below is from the UAT cluster; your pod names will differ.

```bash
oc exec deploy/claims-api -n claims-uat -- env | grep -E '^(APP|DB|SMTP|LOG)_' | sort
```

```plaintext
APP_ENV=uat
DB_HOST=claims-db.claims-uat.svc
DB_PASSWORD=Uat#Claims2026
DB_PORT=5432
DB_URL=jdbc:postgresql://claims-db.claims-uat.svc:5432/claims
LOG_LEVEL=DEBUG
SMTP_HOST=mailtrap.internal
```

#### Load from a ConfigMap or Secret, and remove

```bash
oc set env deployment/claims-api --from=configmap/claims-config --prefix=CLAIMS_ -n claims-uat
oc set env deployment/claims-api --from=secret/claims-db --keys=password -n claims-uat
oc set env deployment/claims-api LOG_LEVEL- -n claims-uat
```

*`--from` adds one `valueFrom` entry per key, `--prefix` adds a prefix to each name, `--keys` picks only some keys, and a trailing dash removes a variable.*

You can use the same command on a BuildConfig, for example `oc set env bc/claims-api MAVEN_MIRROR_URL=http://nexus.tools.svc:8081/repository/maven-public/`, to pass settings to the build instead of the running app.

---

## 5. When Pods See a New Value

This part trips up almost everyone once. Environment variables are read **only when the container starts**. A running process never sees a change.

![Decision flow. At the top, highlighted in yellow: what did you change, the Deployment or its data? If you changed env in the Deployment, a new ReplicaSet is created and the rollout starts by itself. If you changed ConfigMap or Secret data, nothing happens and pods keep the old values, shown in grey. From there you run oc rollout restart, which triggers the rollout and leads to the new ReplicaSet. Both paths end at new pods, which read fresh values at start.](../images/openshift-environment-variables-2/1796023815385-691278407.png)

*Changing the Deployment rolls pods for you. Changing a ConfigMap does not.*

When you run `oc set env` on the Deployment, the pod template changes, so OpenShift starts a normal rolling update. When you only edit the ConfigMap, the pod template is the same, so nothing restarts. You restart on purpose.

```bash
oc patch configmap claims-config -n claims-uat --type merge -p '{"data":{"FEATURE_AUTO_APPROVE":"true"}}'
oc rollout restart deployment/claims-api -n claims-uat
oc rollout status deployment/claims-api -n claims-uat
```

*Change the data, restart on purpose, then watch until all new pods are ready.*

```plaintext
configmap/claims-config patched
deployment.apps/claims-api restarted
Waiting for deployment "claims-api" rollout to finish: 1 out of 3 new replicas have been updated...
Waiting for deployment "claims-api" rollout to finish: 2 out of 3 new replicas have been updated...
Waiting for deployment "claims-api" rollout to finish: 1 old replicas are pending termination...
deployment "claims-api" successfully rolled out
```

`oc rollout restart` works by adding a `kubectl.kubernetes.io/restartedAt` annotation to the pod template. That small change is enough to start a fresh rollout with zero downtime, as long as your readiness probe is correct.

---

## 6. Environment Variables and Secrets

Putting a password in an environment variable through `secretKeyRef` is common and much better than baking it into the image. It still has weak spots you should know about.

- Anyone allowed to run `oc exec` in the project can print every variable, as the output above shows.
- `oc set env --list --resolve` prints Secret values in plain text to anyone who can read that Secret.
- Child processes inherit the whole environment, and some crash reporters and debug pages dump it.
- A Secret change needs a pod restart, just like a ConfigMap change.

> 💡 **Rohan's rule of thumb**
> 
> Plain settings go in ConfigMaps and become variables. Low risk secrets like a UAT SMTP password can be variables too. High value secrets such as production database passwords or signing keys are better mounted as files, which the next topic covers.

---

## 7. Rohan's Fix, Step by Step

Here is how Rohan moved the claims API off baked in settings in one afternoon, without any downtime.

1. **List every setting:** go through `application.properties` and mark each line as plain config or secret. There were 14 settings, 3 of them secret.
2. **Create the ConfigMaps:** one `claims-config` per project, with UAT pointing to `mailtrap.internal` and prod to the real SMTP relay.
3. **Create the Secrets:** `oc create secret generic claims-db --from-literal=password=...` in each project, typed by the DBA, not stored in Git.
4. **Change the code once:** read every setting from variables, with safe defaults only for harmless ones like `LOG_LEVEL`.
5. **Build one image:** tag it `2.4.1` and promote the same digest through dev, UAT and prod.
6. **Wire the Deployment:** `envFrom` for the ConfigMap, `secretKeyRef` for the password, `enableServiceLinks: false`.
7. **Verify:** `oc exec deploy/claims-api -- env | grep SMTP` in each project before calling it done.

The next time the testers wanted DEBUG logs in UAT, it took one `oc set env` command and about 90 seconds of rollout. Prod was never touched, because prod has its own ConfigMap in its own project. No more test mails to real policy holders.

---

## 8. Common Myths

**✅ Pros**

- Reality: a running process never sees a new value; the pod must restart.
- Reality: secretKeyRef keeps the value out of the YAML, but oc exec can still print it.
- Reality: one image promoted through every project is safer than one image per environment.
- Reality: env keys override envFrom keys, so a forgotten old entry can hide the ConfigMap value.

**❌ Cons**

- Myth: editing a ConfigMap updates the variables in running pods within a minute.
- Myth: a variable from a Secret is fully hidden from anyone in the project.
- Myth: each environment needs its own image with its own settings inside.
- Myth: if a key is in the ConfigMap, that is the value the app gets.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing the ConfigMap and waiting | Pods keep the old value for days | Run oc rollout restart after the change |
| Unquoted numbers in a ConfigMap | The API rejects the ConfigMap because data values must be strings | Quote values like "5432" and "false" |
| Putting passwords in env[].value | The password is in Git and in oc get -o yaml | Use secretKeyRef or a mounted Secret |
| Referencing $(VAR) defined later | The literal text $(VAR) reaches the app | Define a variable before the one that uses it |
| Leaving service links on in big projects | Hundreds of extra variables and slow starts | Set enableServiceLinks: false |
| Trusting oc set env --list alone | envFrom keys are missing from the output | Check with oc exec deploy/NAME -- env |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you pass config to a pod? | env, envFrom, ConfigMap and Secret refs, Downward API, one image for all environments |
| You changed a ConfigMap. Why does the app still show the old value? | Variables are read at container start; restart with oc rollout restart |
| env vs envFrom? | env sets single keys with value or valueFrom; envFrom loads a whole ConfigMap or Secret; env wins on clashes |
| How does a pod learn its own name or memory limit? | Downward API with fieldRef and resourceFieldRef, divisor for units |
| Are secrets in variables safe? | Better than in the image, but visible through oc exec and child processes; files for high value secrets |

#### A weak answer and a strong one

> I put the settings in a ConfigMap and the pod picks them up automatically.

> I keep one image and give each project its own ConfigMap and Secret, loaded with envFrom and secretKeyRef. Variables are read only at container start, so after changing a ConfigMap I run oc rollout restart and watch rollout status. I set enableServiceLinks to false in large projects, and for production database passwords I prefer a mounted Secret over a variable.

The second answer shows the restart behaviour, which is the follow up every interviewer asks, and it shows judgement about secrets instead of treating every value the same.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on your laptop, and spend 20 minutes on this.

- **Deploy:** `oc create deployment envdemo --image=registry.access.redhat.com/ubi9/ubi-minimal -- sleep infinity`.
- **Set and read:** `oc set env deployment/envdemo GREETING=namaste`, then `oc exec deploy/envdemo -- env | grep GREETING`.
- **Use a ConfigMap:** create one with `oc create configmap demo --from-literal=CITY=Pune`, add it with `oc set env deployment/envdemo --from=configmap/demo`, and check again.
- **See the restart rule:** change CITY with `oc edit configmap demo`, confirm the pod still shows Pune, then run `oc rollout restart deployment/envdemo` and check once more.

---

## 12. Key Takeaways

- Environment variables let one image run with different settings in every OpenShift project.
- Values come from plain text, ConfigMaps, Secrets or the Downward API, through env and envFrom.
- oc set env adds, lists and removes variables, and any change to the Deployment starts a rollout.
- Variables are read only at container start, so ConfigMap and Secret edits need oc rollout restart.
- Variables from Secrets stay out of YAML but are still visible to anyone who can exec into the pod.
- Next up is **Secret volumes**, which shows how to mount Secrets as files that update without a restart and stay out of the process environment.
