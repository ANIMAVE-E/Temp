# Helm

*OpenShift › Configuration & Deployment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-helm

Vanya was the only platform engineer at a logistics startup in Pune that tracked about 60,000 shipments a day. The shipment tracking API ran on OpenShift in three projects: `tracker-dev`, `tracker-staging` and `tracker-prod`. Each project had its own folder of 14 YAML files, copied from dev and edited by hand. That was 42 files that were supposed to differ in only a handful of lines: replica count, database host, memory limits and the Route hostname.

On the Friday before the Diwali sale, a developer added a new environment variable to the dev Deployment and copied the whole file into the prod folder to save time. The copy carried dev's database host and a single replica. For 25 minutes every tracking page in prod returned errors, around 18,000 status updates were lost and had to be replayed from the courier partners, and the support team took over 900 angry calls.

In the postmortem the question was simple: why does a change to one line need to be made in three places by hand? Vanya's answer was to package the service as a Helm chart, with one set of templates and one small values file per environment. This lesson follows that rebuild.

![Map of this topic. A black header node labelled Helm points to six parts. Charts and releases, the core vocabulary. Install and upgrade, helm upgrade --install. Chart anatomy, Chart.yaml, values and templates. OpenShift specifics, Routes, SCCs and chart repositories. Values per environment, one chart and many files. Interview questions, what they really ask.](../images/openshift-helm/1796030342239-723803727.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Helm Is

> 💡 **In one line**
> 
> Helm is the package manager for Kubernetes and OpenShift: it bundles your YAML into a versioned chart with placeholders, fills those placeholders from values files, and installs the result as a release that it can upgrade and roll back.

Four words cover almost everything you will do with Helm.

- **Chart:** a folder (or a packaged `.tgz`) holding templates, default values and metadata for one application.
- **Values:** the settings that change between installs, such as replicas, image tag or hostname. They live in YAML files or come from `--set` flags.
- **Release:** one installed copy of a chart in one namespace, with a name like `tracker`. The same chart can be installed many times as different releases.
- **Repository:** an HTTP server or OCI registry that hosts packaged charts, so other teams can install them by name and version.

Helm runs entirely on the client. Since Helm 3 there is no server side component; the `helm` CLI talks to the OpenShift API with the same credentials as `oc`, so it can only do what your user is allowed to do in that project.

---

## 2. Where Helm Fits in Configuration Management

This module covers three ways of producing environment specific YAML on OpenShift. Helm is the one that adds packaging and release history on top of templating.

|  | OpenShift Templates | Helm | Kustomize |
|---|---|---|---|
| How it customises | Parameters like ${REPLICAS} | Go templates filled from values files | Patches layered on plain YAML |
| Works on plain Kubernetes | No, OpenShift only | Yes | Yes |
| Release history and rollback | No | Yes, every upgrade is a revision | No, Git is the history |
| Logic like if and range | No | Yes | No, by design |
| Sharing with other teams | Template objects in a project | Versioned charts in a repository | Git folders or remote bases |
| Built into the CLI | oc process | Separate helm binary | oc apply -k, oc kustomize |

Red Hat still supports OpenShift Templates, but for new applications Helm and Kustomize are the usual choices because they also work on any Kubernetes cluster and fit GitOps tools like OpenShift GitOps (Argo CD).

---

## 3. Inside a Chart

`helm create shipment-tracker` generates a starter chart. Vanya deleted most of the example files and kept a small, readable layout.

```plaintext
shipment-tracker/
  Chart.yaml
  values.yaml
  values-dev.yaml
  values-staging.yaml
  values-prod.yaml
  templates/
    _helpers.tpl
    deployment.yaml
    service.yaml
    route.yaml
    NOTES.txt
```

*The environment values files can live inside the chart folder or next to it in a separate config repository.*

```yaml
apiVersion: v2
name: shipment-tracker
description: Shipment tracking API for OpenShift
type: application
version: 1.4.0
appVersion: "2.7.1"
```

*Chart.yaml. `version` is the chart's own version and must change when the templates change. `appVersion` is the version of the application inside.*

The templates are normal Kubernetes YAML with placeholders. `.Values` reads from values files, `.Release.Name` is the release name you chose, and `.Chart.Name` comes from Chart.yaml. Functions like `quote`, `toYaml` and `nindent` keep the output valid YAML.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
  labels:
    app.kubernetes.io/name: {{ .Chart.Name }}
    app.kubernetes.io/instance: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app.kubernetes.io/instance: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app.kubernetes.io/instance: {{ .Release.Name }}
    spec:
      containers:
        - name: tracker
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          ports:
            - name: http
              containerPort: 8080
          env:
            - name: DB_HOST
              value: {{ .Values.database.host | quote }}
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
          securityContext:
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            capabilities:
              drop: ["ALL"]
```

*templates/deployment.yaml. Notice there is no fixed runAsUser. On OpenShift the restricted-v2 SCC assigns a user ID from the project's range.*

```yaml
{{- if .Values.route.enabled }}
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: {{ .Release.Name }}
spec:
  host: {{ .Values.route.host | quote }}
  to:
    kind: Service
    name: {{ .Release.Name }}
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
{{- end }}
```

*templates/route.yaml. The whole Route is skipped when route.enabled is false, which is handy for internal only environments.*

![How Helm builds YAML, top to bottom. Chart templates for the deployment, service and route, and values files, the defaults plus the prod file, highlighted in yellow, both flow into the Helm template engine, also yellow, which fills in the placeholders. The engine produces plain Kubernetes YAML: a Deployment, a Service and a Route. That YAML goes to the OpenShift API server, shown in black, which creates the objects in the project.](../images/openshift-helm/1796030346293-525099002.png)

*Templates plus values give plain YAML. OpenShift never sees a placeholder.*

---

## 4. One Chart, Many Values Files

The chart's own `values.yaml` holds safe defaults, usually the dev settings. Each environment file holds only what is different.

```yaml
replicaCount: 1
image:
  repository: image-registry.openshift-image-registry.svc:5000/tracker/shipment-tracker
  tag: "2.7.1"
database:
  host: postgres.tracker-dev.svc
route:
  enabled: true
  host: ""
resources:
  requests:
    cpu: 100m
    memory: 256Mi
  limits:
    memory: 512Mi
```

*values.yaml, the defaults.*

```yaml
replicaCount: 4
database:
  host: pg-prod.db.internal
route:
  host: track.example.in
resources:
  requests:
    cpu: 500m
    memory: 1Gi
  limits:
    memory: 2Gi
```

*values-prod.yaml. Only six settings differ from the defaults. The image block is not repeated, so prod inherits it.*

Helm merges values in a fixed order, and the last one wins:

1. The chart's own `values.yaml`.
2. Each `-f` file, in the order you pass them.
3. Each `--set` flag on the command line.

Maps are merged key by key, so `resources.limits.memory: 2Gi` in the prod file replaces only that key and keeps everything else. Lists are not merged; a list in a later file replaces the whole list.

Before touching the cluster, check and render the chart locally:

```bash
helm lint ./shipment-tracker -f shipment-tracker/values-prod.yaml
helm template tracker ./shipment-tracker -f shipment-tracker/values-prod.yaml --namespace tracker-prod | grep -E 'replicas|DB_HOST' -A1
```

*`helm lint` catches broken templates. `helm template` prints the final YAML without installing anything.*

```plaintext
==> Linting ./shipment-tracker
[INFO] Chart.yaml: icon is recommended

1 chart(s) linted, 0 chart(s) failed
  replicas: 4
  selector:
--
            - name: DB_HOST
              value: "pg-prod.db.internal"
```

---

## 5. Installing, Upgrading and Rolling Back

One command handles both the first install and every later upgrade, which makes it the right choice for pipelines.

```bash
oc project tracker-prod
helm upgrade --install tracker ./shipment-tracker \
  --namespace tracker-prod \
  -f shipment-tracker/values-prod.yaml \
  --set image.tag=2.7.1 \
  --wait --timeout 5m
```

*`--install` creates the release if it does not exist. `--wait` blocks until the pods are Ready, so a broken image fails the pipeline instead of passing silently.*

On Vanya's cluster the output looked like this; dates and revision numbers will differ on yours.

```plaintext
Release "tracker" has been upgraded. Happy Helming!
NAME: tracker
LAST DEPLOYED: Sat Nov 28 10:42:11 2026
NAMESPACE: tracker-prod
STATUS: deployed
REVISION: 3
TEST SUITE: None
```

![What helm upgrade does, in two rows. First row: helm upgrade with the chart and values, then render, where templates become YAML, then compare with the last revision, highlighted in yellow. Second row: apply, which patches only the changed objects, also yellow, then wait until pods become Ready. Below that, store revision, shown in black, as a Secret named sh.helm.release.v1.](../images/openshift-helm/1796030347512-760211466.png)

*Every successful upgrade leaves a new revision behind, and that is what makes rollback possible.*

Helm keeps each revision as a Secret in the same project. You can see them with `oc`:

```bash
oc get secrets -l owner=helm -n tracker-prod
helm history tracker -n tracker-prod
```

```plaintext
NAME                            TYPE                 DATA   AGE
sh.helm.release.v1.tracker.v1   helm.sh/release.v1   1      6d
sh.helm.release.v1.tracker.v2   helm.sh/release.v1   1      2d
sh.helm.release.v1.tracker.v3   helm.sh/release.v1   1      4m

REVISION  UPDATED                   STATUS      CHART                   APP VERSION  DESCRIPTION
1         Tue Nov 24 11:02:45 2026  superseded  shipment-tracker-1.3.0  2.6.0        Install complete
2         Sat Nov 28 09:15:03 2026  superseded  shipment-tracker-1.4.0  2.7.0        Upgrade complete
3         Sat Nov 28 10:42:11 2026  deployed    shipment-tracker-1.4.0  2.7.1        Upgrade complete
```

If revision 3 misbehaves, `helm rollback tracker 2 -n tracker-prod` re-applies the manifests from revision 2 and records the rollback as revision 4. `helm upgrade` keeps the last 10 revisions by default; change that with `--history-max`.

> **Note**
> 
> Anyone who can read Secrets in the project can decode a release Secret and see the rendered manifests and values. Never put real passwords in values files; reference an existing Secret or use the External Secrets Operator instead.

---

## 6. What Is Different on OpenShift

Most charts written for plain Kubernetes run on OpenShift, but a few details trip people up.

- **Security context constraints:** the default restricted-v2 SCC runs pods with a random user ID from the project's range and blocks root. Charts that hardcode `runAsUser: 1000` or need root fail with errors like *unable to validate against any security context constraint*. Leave runAsUser empty and build images that run as any user.
- **Routes:** OpenShift exposes apps with Route objects. It can also turn a plain Ingress into a Route, but writing a Route template gives you TLS termination options directly.
- **Chart repositories in the console:** the web console has a Helm section where developers browse charts and install them with a form. Red Hat's certified charts appear by default. Cluster admins add more with a cluster scoped `HelmChartRepository`, and project admins with a namespaced `ProjectHelmChartRepository`.
- **Releases in the console:** releases installed from the CLI show up in the console too, with their revision history and a rollback button, because both read the same release Secrets.

```yaml
apiVersion: helm.openshift.io/v1beta1
kind: ProjectHelmChartRepository
metadata:
  name: logistics-charts
  namespace: tracker-prod
spec:
  name: Logistics Charts
  connectionConfig:
    url: https://charts.example.in
```

*A ProjectHelmChartRepository makes the team's private charts appear in the console for the tracker-prod project only.*

---

## 7. Vanya's Rebuild, Step by Step

Vanya finished the move in two days, with no downtime, by taking it one project at a time.

1. **Collect the differences:** `diff` the dev and prod folders and list every line that really differs. There were only 11.
2. **Write the chart:** turn those 11 lines into values and everything else into fixed template text.
3. **Render and compare:** run `helm template` with each values file and diff the output against the live objects from `oc get -o yaml`.
4. **Adopt the existing objects:** add the label `app.kubernetes.io/managed-by=Helm` and the annotations `meta.helm.sh/release-name` and `meta.helm.sh/release-namespace` so Helm takes ownership instead of failing on objects that already exist.
5. **Install per environment:** `helm upgrade --install` in dev, then staging, then prod, each with `--wait`.
6. **Lock the process:** the pipeline now runs `helm lint`, `helm template` and `helm upgrade`, and nobody edits prod YAML by hand.

> 💡 **What changed**
> 
> The cluster, the images and the team stayed the same. What changed was that prod could only differ from dev through values-prod.yaml, a file small enough to review in one glance. A copied dev file could no longer reach prod, and if something did go wrong, helm rollback put the last good revision back in under a minute.

---

## 8. Common Myths

**✅ Pros**

- Reality: Helm 3 and later run only on the client and use your normal OpenShift permissions.
- Reality: charts are just templates and values, and helm template shows the exact YAML they produce.
- Reality: Helm and GitOps work together; Argo CD can render a chart from Git on every sync.
- Reality: most upstream charts run on OpenShift once they stop forcing a fixed user ID.

**❌ Cons**

- Myth: Helm needs a privileged server component installed in the cluster.
- Myth: a chart is a black box and you cannot see what it will create.
- Myth: using Helm means you cannot do GitOps.
- Myth: Helm charts written for Kubernetes never work on OpenShift.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying the whole values.yaml into every environment file | Defaults drift and nobody knows which file is the truth | Keep only the differences in each environment file |
| Putting passwords in values files | They end up in Git and in readable release Secrets | Reference an existing Secret or use External Secrets |
| Using helm install in pipelines | The second run fails because the release already exists | Use helm upgrade --install |
| Skipping --wait | The pipeline goes green while pods crash | Add --wait and a sensible --timeout |
| Hardcoding runAsUser in templates | Pods are rejected by the restricted-v2 SCC | Leave the user ID to OpenShift |
| Editing Helm managed objects with oc edit | The next upgrade silently overwrites the change | Change the values file and upgrade |

---

## 10. Interview Questions on This Topic

Helm questions come up in almost every OpenShift or Kubernetes interview, usually right after a question about deployments.

| Question | What a strong answer includes |
|---|---|
| What is a chart and what is a release? | Chart is the package of templates and values; release is one installed copy in a namespace |
| How does Helm decide which value wins? | Chart values.yaml, then -f files in order, then --set; maps merge, lists replace |
| Where does Helm store release history? | As Secrets of type helm.sh/release.v1 in the release namespace |
| How do you roll back a bad upgrade? | helm history, then helm rollback to a revision, which creates a new revision |
| Helm or Kustomize for a new app? | Helm for packaging, logic and rollback; Kustomize for patching plain YAML; many teams use both |

#### A weak answer and a strong one

> Helm is a tool to deploy YAML files to Kubernetes using templates.

> Helm packages an app as a chart: templates plus default values. I keep one values file per environment with only the differences, render them with helm template in CI, and deploy with helm upgrade --install --wait. Each upgrade becomes a revision stored as a Secret, so helm rollback restores the last good version. On OpenShift I make sure charts do not hardcode a user ID so they pass the restricted-v2 SCC.

The second answer explains the vocabulary, shows a real workflow, covers rollback and adds one OpenShift specific detail. That combination is what interviewers listen for.

---

## 11. Try This Today

You can do most of this without any cluster, and the rest on a free OpenShift environment.

- **Install Helm:** on a Mac run `brew install helm`; on Linux use the install script from helm.sh or your package manager.
- **Create a chart:** run `helm create demo` and read `templates/deployment.yaml` line by line.
- **Add two environments:** write `values-dev.yaml` with 1 replica and `values-prod.yaml` with 3, then compare `helm template demo ./demo -f values-dev.yaml` with the prod version.
- **Deploy for real:** sign up for the free Developer Sandbox for Red Hat OpenShift, log in with `oc login`, run `helm upgrade --install`, upgrade once with a new value, then run `helm history` and `helm rollback`.

---

## 12. Key Takeaways

- A chart is templates plus default values; a release is one installed copy of it in a project.
- Keep one small values file per environment holding only the differences.
- Values merge in order: chart defaults, then -f files, then --set, with the last one winning.
- helm upgrade --install --wait is the pipeline friendly command, and every upgrade is a revision you can roll back to.
- On OpenShift, avoid fixed user IDs, prefer Route templates and use chart repository resources to share charts in the console.
- Next up is **Kustomize**, which customises plain YAML with patches and overlays instead of templates.
