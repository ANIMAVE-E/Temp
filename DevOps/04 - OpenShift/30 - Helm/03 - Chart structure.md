# Chart structure

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-chart-structure

Samar worked as a platform engineer at a logistics startup in Pune. The company ran 14 microservices on an OpenShift cluster, and every service had its own folder of nine raw YAML files: a Deployment, a Service, a Route, a ConfigMap and a few more, copied once for dev, once for staging and once for production. That came to well over 300 files that all looked almost the same. When the team decided to raise the memory limit of every Java service from 512 MiB to 768 MiB, it took Samar a full working day of careful find and replace.

Then the copy and paste finally hurt. A staging Route for the invoices service still pointed at the Service of the payments service, because someone had copied the folder and missed one line. For 40 minutes, testers sending invoice requests were hitting the wrong app, and two QA engineers lost an afternoon chasing a bug that did not exist. The team lead asked Samar to move everything to Helm charts. Samar ran `helm create`, saw a folder full of files with curly braces in them, and had no idea which ones mattered. This lesson is the map Samar wished for that day.

![Map of this topic. A black header node called Chart structure points to six parts. The folder layout, what helm create makes. OpenShift friendly, Routes and SCC safe pods. Top level files, Chart.yaml and values.yaml. Lint and package, from folder to .tgz. The templates folder, manifests, helpers and notes. And interview questions, what they really ask.](../images/openshift-chart-structure/1796030961319-955295747.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Chart Structure Is

> 💡 **In one line**
> 
> A Helm chart is a folder with a fixed layout: a Chart.yaml that names and versions the chart, a values.yaml that holds default settings, and a templates folder of Kubernetes manifests with placeholders that Helm fills in before sending them to the cluster.

Helm does not care about clever folder names. It looks for files in exact places with exact names. `Chart.yaml` must be spelled with a capital C. Templates must live under `templates/`. Dependencies land in `charts/`. If a file is in the wrong place, Helm either ignores it or refuses to load the chart.

That strictness is a gift. Once you know the layout, you can open any chart, from a Bitnami database chart to a Red Hat certified operator chart, and find your way around in a minute. On OpenShift the same layout is used whether you install from the `helm` command line or from the Helm section of the web console.

---

## 2. Creating a Chart with helm create

The fastest way to see the structure is to let Helm build a starter chart. Download the `helm` binary from the Command line tools page of the OpenShift web console, or install it from the Helm project, then run:

```bash
helm create payments-api
find payments-api -type f | LC_ALL=C sort
```

*`helm create` writes a working starter chart. `find` lists every file, and `LC_ALL=C sort` gives a stable order.*

With Helm 3.17 on an Ubuntu laptop the output looks like this. Newer Helm releases may add a starter file or two, such as an HTTPRoute template, but the layout is the same.

```plaintext
Creating payments-api
payments-api/.helmignore
payments-api/Chart.yaml
payments-api/templates/NOTES.txt
payments-api/templates/_helpers.tpl
payments-api/templates/deployment.yaml
payments-api/templates/hpa.yaml
payments-api/templates/ingress.yaml
payments-api/templates/service.yaml
payments-api/templates/serviceaccount.yaml
payments-api/templates/tests/test-connection.yaml
payments-api/values.yaml
```

There is also an empty `charts/` folder. It does not show up here because `find -type f` lists files only. If your team keeps its own starter layout, `helm create payments-api --starter our-starter` copies that instead of the default one.

---

## 3. The Files at the Top Level

Only `Chart.yaml` is strictly required. Everything else is optional, but most real charts have the first five rows of this table.

| File or folder | Required? | What it holds |
|---|---|---|
| Chart.yaml | Yes | Chart name, chart version, appVersion, type, dependencies |
| values.yaml | No, but almost always present | Default values the templates read through .Values |
| templates/ | No, but a chart without it installs nothing | Manifests with placeholders, helpers and NOTES.txt |
| charts/ | No | Dependency charts, as folders or .tgz files |
| .helmignore | No | Patterns of files to leave out of the packaged chart |
| values.schema.json | No | A JSON Schema that checks values before rendering |
| Chart.lock | No | Exact dependency versions, written by helm dependency update |
| crds/ | No | CustomResourceDefinitions installed before the templates, never templated |
| README.md and LICENSE | No | Human docs, shown on chart repositories |

`Chart.yaml` and `values.yaml` each get a full lesson next in this module, so here is just the minimum Samar's chart needs.

```yaml
apiVersion: v2
name: payments-api
description: Payments API for the delivery platform
type: application
version: 0.1.0
appVersion: "2.4.1"
```

*payments-api/Chart.yaml. `version` is the chart's own version; `appVersion` is the version of the app inside it.*

```yaml
replicaCount: 2

image:
  repository: quay.io/example-logistics/payments-api
  tag: ""
  pullPolicy: IfNotPresent

service:
  port: 8080

route:
  enabled: true
  host: ""

resources:
  requests:
    cpu: 250m
    memory: 256Mi
  limits:
    memory: 512Mi
```

*payments-api/values.yaml. Every setting that differs between environments belongs here, not inside a template.*

---

## 4. Inside the templates Folder

Helm reads every file in `templates/`, runs it through the Go template engine, and sends the result to the cluster. A few names follow special rules.

- **Files ending in .yaml:** each one renders to zero or more Kubernetes objects. One object per file keeps reviews easy.
- **Files starting with an underscore:** such as `_helpers.tpl`, are never rendered as manifests. They hold named templates like the chart's full name and its common labels, reused everywhere with `include`.
- **NOTES.txt:** is rendered and printed to the terminal after `helm install` or `helm upgrade`. It is the place for "here is how to reach your app".
- **tests/:** holds Pods with the `helm.sh/hook: test` annotation. They run only when someone types `helm test`.

Here is the helper file Samar kept, trimmed from the one `helm create` writes. The `fullname` logic avoids names like `payments-api-payments-api` when the release and chart names match.

```plaintext
{{- define "payments-api.fullname" -}}
{{- if contains .Chart.Name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{- define "payments-api.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "payments-api.labels" -}}
{{ include "payments-api.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end }}
```

*payments-api/templates/_helpers.tpl. Names are capped at 63 characters because Kubernetes object names and label values have that limit.*

The diagram shows how the three parts meet. Chart.yaml gives metadata, values.yaml gives the numbers, and the templates give the shape. Only the combined, plain YAML ever reaches OpenShift.

![How a chart becomes objects. The top row has three inputs: Chart.yaml with name, version and appVersion. values.yaml with default settings. And the templates folder, YAML with placeholders, highlighted in yellow. All three feed the Helm template engine below them, highlighted in yellow, which fills every placeholder. It produces plain manifests such as a Deployment, Service and Route, which go to the OpenShift API server, shown in black, which creates the objects.](../images/openshift-chart-structure/1796030962836-339337264.png)

*The cluster never sees a placeholder. Helm renders everything on your side first.*

---

## 5. Making the Chart OpenShift Friendly

The starter chart is written for plain Kubernetes. Two changes make it fit OpenShift properly.

#### Swap ingress.yaml for a Route

OpenShift exposes apps through Routes handled by the built in router. Samar deleted `ingress.yaml`, `hpa.yaml` and `serviceaccount.yaml` for now, and added a Route template that can be switched off from values.

```plaintext
{{- if .Values.route.enabled }}
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: {{ include "payments-api.fullname" . }}
  labels:
    {{- include "payments-api.labels" . | nindent 4 }}
spec:
  {{- with .Values.route.host }}
  host: {{ . }}
  {{- end }}
  to:
    kind: Service
    name: {{ include "payments-api.fullname" . }}
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
{{- end }}
```

*payments-api/templates/route.yaml. When `route.host` is empty, OpenShift generates a host like `payments-api-payments-dev.apps.<cluster domain>`.*

#### Leave the user ID to OpenShift

The default `restricted-v2` Security Context Constraint runs each pod with a random high UID from the project's range. A template that hardcodes `runAsUser: 1000` gets rejected. Samar's Deployment sets only the safe fields, `runAsNonRoot: true`, `allowPrivilegeEscalation: false` and dropped capabilities, and lets OpenShift pick the UID.

> **Note**
> 
> A chart that works on OpenShift's restricted SCC almost always works on other Kubernetes clusters too. The reverse is not true, so write charts to the stricter platform.

---

## 6. Checking and Packaging the Chart

#### Lint the structure

```bash
helm lint ./payments-api
```

*`helm lint` checks the layout, Chart.yaml fields and template syntax without touching any cluster.*

```plaintext
==> Linting ./payments-api
[INFO] Chart.yaml: icon is recommended

1 chart(s) linted, 0 chart(s) failed
```

#### Render without installing

```bash
helm template payments-api ./payments-api --show-only templates/route.yaml
```

*`helm template` renders locally. `--show-only` prints a single template, which is handy while reviewing one file.*

```plaintext
---
# Source: payments-api/templates/route.yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: payments-api
  labels:
    app.kubernetes.io/name: payments-api
    app.kubernetes.io/instance: payments-api
    app.kubernetes.io/version: "2.4.1"
    app.kubernetes.io/managed-by: Helm
    helm.sh/chart: payments-api-0.1.0
spec:
  to:
    kind: Service
    name: payments-api
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

The `# Source:` comment tells you which file produced each object, which saves a lot of searching in a chart with 20 templates.

#### Package and look inside

```bash
helm package ./payments-api
tar -tzf payments-api-0.1.0.tgz
```

*`helm package` builds a versioned archive, skipping anything listed in `.helmignore`.*

```plaintext
Successfully packaged chart and saved it to: /home/samar/work/payments-api-0.1.0.tgz
payments-api/Chart.yaml
payments-api/values.yaml
payments-api/templates/NOTES.txt
payments-api/templates/_helpers.tpl
payments-api/templates/deployment.yaml
payments-api/templates/route.yaml
payments-api/templates/service.yaml
payments-api/templates/tests/test-connection.yaml
payments-api/.helmignore
```

The archive name comes from the `name` and `version` fields in Chart.yaml. From here, `helm push payments-api-0.1.0.tgz oci://quay.io/example-logistics/charts` stores it in an OCI registry, and any project on the cluster can install it.

![Life of a chart in two rows. First row: helm create makes the starter folder. Edit the files, values and templates. helm lint catches mistakes early, highlighted in yellow. Second row: helm package builds payments-api-0.1.0.tgz, highlighted in yellow. helm push sends it to an OCI registry such as Quay. helm install, shown in black, creates a release in an OpenShift project.](../images/openshift-chart-structure/1796030971432-245726300.png)

*The same folder goes from a starter to a versioned package that any project can install.*

---

## 7. Samar's Rollout, Done Properly

With the layout clear, Samar replaced the copied folders in about a week. The steps that worked:

1. **Create one chart per service shape:** 11 of the 14 services were plain HTTP APIs, so one shared chart covered them.
2. **Move every difference into values:** image, replicas, memory and the Route host, nothing hardcoded in templates.
3. **Add a values file per environment:** `values-dev.yaml`, `values-staging.yaml`, `values-prod.yaml` next to the chart.
4. **Lint and render in the pipeline:** `helm lint` and `helm template` run on every pull request.
5. **Install into each project:** `oc new-project payments-dev`, then `helm install payments-api ./payments-api -n payments-dev -f values-dev.yaml`.
6. **Delete the old YAML folders** once every release showed `deployed` in `helm list -A`.

```plaintext
NAME: payments-api
LAST DEPLOYED: Mon Nov 30 11:42:10 2026
NAMESPACE: payments-dev
STATUS: deployed
REVISION: 1
TEST SUITE: None
NOTES:
Payments API is installed. Get its URL with:
  oc get route payments-api -n payments-dev -o jsonpath='{.spec.host}'
```

*Output of the helm install above. The NOTES part is the rendered NOTES.txt.*

> 💡 **What changed**
> 
> The next memory change was one line in values.yaml, reviewed in one pull request and rolled out to all 11 API services in six minutes. The invoices Route bug could not happen again, because the Service name in the Route now comes from the same helper as the Service itself.

---

## 8. Common Myths

**✅ Pros**

- Reality: only Chart.yaml is mandatory; a chart can be three files.
- Reality: OpenShift reads the same chart layout as any Kubernetes cluster.
- Reality: files starting with an underscore are never sent to the cluster.
- Reality: helm template and helm lint check a chart with no cluster at all.

**❌ Cons**

- Myth: every file helm create makes must stay in the chart.
- Myth: OpenShift needs a special Red Hat chart format.
- Myth: _helpers.tpl creates its own object in the cluster.
- Myth: you only find chart errors after installing it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Naming the file chart.yaml | Helm cannot find the chart and refuses to load it | Spell it Chart.yaml, with a capital C |
| Putting manifests outside templates/ | Helm silently ignores them and the object never appears | Keep every manifest inside templates/ |
| Keeping ingress.yaml on OpenShift without thought | Two ways to expose the app, or a host nobody set | Use a Route template, or decide on Ingress on purpose |
| Hardcoding runAsUser in the Deployment | Pods are rejected by the restricted-v2 SCC | Set runAsNonRoot and let OpenShift pick the UID |
| No .helmignore entries for local files | Secrets or test data end up inside the .tgz | List .env, *.tmp and local values files in .helmignore |

---

## 10. Interview Questions on This Topic

Helm questions in OpenShift and Kubernetes interviews often start with the layout before moving to templating.

| Question | What a strong answer includes |
|---|---|
| What files make up a Helm chart? | Chart.yaml, values.yaml, templates/, charts/, .helmignore, optional schema and crds/ |
| Which file is mandatory? | Only Chart.yaml, with apiVersion, name and version |
| What is _helpers.tpl for? | Named templates reused with include; never rendered as an object |
| Where do CRDs go and why? | crds/ folder, installed first and never templated or upgraded by Helm |
| How do you adapt a chart for OpenShift? | Route instead of Ingress, no fixed runAsUser, works under restricted-v2 |

#### A weak answer and a strong one

> A chart has some YAML files and a values file, and you run helm install.

> A chart is a folder with a fixed layout. Chart.yaml names and versions it, values.yaml holds defaults, templates/ holds manifests that Helm renders, and charts/ holds dependencies. Files starting with an underscore are helpers only. For OpenShift I replace the Ingress template with a Route and never hardcode runAsUser, so pods pass the restricted-v2 SCC. We cut 300 copied YAML files down to one chart this way.

The strong answer names each part, explains a non obvious rule and ends with a real result that invites follow up questions.

---

## 11. Try This Today

This takes about 30 minutes and costs nothing.

- **Get a cluster:** start the free Developer Sandbox for Red Hat OpenShift, or use any local Kubernetes such as kind if you only want to practise the layout.
- **Create:** run `helm create demo-api` and list the files with `find demo-api -type f | LC_ALL=C sort`.
- **Adapt:** delete `ingress.yaml`, add a `route.yaml` like the one above, and add a `route.enabled` value.
- **Check:** run `helm lint ./demo-api` and `helm template demo ./demo-api --show-only templates/route.yaml`.
- **Package:** run `helm package ./demo-api` and look inside with `tar -tzf`. Then install it into your sandbox project with `helm install`.

---

## 12. Key Takeaways

- A chart is a folder with a fixed layout, and only Chart.yaml is mandatory.
- values.yaml holds defaults; templates/ holds manifests with placeholders; charts/ holds dependencies.
- Files starting with an underscore are helpers, NOTES.txt prints after install, and tests/ runs only on helm test.
- On OpenShift, use a Route template and let the restricted-v2 SCC choose the user ID.
- helm lint, helm template and helm package check and ship a chart without touching the cluster.
- Next up is **Chart.yaml**, which explains every field in the file that names, versions and describes your chart.
