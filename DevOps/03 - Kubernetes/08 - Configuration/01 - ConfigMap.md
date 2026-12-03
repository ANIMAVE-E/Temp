# ConfigMap

*Kubernetes › Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-configmap

Aadhya worked on the platform team of a telemedicine startup in Chennai. The appointment service sent SMS reminders two hours before every video consultation, about 14,000 a day. One Tuesday at 7:40 AM the SMS provider moved its API to a new URL and switched off the old one with a day's notice that nobody had read. Reminders started failing with connection errors.

The fix was one line: the gateway URL. But that URL lived in `application.properties` inside the container image. Changing it meant a code change, a pull request, a 12 minute pipeline, an image push and a rollout across three replicas. By the time the new image was live it was 8:18 AM. In those 38 minutes about 1,900 reminders failed, and 230 patients missed their slot with a doctor.

In the incident review, the lead asked a simple question: why does changing a URL need a new image? The answer the team adopted is the **ConfigMap**.

![Map of this topic. At the top is a black header node, ConfigMap, pointing to a dashed box with six parts. What it holds, plain settings, not secrets. How updates behave, env vs mounted files. Creating one, kubectl and YAML. Aadhya's SMS outage, config baked in the image. Using it in Pods, env, envFrom and volumes. And interview questions, what they really ask.](../images/kubernetes-configmap/1796029056087-718272626.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ConfigMap Is

> 💡 **In one line**
> 
> A ConfigMap is a Kubernetes object that stores non confidential settings as key and value pairs, so Pods can read them as environment variables or files and the same container image can run unchanged in every environment.

Think of URLs, timeouts, log levels, feature flags and whole config files like `application.yaml` or `nginx.conf`. These change between dev, staging and prod, and sometimes in the middle of an incident. A ConfigMap keeps them outside the image, in the cluster, next to the app that uses them.

- **data:** string values. Most ConfigMaps only use this.
- **binaryData:** base64 encoded bytes for things like a small keystore that is not secret.
- **Namespace scoped:** a Pod can only use ConfigMaps from its own namespace.
- **Size limit:** 1 MiB per ConfigMap. Large files belong in a volume or object storage.
- **Not secret:** values are stored and shown in plain text. Passwords and API keys go in Secrets.

> Build the image once, configure it per environment. That one habit removes a whole class of outages.

---

## 2. Creating a ConfigMap

You can create one straight from the command line. This is handy for quick tests.

```bash
kubectl create configmap appointment-config -n booking \
  --from-literal=SMS_GATEWAY_URL=https://sms.example.net/v2/send \
  --from-literal=SMS_TIMEOUT_MS=3000 \
  --from-literal=LOG_LEVEL=info \
  --from-file=application.yaml
```

*`--from-literal` adds one key. `--from-file` adds a key named after the file, with the whole file as its value. `--from-env-file` reads KEY=value lines.*

For real work, keep it as YAML in Git so every change is reviewed. Add `--dry-run=client -o yaml` to the command above to print the YAML instead of creating the object.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: appointment-config
  namespace: booking
data:
  SMS_GATEWAY_URL: https://sms.example.net/v2/send
  SMS_TIMEOUT_MS: "3000"
  LOG_LEVEL: info
  application.yaml: |
    reminders:
      hoursBefore: 2
      maxRetries: 3
    features:
      videoConsult: true
      whatsappReminders: false
```

*configmap.yaml: three simple keys and one key that holds a whole file. Numbers are quoted because every value must be a string.*

```bash
kubectl apply -f configmap.yaml
kubectl get configmap -n booking
kubectl describe configmap appointment-config -n booking | head -14
```

On a Kubernetes 1.34 cluster the output looks like this; your ages will differ. The `kube-root-ca.crt` ConfigMap exists in every namespace and holds the cluster's CA certificate.

```plaintext
configmap/appointment-config created
NAME                 DATA   AGE
appointment-config   4      5s
kube-root-ca.crt     1      94d
Name:         appointment-config
Namespace:    booking
Labels:       <none>
Annotations:  <none>

Data
====
LOG_LEVEL:
----
info

SMS_GATEWAY_URL:
----
https://sms.example.net/v2/send
```

---

## 3. Using It in a Pod

There are three common ways to hand a ConfigMap to a container, and a single Deployment can use all of them.

![How a ConfigMap reaches a Pod, from top to bottom. A black node, ConfigMap appointment-config, splits into two yellow paths. Left path: env and envFrom, read once at container start, leading to a white container node that sees SMS_GATEWAY_URL. Right path: configMap volume, where keys become files, leading to a white container node that reads /etc/appointment. Both end at a black node, one Pod running the same image in every environment.](../images/kubernetes-configmap/1796029056695-816129178.png)

*Environment variables are read once at start. Mounted files live on disk inside the container.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: appointment-api
  namespace: booking
spec:
  replicas: 3
  selector:
    matchLabels:
      app: appointment-api
  template:
    metadata:
      labels:
        app: appointment-api
    spec:
      containers:
        - name: api
          image: registry.example.com/booking/appointment-api:4.12.0
          ports:
            - containerPort: 8080
          env:
            - name: SMS_GATEWAY_URL
              valueFrom:
                configMapKeyRef:
                  name: appointment-config
                  key: SMS_GATEWAY_URL
            - name: SMS_TIMEOUT_MS
              valueFrom:
                configMapKeyRef:
                  name: appointment-config
                  key: SMS_TIMEOUT_MS
          envFrom:
            - configMapRef:
                name: shared-config
                optional: true
              prefix: SHARED_
          volumeMounts:
            - name: app-config
              mountPath: /etc/appointment
              readOnly: true
      volumes:
        - name: app-config
          configMap:
            name: appointment-config
            items:
              - key: application.yaml
                path: application.yaml
```

*deployment.yaml: two single keys as env vars, a whole optional ConfigMap through envFrom, and one key mounted as a file.*

- **env with configMapKeyRef:** picks one key and gives it an env var name. Clear and explicit.
- **envFrom with configMapRef:** turns every key into an env var. `prefix: SHARED_` avoids name clashes, and `optional: true` lets the Pod start even if `shared-config` does not exist.
- **configMap volume:** each selected key becomes a file under `mountPath`. Here the app reads `/etc/appointment/application.yaml`.
- **items:** mounts only the listed keys. Without it, every key becomes a file.

```bash
kubectl exec deploy/appointment-api -n booking -- printenv SMS_GATEWAY_URL SMS_TIMEOUT_MS
kubectl exec deploy/appointment-api -n booking -- ls -la /etc/appointment
```

*Check what the container really sees, not what you think you applied.*

```plaintext
https://sms.example.net/v2/send
3000
total 0
drwxrwxrwx 3 root root  100 Nov 30 09:14 .
drwxr-xr-x 1 root root 4096 Nov 30 09:14 ..
drwxr-xr-x 2 root root   60 Nov 30 09:14 ..2026_11_30_09_14_02.3485961283
lrwxrwxrwx 1 root root   32 Nov 30 09:14 ..data -> ..2026_11_30_09_14_02.3485961283
lrwxrwxrwx 1 root root   23 Nov 30 09:14 application.yaml -> ..data/application.yaml
```

Those symlinks are how the kubelet updates files safely. It writes a new timestamped folder, then switches the `..data` link in one step, so the app never reads half a file.

---

## 4. How Updates Really Behave

This is the part that catches most people, including Aadhya's team on their first try.

| How the Pod uses it | After you edit the ConfigMap | What you must do |
|---|---|---|
| env or envFrom | Nothing changes in running containers | Restart the Pods |
| Mounted volume | Files update on their own, usually within a minute or so | The app must re-read the file |
| Mounted with subPath | Never updates | Restart the Pods |
| immutable: true | Edits to data are rejected | Create a new ConfigMap with a new name |

![Update flow in two rows. Top row: kubectl apply of an edited ConfigMap, then the API server stores the new version, then the kubelet syncs mounted files, highlighted in yellow. Bottom row: env vars are still the old values, shown in grey, then a rollout restart starts new Pods, highlighted in yellow, and finally new values are everywhere with no rebuild, shown in black.](../images/kubernetes-configmap/1796029057363-288281343.png)

*Files catch up by themselves. Environment variables need new Pods.*

```bash
kubectl apply -f configmap.yaml
kubectl rollout restart deployment/appointment-api -n booking
kubectl rollout status deployment/appointment-api -n booking
```

*The standard way to roll a config change into env vars. Pods are replaced gradually, so there is no downtime.*

```plaintext
configmap/appointment-config configured
deployment.apps/appointment-api restarted
Waiting for deployment "appointment-api" rollout to finish: 1 out of 3 new replicas have been updated...
Waiting for deployment "appointment-api" rollout to finish: 2 out of 3 new replicas have been updated...
Waiting for deployment "appointment-api" rollout to finish: 1 old replicas are pending termination...
deployment "appointment-api" successfully rolled out
```

> 💡 **A cleaner pattern for production**
> 
> Give each version of the config its own name and point the Deployment at it. Changing the name changes the Pod template, so Kubernetes rolls out new Pods automatically, and rolling back the Deployment also rolls back the config. Kustomize does this for you with configMapGenerator.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: booking
resources:
  - deployment.yaml
configMapGenerator:
  - name: appointment-config
    literals:
      - SMS_GATEWAY_URL=https://sms.example.net/v2/send
      - SMS_TIMEOUT_MS=3000
      - LOG_LEVEL=info
    files:
      - application.yaml
```

*kustomization.yaml: Kustomize builds the ConfigMap, adds a hash of its contents to the name and rewrites the Deployment to use it.*

```bash
kubectl kustomize . | grep -m1 'name: appointment-config'
```

```plaintext
  name: appointment-config-65mhtg2t98
```

#### Immutable ConfigMaps

Setting `immutable: true` locks the data. Nobody can edit it by mistake, and the kubelet stops watching it for changes, which takes real load off the API server in clusters with thousands of Pods. To change the values you create a new ConfigMap, such as `appointment-config-v8`, and point the Deployment at it.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: appointment-config-v7
  namespace: booking
immutable: true
data:
  SMS_GATEWAY_URL: https://sms.example.net/v3/send
  SMS_TIMEOUT_MS: "3000"
  LOG_LEVEL: info
```

*An immutable ConfigMap. The version number lives in the name.*

---

## 5. ConfigMap Compared With Other Options

| Option | Good for | Watch out for |
|---|---|---|
| Baked into the image | Defaults that never change per environment | Every change needs a rebuild |
| Plain `env` in the Deployment | One or two values owned by the app team | Values repeated across Deployments |
| ConfigMap | Non secret settings and config files | Plain text, 1 MiB limit |
| Secret | Passwords, tokens, keys, certificates | Needs RBAC and encryption at rest to be truly safe |
| External store such as AWS AppConfig or Consul | Live feature flags shared across many services | Another system to run and secure |

---

## 6. Common Myths

**✅ Pros**

- Reality: ConfigMap data is plain text that anyone with read access can see.
- Reality: env vars keep their old values until the container restarts.
- Reality: one image with a ConfigMap per environment is the normal pattern.
- Reality: a missing ConfigMap blocks the Pod unless the reference is optional.

**❌ Cons**

- Myth: a ConfigMap is a safe place for a database password.
- Myth: editing a ConfigMap updates every running app instantly.
- Myth: you need a separate image for dev, staging and prod.
- Myth: if a ConfigMap is missing, the Pod just starts with empty values.

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting passwords in a ConfigMap | Anyone who can read ConfigMaps sees them | Use a Secret, covered next |
| Expecting env vars to update | The app keeps the old URL after you apply | Run `kubectl rollout restart` or use hashed names |
| Mounting with subPath and waiting | The file never changes | Mount the folder, or restart after edits |
| Typo in the ConfigMap name | Pod stuck in CreateContainerConfigError | Check `kubectl describe pod` events |
| Unquoted numbers and booleans in data | kubectl apply fails because values must be strings | Quote them, like `"3000"` |

When a Pod refers to a ConfigMap that does not exist, the events tell you exactly what is wrong. On a test cluster with a typo in the name the output looks like this; your Pod names will differ.

```bash
kubectl get pods -n booking
kubectl describe pod -n booking -l app=appointment-api | grep -A3 Events
```

```plaintext
NAME                               READY   STATUS                       RESTARTS   AGE
appointment-api-7c9d5b8f6d-x2k4p   0/1     CreateContainerConfigError   0          41s
Events:
  Type     Reason     Age               From               Message
  ----     ------     ----              ----               -------
  Warning  Failed     8s (x5 over 41s)  kubelet            Error: configmap "appointmnet-config" not found
```

---

## 8. Aadhya's Fix, Step by Step

The week after the incident, Aadhya moved the appointment service's settings out of the image.

1. **List the settings:** pull every URL, timeout and flag out of `application.properties` and keep only true defaults in the image.
2. **Write the ConfigMap** in Git, one per environment, through a Kustomize overlay.
3. **Wire it in:** env vars for the SMS URL and timeout, a mounted `application.yaml` for reminder rules.
4. **Use hashed names** with configMapGenerator so every config change rolls out like a normal deploy.
5. **Move the SMS API key** into a Secret, because it never belonged in a ConfigMap either.
6. **Rehearse:** change the URL in staging and time the rollout.

A month later the SMS provider changed its endpoint again. This time Aadhya edited one line in Git, the pipeline applied the overlay, and the new Pods were live in under two minutes. No reminder failed, and no new image was built.

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a ConfigMap? | Non secret key and value config, namespace scoped, decouples config from the image |
| How can a Pod consume it? | env with configMapKeyRef, envFrom, and volume mounts |
| Do Pods see ConfigMap updates? | Mounted files yes after a short delay, env vars and subPath no |
| ConfigMap vs Secret? | Secrets for sensitive data, with RBAC and encryption at rest |
| How do you roll out a config change safely? | rollout restart, or hashed names with Kustomize or a checksum annotation in Helm |

#### A weak answer and a strong one

> A ConfigMap stores configuration and the Pod picks up changes automatically.

> A ConfigMap holds non secret settings so one image runs in every environment. I inject single keys with configMapKeyRef and mount whole files as volumes. Mounted files update after a short delay but env vars do not, so I use Kustomize hashed names, which turns every config change into a normal rollout that I can roll back. Anything sensitive goes in a Secret.

The strong answer fixes the update myth in the weak one and shows a production habit, which is what the follow up questions will test.

---

## 10. Try This Today

This takes about 15 minutes on minikube or kind, both free.

- **Create:** run `kubectl create configmap demo --from-literal=COLOR=blue`.
- **Use it twice:** run a busybox Pod that reads COLOR as an env var and also mounts the ConfigMap at `/config`, with `sleep 3600` as its command.
- **Change it:** run `kubectl edit configmap demo` and set COLOR to green.
- **Observe:** check `printenv COLOR` and `cat /config/COLOR` every 20 seconds and note which one changes, and how long it takes.

---

## 11. Key Takeaways

- A ConfigMap stores non secret settings outside the image, so one image runs in every environment.
- Pods use it through env with configMapKeyRef, envFrom, or a mounted volume.
- Mounted files update after a short delay; env vars and subPath mounts need a Pod restart.
- Hashed or versioned ConfigMap names turn config changes into normal, reversible rollouts.
- ConfigMaps are plain text, limited to 1 MiB and namespace scoped.
- Next up is **Secrets**, which covers where passwords, tokens and keys should live and how to keep them safe in a cluster.
