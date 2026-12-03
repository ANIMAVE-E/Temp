# Templates

*OpenShift › Configuration & Deployment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-templates-3

Samar was a platform engineer at a hospital chain in Chennai that ran online appointment booking for 14 hospitals. The booking platform had 11 services on OpenShift, each with staging and production. Every service had its own folder of YAML files per environment, so the repo held 22 copies of nearly the same Deployment, Service, Route and ConfigMap.

One Monday a developer created the production folder for a new appointments service by copying the staging folder and editing the values by hand. The image tag and replica count were changed. The `DB_URL` in the ConfigMap was not. For 35 minutes, 1,200 real bookings went into the staging database. Six people spent the next day typing them into production by hand, and two patients turned up for slots that no longer existed.

Samar did not want a new tool rollout during an incident review. The cluster already had something built in for exactly this: OpenShift Templates. One template per kind of service, one small parameter file per environment, and nothing copied by hand again.

![Map of this topic. At the top is a black header node, Templates. It points to six parts in a dashed box. One template for many environments. A shared library, referenced as namespace//name. Parameter files, one per environment. Where they stop, and where Helm and Kustomize take over. Preview, then apply, with oc process and oc diff. Interview questions: what they really ask.](../images/openshift-templates-3/1796031643582-28791816.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Templates as a Configuration Tool

> 💡 **In one line**
> 
> An OpenShift Template is a parameterised list of objects, kind Template in the template.openshift.io/v1 API, that oc process turns into plain YAML by filling in values, so one file can produce the same app for every environment with only the differences written down.

You met Templates in the developer experience module as a quick way to spin up apps from the catalog. In this module the angle is different: using them to manage configuration across environments without copy and paste. The question is not "how do I create an app" but "how do I keep 22 environments consistent".

Templates do one thing: string substitution. There are no loops, no conditions and no release history. That sounds limited, and it is, but for a fleet of similar services it is often enough, and every `oc` client already understands it.

---

## 2. A Template for a Standard Web Service

Samar's team wrote one template that every web service uses. It creates a ConfigMap, a Deployment, a Service and an edge TLS Route.

```yaml
apiVersion: template.openshift.io/v1
kind: Template
metadata:
  name: web-service
  annotations:
    description: Deployment, Service, Route and ConfigMap for one web service
labels:
  managed-by: web-service-template
objects:
  - apiVersion: v1
    kind: ConfigMap
    metadata:
      name: ${APP_NAME}-config
    data:
      DB_URL: ${DB_URL}
      LOG_LEVEL: ${LOG_LEVEL}
  - apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: ${APP_NAME}
      labels:
        app: ${APP_NAME}
    spec:
      replicas: ${{REPLICAS}}
      selector:
        matchLabels:
          app: ${APP_NAME}
      template:
        metadata:
          labels:
            app: ${APP_NAME}
        spec:
          containers:
            - name: ${APP_NAME}
              image: ${IMAGE}
              ports:
                - name: http
                  containerPort: 8080
              envFrom:
                - configMapRef:
                    name: ${APP_NAME}-config
              resources:
                requests:
                  cpu: ${CPU_REQUEST}
                  memory: ${MEMORY_LIMIT}
                limits:
                  memory: ${MEMORY_LIMIT}
  - apiVersion: v1
    kind: Service
    metadata:
      name: ${APP_NAME}
    spec:
      selector:
        app: ${APP_NAME}
      ports:
        - name: http
          port: 8080
          targetPort: http
  - apiVersion: route.openshift.io/v1
    kind: Route
    metadata:
      name: ${APP_NAME}
    spec:
      to:
        kind: Service
        name: ${APP_NAME}
      port:
        targetPort: http
      tls:
        termination: edge
parameters:
  - name: APP_NAME
    required: true
  - name: IMAGE
    description: Full image reference with a fixed tag
    required: true
  - name: DB_URL
    required: true
  - name: REPLICAS
    value: "2"
  - name: LOG_LEVEL
    value: info
  - name: CPU_REQUEST
    value: 250m
  - name: MEMORY_LIMIT
    value: 512Mi
```

*templates/web-service.yaml*

- **objects:** the list of resources to create, written with `${PARAM}` placeholders.
- **parameters:** each one has a name, an optional default `value`, and `required: true` when there is no safe default.
- **${{REPLICAS}}:** the double brace form inserts the value without quotes, so `replicas` becomes the number 4 rather than the string "4".
- **labels:** the top level `labels` are added to every object the template creates, which makes cleanup and searching easy.

---

## 3. One Template, Many Environments

The differences between environments go into parameter files. Each line is `NAME=value`, and anything not listed falls back to the template default.

```plaintext
APP_NAME=appointments
IMAGE=quay.io/example-org/appointments:4.12.0
DB_URL=jdbc:postgresql://appointments-db.prod.internal:5432/appointments
REPLICAS=4
LOG_LEVEL=warn
MEMORY_LIMIT=1Gi
```

*params/prod.env*

```plaintext
APP_NAME=appointments
IMAGE=quay.io/example-org/appointments:4.13.0-rc2
DB_URL=jdbc:postgresql://appointments-db.staging.internal:5432/appointments
REPLICAS=1
LOG_LEVEL=debug
```

*params/staging.env. CPU_REQUEST and MEMORY_LIMIT use the template defaults.*

![Flow in two rows. Top row: the web-service template, with objects and parameters, and the prod.env file, with one value per line, both feed oc process, in yellow, which fills in the values. Bottom row: the result is a list of objects in plain YAML, which goes to oc diff, in yellow, to review changes, and then to oc apply into the appointments-prod project, shown in black.](../images/openshift-templates-3/1796031645987-650647521.png)

*The template is the shape. The parameter file is the only thing that changes per environment.*

Now a reviewer looking at a production change reads six lines, not two hundred. The staging database URL appearing in `prod.env` would stand out in any pull request.

---

## 4. Preview, Then Apply

First check which parameters a template expects. This works on any OpenShift 4 client; the output below is from oc 4.x on a laptop.

```bash
oc process --parameters -f templates/web-service.yaml
```

```plaintext
NAME           DESCRIPTION                             GENERATOR   VALUE
APP_NAME
IMAGE          Full image reference with a fixed tag
DB_URL
REPLICAS                                                           2
LOG_LEVEL                                                          info
CPU_REQUEST                                                        250m
MEMORY_LIMIT                                                       512Mi
```

Then render and compare with what is running. The `--local` flag processes the template on your machine without asking the cluster, and `oc diff` shows what `oc apply` would change.

```bash
oc process --local -f templates/web-service.yaml --param-file=params/prod.env -o yaml > /tmp/appointments-prod.yaml
oc diff -n appointments-prod -f /tmp/appointments-prod.yaml
```

```plaintext
diff -u -N /tmp/LIVE-1873641902/v1.ConfigMap.appointments-prod.appointments-config /tmp/MERGED-3311592047/v1.ConfigMap.appointments-prod.appointments-config
--- /tmp/LIVE-1873641902/v1.ConfigMap.appointments-prod.appointments-config
+++ /tmp/MERGED-3311592047/v1.ConfigMap.appointments-prod.appointments-config
@@ -1,6 +1,6 @@
 apiVersion: v1
 data:
-  DB_URL: jdbc:postgresql://appointments-db.staging.internal:5432/appointments
+  DB_URL: jdbc:postgresql://appointments-db.prod.internal:5432/appointments
   LOG_LEVEL: warn
```

*Trimmed diff from the morning of the incident. One command shows exactly what is wrong.*

```bash
oc apply -n appointments-prod -f /tmp/appointments-prod.yaml
```

```plaintext
configmap/appointments-config configured
deployment.apps/appointments unchanged
service/appointments unchanged
route.route.openshift.io/appointments unchanged
```

*Only the changed ConfigMap is updated. Everything else already matches.*

The rendered file is ordinary Kubernetes YAML. Here are the first three objects for production, which you can lint and validate like any hand written manifest.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: appointments-config
  labels:
    managed-by: web-service-template
data:
  DB_URL: jdbc:postgresql://appointments-db.prod.internal:5432/appointments
  LOG_LEVEL: warn
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: appointments
  labels:
    app: appointments
    managed-by: web-service-template
spec:
  replicas: 4
  selector:
    matchLabels:
      app: appointments
  template:
    metadata:
      labels:
        app: appointments
    spec:
      containers:
        - name: appointments
          image: quay.io/example-org/appointments:4.12.0
          ports:
            - name: http
              containerPort: 8080
          envFrom:
            - configMapRef:
                name: appointments-config
          resources:
            requests:
              cpu: 250m
              memory: 1Gi
            limits:
              memory: 1Gi
---
apiVersion: v1
kind: Service
metadata:
  name: appointments
  labels:
    managed-by: web-service-template
spec:
  selector:
    app: appointments
  ports:
    - name: http
      port: 8080
      targetPort: http
```

*Rendered output for prod, trimmed. oc process wraps the objects in a List; they are shown here as separate documents.*

> **Note**
> 
> A ConfigMap change does not restart pods that read it through `envFrom`. After applying, run `oc rollout restart deployment/appointments`, or put a config version in a pod template annotation so the rollout happens on its own.

---

## 5. A Shared Template Library

Keeping the template in each service repo brings back the copy problem. Samar's team stores templates in one project, `platform-templates`, and lets every authenticated user read them.

```bash
oc apply -f templates/web-service.yaml -n platform-templates
oc policy add-role-to-group view system:authenticated -n platform-templates
oc process platform-templates//web-service --param-file=params/prod.env | oc apply -n appointments-prod -f -
```

*Upload once, grant read access, then process by reference with the namespace//name syntax.*

- **Version by name:** publish breaking changes as `web-service-v2` so existing services keep working until they move.
- **Review in Git:** the source of each template still lives in Git; the cluster copy is applied from CI, never edited in the console.
- **Catalog visibility:** templates in the `openshift` namespace show up in the Developer Catalog for everyone. Red Hat has deprecated the Cluster Samples Operator that installs the stock ones, so treat the catalog as legacy and keep your own library.

---

## 6. Deploying From a Pipeline

```bash
#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:?usage: deploy.sh staging|prod}"
NAMESPACE="appointments-${ENVIRONMENT}"
RENDERED="$(mktemp)"
trap 'rm -f "$RENDERED"' EXIT

oc process --local -f templates/web-service.yaml \
  --param-file="params/${ENVIRONMENT}.env" \
  -o yaml > "$RENDERED"

oc diff -n "$NAMESPACE" -f "$RENDERED" || [ $? -eq 1 ]
oc apply -n "$NAMESPACE" -f "$RENDERED"
oc rollout status deployment/appointments -n "$NAMESPACE" --timeout=5m
```

*deploy.sh, run by the CI job with a service account that can edit only the target project.*

`oc diff` exits with 1 when it finds differences, which is normal, so the script accepts that code and still stops on real errors. The rendered file is deleted on exit even if a step fails.

#### Generated values and why they bite

```yaml
parameters:
  - name: SESSION_SECRET
    generate: expression
    from: "[a-zA-Z0-9]{32}"
```

*A generated parameter. oc process creates a new random value every time it runs.*

Generated values are fine for a one time setup. In a pipeline that processes and applies on every deploy, the secret changes on every run and logs every user out. Keep real secrets out of templates and parameter files entirely, and use External Secrets or a Secret created once.

---

## 7. Where Templates Stop Scaling

| Need | OpenShift Template | Helm | Kustomize |
|---|---|---|---|
| Fill values into YAML | Yes, string substitution | Yes, Go templates | No, patches instead |
| Conditions and loops | No | Yes | No |
| Release history and rollback | No | Yes | No |
| Removing an object | Stays in the cluster until deleted | Removed on upgrade | Stays unless you prune |
| Works outside OpenShift | No | Yes | Yes |
| Built into oc | Yes | Separate CLI | Yes, oc apply -k |

![Decision flow from top to bottom. First question, in yellow: need releases, with upgrade, rollback and hooks? If yes, use a Helm chart, a versioned package, shown in black. If no, second question, in yellow: small patches per environment on the same base YAML? If yes, use Kustomize overlays, built into oc. If no, use an OpenShift Template with simple parameters.](../images/openshift-templates-3/1796031647578-777321982.png)

*Templates fit the simple middle ground. Reach for Helm once you need releases.*

---

## 8. Samar's Fix, Step by Step

1. **Group the 11 services** by shape. Nine were plain web services, two were batch workers.
2. **Write two templates**, web-service and batch-worker, and store them in `platform-templates`.
3. **Generate parameter files** from the live objects, one per service per environment, and review every DB_URL line.
4. **Run oc diff for all 22 environments**, which found two wrong memory limits and a production LOG_LEVEL left at debug.
5. **Switch CI to deploy.sh**, and remove edit rights for humans in production projects.
6. **Delete the 22 copied folders** once every service deployed cleanly from its template.

> 💡 **What changed**
> 
> The repo went from 22 folders of near identical YAML to two templates and 22 files of about six lines each. Six weeks later a new cardiology service went live in production in 20 minutes, and the pull request that did it was nine lines long.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: Templates still work on current OpenShift 4 releases; only the stock catalog content is legacy.
- Reality: oc process output is plain YAML you can diff, lint and keep in Git.
- Reality: Templates do substitution only; logic belongs in Helm.
- Reality: deleting an object from the template leaves it running until you delete it.

**❌ Cons**

- Myth: Templates were removed with OpenShift 4.
- Myth: a processed template is a black box you cannot inspect.
- Myth: you can add if conditions to a Template.
- Myth: oc apply removes objects you dropped from the template.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using ${REPLICAS} for numbers | The API rejects the string "4" for replicas | Use ${{REPLICAS}} for non string fields |
| Secrets in parameter files | Passwords end up in Git | Use External Secrets or a Secret created once |
| Generated values in a pipeline | A new secret on every deploy | Generate once, or do not generate at all |
| Applying without oc diff | Surprise changes reach production | Diff first, then apply |
| Editing templates in the console | The cluster copy drifts from Git | Apply templates only from CI |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an OpenShift Template? | template.openshift.io/v1, objects plus parameters, rendered by oc process |
| ${PARAM} versus ${{PARAM}}? | Single braces give a string; double braces insert the raw value for numbers and booleans |
| How do you manage environments with Templates? | One template, one param file per env, oc process with --param-file, oc diff, oc apply |
| When would you choose Helm instead? | Need conditions, release history, rollback, hooks or non OpenShift clusters |
| How do you share templates across teams? | Central project, read access, namespace//name references, versioned names |

#### A weak answer and a strong one

> Templates are like Helm for OpenShift, you use them to create apps from the catalog.

> A Template is a list of objects with parameters that oc process renders into plain YAML. We keep one template per type of service in a shared project, and each environment has a short param file. CI runs oc process with --local, then oc diff, then oc apply. That caught a staging DB URL sitting in production config. When a service needs conditions or rollback, we move it to a Helm chart.

The strong answer shows the full flow, a real benefit and an honest view of the limits. That balance is what interviewers look for.

---

## 11. Try This Today

This takes about 30 minutes on the free Developer Sandbox for Red Hat OpenShift.

- **Write a template:** copy the web-service template from section 2 into a file and change the image to a public one, such as `registry.access.redhat.com/ubi9/httpd-24`.
- **Make two param files:** `dev.env` with 1 replica and `test.env` with 2, each with a different `LOG_LEVEL`.
- **Render locally:** run `oc process --local -f` with each file and compare the two outputs with `diff`.
- **Apply and change:** apply dev, change one line in `dev.env`, run `oc diff`, and apply again.

---

## 12. Key Takeaways

- A Template is a list of objects plus parameters, and oc process renders it into plain YAML.
- One template and one short parameter file per environment replace copied folders of YAML.
- Use ${{PARAM}} for numbers and booleans, and keep secrets out of templates and param files.
- Always preview with oc process --local and oc diff before oc apply.
- Templates have no conditions, no release history and no pruning, which is where Helm takes over.
- Next up is **Helm**, which shows how charts add logic, versioned releases and rollback on top of the same idea of templated YAML.
