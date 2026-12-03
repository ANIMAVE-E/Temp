# Developer Catalog

*OpenShift › Developer Experience*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-developer-catalog

Kartik was the only platform engineer at a retail company in Chennai whose 18 development teams shared one OpenShift cluster. Every week the same tickets arrived: which PostgreSQL should we use, how do I get a Node.js build, can you set up Redis for us. Kartik counted 62 such tickets in one month, and each one took a day or two to answer. The answer was usually sitting in the console's Developer Catalog, but developers either did not know it was there or did not trust what they found.

They had reasons not to trust it. The catalog showed about 140 items, including builder images for language versions that were out of support, old sample templates nobody used, and a community Redis chart the security team had never reviewed. In October one team built a new service on an old Node.js builder image, the image failed the security scan the night before release, and the launch slipped by three days. Kartik's manager asked for a fix that did not involve more tickets. Kartik decided to turn the catalog into the one place developers could pick approved building blocks themselves.

![Map of this topic. A black header node, Developer Catalog, points to a dashed box with six parts in two rows of three. Top row: what it is, self service for developers, in yellow; where items come from, six sources in the cluster; and clicking Create, what really gets made. Bottom row: curating it, categories and types, in yellow; adding your own, samples, templates and charts; and interview questions, what they really ask, in grey.](../images/openshift-developer-catalog/1796031297118-519964223.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Developer Catalog Is

> 💡 **In one line**
> 
> The Developer Catalog is the OpenShift web console's self service shop for developers, where builder images, templates, Helm charts, Operator backed services, devfiles and samples from the cluster appear as cards that a developer can create in their own project with a form.

The catalog itself stores nothing. Every card is generated live from objects that already exist in the cluster: image streams, templates, chart repositories, installed Operators and sample definitions. That is the key idea for anyone who runs a cluster. If you want to change what developers see, you change those objects or the console's catalog settings, not the catalog page.

For a developer, the value is speed without tickets. Pick PostgreSQL, fill in a database name, click Create, and the right objects appear in your project with permissions that match your role. For the platform team, the value is control: whatever you put in the catalog becomes the easy path, and the easy path is the one people take.

---

## 2. Where Catalog Items Come From

Each type of card in the catalog has its own source inside the cluster.

![Sources of catalog items, top to bottom, in three dashed rows of two. First row: builder image streams tagged builder, and templates from the openshift project and your own project. Second row: Helm repositories registered in the cluster, and installed Operators with their custom resources. Third row: the devfile registry with starter projects, and ConsoleSample objects with ready to run samples. The rows feed the Developer Catalog in yellow, which filters by type, category and access. The catalog leads to a black node: the developer clicks Create and objects appear in their project.](../images/openshift-developer-catalog/1796031298527-900429007.png)

*Six kinds of source, one catalog. Change the sources and the catalog changes with them.*

| Catalog type | Where it comes from | What Create makes |
|---|---|---|
| Builder Images | Image stream tags annotated with the builder tag, mostly in the openshift project | A Source to Image build plus Deployment, Service and optional Route |
| Templates | Template objects in the openshift project and in your current project | All objects listed in the template, after you fill its parameters |
| Helm Charts | HelmChartRepository and ProjectHelmChartRepository objects | A Helm release in your project |
| Operator Backed | Custom resource types owned by Operators installed through OLM | One custom resource, which the Operator turns into a running service |
| Devfiles | A devfile registry, by default the public one at registry.devfile.io | An application built from a starter project and its devfile |
| Samples | ConsoleSample objects and sample builder image apps | An app imported from a Git repository or a container image |

Some types appear only when their feature is installed. With OpenShift Serverless, for example, Event Sources and Event Sinks join the list. The catalog also respects access: an Operator installed only for another namespace does not show its services in your project.

---

## 3. Finding the Catalog in Today's Console

For years the catalog lived in the Developer perspective, reached from the +Add page. From OpenShift 4.19 the console starts in a single unified perspective and the Developer perspective is turned off by default. The catalog still exists; it is just reached from the main navigation instead, and menu labels have shifted between releases. If you cannot find it, look for a Catalog entry in the navigation of your console version.

If your teams prefer the old layout, an administrator can turn the Developer perspective back on in the console settings, or with the same `Console` object you will edit later in this lesson.

```yaml
spec:
  customization:
    perspectives:
      - id: dev
        visibility:
          state: Enabled
```

*A merge patch for the console operator configuration that makes the Developer perspective visible again.*

---

## 4. What Happens When You Click Create

A catalog card is a shortcut, not magic. Each type opens a different form and creates different objects.

![What Create does, from top to bottom. A developer picks an item and clicks Create. A yellow decision asks which item type it is. For Builder Image, the Import from Git form creates a BuildConfig, Deployment and Route. For Helm Chart, the values form creates a Helm release. For Operator Backed, the resource form creates one custom resource. All three lead to a running workload in the developer's project, shown in black.](../images/openshift-developer-catalog/1796031301391-848278132.png)

*Three common card types, three different forms, one result: something running in your project.*

The builder image path is a good example. When a developer picks the Node.js card and points it at a Git repository, the console creates roughly what this one command creates from a terminal.

```bash
oc new-app nodejs:22-ubi9~https://github.com/retailhub-example/cart-api.git --name=cart-api -n retailhub-cart
```

*Build the Git repository with the nodejs:22-ubi9 builder image from the openshift project, then deploy it as cart-api.*

```plaintext
--> Creating resources ...
    imagestream.image.openshift.io "cart-api" created
    buildconfig.build.openshift.io "cart-api" created
    deployment.apps "cart-api" created
    service "cart-api" created
--> Success
    Build scheduled, use 'oc logs -f buildconfig/cart-api' to track its progress.
    Run 'oc status' to view your app.
```

That output is trimmed from an OpenShift 4.x cluster; the full output also describes the builder image. The console form does the same work and can add a Route in the same step. Operator backed cards are different: they create one custom resource, such as a database cluster definition, and the Operator does the rest, including storage, users and backups if it supports them.

---

## 5. Seeing the Sources From the CLI

Before changing anything, Kartik listed what was feeding the catalog. These read only commands are safe to run on any cluster where you can read the `openshift` project.

```bash
oc get imagestream nodejs -n openshift -o jsonpath='{range .spec.tags[*]}{.name}{"  "}{.annotations.tags}{"\n"}{end}'
```

*List the tags of the Node.js image stream with their catalog tags. Only tags with builder in the list appear as Builder Images.*

```plaintext
20-ubi9  builder,nodejs
22-ubi9  builder,nodejs
latest  builder,nodejs
```

That output is from a 4.x cluster with the Samples Operator managed; the tags you see depend on your version. Next come templates and chart repositories.

```bash
oc get templates -n openshift --no-headers | wc -l
oc get helmchartrepositories
```

*Count the shared templates and list cluster wide Helm repositories.*

```plaintext
38
NAME                    AGE
openshift-helm-charts   410d
redis-community         97d
```

Thirty eight shared templates and an unreviewed Helm repository. That matched what developers had been complaining about.

---

## 6. Curating Types and Categories

The catalog's look is controlled by the cluster scoped `Console` object named `cluster` in the `operator.openshift.io` group. Two settings under `spec.customization.developerCatalog` matter most.

- **types:** which item types appear. Set `state: Enabled` with an `enabled` list to show only those types, or `state: Disabled` to hide the types you list or, with no list, the whole catalog.
- **categories:** the left hand menu. Each category has an `id`, a `label` and `tags`; items whose tags match appear under it. Your list replaces the default categories such as Languages, Databases, Middleware and CI/CD.

Kartik's retail teams never used devfiles, so the patch keeps five types and defines three categories, including one for platform approved items.

```yaml
spec:
  customization:
    developerCatalog:
      categories:
        - id: languages
          label: Languages
          tags:
            - nodejs
            - java
            - python
        - id: databases
          label: Databases
          tags:
            - database
          subcategories:
            - id: postgresql
              label: PostgreSQL
              tags:
                - postgresql
        - id: retailhub-approved
          label: RetailHub approved
          tags:
            - retailhub
      types:
        state: Enabled
        enabled:
          - BuilderImage
          - HelmChart
          - OperatorBackedService
          - Sample
          - Template
```

*catalog-patch.yaml*

```bash
oc patch console.operator.openshift.io cluster --type merge --patch-file catalog-patch.yaml
```

*Apply the patch. This needs cluster admin rights, and the console picks up the change within a minute or two.*

```plaintext
console.operator.openshift.io/cluster patched
```

> **Note**
> 
> Disabling a type only hides it from the catalog. The objects behind it still exist, and anyone with the right permissions can still use them from the CLI. Curation is about guiding people, not about security; use RBAC and admission policies for real restrictions.

---

## 7. Adding Your Own Items and Removing Old Ones

Hiding things is half the job. The other half is putting your approved building blocks where developers look. Kartik used three tools.

#### A ConsoleSample for the approved starter app

```yaml
apiVersion: console.openshift.io/v1
kind: ConsoleSample
metadata:
  name: retailhub-node-api
spec:
  title: RetailHub Node.js API starter
  abstract: Approved Node.js 22 API with health checks and logging
  description: |
    The starting point for every new RetailHub service.
    Includes readiness and liveness endpoints, JSON logs and a Dockerfile on UBI 9.
  provider: RetailHub Platform Team
  tags:
    - retailhub
    - nodejs
  source:
    type: GitImport
    gitImport:
      repository:
        url: https://github.com/retailhub-example/node-api-starter
        revision: main
      service:
        targetPort: 8080
```

*retailhub-sample.yaml: a cluster scoped sample. The retailhub tag places it under the RetailHub approved category.*

#### Templates and charts with the right tags

Kartik put the company's approved templates in the `openshift` project with `tags: retailhub,database` in their annotations, and replaced the community Redis repository with the platform team's own `HelmChartRepository`. Tags on templates and image streams decide which category a card lands in.

#### Pruning Red Hat samples you do not use

The Cluster Samples Operator owns the sample image streams and templates in the `openshift` project. Deleting them by hand does not last, because the operator recreates them. Instead, list the ones to skip in its configuration.

```yaml
spec:
  skippedImagestreams:
    - perl
    - ruby
  skippedTemplates:
    - cakephp-mysql-example
    - dancer-mysql-example
```

*samples-config.yaml: applied with oc patch configs.samples.operator.openshift.io cluster --type merge --patch-file samples-config.yaml*

---

## 8. Kartik's Catalog, Done Properly

1. **Audit:** list image streams, templates, chart repositories and installed Operators that feed the catalog.
2. **Agree the approved list:** one meeting with the security team and two senior developers, 23 items in total.
3. **Trim types and set categories:** the `catalog-patch.yaml` above, applied once.
4. **Add the approved items:** a ConsoleSample per starter app, tagged templates, the internal Helm repository and the PostgreSQL Operator.
5. **Remove the rest:** skip unused samples in the Samples Operator config and delete the community Helm repository.
6. **Tell people:** a two minute screen recording in the developer channel showing where the catalog is and what RetailHub approved means.

> 💡 **What changed for Kartik**
> 
> The catalog went from about 140 cards to 23 that the security team had already approved. In the next month, setup tickets fell from 62 to 9, and every new service started from the approved Node.js starter instead of whatever builder image happened to be first in the list.

---

## 9. Myths and Beginner Mistakes

#### Myth vs Reality

**✅ Pros**

- Reality: every card is generated from objects in the cluster, so platform teams fully control it.
- Reality: the catalog still exists after the 4.19 perspective change; only the navigation moved.
- Reality: a curated catalog with 20 trusted items beats a long list nobody trusts.
- Reality: catalog forms create normal objects that you can inspect and manage with oc.

**❌ Cons**

- Myth: the catalog is a fixed Red Hat list that cannot be changed.
- Myth: the Developer Catalog was removed when the Developer perspective was turned off by default.
- Myth: more catalog items always means a better developer experience.
- Myth: things created from the catalog are hidden or special objects.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting sample image streams by hand | The Samples Operator puts them back | Use skippedImagestreams and skippedTemplates |
| Treating hidden types as blocked | Developers can still use them from the CLI | Use RBAC and policies for real restrictions |
| Setting categories with tags no item has | Categories show up empty | Tag your templates, image streams and samples to match |
| Leaving unreviewed Helm repositories enabled | Unvetted charts look as official as approved ones | Disable or delete them and register your own |
| Never telling developers what changed | People keep raising the same tickets | Announce the approved category with a short demo |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the Developer Catalog? | Console self service built live from cluster objects, with types like builder images, templates, Helm charts, Operator backed services |
| Where do Builder Images come from? | Image stream tags with the builder tag, mostly from the Samples Operator in the openshift project |
| How do you hide a catalog type? | spec.customization.developerCatalog.types on the console operator config |
| How do you add your own items? | ConsoleSample, templates in the openshift project, Helm repositories, Operators, all tagged for categories |
| Does hiding an item secure it? | No, it only changes the console; RBAC and policies enforce access |

#### A weak answer and a strong one

> The Developer Catalog is where developers can deploy apps from the OpenShift console.

> The Developer Catalog is the console's self service view, generated from cluster objects: builder image streams, templates, Helm chart repositories, Operator owned resources, devfiles and ConsoleSamples. Platform teams curate it through the console operator config, which sets types and categories, and through the Samples Operator. I trimmed one from 140 cards to 23 approved items and setup tickets dropped from 62 to 9 a month. Hiding items is not security, so we still rely on RBAC.

The strong answer explains where the cards come from, how to control them and what curation achieved, and shows the candidate knows its limits.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local if you want admin rights for the curation steps.

- **Explore:** open the catalog, filter by each type in turn, and note the source of three cards using the table in section 2.
- **Create from a builder image:** deploy a sample Git repository with the Node.js or Python builder, then run `oc get buildconfig,deployment,route` to see what the form made.
- **Read the sources:** run the image stream and template commands from section 5 and match them to cards.
- **Curate:** on OpenShift Local, apply a `types` patch that hides Devfiles and confirm the filter disappears, then remove the patch.

---

## 12. Key Takeaways

- The Developer Catalog is generated live from cluster objects; it stores nothing of its own.
- Builder images, templates, Helm charts, Operator backed services, devfiles and samples each have their own source.
- From OpenShift 4.19 the Developer perspective is off by default, but the catalog is still there.
- Curate with spec.customization.developerCatalog on the console operator config and with the Samples Operator.
- Curation guides developers; RBAC and policies are what actually restrict them.
- Next up is **Helm charts**, which looks closely at how chart repositories feed the catalog and how releases are installed, upgraded and rolled back on OpenShift.
