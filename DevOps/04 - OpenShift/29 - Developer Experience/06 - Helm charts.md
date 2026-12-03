# Helm charts

*OpenShift › Developer Experience*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-helm-charts

Charvi was a developer at an edtech company in Noida that ran its course platform on OpenShift. The team needed a Redis cache for login sessions before a big exam week, when traffic was expected to jump from 8,000 to 60,000 students an hour. Charvi found a popular Redis Helm chart on the internet, ran `helm install` from a laptop, and waited. Nothing started.

Three hours later the cause turned up in the events: the chart forced the container to run as user 999, and OpenShift's default security rules rejected it. By then the team had found a second problem. Over six months, different developers had installed 11 Helm releases from five different chart sources, and nobody knew which versions were running or who owned them. The team lead gave Charvi one job before exam week: make Helm on OpenShift boring and safe. This lesson follows how Charvi did it.

![Map of this topic. A black header node, Helm charts on OpenShift, points to a dashed box with six parts in two rows of three. Top row: charts and releases, package versus install, in yellow; chart repositories, cluster and project scope; and installing, from the console form or the helm CLI. Bottom row: managing releases, upgrade, rollback and uninstall, in yellow; OpenShift friendly charts, SCCs, Routes and certified charts; and interview questions, what they really ask, in grey.](../images/openshift-helm-charts/1796031118023-969433911.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Charts and Releases on OpenShift

> 💡 **In one line**
> 
> A Helm chart is a versioned package of Kubernetes templates and default values, and OpenShift lets you browse, install, upgrade and roll back charts from the web console as well as with the helm CLI, tracking every install as a release in your project.

Two words matter here. A **chart** is the package: a `Chart.yaml` with a name and version, a `values.yaml` with defaults, and a `templates/` folder. A **release** is one installed copy of a chart in a namespace, with a name you choose. Install the same chart twice with two names and you get two independent releases.

OpenShift does not run its own Helm server. The console uses the same Helm library as the CLI, so a release installed from the console shows up in `helm list`, and a release installed from the CLI shows up on the console's Helm page. The **Helm Charts** type in the Developer Catalog is simply a view of the chart repositories the cluster knows about.

---

## 2. How the Console Finds Charts

The catalog does not search the internet. It only shows charts from repositories that an administrator or a project owner has registered with a custom resource.

![How charts reach the console, top to bottom. A dashed box holds two repository types side by side: HelmChartRepository, for the whole cluster, and ProjectHelmChartRepository, for one project only. Both feed the console, which reads each repository's index.yaml for chart names and versions, in yellow. That fills the Helm Charts section of the catalog with one card per chart. A card opens the install form, Form view or YAML view, in yellow. Installing creates a Helm release in black: the objects plus a release Secret.](../images/openshift-helm-charts/1796031119269-722314139.png)

*Register a repository, and its charts appear as catalog cards.*

- **A chart repository:** is any HTTPS server that serves an `index.yaml` file listing charts and the URLs of their `.tgz` packages. GitHub Pages, ChartMuseum, Nexus and Harbor can all serve one.
- **The default repository:** a fresh cluster already has a `HelmChartRepository` named `openshift-helm-charts` pointing at `https://charts.openshift.io/`, with Red Hat, partner and community charts.
- **Scope decides who sees it:** a cluster scoped repository appears in every project; a project scoped one appears only in its own namespace.

---

## 3. Registering Chart Repositories

Charvi's platform team already hosted vetted charts at an internal URL. To try them in one project first, Charvi created a project scoped repository. A user with admin rights on the project can do this without asking a cluster administrator.

```yaml
apiVersion: helm.openshift.io/v1beta1
kind: ProjectHelmChartRepository
metadata:
  name: learnhub-charts
  namespace: learnhub-dev
spec:
  name: LearnHub charts
  description: Charts approved by the LearnHub platform team
  connectionConfig:
    url: https://charts.learnhub.example.com
```

*project-repo.yaml: the charts from this URL appear in the learnhub-dev catalog only.*

Once the team trusted it, a cluster administrator added the same URL for every project. Because the server used a certificate from the company's internal CA, the repository points at a ConfigMap holding that CA. For a cluster scoped repository, that ConfigMap must live in the `openshift-config` namespace, under the key `ca-bundle.crt`.

```yaml
apiVersion: helm.openshift.io/v1beta1
kind: HelmChartRepository
metadata:
  name: learnhub-charts
spec:
  name: LearnHub charts
  connectionConfig:
    url: https://charts.learnhub.example.com
    ca:
      name: learnhub-charts-ca
```

*cluster-repo.yaml: no namespace, because HelmChartRepository is cluster scoped.*

```bash
oc apply -f cluster-repo.yaml
oc get helmchartrepositories
```

*Create the repository and list all cluster scoped ones.*

```plaintext
helmchartrepository.helm.openshift.io/learnhub-charts created
NAME                    AGE
learnhub-charts         4s
openshift-helm-charts   212d
```

To stop developers installing from a source, set `spec.disabled: true` instead of deleting the object. Charvi's team kept the Red Hat repository enabled but made the internal one the documented default.

```bash
oc patch helmchartrepository openshift-helm-charts --type merge -p '{"spec":{"disabled":true}}'
```

*Hide a repository from the catalog without deleting it. Charvi only tested this on a lab cluster.*

---

## 4. Installing a Chart From the Console

In the console, Charvi opened the catalog, filtered by the Helm Charts type and the LearnHub charts repository, and picked `redis-cache`. The install page has a few parts worth knowing.

- **Release name:** defaults to the chart name. Charvi used `session-cache` so the purpose was clear.
- **Chart version:** a dropdown of every version in the index. Pin the one you tested rather than taking the newest.
- **Form view:** appears when the chart ships a `values.schema.json`. The console turns the schema into labelled fields with validation.
- **YAML view:** always available. It shows the full `values.yaml` so you can edit any setting, including ones the form does not show.

Charvi switched to the YAML view and kept only the settings that differed from the defaults.

```yaml
replicaCount: 1
persistence:
  enabled: true
  size: 2Gi
resources:
  requests:
    cpu: 100m
    memory: 128Mi
  limits:
    memory: 256Mi
podSecurityContext:
  runAsNonRoot: true
route:
  enabled: false
```

*cache-values.yaml: these keys belong to this particular chart. Every chart defines its own values, so always read its values.yaml first.*

After you click Install, the console shows the release in the Topology view grouped under a Helm release badge, and the Helm page lists it with its revision and status.

---

## 5. The Same Work With the helm CLI

Pipelines and scripts use the CLI. You can download a matching `helm` binary from the console's Command Line Tools page. These commands were run from a laptop logged in with `oc login`; Helm uses the same kubeconfig.

```bash
helm repo add learnhub https://charts.learnhub.example.com
helm search repo learnhub
```

*Add the internal repository locally and list its charts.*

```plaintext
"learnhub" has been added to your repositories
NAME                    CHART VERSION   APP VERSION     DESCRIPTION
learnhub/learnhub-api   1.8.0           3.2.1           LearnHub course API with OpenShift Route support
learnhub/redis-cache    0.4.2           7.2.5           Redis cache for sessions, runs as non root
```

```bash
helm install session-cache learnhub/redis-cache --version 0.4.2 -n learnhub-dev -f cache-values.yaml
```

*Install a pinned chart version into the learnhub-dev project with the values file.*

```plaintext
NAME: session-cache
LAST DEPLOYED: Mon Nov 30 11:42:07 2026
NAMESPACE: learnhub-dev
STATUS: deployed
REVISION: 1
TEST SUITE: None
```

> **Note**
> 
> A project scoped repository only exists inside the cluster for the console. The helm CLI keeps its own list of repositories on your machine, so you still need `helm repo add` there. The charts and the releases are the same either way.

---

## 6. Managing Releases: Upgrade, Rollback, Uninstall

Every install, upgrade and rollback creates a new numbered revision. Helm stores each revision as a Secret of type `helm.sh/release.v1` in the release's namespace, which is why the console and the CLI always agree.

![Release lifecycle from top to bottom. Install creates revision 1 with chart 1.7.0. Upgrade creates revision 2 with chart 1.8.0. A yellow decision asks whether the release is healthy after the upgrade. If yes, keep revision 2 with status deployed. If no, rollback to 1 in yellow, which creates revision 3. Revision 3 is deployed in black, with the same objects as revision 1.](../images/openshift-helm-charts/1796031125114-266866805.png)

*A rollback never rewrites history. It adds a new revision that copies an old one.*

During exam week rehearsal, the API team upgraded `learnhub-api` from chart 1.7.0 to 1.8.0, and login errors jumped. From the console, the release's Actions menu offers upgrade, roll back and uninstall. Charvi used the CLI to see the history first.

```bash
helm history learnhub-api -n learnhub-dev
```

```plaintext
REVISION        UPDATED                         STATUS          CHART                   APP VERSION     DESCRIPTION
1               Mon Nov 30 10:05:12 2026        superseded      learnhub-api-1.7.0      3.1.0           Install complete
2               Mon Nov 30 11:20:31 2026        deployed        learnhub-api-1.8.0      3.2.1           Upgrade complete
```

```bash
helm rollback learnhub-api 1 -n learnhub-dev
helm list -n learnhub-dev
```

*Roll back to revision 1, then list every release in the project.*

```plaintext
Rollback was a success! Happy Helming!
NAME            NAMESPACE       REVISION        UPDATED                                 STATUS          CHART                   APP VERSION
learnhub-api    learnhub-dev    3               2026-11-30 11:58:40.183244 +0530 IST    deployed        learnhub-api-1.7.0      3.1.0
session-cache   learnhub-dev    1               2026-11-30 11:42:07.512807 +0530 IST    deployed        redis-cache-0.4.2       7.2.5
```

```bash
oc get secrets -n learnhub-dev -l owner=helm
```

*The release Secrets behind those revisions. Helm labels them with owner=helm.*

```plaintext
NAME                                  TYPE                 DATA   AGE
sh.helm.release.v1.learnhub-api.v1    helm.sh/release.v1   1      115m
sh.helm.release.v1.learnhub-api.v2    helm.sh/release.v1   1      40m
sh.helm.release.v1.learnhub-api.v3    helm.sh/release.v1   1      2m
sh.helm.release.v1.session-cache.v1   helm.sh/release.v1   1      18m
```

`helm uninstall session-cache -n learnhub-dev` removes the release's objects and its release Secrets. PersistentVolumeClaims created by a StatefulSet's volume claim templates are not removed, so check for leftover storage afterwards.

---

## 7. Making Charts Work Well on OpenShift

The chart that failed for Charvi was not broken. It was written for clusters where containers may run as any user. OpenShift's default `restricted-v2` security context constraint assigns each project its own range of user IDs, and a fixed `runAsUser` outside that range is rejected. The events showed exactly this.

```plaintext
Error creating: pods "cache-redis-7c9d5b6f4-" is forbidden: unable to validate against any security context constraint: [provider "anyuid": Forbidden: not usable by user or serviceaccount, provider restricted-v2: .containers[0].runAsUser: Invalid value: 999: must be in the ranges: [1000680000, 1000689999]]
```

*From oc get events -n learnhub-dev on the failed install, trimmed. The project's UID range will differ on your cluster.*

| Check | Why it matters on OpenShift | What a good chart does |
|---|---|---|
| No fixed runAsUser | restricted-v2 assigns a UID range per project | Leaves runAsUser unset or makes it optional |
| Writable paths | The random UID must still write data | Uses group 0 permissions or volumes for writable paths |
| Routes | OpenShift exposes apps with Routes | Offers an optional Route, or an Ingress the router can serve |
| values.schema.json | Gives a validated Form view in the console | Ships a schema for its main settings |
| Certification | Shows the chart was tested on OpenShift | Passes Red Hat's chart verifier checks |

Never fix an SCC error by granting `anyuid` to a service account just to make a chart start. Pick or adjust a chart that runs as an arbitrary user. Charvi's platform team rebuilt `redis-cache` on a Red Hat Universal Base Image that runs as non root.

---

## 8. Charvi's Setup Before Exam Week

1. **One source of charts:** the internal repository registered as a `HelmChartRepository`, with only vetted, OpenShift friendly charts.
2. **Inventory first:** `helm list -A` found all 11 releases; the four nobody owned were uninstalled after a week's notice.
3. **Pinned versions:** every install names `--version` and a values file kept in Git.
4. **Dry run before change:** `helm upgrade learnhub-api learnhub/learnhub-api --version 1.8.1 -n learnhub-dev -f values-dev.yaml --dry-run=server` renders against the real cluster without changing anything.
5. **Fast rollback:** on errors, `helm rollback` to the last good revision, then investigate.

> 💡 **What changed for Charvi**
> 
> The session cache installed in under five minutes from the catalog, with no SCC errors. During exam week the cache handled 60,000 students an hour, and when a later API upgrade misbehaved, the rollback took 40 seconds instead of a late night debugging session.

---

## 9. Myths and Beginner Mistakes

#### Myth vs Reality

**✅ Pros**

- Reality: Helm is fully supported on OpenShift, and the console has a Helm page and catalog built in.
- Reality: console and CLI share the same release Secrets, so you can mix them safely.
- Reality: the catalog shows only repositories registered with HelmChartRepository or ProjectHelmChartRepository.
- Reality: a rollback adds a new revision, so the full history stays visible.

**❌ Cons**

- Myth: Helm is a vanilla Kubernetes tool that OpenShift does not support.
- Myth: releases installed from the console cannot be managed with the CLI.
- Myth: the catalog can install any chart from the internet.
- Myth: a rollback deletes the bad revision from history.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing random internet charts | Fixed UIDs fail SCC checks or bring unknown images | Use vetted repositories registered in the cluster |
| Granting anyuid to make a chart start | Containers run with far more privilege than needed | Use a chart that runs as an arbitrary non root user |
| Not pinning chart versions | A new chart version changes behaviour silently | Always pass --version and keep values in Git |
| Editing release objects by hand | The next upgrade overwrites or conflicts with the edit | Change values and run helm upgrade |
| Forgetting storage after uninstall | Leftover PVCs keep using storage quota | Check oc get pvc after helm uninstall |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Chart versus release? | Chart is the versioned package; release is one named install with revisions |
| How do charts appear in the OpenShift catalog? | HelmChartRepository for the cluster, ProjectHelmChartRepository for one project, index.yaml |
| Where does Helm store release state? | Secrets of type helm.sh/release.v1 in the release's namespace |
| A chart fails with an SCC error. What now? | Read the event, avoid fixed runAsUser, pick a chart that runs as any UID, not anyuid |
| How does rollback work? | helm rollback creates a new revision copying an older one |

#### A weak answer and a strong one

> Helm is a package manager for Kubernetes, and OpenShift also supports it in the console.

> A chart is a versioned package and a release is one install of it with numbered revisions stored as Secrets in the namespace. On OpenShift, charts reach the catalog through HelmChartRepository or ProjectHelmChartRepository objects, and the console and CLI share the same releases. When an internet Redis chart failed our restricted-v2 SCC because of a fixed UID, we moved to an internal repository of vetted charts and pinned versions, and a bad upgrade later took one helm rollback to fix.

The strong answer separates chart from release, names the OpenShift specific objects and shows a real problem handled the right way.

---

## 11. Try This Today

Everything here works on the free Developer Sandbox for Red Hat OpenShift in about 30 minutes.

- **Browse:** open the catalog, filter by Helm Charts, and note which repository each card comes from.
- **Install:** pick a simple chart such as a sample web app, read its values in the YAML view, and install it with a custom release name.
- **Inspect:** run `helm list` and `oc get secrets -l owner=helm` to see the release from the CLI side.
- **Upgrade and roll back:** change one value from the console's Upgrade action, then roll back and check `helm history`.
- **Clean up:** uninstall the release and confirm no PVCs are left behind.

---

## 12. Key Takeaways

- A chart is a versioned package; a release is one named install with numbered revisions.
- The OpenShift catalog shows charts only from HelmChartRepository and ProjectHelmChartRepository objects.
- Console and helm CLI share release state, stored as helm.sh/release.v1 Secrets in the namespace.
- Pin chart versions, keep values in Git, dry run upgrades and roll back fast when needed.
- Good OpenShift charts never hard code runAsUser and work under restricted-v2 without anyuid.
- Next up is **Templates**, which covers OpenShift's own way of packaging a set of objects with parameters, and when it beats a Helm chart.
