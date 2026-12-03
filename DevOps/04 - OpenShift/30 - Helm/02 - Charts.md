# Charts

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-charts

Harsh ran the platform team at a grocery delivery company in Chennai. The checkout service used a popular community Redis chart for its cart cache. Nobody had pinned a chart version. The install command in the runbook simply said `helm upgrade --install cart-cache community/redis`, which always pulled whatever was newest.

On a Saturday evening, with about 12,000 people building carts, a routine pipeline run picked up a new major version of that chart. Two value names had changed, the old settings were silently ignored, and the upgrade tried to change an immutable StatefulSet selector. The release went into a failed state, the cache was unavailable for 35 minutes and the business team later estimated around ₹6 lakh in abandoned orders. In the review someone asked a simple question: "Which chart version were we running before?" Nobody could answer without digging through Secrets.

The tools were fine. The team simply did not understand what a chart is, how its versions work, or why you never install one you have not looked inside.

![Map of this topic. A black header node reads Charts and points to six parts in a dashed box. Top row: What a chart is, a versioned package, in yellow; Chart vs app version, SemVer that means something; and Where charts come from, repos, OCI, catalog. Bottom row: Inspect before install, show, template, lint, in yellow; Package and publish, tgz and OCI registries; and Interview questions, what they really ask, in grey.](../images/openshift-charts/1796031097586-511501010.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Chart Really Is

> 💡 **In one line**
> 
> A Helm chart is a versioned package of templated Kubernetes manifests, default values and metadata, shipped as a folder or a .tgz archive, that Helm can render and install as a release on any Kubernetes or OpenShift cluster.

A chart is to a Kubernetes app what a `.deb` or `.rpm` file is to a Linux program. It has a name, a version, a description and, optionally, dependencies on other charts. Inside it are templates that become Deployments, Services, Routes and ConfigMaps once values are filled in.

Three things make a chart useful beyond a folder of YAML:

- **It is versioned:** every published chart carries a SemVer version, so you can say exactly what is running and go back to it.
- **It is configurable:** one chart serves dev, staging and prod through values, without copying files.
- **It is shareable:** charts live in repositories and OCI registries where other teams and pipelines can pull a specific version.

> If you cannot say which chart version is in prod, you are not really using Helm. You are using a fancy kubectl apply.

---

## 2. Chart Version Versus App Version

Every chart's `Chart.yaml` holds two different versions. Mixing them up causes a lot of confusion. The next topics cover Chart.yaml in depth; here is just enough to understand versions.

```yaml
apiVersion: v2
name: checkout-api
description: Checkout API for Storeline stores
type: application
version: 1.3.0
appVersion: "4.2.0"
dependencies:
  - name: platform-common
    version: "~0.6.0"
    repository: oci://quay.io/storeline/charts
```

*Chart.yaml for Harsh's own checkout chart.*

| Field | What it versions | Who bumps it | Example |
|---|---|---|---|
| version | The chart itself: templates, values, defaults | Whoever changes the chart | 1.3.0 |
| appVersion | The application the chart deploys, for information | Whoever ships a new app release | 4.2.0 |
| dependencies[].version | Allowed versions of a subchart, as a range | Chart maintainers | ~0.6.0 means 0.6.x |

The chart `version` must follow Semantic Versioning, and Helm uses it to find and pin packages. `appVersion` is free text that shows up in `helm list`. A new image of the same app usually bumps both; a fix to a template bumps only the chart version.

![Deciding a chart version bump. A black node asks: what changed in the chart? Below it, three options side by side in a dashed box: value renamed, bump MAJOR to 2.0.0, in yellow; new option, bump MINOR to 1.4.0; bug fix, bump PATCH to 1.3.1. All lead to a black node: package, push, pin, and never reuse a version.](../images/openshift-charts/1796031099951-214459495.png)

*Chart SemVer only helps if maintainers bump it honestly. A renamed value is a breaking change.*

That is exactly what bit Harsh. The Redis chart's major version jump was an honest signal that values had changed. The team just never read it, because they never pinned or compared versions.

---

## 3. Application Charts, Library Charts and Dependencies

- **Application chart:** the default `type: application`. It renders real objects and can be installed as a release.
- **Library chart:** `type: library`. It only holds reusable named templates, such as a standard label block or a common Deployment shape. It renders nothing on its own and cannot be installed.
- **Dependency or subchart:** a chart listed under `dependencies`. Helm downloads it into the parent chart's `charts/` folder and renders it together with the parent.

Harsh's team built a small library chart called `platform-common` so every service gets the same labels, probes and OpenShift friendly security context. Trying to install it directly gives a clear error.

```plaintext
Error: INSTALLATION FAILED: library charts are not installable
```

---

## 4. Where Charts Come From

| Source | How you use it | Good for |
|---|---|---|
| Local folder | helm install name ./checkout-api | Developing and testing your own chart |
| Packaged .tgz | helm install name checkout-api-1.3.0.tgz | Air gapped clusters, passing a fixed artifact |
| HTTP chart repository | helm repo add, then repo/chart with --version | Classic repos served with an index.yaml |
| OCI registry | oci://quay.io/org/charts/name with --version | Storing charts next to images, same auth and scanning |
| OpenShift Developer Catalog | Install from the console, backed by chart repositories | Red Hat Helm chart repository and your own repos |

For an HTTP repository, you add it once, refresh the index and search. The `--versions` flag lists every published version instead of only the newest.

```bash
helm repo add storeline https://charts.storeline.internal/stable
helm repo update
helm search repo storeline/checkout-api --versions
```

On a laptop with the Helm 3 CLI the output looks like this; the repository and versions are the team's own.

```plaintext
"storeline" has been added to your repositories
Hang tight while we grab the latest from your chart repositories...
...Successfully got an update from the "storeline" chart repository
Update Complete. Happy Helming!
NAME                     CHART VERSION  APP VERSION  DESCRIPTION
storeline/checkout-api   1.3.0          4.2.0        Checkout API for Storeline stores
storeline/checkout-api   1.2.1          4.1.3        Checkout API for Storeline stores
storeline/checkout-api   1.2.0          4.1.0        Checkout API for Storeline stores
```

OCI registries need no `helm repo add`. You point at the full `oci://` reference and always pass `--version`. Quay, Harbor, Amazon ECR, Azure Container Registry and Artifact Registry on Google Cloud all store Helm charts as OCI artifacts. On OpenShift, the Red Hat Helm chart repository at `https://charts.openshift.io/` is available in the Developer Catalog by default and holds charts certified to run on OpenShift.

---

## 5. Inspect a Chart Before You Trust It

A chart can create any object your account is allowed to create: Roles, Secrets, CronJobs, even cluster scoped resources if you have the rights. Reading it first is not paranoia, it is the job.

```bash
helm show chart storeline/checkout-api --version 1.3.0
helm show values storeline/checkout-api --version 1.3.0 > values-1.3.0.yaml
helm template checkout storeline/checkout-api --version 1.3.0 -f values-prod.yaml | kubeconform -strict -summary
```

*Read the metadata, save the default values to a file, and validate everything the chart would render.*

Run against the team's repository, the metadata and validation output look like this; the resource count depends on the chart.

```plaintext
apiVersion: v2
appVersion: 4.2.0
dependencies:
- name: platform-common
  repository: oci://quay.io/storeline/charts
  version: ~0.6.0
description: Checkout API for Storeline stores
name: checkout-api
type: application
version: 1.3.0
Summary: 6 resources found parsing stdin - Valid: 6, Invalid: 0, Errors: 0, Skipped: 0
```

1. **Read Chart.yaml** with `helm show chart`: version, appVersion, type and dependencies.
2. **Diff the values**: save `helm show values` for the old and new versions and compare them to spot renamed keys.
3. **Render with your values** using `helm template` and read every kind it creates.
4. **Validate** the output with `kubeconform` or `oc apply --dry-run=server -f -`.
5. **Check security settings**: runAsUser, privileged flags and hostPath volumes that will fail the restricted-v2 SCC.

> **Note**
> 
> Comparing the saved values files of two chart versions with a plain `diff` would have shown Harsh's team the two renamed Redis settings in about ten seconds.

---

## 6. Packaging and Publishing Your Own Chart

![Chart release pipeline in two rows. Top row: chart folder in Git, reviewed; helm lint, catches mistakes early; helm package in yellow, producing checkout-api-1.3.0.tgz. That leads down to the second row: helm push in yellow, to an OCI registry on Quay; staging install with --version 1.3.0; and a black node, prod install with the same pinned version.](../images/openshift-charts/1796031098879-88802247.png)

*The same .tgz, with the same version, moves from staging to prod.*

```bash
helm dependency update ./checkout-api
helm lint ./checkout-api
helm package ./checkout-api
helm registry login quay.io -u storeline+ci
helm push checkout-api-1.3.0.tgz oci://quay.io/storeline/charts
```

*Fetch dependencies, lint, package and push the chart to an OCI repository on Quay.*

In the team's CI job the combined output looks like this; digests and paths will differ.

```plaintext
Saving 1 charts
Downloading platform-common from repo oci://quay.io/storeline/charts
Pulled: quay.io/storeline/charts/platform-common:0.6.2
Digest: sha256:4f1c9a2be07d6b5e3a8f0c1d2e7b9a6c5d4e3f2a1b0c9d8e7f6a5b4c3d2e1f0a
Deleting outdated charts
==> Linting ./checkout-api
[INFO] Chart.yaml: icon is recommended

1 chart(s) linted, 0 chart(s) failed
Successfully packaged chart and saved it to: /home/harsh/charts/checkout-api-1.3.0.tgz
Password:
Login Succeeded
Pushed: quay.io/storeline/charts/checkout-api:1.3.0
Digest: sha256:9b2e7c4a1d0f3e6b8a5c2d9e0f1a4b7c3d6e9f2a5b8c1d4e7f0a3b6c9d2e5f8a
```

Installing a pinned version from the registry is then a single line. `upgrade --install` creates the release if it does not exist and upgrades it if it does, which suits pipelines.

```bash
helm upgrade --install checkout oci://quay.io/storeline/charts/checkout-api --version 1.3.0 -n shop-prod -f values-prod.yaml
```

> 💡 **How Harsh closed the incident**
> 
> The team mirrored the Redis chart into their own Quay organisation, pinned every install with --version, and added a CI step that diffs helm show values between the current and proposed chart versions. Two months later the next major Redis chart upgrade went to staging first, the diff showed the renamed keys, the values file was fixed, and prod was upgraded on a Tuesday morning with no cart errors at all.

---

## 7. Common Myths

**✅ Pros**

- Reality: a chart is just templates and values you can read with helm show and helm template.
- Reality: the chart version and the app version are separate and change for different reasons.
- Reality: OCI registries like Quay store charts natively, next to your images.
- Reality: published chart versions should be immutable; fix forward with a new version.

**❌ Cons**

- Myth: a chart from a well known publisher is safe to install without reading it.
- Myth: the chart version is the same as the version of the app inside it.
- Myth: you need a separate chart server like ChartMuseum to share charts.
- Myth: it is fine to overwrite 1.3.0 with a quick fix under the same number.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing without --version | A new major version arrives without warning | Pin every install and upgrade with --version |
| Republishing the same version | Two clusters run different code under one number | Bump the version for every change |
| Only bumping appVersion | Template changes hide behind an unchanged chart version | Bump version whenever the chart changes |
| Skipping helm show values on upgrade | Renamed keys are silently ignored | Diff values between old and new versions |
| Installing a library chart | Helm refuses with an error | Use it as a dependency of an application chart |
| Pulling straight from public repos in prod | Outages when the upstream repo changes or disappears | Mirror charts into your own registry |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Helm chart? | Versioned package of templates, values and metadata, installed as releases |
| version vs appVersion? | Chart SemVer used for pinning; appVersion is informational for the deployed app |
| What is a library chart? | type: library, shared named templates, not installable, used as a dependency |
| Where can charts be stored? | HTTP repos with index.yaml, OCI registries, local folders and .tgz files |
| How do you upgrade a third party chart safely? | Pin versions, diff values, render and validate, try in staging, mirror the chart |

#### A weak answer and a strong one

> A chart is a bunch of YAML templates that Helm installs.

> A chart is a versioned package: templates, default values and a Chart.yaml with a SemVer version and an appVersion. We publish ours as OCI artifacts to Quay, pin every install with --version, and before a third party major upgrade we diff helm show values between versions. That habit caught two renamed Redis settings that had caused a 35 minute cart outage the year before.

The strong answer shows the candidate knows how charts are versioned, stored and upgraded in practice, not only what they contain.

---

## 10. Try This Today

This takes about 30 minutes and needs only the Helm CLI and a free Quay.io account. Installing is optional and works in the free Red Hat Developer Sandbox.

- **Create:** run `helm create hello-chart` and set `version: 0.1.0` and `appVersion: "1.0.0"` in Chart.yaml.
- **Check:** run `helm lint ./hello-chart` and `helm template demo ./hello-chart` and read the output.
- **Package and push:** run `helm package ./hello-chart`, `helm registry login quay.io` and `helm push hello-chart-0.1.0.tgz oci://quay.io/YOUR_USER`.
- **Bump and compare:** change a value name, bump to 0.2.0, push again, then compare `helm show values` for both versions.

---

## 11. Key Takeaways

- A chart is a versioned, configurable, shareable package of Kubernetes manifests.
- The chart version follows SemVer and is what you pin; appVersion describes the app inside.
- Library charts share templates and cannot be installed; dependencies are pulled into charts/.
- Charts come from local folders, .tgz files, HTTP repositories and OCI registries such as Quay.
- Always inspect, diff values, render and validate a chart before installing or upgrading it.
- Next up is **Chart structure**, which opens a chart folder file by file so you know exactly what lives where.
