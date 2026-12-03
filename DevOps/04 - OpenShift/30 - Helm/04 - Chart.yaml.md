# Chart.yaml

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-chart-yaml

Vanya was the only DevOps engineer at a health tech startup in Hyderabad that ran appointment booking for 120 partner clinics. The booking API lived on a managed OpenShift cluster and shipped through a Helm chart. The chart worked, so nobody looked at its Chart.yaml. Over five months the team made more than 40 changes to the templates, and the chart version stayed at `0.1.0` the whole time.

One Monday at 9:40 AM, the busiest hour for clinic bookings, a production upgrade went out with an older copy of the chart that had no readiness probe. The internal chart repository held two different archives both called `clinic-api-0.1.0.tgz`, and nobody could say which one production had pulled. On top of that, the Redis dependency was declared as `version: "*"`, so the same upgrade quietly picked up a new major version of the Redis chart with renamed values. For 25 minutes, about 1,800 booking requests failed. The postmortem had one line that stung: "Our Chart.yaml told us nothing." This lesson is about making that file tell you everything.

![Map of this topic. A black header node called Chart.yaml points to six parts. Required fields, the three must haves. Dependencies, ranges and Chart.lock. version versus appVersion, the chart and the app kept apart. kubeVersion and type, guards and library charts. Metadata fields, owners, icon and notes. And interview questions, what they really ask.](../images/openshift-chart-yaml/1796031129259-593873944.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Chart.yaml Is

> 💡 **In one line**
> 
> Chart.yaml is the identity card of a Helm chart: it says which chart format it uses, what the chart is called, which version of the chart this is, which version of the app it ships, and what it depends on.

Helm reads this file before anything else. It decides whether the chart can be installed at all, whether the cluster is new enough, which dependency charts to pull and what to call the package. The templates can also read its fields through the built in `.Chart` object, for example `.Chart.Name` and `.Chart.AppVersion`.

Only three fields are required: `apiVersion`, `name` and `version`. Everything else is optional, but the optional fields are exactly what would have saved Vanya's Monday.

---

## 2. A Complete Chart.yaml, Field by Field

Here is the file Vanya ended up with. Read it once, then use the table below as a reference.

```yaml
apiVersion: v2
name: clinic-api
description: Appointment booking API for partner clinics
type: application
version: 1.6.0
appVersion: "3.2.0"
kubeVersion: ">=1.29.0-0"
keywords:
  - appointments
  - healthcare
home: https://git.clinicapp.example/platform/clinic-api
sources:
  - https://git.clinicapp.example/platform/clinic-api
maintainers:
  - name: Vanya
    email: platform@clinicapp.example
icon: https://charts.clinicapp.example/icons/clinic-api.png
annotations:
  charts.openshift.io/name: Clinic API
dependencies:
  - name: common-lib
    version: "~1.4.0"
    repository: https://charts.clinicapp.example/stable
  - name: redis
    version: "20.3.x"
    repository: https://charts.clinicapp.example/stable
    condition: redis.enabled
```

*clinic-api/Chart.yaml. Quote appVersion and kubeVersion so YAML treats them as text.*

| Field | Required? | What it does |
|---|---|---|
| apiVersion | Yes | Chart format. v2 for Helm 3 and later |
| name | Yes | Chart name; should match the folder name |
| version | Yes | Chart version in SemVer 2, used in the package file name |
| appVersion | No | Version of the app inside; free text, often the image tag |
| type | No | application (default) or library |
| kubeVersion | No | SemVer range of Kubernetes versions the chart supports |
| dependencies | No | Other charts this chart pulls into charts/ |
| description, keywords, home, sources | No | Shown by helm search and chart catalogues |
| maintainers | No | Name, email and url of the owners |
| icon | No | URL of an SVG or PNG; helm lint suggests adding it |
| deprecated | No | true marks the chart as no longer maintained |
| annotations | No | Free key and value pairs read by tools |

The `annotations` map is where platforms add their own metadata. Red Hat's chart certification, for example, asks for `charts.openshift.io/name`, a friendly display name for the chart. Helm itself ignores annotations, so they are safe to add.

---

## 3. version and appVersion Are Not the Same Thing

This was the root of Vanya's outage. The two fields look similar, but they track different things.

- **version:** is the version of the chart: templates, default values, dependencies. It must be valid SemVer 2 such as `1.6.0`. Helm uses it in the archive name `clinic-api-1.6.0.tgz` and as the tag when you push to an OCI registry.
- **appVersion:** is the version of the software the chart deploys, usually the container image tag. It is free text, so `3.2.0`, `2026.11.30` or a short git SHA are all fine. Many templates use it as the default tag with `.Values.image.tag | default .Chart.AppVersion`.

The rule is simple: **any change to the chart folder means a new `version`**. A new app build with no chart change still needs a new `appVersion` and at least a patch bump, because the packaged chart is different.

![Decision diagram for bumping versions. A black node asks: what changed in this chart? Three branches. Only the app image, a new build of the service, leads to: bump appVersion plus a patch version. Template fix or new value, where old values still work, leads to: patch or minor bump, 1.6.0 to 1.6.1 or 1.7.0. Renamed or removed value, where old values files break, leads to: major bump, 1.6.0 to 2.0.0. All three outcomes are yellow.](../images/openshift-chart-yaml/1796031132135-335554839.png)

*Treat the chart version like an API version for everyone who writes a values file.*

In a pipeline you rarely edit these by hand. `helm package` can stamp both at build time:

```bash
helm package ./clinic-api --version 1.6.1 --app-version 3.2.1
```

*`--version` overrides the chart version and `--app-version` overrides appVersion in the packaged copy only.*

```plaintext
Successfully packaged chart and saved it to: /home/vanya/charts/clinic-api-1.6.1.tgz
```

---

## 4. apiVersion and type

`apiVersion: v2` is the chart format that Helm 3 introduced. You will still meet old `v1` charts from the Helm 2 days.

|  | apiVersion: v1 | apiVersion: v2 |
|---|---|---|
| Made for | Helm 2 | Helm 3 and later |
| Where dependencies live | A separate requirements.yaml | The dependencies list in Chart.yaml |
| Lock file | requirements.lock | Chart.lock |
| type field | Not supported | application or library |
| Installs with Helm 3 | Yes | Yes |

The `type` field decides whether a chart can be installed. An `application` chart creates objects. A `library` chart only provides named templates, such as standard labels and probes, for other charts to use as a dependency. Vanya's team keeps one:

```yaml
apiVersion: v2
name: common-lib
description: Shared labels, names and probes for all clinic services
type: library
version: 1.4.2
```

*common-lib/Chart.yaml. A library chart has helpers in templates/ but no manifests of its own.*

```bash
helm install common ./common-lib -n clinic-dev
```

```plaintext
Error: INSTALLATION FAILED: library charts are not installable
```

That error is a feature. It stops someone from installing helpers that would create nothing.

---

## 5. kubeVersion: Guarding Against the Wrong Cluster

`kubeVersion` is a SemVer range checked against the cluster's Kubernetes version before anything is created. On OpenShift you think in OpenShift releases, so keep this mapping handy.

| OpenShift release | Kubernetes version | Matching kubeVersion |
|---|---|---|
| 4.16 | 1.29 | >=1.29.0-0 |
| 4.17 | 1.30 | >=1.30.0-0 |
| 4.18 | 1.31 | >=1.31.0-0 |
| 4.19 | 1.32 | >=1.32.0-0 |
| 4.20 | 1.33 | >=1.33.0-0 |

The `-0` at the end matters. Without it, a range does not match pre release versions, and some managed platforms report versions with extra suffixes. Adding `-0` is the pattern the Helm docs use.

You can test the guard on a laptop. `helm template` accepts a pretend cluster version:

```bash
helm template clinic-api ./clinic-api --kube-version 1.29.10
```

*Here the chart was changed to `kubeVersion: ">=1.31.0-0"` to show the failure.*

```plaintext
Error: chart requires kubeVersion: >=1.31.0-0 which is incompatible with Kubernetes v1.29.10
```

On a real cluster, `helm install` and `helm upgrade` run the same check against the version the API server reports, and fail before touching a single object.

---

## 6. Dependencies and Chart.lock

Each dependency entry needs a `name`, a `version` range and a `repository`. The repository can be an HTTPS chart repository, an `oci://` registry path or a local `file://` path. Optional fields add control:

- **condition:** a values path such as `redis.enabled`. When it is false, the subchart is skipped.
- **alias:** installs the same chart twice under different names, for example two Redis instances.
- **tags:** group several dependencies so one value can switch them all on or off.

Ranges decide how much can change without you noticing. `~1.4.0` means at least 1.4.0 and below 1.5.0. `20.3.x` means the same for 20.3. `^1.4.0` allows anything below 2.0.0. The `*` that hurt Vanya allows any version at all, including a new major.

```bash
helm repo add clinic https://charts.clinicapp.example/stable
helm dependency update ./clinic-api
```

*`helm dependency update` resolves each range, downloads the charts into charts/ and writes Chart.lock.*

```plaintext
"clinic" has been added to your repositories
Hang tight while we grab the latest from your chart repositories...
...Successfully got an update from the "clinic" chart repository
Update Complete. ⎈Happy Helming!⎈
Saving 2 charts
Downloading common-lib from repo https://charts.clinicapp.example/stable
Downloading redis from repo https://charts.clinicapp.example/stable
Deleting outdated charts
```

```yaml
dependencies:
- name: common-lib
  repository: https://charts.clinicapp.example/stable
  version: 1.4.2
- name: redis
  repository: https://charts.clinicapp.example/stable
  version: 20.3.1
digest: sha256:7c1e4f0b9a2d63e85f1c0a47b3d9e2f6a8c5b1d04e7f39a2c6b8d1e5f0a3c972
generated: "2026-11-30T10:15:42.118345+05:30"
```

*clinic-api/Chart.lock. Commit this file. It records the exact versions that were resolved.*

In CI, use `helm dependency build` instead. It installs exactly what Chart.lock says, so every pipeline run gets the same subcharts. Run `update` only when you mean to move to newer versions.

> **Note**
> 
> The diagram below shows the order in which Helm uses these fields during an install or upgrade.

![Order in which Helm uses Chart.yaml during an install, from top to bottom. A black node: helm install or upgrade reads Chart.yaml first. Then apiVersion and type are checked, v2 and not a library. Then the kubeVersion check against the cluster version, highlighted in yellow. Then subcharts are loaded from the charts folder, where dependency build placed the versions pinned in Chart.lock. Then templates are rendered with values like .Chart.Name and .Chart.AppVersion, highlighted in yellow. Finally a black node: the release is recorded, labelled clinic-api-1.6.0.](../images/openshift-chart-yaml/1796031131050-809680046.png)

*Most problems with a chart are caught in the first three steps, before any object is created.*

---

## 7. Vanya's Fix, Done Properly

After the postmortem, Vanya spent one afternoon on Chart.yaml and one more on the pipeline.

1. **Set a real version:** the chart jumped from `0.1.0` to `1.0.0`, and every later change bumps it.
2. **Separate the app:** `appVersion` now carries the image tag, stamped by the pipeline with `--app-version`.
3. **Pin dependencies:** `*` became `20.3.x` for Redis, and Chart.lock is committed.
4. **Use the lock in CI:** the pipeline runs `helm dependency build`, never `update`.
5. **Guard the cluster:** `kubeVersion: ">=1.29.0-0"` matches the OpenShift 4.16 production cluster.
6. **Block repeats:** a pipeline step fails the build if the chart version already exists in the repository.

> 💡 **What changed**
> 
> Two months later a template bug slipped into a release again. This time the release history showed clinic-api-1.9.0 in production, the diff against 1.8.2 was one file, and Vanya ran helm rollback in under four minutes. No guessing which 0.1.0 was which.

---

## 8. Common Myths

**✅ Pros**

- Reality: version and appVersion track different things and both should change on purpose.
- Reality: only apiVersion, name and version are required, but kubeVersion and pinned dependencies prevent outages.
- Reality: Chart.lock belongs in git so every build uses the same subcharts.
- Reality: a library chart is meant to be used as a dependency, never installed.

**❌ Cons**

- Myth: version and appVersion are the same, so set them both to the image tag.
- Myth: the optional fields are decoration for public charts only.
- Myth: Chart.lock is a generated file, so it should stay out of git.
- Myth: a library chart is broken because helm install refuses it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Never bumping version | Two different archives share one name and nobody knows which is live | Bump version on every chart change |
| Unquoted appVersion like 1.10 | YAML can read it as the number 1.1 | Always quote appVersion |
| Dependency version "*" | A new major version arrives without warning | Use ranges like ~1.4.0 and commit Chart.lock |
| Running dependency update in CI | Each build may resolve different subchart versions | Use helm dependency build in CI |
| kubeVersion without -0 | Some clusters with suffixed versions fail the check | Write ranges like >=1.29.0-0 |

---

## 10. Interview Questions on This Topic

Interviewers like Chart.yaml because the version question quickly shows who has run Helm in production.

| Question | What a strong answer includes |
|---|---|
| Which fields are required in Chart.yaml? | apiVersion, name and version |
| version versus appVersion? | Chart version in SemVer versus app version, often the image tag |
| What is a library chart? | type: library, helpers only, used as a dependency, not installable |
| What does Chart.lock do? | Records exact resolved dependency versions; dependency build uses it |
| How do you stop a chart installing on an old cluster? | kubeVersion range such as >=1.29.0-0, checked before install |

#### A weak answer and a strong one

> Chart.yaml has the chart name and version and some other details.

> Chart.yaml needs apiVersion, name and version. version is the chart's own SemVer and must change with every chart change, while appVersion is the app inside, usually the image tag. I pin dependency ranges, commit Chart.lock and use helm dependency build in CI. I also set kubeVersion with a -0 suffix. We once had two different 0.1.0 archives in our repo and a 25 minute outage, which is why our pipeline now refuses a repeated version.

The strong answer covers the required fields, the most common confusion, dependencies and a real lesson learned.

---

## 11. Try This Today

About 30 minutes, free, no cluster needed for most of it.

- **Create:** run `helm create demo-api` and open `demo-api/Chart.yaml`.
- **Edit:** set `version: 1.0.0`, a quoted `appVersion`, `kubeVersion: ">=1.29.0-0"`, a maintainer and an icon URL.
- **Test the guard:** change kubeVersion to `">=1.40.0-0"` and run `helm template demo ./demo-api --kube-version 1.31.0` to see the error.
- **Library chart:** run `helm create common-lib`, set `type: library`, delete the manifests, and try `helm install` on it in the Developer Sandbox for Red Hat OpenShift.
- **Package:** run `helm package ./demo-api --version 1.0.1 --app-version 2.0.0` and check the file name.

---

## 12. Key Takeaways

- Chart.yaml needs apiVersion, name and version; everything else is optional but useful.
- version is the chart's SemVer and changes with every chart change; appVersion is the app inside.
- type: library charts hold shared helpers and cannot be installed on their own.
- kubeVersion with a -0 suffix blocks installs on clusters that are too old.
- Pin dependency ranges, commit Chart.lock and use helm dependency build in CI.
- Next up is **values.yaml**, which covers default settings, overrides per environment and how Helm decides which value wins.
