# OperatorHub

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-operatorhub

Nakul worked on the platform team of a general insurance company in Pune. The company ran three OpenShift clusters, and the production one sat in a locked down network with no route to the internet, because the regulator and the security team both insisted on it. Twelve application teams deployed there. One Monday the claims team asked for a Kafka cluster, the analytics team asked for a PostgreSQL operator, and the DevOps lead wanted OpenShift Pipelines, all by Friday.

Nakul opened the web console on production, clicked on OperatorHub, and saw a spinner, then an empty page. In the test cluster, which had internet access, the same page showed more than 500 tiles, including community operators that nobody at the company was allowed to run in production. Two problems at once: production showed nothing, and test showed far too much. A quick look at the openshift-marketplace namespace showed four catalog pods stuck in ImagePullBackOff for 19 days. Nobody had noticed.

![Map of this topic. A black header node, OperatorHub, points to six parts: what it is, the cluster's operator shop. Browsing from the CLI, packagemanifests and channels. Default catalogs, who builds and supports them. Custom catalogs, mirrored and approved only. Under the hood, from CatalogSource to tile. Interview questions, what they really ask.](../images/openshift-operatorhub/1796023733591-573220441.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OperatorHub Actually Is

> 💡 **In one line**
> 
> OperatorHub is the catalog of operators built into every OpenShift 4 cluster, where administrators browse operators from Red Hat, partners and the community and install them through the Operator Lifecycle Manager with a few clicks or a few lines of YAML.

You already know from the last two topics that OLM installs and upgrades operators. OLM needs to know which operators exist, which versions are available and where their images live. OperatorHub is the part that answers those questions and shows the answers to humans. In the web console it sits under **Operators** then **OperatorHub** on most 4.x clusters. On the newest releases the same catalog is presented as the **Software Catalog** under the **Ecosystem** menu, but the objects underneath are the same.

OperatorHub is two things at once. It is a screen full of tiles, and it is a cluster wide configuration object of kind `OperatorHub` named `cluster`, which decides which catalogs feed that screen. Most engineers only ever see the first. Platform engineers spend most of their time on the second.

> **Note**
> 
> OperatorHub.io is a separate public website run by the community for upstream Kubernetes. The OperatorHub inside OpenShift can show community operators too, but it is not the same thing as that website.

---

## 2. The Default Catalogs and Who Supports Them

A fresh connected cluster comes with four catalogs, each a `CatalogSource` object in the `openshift-marketplace` namespace. The tile in the console shows a provider type badge so you can tell them apart.

| CatalogSource name | What it holds | Who supports it |
|---|---|---|
| redhat-operators | Operators packaged and shipped by Red Hat, such as Pipelines, GitOps, Logging | Red Hat, under your subscription |
| certified-operators | Operators from software vendors, tested and certified by Red Hat | The vendor, with Red Hat helping on the platform side |
| redhat-marketplace | Certified operators bought through Red Hat Marketplace | The vendor, billed through the marketplace |
| community-operators | Operators maintained by open source communities | Nobody contractually; community help only |

This table matters more than it looks. If a community operator breaks your production database at 3 AM, there is no support case to open. Many enterprises in India, especially in banking and insurance, allow only the first two catalogs in production and keep the community catalog for test clusters.

---

## 3. Under the Hood: From Catalog Image to Tile

Every catalog is really a container image called an **index image** or catalog image. It holds metadata for every operator package: names, channels, versions, descriptions, icons and the bundle images that contain the actual manifests.

![Flow from top to bottom: a catalog index image such as redhat-operator-index v4.20 is referenced by a CatalogSource in the openshift-marketplace namespace, highlighted in yellow. The CatalogSource starts a registry pod that serves gRPC on port 50051. The package server reads from it and exposes PackageManifests, highlighted in yellow. Those become OperatorHub tiles in the console and in oc get. At the bottom, in black, when someone clicks Install, OLM receives a Subscription.](../images/openshift-operatorhub/1796023734497-258014445.png)

*OperatorHub only displays what the catalog pods serve. If those pods are down, the page is empty.*

- **CatalogSource:** points at one index image and tells OLM how often to poll it for updates.
- **Registry pod:** one pod per CatalogSource, named after it, that runs the index image and answers gRPC queries on port 50051.
- **Package server:** part of OLM. It turns catalog content into read only `PackageManifest` objects that you can list with `oc`.
- **Marketplace operator:** runs in `openshift-marketplace` and creates or removes the default CatalogSources based on the `OperatorHub` config.

That explains Nakul's empty page. The four default CatalogSources pointed at `registry.redhat.io`, the production network could not reach it, the registry pods never started, and so there were no PackageManifests to show.

---

## 4. Browsing OperatorHub from the CLI

The console is fine for exploring, but the CLI tells you exactly what the cluster sees. The outputs below are from a connected OpenShift 4.20 cluster; names, ages and versions on your cluster will differ.

#### Which catalogs exist and are they healthy?

```bash
oc get catalogsources -n openshift-marketplace
oc get pods -n openshift-marketplace
```

*Each CatalogSource should have one Running registry pod with a matching name prefix.*

```plaintext
NAME                  DISPLAY               TYPE   PUBLISHER   AGE
certified-operators   Certified Operators   grpc   Red Hat     41d
community-operators   Community Operators   grpc   Red Hat     41d
redhat-marketplace    Red Hat Marketplace   grpc   Red Hat     41d
redhat-operators      Red Hat Operators     grpc   Red Hat     41d

NAME                                    READY   STATUS    RESTARTS   AGE
certified-operators-7xk2p               1/1     Running   0          6h12m
community-operators-q9d4m               1/1     Running   0          6h12m
marketplace-operator-6c9f8b7d54-lz2vw   1/1     Running   0          41d
redhat-marketplace-hm5tn                1/1     Running   0          6h12m
redhat-operators-r8bqw                  1/1     Running   0          6h12m
```

#### What can I install?

```bash
oc get packagemanifests -n openshift-marketplace | wc -l
oc get packagemanifests -n openshift-marketplace -l catalog=redhat-operators | grep -E 'pipelines|gitops'
```

*PackageManifests carry a `catalog` label, so you can filter by source.*

```plaintext
538
openshift-gitops-operator                          Red Hat Operators   41d
openshift-pipelines-operator-rh                    Red Hat Operators   41d
```

#### Which channels and versions does a package offer?

```bash
oc get packagemanifest openshift-pipelines-operator-rh -n openshift-marketplace \
  -o jsonpath='{.status.defaultChannel}{"\n"}{range .status.channels[*]}{.name}{"  "}{.currentCSV}{"\n"}{end}'
```

*The first line is the default channel. Each following line is a channel and the newest version in it.*

```plaintext
latest
latest  openshift-pipelines-operator-rh.v1.20.1
pipelines-1.19  openshift-pipelines-operator-rh.v1.19.3
pipelines-1.20  openshift-pipelines-operator-rh.v1.20.1
```

The tile in the console shows the same facts in a friendlier way: provider type, the default channel, the supported install modes, infrastructure features such as *Disconnected* or *FIPS Mode*, and a **capability level**.

| Capability level | What the operator can do |
|---|---|
| Basic Install | Installs the application and configures it |
| Seamless Upgrades | Upgrades the operator and the application safely |
| Full Lifecycle | Handles backup, restore and failure recovery |
| Deep Insights | Exposes metrics, alerts and logs about the application |
| Auto Pilot | Scales and tunes itself and fixes problems without help |

---

## 5. Controlling Which Catalogs Appear

The `OperatorHub` object named `cluster` is the switchboard. You can disable single default sources, or all of them at once.

```yaml
apiVersion: config.openshift.io/v1
kind: OperatorHub
metadata:
  name: cluster
spec:
  disableAllDefaultSources: false
  sources:
    - name: community-operators
      disabled: true
    - name: redhat-marketplace
      disabled: true
```

*Keep the Red Hat and certified catalogs, hide the community and marketplace ones.*

```bash
oc apply -f operatorhub.yaml
oc get catalogsources -n openshift-marketplace
```

*The marketplace operator removes the disabled CatalogSources and their pods within a minute or so.*

```plaintext
NAME                  DISPLAY               TYPE   PUBLISHER   AGE
certified-operators   Certified Operators   grpc   Red Hat     41d
redhat-operators      Red Hat Operators     grpc   Red Hat     41d
```

For a disconnected cluster the usual first step is the one line patch below. It turns off all four defaults so that their broken pods stop pulling from a registry they can never reach.

```bash
oc patch operatorhub cluster --type json \
  -p '[{"op": "add", "path": "/spec/disableAllDefaultSources", "value": true}]'
```

Disabling a catalog hides it from OperatorHub. It does not uninstall operators that were already installed from it, but those operators will stop receiving updates, because their Subscription can no longer find its source.

---

## 6. Custom Catalogs for Disconnected and Curated Clusters

A custom catalog is an index image you build or mirror yourself, served by your own CatalogSource. The standard tool is `oc-mirror`, which copies only the packages and channels you list into a registry inside your network, and prunes the index to match.

```yaml
apiVersion: mirror.openshift.io/v2alpha1
kind: ImageSetConfiguration
mirror:
  operators:
    - catalog: registry.redhat.io/redhat/redhat-operator-index:v4.20
      packages:
        - name: openshift-pipelines-operator-rh
          channels:
            - name: latest
        - name: openshift-gitops-operator
          channels:
            - name: latest
        - name: amq-streams
          channels:
            - name: stable
```

*imageset-config.yaml for oc-mirror v2: three approved packages from the Red Hat catalog.*

```bash
oc mirror -c imageset-config.yaml \
  --workspace file:///home/nakul/oc-mirror-ws \
  docker://mirror.corp.example.in:8443 --v2
```

*Run from a jump host that can reach both registry.redhat.io and the mirror registry. It also writes ready to apply CatalogSource and ImageDigestMirrorSet files under the workspace's cluster-resources folder.*

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: CatalogSource
metadata:
  name: approved-operators
  namespace: openshift-marketplace
spec:
  sourceType: grpc
  image: mirror.corp.example.in:8443/redhat/redhat-operator-index:v4.20
  displayName: Approved Operators
  publisher: Platform Team
  grpcPodConfig:
    securityContextConfig: restricted
  updateStrategy:
    registryPoll:
      interval: 30m
```

*A CatalogSource pointing at the mirrored index. registryPoll makes OLM pick up new versions you mirror later.*

![Two rows. First row: the Red Hat registry with the full index, then oc-mirror, highlighted in yellow, which copies approved packages only, then a mirror registry inside the network. Second row: a custom CatalogSource with the defaults disabled, highlighted in yellow, which feeds OperatorHub, shown in black, with 9 approved operators.](../images/openshift-operatorhub/1796023735525-439348891.png)

*A curated catalog: only what the platform team approved reaches the cluster.*

The mirror step also produces an `ImageDigestMirrorSet` so that nodes pull `registry.redhat.io` image references from the mirror instead. Without it the catalog appears, but installs fail later with image pull errors.

---

## 7. Nakul's Fix, Done Properly

Here is how Nakul cleaned up both clusters in two days instead of a frantic week.

1. **Confirm the cause:** `oc get pods -n openshift-marketplace` showed the four catalog pods in ImagePullBackOff on production.
2. **Agree the list:** security and the application leads approved 9 operators, all from the Red Hat and certified catalogs.
3. **Mirror:** an ImageSetConfiguration with those 9 packages, run with `oc mirror` from the jump host into the internal Quay registry.
4. **Switch off defaults:** `disableAllDefaultSources: true` on production, which removed the broken pods.
5. **Apply the generated files:** the CatalogSource and the ImageDigestMirrorSet from the cluster-resources folder.
6. **Verify:** the new registry pod was Running and `oc get packagemanifests -n openshift-marketplace` listed exactly 9 packages.
7. **Fix test too:** community and marketplace sources disabled so that test matched what production could actually run.

> 💡 **What changed**
> 
> OperatorHub stopped being a shop window that showed whatever Red Hat and the internet offered. It became a curated shelf that showed only what the company had approved and could actually pull. Teams could still self serve, but only from the right shelf.

By Thursday the claims team had Streams for Apache Kafka running, the DevOps lead had Pipelines, and the analytics team got a polite answer: the PostgreSQL operator they wanted came from the community catalog, so it went to security review first.

---

## 8. Common Myths

**✅ Pros**

- Reality: OperatorHub is a catalog view; OLM does the actual installing and upgrading.
- Reality: tiles come from CatalogSources, and you decide which ones exist.
- Reality: community operators carry no Red Hat support, even though they appear in the same console.
- Reality: disconnected clusters use OperatorHub fully, through mirrored custom catalogs.

**❌ Cons**

- Myth: OperatorHub installs operators by itself.
- Myth: OperatorHub always shows the same fixed list on every cluster.
- Myth: everything in OperatorHub is supported by Red Hat.
- Myth: air gapped clusters cannot use OperatorHub at all.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving default sources on a disconnected cluster | Catalog pods sit in ImagePullBackOff forever and the page is empty | Set disableAllDefaultSources and add a mirrored CatalogSource |
| Installing community operators in production | No support case to open when it breaks | Restrict production to Red Hat and certified catalogs |
| Mirroring the whole index | Hundreds of GB copied and a cluttered catalog | List only approved packages and channels in oc-mirror |
| Forgetting the ImageDigestMirrorSet | Catalog shows up but installs fail on image pulls | Apply every file oc-mirror generates |
| Editing default CatalogSources by hand | The marketplace operator puts them back | Change the OperatorHub cluster object instead |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is OperatorHub? | Catalog of operators in OpenShift, fed by CatalogSources, installs through OLM |
| Which default catalogs exist? | redhat-operators, certified-operators, redhat-marketplace, community-operators and their support levels |
| OperatorHub is empty. Where do you look? | Catalog pods in openshift-marketplace, CatalogSource status, registry reachability |
| How do you hide community operators? | Disable that source in the OperatorHub object named cluster |
| How does OperatorHub work without internet? | oc-mirror, mirror registry, custom CatalogSource, ImageDigestMirrorSet |

#### A weak answer and a strong one

> OperatorHub is like an app store in OpenShift where you can click and install operators.

> OperatorHub is the operator catalog in OpenShift. It shows PackageManifests that come from CatalogSources in openshift-marketplace, and installing creates a Subscription that OLM acts on. The OperatorHub object named cluster controls which default catalogs are enabled. On our disconnected production cluster I disabled all defaults and served nine approved operators from a catalog mirrored with oc-mirror.

The strong answer names the real objects, shows where the data comes from and ends with a production decision. An interviewer can push on any part of it and the candidate has more to say.

---

## 11. Try This Today

You can explore OperatorHub without paying anything.

- **Get a cluster:** install Red Hat OpenShift Local with a free Red Hat developer account and run `crc setup` then `crc start`. It needs a machine with about 16 GB of RAM.
- **Look at the plumbing:** log in as kubeadmin and run `oc get catalogsources,pods -n openshift-marketplace`.
- **Count and filter:** count PackageManifests, then filter with `-l catalog=redhat-operators` and compare the numbers.
- **Read a package:** use the jsonpath command from section 4 on `openshift-gitops-operator` and note its channels.
- **Change the shelf:** disable `community-operators` in the OperatorHub object, watch its pod disappear and its tiles vanish from the console, then turn it back on.

---

## 12. Key Takeaways

- OperatorHub is the catalog view in OpenShift; OLM does the installing behind it.
- Tiles come from PackageManifests, which come from CatalogSource registry pods in openshift-marketplace.
- The four default catalogs differ in who builds and who supports the operators.
- The OperatorHub object named cluster turns default sources on or off.
- Disconnected and regulated clusters use oc-mirror and a custom CatalogSource with only approved packages.
- Next up is **Operator installation**, which walks through installing an operator from this catalog with the console and with YAML, and checking that it really worked.
