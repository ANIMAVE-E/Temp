# Helm repositories

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-helm-repositories

Saanvi ran the platform team at an HR software company in Chennai with 14 product teams on OpenShift. Every team found charts on its own. Some used public repositories, some copied charts into Git, and one team installed straight from a URL someone had shared on chat. Nobody knew which chart versions ran in prod.

The problem became real on a Tuesday morning. A team reinstalled its session cache release in prod with `helm upgrade --install` but no `--version`, right after a `helm repo update`. Helm picked the newest chart, a new major version with renamed values. The cache came up with default settings, sessions were not shared between pods, and about 12,000 employees using the leave and payroll app were logged out again and again for 40 minutes. The new prod cluster was also going to be air gapped, so public repositories would soon not be reachable at all. Saanvi needed one trusted place for charts.

![Map of this topic. A black header node, Helm repositories, points to a dashed box with six parts. Two kinds of repo, HTTP index and OCI, and OpenShift catalog, repository resources, are yellow. Daily commands, add, update, search and pull, publishing charts, package, index and push, and Saanvi's fix, pin, mirror and approve, are white. Interview questions, what they really ask, is grey.](../images/openshift-helm-repositories/1796030784319-456581504.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Helm Repository Is

> 💡 **In one line**
> 
> A Helm repository is a place that stores packaged charts by name and version so Helm can find and download them, either as a classic HTTP server with an index.yaml file or as an OCI registry like Quay that stores charts next to container images.

A packaged chart is a single `.tgz` file named `name-version.tgz`, such as `session-cache-2.6.2.tgz`. A repository is simply somewhere those files live with a way to look them up. Helm supports two kinds today.

|  | Classic HTTP repository | OCI registry |
|---|---|---|
| What it is | Any web server with index.yaml and .tgz files | A container registry such as Quay, Harbor or Amazon ECR |
| How you add it | helm repo add name URL | No repo add; use oci:// references directly |
| Finding charts | helm search repo reads the cached index | No search command; you need the chart path |
| Login | Basic auth or TLS options on repo add | helm registry login, like a container registry |
| Typical use | Public catalogs, the OpenShift console catalog | Internal charts, air gapped mirrors, CI pipelines |

OCI support has been generally available since Helm 3.8, and many teams now keep charts in the same registry as their images. Classic repositories are still everywhere, including the Red Hat chart repository that feeds the OpenShift Helm catalog.

---

## 2. How Helm Finds and Downloads a Chart

![Two paths to install a chart, shown as two dashed columns. The left column is a classic HTTP repository: helm repo add with a name plus URL, then index.yaml is cached locally and refreshed by helm repo update, then Helm downloads the .tgz file from the urls listed in the index. The right column is an OCI registry: helm registry login, only needed if the registry is private, then an oci:// reference plus --version, in yellow, then the registry serves the chart artifact. Both columns lead to a black node: the chart is rendered and installed as a release in your namespace.](../images/openshift-helm-repositories/1796030785980-652611395.png)

*Classic repositories go through a cached index. OCI references go straight to the registry.*

The important detail for classic repositories is the local cache. `helm repo add` and `helm repo update` download each repository's `index.yaml` to your machine. `helm search repo` and `helm install` read that cache. So two engineers with caches from different days can get different chart versions from the same command, unless they pin `--version`. That is exactly what happened to the session cache.

---

## 3. Daily Commands for Classic Repositories

Red Hat publishes certified and partner charts at `https://charts.openshift.io/`. Adding it is a good first step on any OpenShift laptop.

```bash
helm repo add openshift-helm-charts https://charts.openshift.io/
helm repo update
helm repo list
```

*Add the Red Hat repository under a local name, refresh every index, and list what is configured.*

With Helm 3 the output looks like this.

```plaintext
"openshift-helm-charts" has been added to your repositories
Hang tight while we grab the latest from your chart repositories...
...Successfully got an update from the "openshift-helm-charts" chart repository
Update Complete. ⎈Happy Helming!⎈
NAME                   URL
openshift-helm-charts  https://charts.openshift.io/
```

For the internal repository, Saanvi's team searches with `--versions` to see every version, not just the newest.

```bash
helm search repo hrcloud/session-cache --versions
```

*Without --versions, search shows only the latest version of each chart.*

```plaintext
NAME                   CHART VERSION  APP VERSION  DESCRIPTION
hrcloud/session-cache  3.0.0          7.4.1        Redis based session store for HRCloud apps
hrcloud/session-cache  2.6.2          7.2.5        Redis based session store for HRCloud apps
hrcloud/session-cache  2.6.1          7.2.5        Redis based session store for HRCloud apps
```

- **helm show values hrcloud/session-cache --version 2.6.2:** prints the chart's default values before you install.
- **helm pull hrcloud/session-cache --version 2.6.2 --untar:** downloads and unpacks the chart so you can read the templates.
- **helm search hub redis:** searches Artifact Hub, the public directory of charts from many publishers.
- **helm repo remove name:** deletes a repository from your local configuration.

---

## 4. Working With OCI Registries

With OCI there is no `repo add` and no index. You log in if the registry is private, then use the full `oci://` path with a version.

```bash
echo "$QUAY_TOKEN" | helm registry login quay.io --username hrcloud+ci --password-stdin
helm push dist/session-cache-2.6.2.tgz oci://quay.io/hrcloud/charts
helm show chart oci://quay.io/hrcloud/charts/session-cache --version 2.6.2
helm upgrade --install session-cache oci://quay.io/hrcloud/charts/session-cache --version 2.6.2 -n hr-apps
```

*Log in with a robot account token from an environment variable, push the packaged chart, inspect it and install a pinned version.*

The push prints the reference and digest. The digest below is shortened here; yours will be a full 64 character hash.

```plaintext
Login Succeeded
Pushed: quay.io/hrcloud/charts/session-cache:2.6.2
Digest: sha256:4c0b9c891e1a4a55e25178863942413b...
```

Notice that you push to `oci://quay.io/hrcloud/charts` and Helm adds the chart name and version as the repository and tag. Use `--password-stdin` so the token never shows in shell history or CI logs.

---

## 5. Publishing to a Classic Repository

A classic repository needs only static files. You package the chart, generate an index, and upload both to any web server or object storage bucket.

```bash
helm package charts/session-cache --destination public
helm repo index public --url https://charts.hrcloud.example.com
```

*helm repo index scans the folder for .tgz files and writes public/index.yaml with full download URLs. Add --merge with the old index to keep earlier entries.*

```yaml
apiVersion: v1
entries:
  session-cache:
    - apiVersion: v2
      appVersion: 7.2.5
      created: "2026-11-30T10:12:44.118201+05:30"
      description: Redis based session store for HRCloud apps
      digest: 9f2b6c1d0e8a47f3b5c2d91e6a7f04c8b3d5e2a1f6c90b7d48e3a2c15f6b9d70
      name: session-cache
      type: application
      urls:
        - https://charts.hrcloud.example.com/session-cache-2.6.2.tgz
      version: 2.6.2
generated: "2026-11-30T10:12:44.116913+05:30"
```

*public/index.yaml: each entry has the version, a SHA 256 digest of the package and where to download it.*

> **Note**
> 
> Chart versions are meant to be immutable. Never upload a changed chart with the same version number; caches and pinned installs will disagree about what 2.6.2 means. Bump the version in Chart.yaml instead.

---

## 6. Repositories in the OpenShift Console

The OpenShift web console has its own Helm catalog, which by default shows the Red Hat repository. Cluster admins add more with a cluster scoped `HelmChartRepository`. Project admins can add one for a single namespace with `ProjectHelmChartRepository`, which also supports a username and password.

```yaml
apiVersion: helm.openshift.io/v1beta1
kind: ProjectHelmChartRepository
metadata:
  name: hrcloud-charts
  namespace: hr-apps
spec:
  name: HRCloud approved charts
  description: Charts reviewed by the platform team
  connectionConfig:
    url: https://charts.hrcloud.example.com
    basicAuthConfig:
      name: hrcloud-charts-auth
```

*The Secret hrcloud-charts-auth lives in the same namespace and holds username and password keys.*

```bash
oc apply -f hrcloud-charts.yaml
oc get projecthelmchartrepositories -n hr-apps
```

```plaintext
projecthelmchartrepository.helm.openshift.io/hrcloud-charts created
NAME             AGE
hrcloud-charts   8s
```

Developers in `hr-apps` now see the approved charts in the console's Helm catalog and can install them with a form. A cluster admin can also set `disabled: true` on the default Red Hat `HelmChartRepository` if the company allows only internal charts.

---

## 7. Saanvi's Setup, Built Properly

![Saanvi's chart supply chain in two rows. First row: chart source in Git, reviewed by pull request, then CI lints and packages it with helm lint and helm package, then helm push to Quay, the internal OCI registry, in yellow. Second row: the deploy pins a version, --version 2.6.2, in yellow, then the release runs on OpenShift with the same chart every time, in black.](../images/openshift-helm-repositories/1796030786966-273546527.png)

*Every chart goes through review and CI into one registry, and every deploy names an exact version.*

1. **One source:** all internal charts move into a `charts/` folder in one Git repository, changed only by pull request.
2. **One pipeline:** CI lints, packages and pushes every chart to `oci://quay.io/hrcloud/charts`.
3. **Mirror what you use:** the few public charts teams need are pulled at a pinned version, reviewed and pushed to the same registry, so the air gapped cluster never needs the internet.
4. **Pin every deploy:** pipelines must pass `--version`; a check fails any deploy command without it.
5. **Show approved charts:** a `ProjectHelmChartRepository` in each team namespace lists the approved classic repository in the console.

```bash
#!/usr/bin/env bash
set -euo pipefail

registry="oci://quay.io/hrcloud/charts"
mkdir -p dist

for dir in charts/*/; do
  helm lint "$dir"
  pkg=$(helm package "$dir" --destination dist | awk '{print $NF}')
  helm push "$pkg" "$registry"
done
```

*publish-charts.sh: helm package prints the saved path as its last word, and awk passes that path to helm push.*

> 💡 **What changed for Saanvi**
> 
> Six weeks later, the session cache team tried the 3.0.0 chart in dev on purpose, fixed the renamed values and promoted it with a one line version change. Prod stayed on 2.6.2 until then. The air gapped cluster installed everything from Quay, and the question of which chart version runs in prod now has a one line answer in Git.

---

## 8. Myths and Beginner Mistakes

#### Myth vs Reality

**✅ Pros**

- Reality: a classic repository is just static files, so any web server or bucket can host one.
- Reality: OCI registries such as Quay store charts next to images, with the same logins and access rules.
- Reality: helm repo update only refreshes your local index; it never changes running releases.
- Reality: pinning --version is what makes installs repeatable.

**❌ Cons**

- Myth: you need special chart server software to host charts.
- Myth: OCI registries are only for container images.
- Myth: helm repo update upgrades your installed charts.
- Myth: the latest chart version is always the safe choice.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing without --version | A new major version arrives after a repo update | Always pin --version in scripts and pipelines |
| Running helm repo add for an OCI registry | Helm rejects oci:// URLs in repo add | Use helm registry login and full oci:// paths |
| Overwriting a chart with the same version | Caches and digests disagree, installs differ | Bump the version for every change |
| Putting a token in the login command | The secret ends up in shell history and CI logs | Use --password-stdin from a variable |
| Relying on public repos for prod | Outages, removed charts or air gaps block deploys | Mirror approved charts into your own registry |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Helm repository? | Classic index.yaml plus .tgz over HTTP, or an OCI registry |
| What does helm repo update do? | Refreshes the local cached index; installed releases do not change |
| How do you use a chart stored in Quay? | helm registry login, then oci:// path with --version; no repo add |
| How do you add a repo to the OpenShift console? | HelmChartRepository for the cluster, ProjectHelmChartRepository per namespace |
| How do you deploy charts to an air gapped cluster? | Mirror pinned charts into an internal registry and install from there |

#### A weak answer and a strong one

> A Helm repository is like Docker Hub for charts. You add it and then install charts from it.

> A Helm repository stores packaged charts by name and version. A classic one is just an index.yaml and .tgz files on a web server; helm repo add and update cache the index locally. An OCI registry like Quay stores charts as artifacts, and you use helm registry login and oci:// paths instead. On OpenShift we added our internal repo to the console with ProjectHelmChartRepository. After an unpinned install pulled a breaking major version, we mirrored approved charts into Quay and made --version mandatory in every pipeline.

The strong answer covers both repository kinds, the OpenShift specific piece and a real lesson learned.

---

## 10. Try This Today

This needs only Helm on your laptop and a free Quay.io account; the last step uses the free Developer Sandbox for Red Hat OpenShift.

- **Browse:** add `https://charts.openshift.io/`, run `helm search repo openshift-helm-charts` and pick one chart to read with `helm show values`.
- **Build a classic repo:** run `helm create demo`, `helm package demo -d public` and `helm repo index public`, then open `public/index.yaml`.
- **Push to OCI:** create a Quay.io repository, log in with `helm registry login quay.io` and run `helm push` with your package.
- **Install pinned:** on the sandbox, run `helm install demo oci://quay.io/YOUR_USER/demo --version 0.1.0` and check it with `helm list`.

---

## 11. Key Takeaways

- A Helm repository is either a classic HTTP server with index.yaml or an OCI registry such as Quay.
- helm repo add and update cache the index locally; OCI uses helm registry login and oci:// paths.
- Publish classic repos with helm package and helm repo index, and OCI with helm push.
- OpenShift adds repositories to the console catalog with HelmChartRepository and ProjectHelmChartRepository.
- Pin --version everywhere and mirror approved charts into your own registry.
- Next up is **Helm hooks**, which shows how a chart can run jobs such as database migrations at set points before or after an install or upgrade.
