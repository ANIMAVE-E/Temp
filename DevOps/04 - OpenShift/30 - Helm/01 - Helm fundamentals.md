# Helm fundamentals

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-helm-fundamentals

Esha was a platform engineer at an edtech company in Hyderabad that runs online mock tests for board exams. The team had nine microservices on OpenShift, and each one needed six YAML files: a Deployment, Service, Route, ConfigMap, HorizontalPodAutoscaler and ServiceAccount. Multiply that by dev, staging and prod and Esha was looking after 162 files that were mostly copies of each other.

On result day, with about 80,000 students online, the quiz service in prod started failing. A developer had changed the Redis URL in the staging ConfigMap but missed the prod copy. The site was broken for 25 minutes. Rolling back was worse: someone had to dig the old YAML out of Git history and apply six files by hand, in the right order, while the support channel exploded. After the incident review Esha wrote one line on the whiteboard: "One app, one package, one command to roll back." That is exactly what Helm gives you.

![Map of this topic. A black header node reads Helm fundamentals and points to six parts in a dashed box. Top row: What Helm is, a package manager, in yellow; Four key words, chart, values, release, repo; and Values and templates, one chart, many envs. Bottom row: Install and upgrade, releases and revisions, in yellow; Helm on OpenShift, console and chart repos; and Interview questions, what they really ask, in grey.](../images/openshift-helm-fundamentals/1796030941180-451283258.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Helm Actually Is

> 💡 **In one line**
> 
> Helm is the package manager for Kubernetes and OpenShift: it bundles all the YAML an application needs into a versioned chart, fills it with environment specific values, installs it as a named release and keeps a history so you can upgrade or roll back with one command.

If you have used `apt` on Ubuntu or `npm` for JavaScript, the idea is familiar. Instead of applying six loose files, you install one package. Helm is a graduated CNCF project, and OpenShift supports it directly in both the `helm` CLI and the web console.

Helm runs entirely on your machine or in your pipeline. Since Helm 3 there is no server side component; the old Tiller pod from Helm 2 is gone. Helm talks to the cluster API with your own login, so OpenShift RBAC and security context constraints apply exactly as they do to `oc apply`. Helm 4, released in November 2025, keeps the same core commands, and everything in this lesson works the same way in Helm 3 and Helm 4.

> Helm does not run your app. It decides what YAML to send, sends it and remembers what it sent.

---

## 2. The Four Words You Must Know

| Term | What it is | Esha's example |
|---|---|---|
| Chart | A folder or .tgz with templates, default values and metadata | charts/quiz-api, version 0.4.0 |
| Values | Settings that fill the templates, from values.yaml, -f files and --set | values-prod.yaml with 6 replicas |
| Release | One installed copy of a chart in a namespace, with a name | quiz-api in exams-prod |
| Revision | A numbered snapshot of a release after each install, upgrade or rollback | Revision 3 after the latest upgrade |
| Repository | A place that serves charts, over HTTP or as OCI artifacts in a registry | The team's internal chart repo |

The same chart can be installed many times. `quiz-api` in staging and `quiz-api` in prod are two separate releases of one chart, each with its own values and its own history.

---

## 3. How Helm Works Under the Hood

![How a Helm install works, in two rows. Top row: the chart with templates and defaults, and values-prod.yaml plus --set flags, both flow into the Helm CLI in yellow, which merges values and renders templates. The Helm CLI connects down to the second row: the OpenShift API creates the objects, then a black node, the release Secret named sh.helm.release.v1, records what was installed.](../images/openshift-helm-fundamentals/1796030942493-370775421.png)

*Helm renders on the client, applies through the normal API and stores the release record inside the namespace.*

1. **Load the chart** from a local folder, a packaged .tgz, a repository or an OCI registry.
2. **Merge values**: chart defaults first, then each `-f` file in order, then `--set` flags, with later ones winning.
3. **Render templates** using Go templates, turning `{{ .Values.replicaCount }}` into a real number.
4. **Apply the objects** through the OpenShift API in a sensible order, with your user's permissions.
5. **Save the release** as a Secret of type `helm.sh/release.v1` in the same namespace, one Secret per revision.

---

## 4. Templates and Values: One Chart, Every Environment

Esha turned the six copied files into templates. Here is a cut down Deployment template from the chart.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
  labels:
    app: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app: {{ .Release.Name }}
    spec:
      containers:
        - name: api
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          ports:
            - containerPort: {{ .Values.service.port }}
          env:
            - name: REDIS_URL
              value: {{ .Values.redisUrl | quote }}
```

*templates/deployment.yaml. Anything inside double curly braces is filled in by Helm.*

The chart ships safe defaults in `values.yaml`. Each environment only overrides what is different.

```yaml
replicaCount: 1
image:
  repository: quay.io/examprep/quiz-api
  tag: "2.8.0"
service:
  port: 8080
redisUrl: redis://quiz-cache:6379
```

*values.yaml inside the chart: the defaults.*

```yaml
replicaCount: 6
redisUrl: redis://quiz-cache-prod.exams-prod.svc:6379
```

*values-prod.yaml kept next to the chart: only the prod differences.*

Before touching the cluster, always look at what Helm will send. `helm template` renders locally and prints plain YAML.

```bash
helm template quiz-api ./charts/quiz-api -f values-prod.yaml --set image.tag=2.8.1
```

*Render with prod values and a one off image tag override.*

```plaintext
---
# Source: quiz-api/templates/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quiz-api
  labels:
    app: quiz-api
spec:
  replicas: 6
  selector:
    matchLabels:
      app: quiz-api
  template:
    metadata:
      labels:
        app: quiz-api
    spec:
      containers:
        - name: api
          image: "quay.io/examprep/quiz-api:2.8.1"
          ports:
            - containerPort: 8080
          env:
            - name: REDIS_URL
              value: "redis://quiz-cache-prod.exams-prod.svc:6379"
```

Replicas came from `values-prod.yaml`, the image tag from `--set`, and the port from the chart default. The Redis URL bug that hurt Esha on result day cannot happen silently any more, because prod has exactly one place where that URL lives.

> **Note**
> 
> Use `helm template` or `helm install --dry-run` in code review and CI. Piping the output into `kubeconform` or `oc apply --dry-run=server -f -` catches broken YAML before it reaches a real namespace.

---

## 5. Install, Upgrade, History and Rollback

#### Install and list

```bash
helm install quiz-api ./charts/quiz-api -n exams-prod -f values-prod.yaml
helm list -n exams-prod
```

With the Helm 3 CLI against an OpenShift 4 cluster the output looks like this; your dates and versions will differ.

```plaintext
NAME: quiz-api
LAST DEPLOYED: Mon Nov 30 11:02:17 2026
NAMESPACE: exams-prod
STATUS: deployed
REVISION: 1
TEST SUITE: None
NAME      NAMESPACE   REVISION  UPDATED                                 STATUS    CHART           APP VERSION
quiz-api  exams-prod  1         2026-11-30 11:02:17.482136 +0530 IST   deployed  quiz-api-0.4.0  2.8.0
```

`CHART` shows the chart name and chart version, while `APP VERSION` is the version of the application the chart was written for. They change independently.

#### Upgrade and history

```bash
helm upgrade quiz-api ./charts/quiz-api -n exams-prod -f values-prod.yaml --set image.tag=2.8.1
helm history quiz-api -n exams-prod
```

*Each upgrade creates a new revision. Older ones are marked superseded.*

```plaintext
REVISION  UPDATED                   STATUS      CHART           APP VERSION  DESCRIPTION
1         Mon Nov 30 11:02:17 2026  superseded  quiz-api-0.4.0  2.8.0        Install complete
2         Mon Nov 30 15:40:05 2026  superseded  quiz-api-0.4.0  2.8.0        Upgrade complete
3         Tue Dec  1 10:12:48 2026  deployed    quiz-api-0.4.0  2.8.0        Upgrade complete
```

Notice that APP VERSION still says 2.8.0 even though revision 3 runs image 2.8.1. That column comes from the chart's metadata, not from `--set`, which is why teams bump `appVersion` in the chart rather than overriding tags by hand.

#### Rollback

![Release history in two rows. Top row: revision 1, install with tag 2.8.0; revision 2, upgrade with a new Redis URL; revision 3 in yellow, upgrade with tag 2.8.1. Revision 3 leads down to the second row: errors spike because 2.8.1 is broken, then a black node, revision 4, a rollback that is a copy of revision 2.](../images/openshift-helm-fundamentals/1796030943974-548550203.png)

*A rollback never deletes history. It creates a new revision that copies an older one.*

```bash
helm rollback quiz-api 2 -n exams-prod
oc get secrets -n exams-prod -l owner=helm,name=quiz-api
```

```plaintext
Rollback was a success! Happy Helming!
NAME                             TYPE                 DATA   AGE
sh.helm.release.v1.quiz-api.v1   helm.sh/release.v1   1      23h
sh.helm.release.v1.quiz-api.v2   helm.sh/release.v1   1      18h
sh.helm.release.v1.quiz-api.v3   helm.sh/release.v1   1      9m
sh.helm.release.v1.quiz-api.v4   helm.sh/release.v1   1      6s
```

Revision 4 now holds the same manifests and values as revision 2. Helm keeps 10 revisions per release by default for `helm upgrade`; change it with `--history-max`.

> 💡 **Result day, the second time**
> 
> Three weeks later a quiz-api release with a slow query went out during the afternoon. Esha watched the error rate climb, ran helm rollback quiz-api 2 -n exams-prod, and the whole Deployment, ConfigMap and HPA were back to the last good state in about 40 seconds. Nobody opened Git history, and the staging and prod values files could not drift because they were reviewed side by side.

---

## 6. Helm on OpenShift

- **Getting the CLI:** the web console's help menu has a Command Line Tools page with a Red Hat supported `helm` download, or you can install the upstream binary.
- **Releases in the console:** the Helm section of the web console lists releases per project, shows revision history and offers upgrade and rollback buttons. They use the same release Secrets as the CLI, so both views always agree.
- **Chart catalog:** the Developer Catalog shows charts from the Red Hat Helm chart repository at charts.openshift.io, including certified charts from Red Hat partners.
- **Your own repositories:** cluster admins add a cluster wide `HelmChartRepository`; project admins can add a namespaced `ProjectHelmChartRepository`.

```yaml
apiVersion: helm.openshift.io/v1beta1
kind: ProjectHelmChartRepository
metadata:
  name: examprep-charts
  namespace: exams-staging
spec:
  name: ExamPrep internal charts
  description: Charts maintained by the platform team
  connectionConfig:
    url: https://charts.examprep.internal/stable
```

*Adds the team's internal chart repo to the catalog for one project only.*

> **Note**
> 
> Many community charts on the internet assume they can run as root or as a fixed UID like 1001. Under OpenShift's restricted-v2 SCC those pods fail. Before installing, check the chart's securityContext values and prefer charts tested on OpenShift.

---

## 7. Helm Compared With the Alternatives

|  | Plain YAML with oc apply | OpenShift Templates | Kustomize | Helm |
|---|---|---|---|---|
| Parameters | None, copy files | Simple string parameters | Overlays and patches, no templating | Full Go templates and values |
| Release history | No | No | No | Yes, numbered revisions |
| One command rollback | No | No | No | helm rollback |
| Sharing packages | Git only | Template objects in the cluster | Git bases | Repositories and OCI registries |
| Works outside OpenShift | Yes | No, OpenShift only | Yes, built into kubectl and oc | Yes |

Helm and Kustomize are not enemies. Many teams render a Helm chart and then patch it with Kustomize, and GitOps tools like Argo CD understand both.

---

## 8. Common Myths

**✅ Pros**

- Reality: since Helm 3 there is no Tiller, and Helm uses your own RBAC permissions.
- Reality: Helm is fully supported on OpenShift in the CLI and the web console.
- Reality: a rollback creates a new revision; nothing in history is deleted.
- Reality: helm template shows the exact YAML before anything reaches the cluster.

**❌ Cons**

- Myth: Helm needs a powerful server side pod with cluster admin rights.
- Myth: Helm is a Kubernetes thing and does not belong on OpenShift.
- Myth: rolling back erases the bad release from history.
- Myth: Helm is a black box, so you never know what it applies.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing Helm managed objects with oc edit | The next upgrade silently overwrites the change | Change values or templates and run helm upgrade |
| Forgetting -n on every command | The release lands in, or is searched for in, the wrong project | Always pass -n, or set the project with oc project |
| Long chains of --set flags | Nobody can review or repeat the deploy | Keep values files per environment in Git |
| Putting passwords in values files in Git | Secrets leak through Git and release Secrets | Use sealed or external secrets, covered later in this module |
| Installing community charts blindly | Pods fail the restricted-v2 SCC or open extra access | Read helm show values and render with helm template first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Helm and why use it? | Package manager, charts, values per environment, releases with history and rollback |
| Chart vs release? | Chart is the package; release is one installed instance with a name in a namespace |
| Where does Helm store release data? | Secrets of type helm.sh/release.v1 in the release namespace, one per revision |
| What changed from Helm 2 to Helm 3? | Tiller removed, client side only, uses the caller's RBAC, releases scoped to namespaces |
| How do you preview a change? | helm template or --dry-run, plus the helm diff plugin, before upgrade |

#### A weak answer and a strong one

> Helm is a tool that installs YAML files on Kubernetes using templates.

> Helm is the package manager for Kubernetes and OpenShift. A chart bundles templates and default values; installing it creates a named release whose revisions are stored as Secrets in the namespace. We keep one chart per service and a values file per environment, preview with helm template in CI, and when a bad release hit prod we ran helm rollback and were back on the last good revision in under a minute.

The strong answer uses the right vocabulary, knows where state lives and ends with a real operational story.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox and the `helm` CLI on your laptop. It takes about 30 minutes.

- **Create:** run `helm create demo` and open `values.yaml` and `templates/deployment.yaml` side by side.
- **Make it OpenShift friendly:** set `image.repository` to an image that runs as non root on port 8080, such as a UBI based httpd or nginx image, and set `service.port` to 8080.
- **Preview:** run `helm template demo ./demo` and read every object it would create.
- **Install and change:** run `helm install demo ./demo`, then `helm upgrade demo ./demo --set replicaCount=2`, then `helm history demo`.
- **Roll back:** run `helm rollback demo 1` and confirm with `oc get pods` and `oc get secrets -l owner=helm`.

---

## 12. Key Takeaways

- Helm packages an app's YAML into a versioned chart and installs it as a named release.
- Values merge in order: chart defaults, then -f files, then --set flags.
- Every install, upgrade and rollback creates a revision stored as a Secret in the namespace.
- helm template shows exactly what will be applied, so use it in review and CI.
- On OpenShift, Helm works through the CLI and the console and respects RBAC and SCCs.
- Next up is **Charts**, which looks closely at what a chart is, how chart versions work and where charts come from.
