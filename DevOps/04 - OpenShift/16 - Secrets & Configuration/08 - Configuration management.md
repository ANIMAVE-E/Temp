# Configuration management

*OpenShift › Secrets & Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-configuration-management

Anaya was the only DevOps engineer at an edtech company in Hyderabad that sold live coding courses. Their API ran on OpenShift in three projects: dev, staging and production. Each environment had its own container image, because the database URL, log level and payment mode were written into a `config.properties` file that was copied into the image during the build. Three images, three 14 minute pipelines, for the same code.

On a Saturday evening a developer needed a quick hotfix in production. The pipeline was rushed, and the production image was built with the staging properties file by mistake. For 50 minutes the live site sent every payment to the gateway's sandbox. About 1,300 students saw a successful checkout and got no course access, and the support team spent the whole Sunday matching payments by hand. In the post mortem Anaya wrote one sentence on the whiteboard: *the image should not know where it is running*.

![Map of this topic. A black header node reads Configuration management and points to six parts. Config outside the image, one image in many places. ConfigMaps, from literals, files and env files. Using config in pods, envFrom and volumes. When config changes, env vars versus files. Kustomize overlays, Anaya's three environments. And interview questions, what they really ask.](../images/openshift-configuration-management/1796024372584-547155722.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Configuration Management Means in OpenShift

> 💡 **In one line**
> 
> Configuration management in OpenShift means building one container image and supplying everything that differs between environments, such as URLs, flags, log levels and config files, at deploy time through ConfigMaps, Secrets and environment variables, kept in Git and applied the same way every time.

This idea comes from the Twelve Factor App method: store config in the environment, not in the code. A good test is simple. If you could make the repository public right now without leaking anything, and promote the exact same image from dev to production, your config is in the right place.

OpenShift gives you three tools for this. **ConfigMaps** hold non sensitive settings. **Secrets** hold passwords, tokens and keys. **Environment variables** and **mounted files** are how both reach the container. On top of that, a tool like Kustomize lets you keep one base and small per environment changes in Git.

> Build once, configure per environment, deploy many times.

---

## 2. Creating ConfigMaps

A ConfigMap is a namespaced object of key and value pairs. Values can be short strings or whole files, up to a total of 1 MiB per ConfigMap. There are three common ways to create one.

```bash
oc create configmap learnhub-config \
  --from-literal=APP_ENV=staging \
  --from-literal=LOG_LEVEL=debug \
  -n learnhub-staging

oc create configmap learnhub-features \
  --from-file=features.json -n learnhub-staging

oc create configmap learnhub-env \
  --from-env-file=staging.env -n learnhub-staging
```

*`--from-literal` for single values, `--from-file` to store a whole file under its file name, `--from-env-file` to turn each KEY=value line into its own key.*

```plaintext
configmap/learnhub-config created
configmap/learnhub-features created
configmap/learnhub-env created
```

Look at what was stored. The output below is from an OpenShift 4.18 cluster, with metadata trimmed:

```bash
oc get configmap learnhub-features -n learnhub-staging -o yaml
```

```plaintext
apiVersion: v1
data:
  features.json: |
    {
      "newCheckout": false,
      "liveClasses": true
    }
kind: ConfigMap
metadata:
  name: learnhub-features
  namespace: learnhub-staging
```

> **Note**
> 
> Commands like these are fine for learning. In real projects the ConfigMap lives as YAML or a Kustomize generator in Git, so every change is reviewed and can be rolled back.

---

## 3. Using Config Inside Pods

A ConfigMap reaches a container in one of two shapes: as environment variables or as files in a directory.

![Diagram of one pod receiving its configuration. Three nodes in a row point down to the pod in learnhub-prod, which has production values plugged in. The first is a black node, one image learnhub-api version 5.8.2. The second, highlighted in yellow, is ConfigMaps, giving environment variables and the features.json file. The third is a Secret with PAYMENT_API_KEY.](../images/openshift-configuration-management/1796024373727-264126861.png)

*The image stays the same everywhere. What changes is what gets plugged into it.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: learnhub-api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: learnhub-api
  template:
    metadata:
      labels:
        app: learnhub-api
    spec:
      containers:
        - name: api
          image: quay.io/acme/learnhub-api:5.8.1
          ports:
            - containerPort: 8080
          envFrom:
            - configMapRef:
                name: learnhub-config
          env:
            - name: PAYMENT_API_KEY
              valueFrom:
                secretKeyRef:
                  name: learnhub-payment
                  key: api-key
          volumeMounts:
            - name: features
              mountPath: /etc/learnhub
              readOnly: true
      volumes:
        - name: features
          configMap:
            name: learnhub-features
```

*`envFrom` turns every key into an environment variable. `secretKeyRef` pulls one value from a Secret. The volume shows each key of learnhub-features as a file under /etc/learnhub.*

The same wiring can be added to an existing Deployment from the command line, which is handy for quick tests:

```bash
oc set env deployment/learnhub-api --from=configmap/learnhub-config
oc set volume deployment/learnhub-api --add --name=features \
  --type=configmap --configmap-name=learnhub-features \
  --mount-path=/etc/learnhub
oc set env deployment/learnhub-api --list
```

*`--list` prints the variables the Deployment will give its containers.*

```plaintext
# deployments/learnhub-api, container api
# APP_ENV from configmap learnhub-config, key APP_ENV
# LOG_LEVEL from configmap learnhub-config, key LOG_LEVEL
# PAYMENT_API_KEY from secret learnhub-payment, key api-key
```

*Trimmed output. Each line names the source of a variable, which is useful when you are not sure where a value comes from.*

---

## 4. What Happens When Config Changes

This is where most surprises come from. Editing a ConfigMap does not restart anything by itself, and the two delivery shapes behave differently.

| How the config is used | After you edit the ConfigMap | What you need to do |
|---|---|---|
| Environment variables (env, envFrom) | Running pods keep the old values | Restart the rollout |
| Mounted volume | Files update in place, usually within a minute or two | App must reread the file, or restart |
| Mounted with subPath | File never updates | Restart the rollout |
| ConfigMap marked immutable: true | Edits are rejected by the API | Create a new ConfigMap and point to it |
| Kustomize generator with hash suffix | A new ConfigMap name appears | Apply; the Deployment rolls out by itself |

```bash
oc rollout restart deployment/learnhub-api -n learnhub-staging
oc rollout status deployment/learnhub-api -n learnhub-staging
```

```plaintext
deployment.apps/learnhub-api restarted
Waiting for deployment "learnhub-api" rollout to finish: 1 out of 2 new replicas have been updated...
deployment "learnhub-api" successfully rolled out
```

To confirm what a running pod actually sees, ask the pod itself rather than the ConfigMap:

```bash
oc exec deploy/learnhub-api -- printenv APP_ENV LOG_LEVEL
oc exec deploy/learnhub-api -- cat /etc/learnhub/features.json
```

> 💡 **The rule that saves debugging time**
> 
> The ConfigMap shows what you asked for. The pod shows what is really running. When the two disagree, the pod was started before the change, or it reads env vars that never refresh. Always check inside the pod.

---

## 5. ConfigMaps, Secrets or the Image?

| Kind of setting | Where it belongs | Example |
|---|---|---|
| Same in every environment | In the image or code defaults | Server port 8080, request timeout |
| Differs per environment, not sensitive | ConfigMap | APP_ENV, LOG_LEVEL, feature flags |
| Sensitive | Secret, ideally from an external store | Database password, payment API key |
| Whole config files | ConfigMap mounted as a volume | nginx.conf, application.yaml |
| Per pod or per node facts | Downward API env vars | Pod name, namespace, node name |

Secrets are consumed exactly like ConfigMaps (`secretRef`, `secretKeyRef`, secret volumes), so the patterns here carry over. Where the secret values themselves should come from is the subject of the next topic.

---

## 6. One Image, Many Environments With Kustomize

Kustomize is built into `oc`, so `oc apply -k` works with no extra install. You keep a **base** with the Deployment and default values, and a small **overlay** per environment that changes only what differs.

```plaintext
learnhub/
  base/
    deployment.yaml
    features.json
    kustomization.yaml
  overlays/
    staging/
      kustomization.yaml
    prod/
      kustomization.yaml
```

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - deployment.yaml
configMapGenerator:
  - name: learnhub-config
    literals:
      - APP_ENV=staging
      - LOG_LEVEL=debug
      - PAYMENT_MODE=sandbox
  - name: learnhub-features
    files:
      - features.json
```

*base/kustomization.yaml. Safe defaults: anything that forgets to override gets sandbox payments, never live ones.*

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: learnhub-prod
resources:
  - ../../base
configMapGenerator:
  - name: learnhub-config
    behavior: merge
    literals:
      - APP_ENV=production
      - LOG_LEVEL=warn
      - PAYMENT_MODE=live
images:
  - name: quay.io/acme/learnhub-api
    newTag: 5.8.2
replicas:
  - name: learnhub-api
    count: 6
```

*overlays/prod/kustomization.yaml. Only the differences: namespace, three values, the image tag and the replica count.*

Preview what will be applied before touching the cluster. This is real output from `oc kustomize overlays/prod` (the same as `kubectl kustomize`), trimmed to the ConfigMap:

```plaintext
apiVersion: v1
data:
  APP_ENV: production
  LOG_LEVEL: warn
  PAYMENT_MODE: live
kind: ConfigMap
metadata:
  name: learnhub-config-8db57tffg2
  namespace: learnhub-prod
```

Notice the suffix `-8db57tffg2`. The generator adds a hash of the contents to the name, and rewrites the Deployment to point at it. Change one value and the name changes, so the pod template changes, and OpenShift does a rolling update on its own. No forgotten restarts.

![Kustomize flow in two rows. First row: base holds the Deployment and defaults, then overlays/prod, highlighted in yellow, merges production values, then oc apply -k overlays/prod. Second row: a new ConfigMap name appears because the hash suffix changes, highlighted in yellow, then the black final node, a rolling update so pods get the new config.](../images/openshift-configuration-management/1796024375828-920560853.png)

*A config change becomes a normal, reviewed, rolling deployment.*

```bash
oc diff -k overlays/prod
oc apply -k overlays/prod
```

*`oc diff -k` shows exactly what would change on the live cluster. Run it in the pipeline before every apply.*

---

## 7. Anaya's Fix, Step by Step

It took Anaya two weeks of evenings, and the result was simpler than what it replaced.

1. **Pull config out:** changed the app to read APP_ENV, LOG_LEVEL and PAYMENT_MODE from environment variables, and features from `/etc/learnhub/features.json`.
2. **One image:** deleted the per environment Dockerfiles. The pipeline now builds `learnhub-api` once per commit, about 14 minutes, instead of three times.
3. **Split by sensitivity:** put plain settings in ConfigMap generators and the payment key in a Secret referenced with `secretKeyRef`.
4. **Overlays:** created base plus staging and prod overlays, with safe sandbox defaults in base.
5. **Promote by tag:** promotion to production became a one line change of `newTag` in overlays/prod, reviewed in a pull request.
6. **Guard rail:** the pipeline runs `oc kustomize overlays/prod | grep 'PAYMENT_MODE: live'` and fails if production would ever run in sandbox mode.

Three months later the same developer shipped a Saturday hotfix. It was the exact image that had passed staging, with production values plugged in by the overlay. Total time from merge to live was 19 minutes, and the support team had a quiet Sunday.

---

## 8. Common Myths

**✅ Pros**

- Reality: one image promoted through environments is what you actually tested.
- Reality: env vars from a ConfigMap stay frozen until the pod restarts.
- Reality: ConfigMaps are plain text, so sensitive values belong in Secrets.
- Reality: a hash suffix generator turns every config change into a rollout.

**❌ Cons**

- Myth: a separate image per environment is safer.
- Myth: editing a ConfigMap updates the running app straight away.
- Myth: a ConfigMap is fine for passwords if the project is private.
- Myth: you have to remember to restart pods after every config change.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Baking environment config into the image | Wrong config ships with the wrong build | One image, config at deploy time |
| Editing ConfigMaps by hand with oc edit | Cluster drifts from Git and nobody knows why | Change YAML in Git, apply with oc apply -k |
| Expecting env vars to refresh | Pods run old values after the change | Restart the rollout or use hashed generators |
| Using subPath for a file that changes | File never updates in the pod | Mount the whole directory instead |
| Risky defaults in base | A forgotten override hits real customers | Make base defaults the safe option |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it shows whether you have run more than one environment.

| Question | What a strong answer includes |
|---|---|
| ConfigMap vs Secret? | Sensitivity, both consumed the same way, Secrets need RBAC and encryption |
| How do pods use a ConfigMap? | env, envFrom, volume mounts, and the subPath caveat |
| You changed a ConfigMap but the app did not change. Why? | Env vars are fixed at start; restart or use hashed names |
| How do you manage dev, staging and prod config? | One image, Kustomize base and overlays, GitOps, oc diff before apply |
| What is an immutable ConfigMap? | immutable: true, edits rejected, less API load, change by creating a new one |

#### A weak answer and a strong one

> I put the config in a ConfigMap and when it changes I update it and the app picks it up.

> We build one image and inject config at deploy time. Plain settings go in ConfigMaps from Kustomize generators, secrets in Secrets. The generator adds a content hash to the ConfigMap name, so any change rolls the Deployment automatically, because env vars never refresh in a running pod. Each environment is a small overlay, and the pipeline runs oc diff -k before oc apply -k. We moved to this after a production build shipped with staging config and sent 1,300 payments to the sandbox.

The strong answer covers where config lives, how changes reach pods, how environments differ, and why the team cares.

---

## 11. Try This Today

Everything here works in the free Red Hat Developer Sandbox or OpenShift Local.

- **Create:** run `oc create configmap demo-config --from-literal=GREETING=hello` and `oc create deployment demo --image=registry.access.redhat.com/ubi9/ubi-minimal -- sleep infinity`.
- **Wire it:** run `oc set env deployment/demo --from=configmap/demo-config`, then `oc exec deploy/demo -- printenv GREETING`.
- **Change it:** edit the value with `oc create configmap demo-config --from-literal=GREETING=namaste --dry-run=client -o yaml | oc apply -f -`, check the pod again, and see the old value until you run `oc rollout restart deployment/demo`.
- **Kustomize:** make a base and an overlay folder like section 6 and compare `oc kustomize` output for each.

---

## 12. Key Takeaways

- Build one image and supply environment specific settings at deploy time.
- ConfigMaps hold plain settings; Secrets hold sensitive ones; both reach pods as env vars or files.
- Env vars never refresh in a running pod; mounted files do, except with subPath.
- Kustomize base and overlays keep per environment differences small and reviewed in Git.
- Hash suffixed ConfigMap generators turn every config change into an automatic rolling update.
- Next up is **External secrets**, which shows how to pull secret values from a vault or cloud secret manager instead of storing them in the cluster by hand.
