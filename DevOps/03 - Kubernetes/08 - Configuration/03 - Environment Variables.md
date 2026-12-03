# Environment Variables

*Kubernetes › Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-environment-variables

Esha was a DevOps engineer at an edtech company in Hyderabad that ran online exams for engineering colleges. The `results-api` ran as 12 pods on Azure Kubernetes Service and wrote every submitted answer sheet to a PostgreSQL database. On the morning of a semester exam for about 18,000 students, a teammate added a shared ConfigMap called `common-config` to every Deployment with `envFrom`, to save copying the same log and timeout settings everywhere.

Nobody noticed that `common-config` also had a `DB_URL` key, left over from testing, pointing at the staging database. It was listed after the app's own ConfigMap, so it quietly won. For 25 minutes, about 4,200 answer sheets went to staging. The data was recovered, but results were delayed by three hours and the college's exam cell called four times.

The YAML was valid and every pod was healthy. The bug was in how Kubernetes builds a container's environment. This lesson walks through every source of environment variables, the order in which they win, and how Esha made the setup safe.

![Map of this topic. A black header node, Environment Variables, points to a dashed box with six parts. Plain values, env with name and value. From config objects, ConfigMaps and Secrets. Downward API, Pod name, IP and limits. Who wins, env beats envFrom. Changing them, set env and a new rollout. Interview questions, what they really ask.](../images/kubernetes-environment-variables/1796028905494-923143799.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Variables Are in Kubernetes

> 💡 **In one line**
> 
> Environment variables are name and value pairs that Kubernetes sets for a container when it starts, built from plain values in the Pod spec, ConfigMaps, Secrets and the Pod's own metadata, so one image can run with different settings in every environment.

Environment variables are the oldest and simplest way to configure an app. Almost every language reads them in one line: `os.environ` in Python, `System.getenv` in Java, `process.env` in Node.js. Kubernetes builds the environment once, when the container starts, from several sources.

| Source | Field in the container spec | Typical use |
|---|---|---|
| Plain value | env with value | APP_ENV=production, feature flags |
| One key from a ConfigMap | env with configMapKeyRef | A setting shared across apps |
| One key from a Secret | env with secretKeyRef | A password or API token |
| Every key in a ConfigMap or Secret | envFrom | Many settings loaded in bulk |
| Pod and container facts | env with fieldRef or resourceFieldRef | Pod name, node name, memory limit |
| The image itself | ENV in the Dockerfile | Safe defaults baked into the image |

---

## 2. Setting Plain Values

The simplest form lists names and values under `env` in each container.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: env-demo
spec:
  containers:
    - name: app
      image: busybox:1.37
      command: ["sh", "-c", "printenv | sort && sleep 3600"]
      env:
        - name: APP_ENV
          value: production
        - name: DB_PORT
          value: "5432"
        - name: DB_HOST
          value: results-db.exams.svc.cluster.local
        - name: DB_URL
          value: postgresql://$(DB_HOST):$(DB_PORT)/results
```

*Values must be strings, so numbers like 5432 need quotes. `$(DB_HOST)` is expanded by Kubernetes, not by a shell.*

- **Quote numbers and booleans:** `value: 5432` or `value: true` is rejected by the API server, because YAML reads them as a number and a boolean.
- **Dependent variables:** `$(NAME)` is replaced with a variable defined **earlier** in the same list. If the name is not defined yet, the text stays as it is. Use `$$(NAME)` when you need the literal text.
- **Image defaults:** anything in `env` overrides an `ENV` line with the same name in the Dockerfile.

---

## 3. Pulling Values from ConfigMaps and Secrets

Real apps keep settings in ConfigMaps and credentials in Secrets, then pull them in. You can take one key at a time or everything at once.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: exams
spec:
  replicas: 12
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      containers:
        - name: api
          image: ghcr.io/example/results-api:3.2.0
          envFrom:
            - configMapRef:
                name: results-config
            - configMapRef:
                name: common-config
              prefix: COMMON_
          env:
            - name: DB_URL
              valueFrom:
                configMapKeyRef:
                  name: results-config
                  key: DB_URL
            - name: LOG_LEVEL
              valueFrom:
                configMapKeyRef:
                  name: common-config
                  key: LOG_LEVEL
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: db-creds
                  key: DB_PASSWORD
```

*This is the version Esha shipped after the incident. The database URL and password come from named keys, and the shared ConfigMap now carries a prefix.*

- **configMapKeyRef and secretKeyRef:** copy exactly one key into one variable, and you can rename it on the way. If the key or object is missing, the container fails to start with `CreateContainerConfigError`, unless you set `optional: true`.
- **envFrom:** loads every key in the object as a variable. Fast to write, but the Deployment no longer shows which variables the app gets.
- **prefix:** adds text in front of every name from that source, so `DB_URL` in `common-config` becomes `COMMON_DB_URL` and cannot clash with anything.

> **Note**
> 
> Secrets in env vars are easy, but they show up in crash dumps, debug pages and child processes. For passwords that rotate, mounting the Secret as a file is often the better choice.

---

## 4. The Downward API: Facts About the Pod Itself

Sometimes an app needs to know where it is running: its Pod name for logs, its namespace, its IP, or its own memory limit. The Downward API exposes these without any call to the Kubernetes API.

```yaml
env:
  - name: POD_NAME
    valueFrom:
      fieldRef:
        fieldPath: metadata.name
  - name: POD_NAMESPACE
    valueFrom:
      fieldRef:
        fieldPath: metadata.namespace
  - name: POD_IP
    valueFrom:
      fieldRef:
        fieldPath: status.podIP
  - name: NODE_NAME
    valueFrom:
      fieldRef:
        fieldPath: spec.nodeName
  - name: MEMORY_LIMIT_MB
    valueFrom:
      resourceFieldRef:
        resource: limits.memory
        divisor: 1Mi
```

*This snippet goes inside a container spec. With a 2Gi limit, `MEMORY_LIMIT_MB` becomes 2048.*

`fieldRef` reads Pod fields such as `metadata.name`, `metadata.namespace`, `status.podIP`, `spec.nodeName` and `spec.serviceAccountName`. `resourceFieldRef` reads the container's requests and limits, and `divisor` sets the unit.

---

## 5. Who Wins When Names Clash

This is the part that caught Esha's team. When the same name comes from more than one source, Kubernetes applies a fixed order.

![Order in which sources are applied, in two rows. First row: image ENV from the Dockerfile, then envFrom 1, results-config, then envFrom 2, common-config, highlighted yellow because a later envFrom source wins over an earlier one. An arrow labelled overridden by goes to the second row: the env list, highlighted yellow, which always wins, then the final environment in black, which is what printenv shows.](../images/kubernetes-environment-variables/1796028906402-422827636.png)

*Later sources override earlier ones, and the env list overrides everything.*

1. Variables from the image's `ENV` lines are the base.
2. Each `envFrom` source is applied in order. If two sources share a key, the **later** one wins.
3. Entries in `env` are applied last, so they override anything from `envFrom` or the image.

In the incident, `common-config` was the second `envFrom` source, so its staging `DB_URL` replaced the correct one from `results-config`. No error, no warning, just a different value.

> 💡 **A simple rule that prevents this**
> 
> Put anything that must never be wrong, like database URLs and credentials, in the `env` list with an explicit source. Use `envFrom` only for low risk settings, and give shared ConfigMaps a `prefix`.

---

## 6. Inspecting and Changing Env Vars

#### Seeing what a container actually got

```bash
kubectl exec -n exams deploy/results-api -- printenv DB_URL LOG_LEVEL HOSTNAME
kubectl get deploy results-api -n exams -o jsonpath='{.spec.template.spec.containers[0].env[*].name}'
```

On a test cluster the output looks like this; your values will differ. `printenv` shows what the running process sees, while the jsonpath query lists the names the Deployment sets through `env`.

```plaintext
postgresql://results-db.exams.svc.cluster.local:5432/results
info
results-api-6d9f7c8b5-x2kqp
DB_URL LOG_LEVEL DB_PASSWORD
```

You will also see variables you never set, such as `KUBERNETES_SERVICE_HOST` and one `_SERVICE_HOST` and `_SERVICE_PORT` pair for every Service that existed in the namespace when the Pod started. These are service links. In a namespace with hundreds of Services they can clash with app variables or slow startup, so many teams set `enableServiceLinks: false` in the Pod spec and use DNS names instead.

#### Changing a value

A running container's environment cannot be changed. Kubernetes changes it by replacing Pods.

```bash
kubectl set env deployment/results-api -n exams LOG_LEVEL=debug
kubectl rollout status deployment/results-api -n exams
```

```plaintext
deployment.apps/results-api env updated
Waiting for deployment "results-api" rollout to finish: 4 out of 12 new replicas have been updated...
deployment "results-api" successfully rolled out
```

![What happens when you change an env var, in two rows. First row: kubectl set env LOG_LEVEL=debug, highlighted yellow, changes the Pod template in the Deployment, which creates a new ReplicaSet. Second row: new Pods start with the new env, then old Pods are terminated, shown in black as the final step.](../images/kubernetes-environment-variables/1796028908937-254496425.png)

*Changing env on a Deployment always means a rolling update.*

Editing a ConfigMap does **not** trigger this. Pods that loaded it through env keep the old values until they restart, so follow a ConfigMap change with `kubectl rollout restart`. In GitOps, keep the change in Git rather than using `set env` by hand.

---

## 7. Esha's Exam Day, Fixed Properly

Here is what Esha changed in the week after the incident.

1. **Find every clash:** run `kubectl get configmap -A -o yaml` and compare the keys in shared ConfigMaps with each app's own keys.
2. **Remove test leftovers:** delete `DB_URL` from `common-config`, which never needed it.
3. **Make critical values explicit:** move `DB_URL` and `DB_PASSWORD` into the `env` list with `configMapKeyRef` and `secretKeyRef`.
4. **Prefix shared config:** load `common-config` with `prefix: COMMON_`.
5. **Turn off service links:** set `enableServiceLinks: false`, since the app reaches its database by DNS name.
6. **Check in CI:** a pipeline step renders each manifest and fails the build if a key appears in two `envFrom` sources.

At the next exam, with 21,000 students, a teammate again added a shared ConfigMap with a stray key. The CI check failed the merge in under a minute, and every answer sheet landed in the production database.

---

## 8. Common Myths

**✅ Pros**

- Reality: env vars are fixed at container start; Pods must restart to see new values.
- Reality: when names clash, a later envFrom source wins and env beats them all, with no warning.
- Reality: env values must be strings, so numbers and booleans need quotes.
- Reality: Secret values in env vars are plain text inside the container.

**❌ Cons**

- Myth: editing a ConfigMap updates env vars in running Pods.
- Myth: Kubernetes rejects a Pod when two sources define the same variable.
- Myth: you can write port numbers without quotes in env.
- Myth: a variable from secretKeyRef stays encrypted in the container.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Loading shared ConfigMaps with envFrom and no prefix | A stray key silently overrides app settings | Use prefix or explicit keyRefs |
| Unquoted numbers in value | The API server rejects the manifest | Write value: "5432" |
| Using $(VAR) before VAR is defined | The literal text $(VAR) reaches the app | Define dependencies earlier in the list |
| Expecting ConfigMap edits to apply live | Pods keep old values for days | Run a rollout restart after the change |
| Logging the whole environment at startup | Passwords land in log storage | Log only selected, non secret names |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Ways to set env vars in a Pod? | value, configMapKeyRef, secretKeyRef, envFrom, fieldRef, resourceFieldRef |
| env and envFrom set the same name. Which wins? | env always wins; among envFrom sources the later one wins |
| How do you give a Pod its own name? | Downward API fieldRef with metadata.name |
| Does a ConfigMap change reach env vars? | No, only after a restart; mounted volumes update in place |
| What are service link variables? | SERVICE_HOST and SERVICE_PORT per Service; disable with enableServiceLinks |

#### A weak answer and a strong one

> We put all our config in a ConfigMap and use envFrom, and Kubernetes sets the variables for the app.

> We use envFrom only for low risk settings, with a prefix on shared ConfigMaps, and we pull critical values like the database URL and password through configMapKeyRef and secretKeyRef in the env list, because env always beats envFrom. After a stray key in a shared ConfigMap once overrode our database URL, we added a CI check that fails on duplicate keys.

The second answer shows the precedence rule, a design choice based on it and a real lesson learnt from production.

---

## 11. Try This Today

About 20 minutes on a free local cluster such as kind or minikube.

- **Create two ConfigMaps:** `kubectl create configmap a --from-literal=DB_URL=prod` and `kubectl create configmap b --from-literal=DB_URL=staging`.
- **Load both:** run a busybox Pod with `envFrom` listing `a` then `b`, and check `printenv DB_URL`. Then swap the order and check again.
- **Override it:** add `DB_URL` to the `env` list and confirm it wins over both.
- **Use the Downward API:** add `POD_NAME` and `MEMORY_LIMIT_MB` from section 4 and print them.
- **Try a change:** edit ConfigMap `a` and see that the running Pod still shows the old value until it is recreated.

---

## 12. Key Takeaways

- Kubernetes builds a container's environment once, at start, from the image, envFrom sources and the env list.
- Among envFrom sources the later one wins, and env always wins over envFrom and the image.
- Use keyRefs for critical values and a prefix on shared ConfigMaps to avoid silent clashes.
- The Downward API gives a container its Pod name, namespace, IP, node and resource limits.
- Changing env means new Pods; ConfigMap edits need a rollout restart to reach env vars.
- Next up is **Volume Configuration**, which covers how Pods mount storage and config as files, from emptyDir and hostPath to ConfigMap, Secret and persistent volumes.
