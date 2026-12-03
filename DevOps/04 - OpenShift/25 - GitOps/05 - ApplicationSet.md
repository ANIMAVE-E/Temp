# ApplicationSet

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-applicationset

Saanvi was a platform engineer at a payroll software company in Bengaluru. Its product paid salaries for about 900 client companies, and it ran 14 microservices on OpenShift across a non production cluster and a production cluster in Mumbai. Each service had its own Argo CD Application per environment, so the GitOps repository held 42 nearly identical Application files. Every new service meant copying three files and changing a few names by hand.

In October, someone copied the staging file for `leave-service` to make the production one and forgot to change the path. Production ran the staging overlay for two days, with a half built feature switched on, and employees of 60 client companies saw a leave policy screen that did not work. A week later the company decided to add a disaster recovery cluster in Hyderabad, which meant 14 more files. Saanvi did the sum: every new cluster or service multiplied the copying and the chances of another wrong path.

![Map of this topic. A black header node, ApplicationSet, points to a dashed box with six parts in two rows. Top row: One template, many Applications; Generators, list, git and cluster; Git and cluster, folders and labels. Bottom row: Matrix generator, services times clusters; Safety settings, deletion and sync policy; Interview questions, what they really ask.](../images/openshift-applicationset/1796032335368-10793800.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an ApplicationSet Is

> 💡 **In one line**
> 
> An ApplicationSet is an Argo CD custom resource that uses generators to produce a list of parameters and a template to turn each set of parameters into an Application, so one file can create and maintain dozens of Applications.

The ApplicationSet controller ships with Argo CD and runs by default in Red Hat OpenShift GitOps, next to the application controller in the `openshift-gitops` namespace. You do not deploy anything extra. You write an `ApplicationSet` in the `argoproj.io/v1alpha1` API group, and the controller keeps its generated Applications matching the generators.

The Applications it creates are ordinary Applications. They show up in the console, sync, report health and keep history exactly like the ones from the previous lesson. The difference is ownership: if you edit a generated Application by hand, the controller puts it back to what the template says.

---

## 2. How an ApplicationSet Works

![Flow from top to bottom. A yellow node, generators, produce parameter sets. They feed the template, which fills in name, path and server. The template produces a black node, Applications, which are created, updated or deleted. Argo CD then syncs each one like a normal Application.](../images/openshift-applicationset/1796032336189-627079827.png)

*Generators decide how many Applications exist. The template decides what each one looks like.*

The simplest generator is **list**, where you write the parameter sets yourself. This one creates three Applications for one service:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: leave-service
  namespace: openshift-gitops
spec:
  goTemplate: true
  goTemplateOptions:
    - missingkey=error
  generators:
    - list:
        elements:
          - env: dev
            ns: payroll-dev
          - env: staging
            ns: payroll-staging
          - env: prod
            ns: payroll-prod
  template:
    metadata:
      name: leave-service-{{.env}}
    spec:
      project: payroll
      source:
        repoURL: https://github.com/paysetu/platform-gitops.git
        targetRevision: main
        path: apps/leave-service/overlays/{{.env}}
      destination:
        server: https://kubernetes.default.svc
        namespace: '{{.ns}}'
```

*goTemplate turns on Go templates. missingkey=error makes a typo in a parameter name fail loudly instead of producing an empty path.*

Each element becomes one set of parameters, and the template is rendered once per set. Here that gives `leave-service-dev`, `leave-service-staging` and `leave-service-prod`, all in `openshift-gitops`, each pointing at its own overlay and namespace. Change one line in the template, such as the repository URL, and all three Applications update together.

The path is now built from `{{.env}}`. Nobody can copy a staging path into a production file by mistake, because there is no production file to copy into.

---

## 3. The Generators You Will Actually Use

| Generator | Where parameters come from | Typical use |
|---|---|---|
| List | Elements written in the ApplicationSet | A few fixed environments |
| Git directories | Folders that match a path pattern in a repo | One Application per service folder |
| Git files | Fields inside JSON or YAML files in a repo | Per cluster config files |
| Cluster | Clusters registered in Argo CD, filtered by labels | Deploy to every prod cluster |
| Matrix | Every combination of two child generators | Every service on every cluster |
| Merge | Child generators merged on a shared key | Defaults plus per cluster overrides |
| Pull Request | Open pull requests on GitHub, GitLab and others | Preview environments per PR |
| SCM Provider | Repositories in an organisation or group | One Application per repo |

---

## 4. Git and Cluster Generators

#### Git directories

Instead of listing services, let the repository list them. Each folder under `apps/` becomes one set of parameters, with `.path.path` holding the full path and `.path.basename` the folder name.

```yaml
generators:
  - git:
      repoURL: https://github.com/paysetu/platform-gitops.git
      revision: main
      directories:
        - path: apps/*
        - path: apps/legacy-*
          exclude: true
```

*Every folder directly under apps becomes a service, except those starting with legacy-.*

#### Cluster

The cluster generator reads the clusters Argo CD knows about. Each registered cluster is a Secret in `openshift-gitops` labelled `argocd.argoproj.io/secret-type: cluster`, and you can add your own labels when registering it:

```bash
argocd cluster add prod-hyderabad-admin --name prod-hyderabad --label env=prod
```

*Registers the cluster from your kubeconfig context and labels its Secret with env=prod.*

```yaml
generators:
  - clusters:
      selector:
        matchLabels:
          env: prod
```

*Produces one parameter set per matching cluster, with .name, .server and .metadata.labels available in the template.*

> **Note**
> 
> The local cluster, `https://kubernetes.default.svc`, has no cluster Secret by default, so a label selector will not match it. If you want the cluster Argo CD runs on to be selected by labels, create a Secret for it with those labels.

---

## 5. Matrix: Every Service on Every Cluster

Saanvi's real need was 14 services on every production cluster, today Mumbai and soon Hyderabad. A matrix generator combines a Git directories generator with a cluster generator and produces one parameter set for every pair.

![Flow from top to bottom. Two white nodes, Git directories with 14 folders under apps, and the cluster generator selecting clusters labelled env=prod, both feed a yellow node, the matrix generator, which combines every pair. That gives 14 times 2 parameter sets, one per service and cluster, which end in a black node, 28 Applications, one per service per cluster.](../images/openshift-applicationset/1796032336884-303223483.png)

*Add a folder and every cluster gets the service. Label a cluster and it gets every service.*

```yaml
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: payroll-prod
  namespace: openshift-gitops
spec:
  goTemplate: true
  goTemplateOptions:
    - missingkey=error
  generators:
    - matrix:
        generators:
          - git:
              repoURL: https://github.com/paysetu/platform-gitops.git
              revision: main
              directories:
                - path: apps/*
          - clusters:
              selector:
                matchLabels:
                  env: prod
  syncPolicy:
    applicationsSync: create-update
    preserveResourcesOnDeletion: true
  template:
    metadata:
      name: '{{.path.basename}}-{{.name}}'
    spec:
      project: payroll
      source:
        repoURL: https://github.com/paysetu/platform-gitops.git
        targetRevision: main
        path: '{{.path.path}}/overlays/prod'
      destination:
        server: '{{.server}}'
        namespace: payroll-prod
      syncPolicy:
        automated:
          prune: true
          selfHeal: true
```

*payroll-prod.yaml. The project is fixed in the template, never built from a parameter.*

After applying it, check that the controller generated parameters without errors, then list what it created. The output below is from a two cluster setup like Saanvi's, trimmed to the first rows; your names will differ.

```bash
oc apply -f payroll-prod.yaml
oc get applicationset payroll-prod -n openshift-gitops -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
oc get applications.argoproj.io -n openshift-gitops | head -5
```

```plaintext
applicationset.argoproj.io/payroll-prod created
ErrorOccurred=False
ParametersGenerated=True
ResourcesUpToDate=True
NAME                            SYNC STATUS   HEALTH STATUS
attendance-api-prod-hyderabad   Synced        Healthy
attendance-api-prod-mumbai      Synced        Healthy
leave-service-prod-hyderabad    Synced        Progressing
leave-service-prod-mumbai       Synced        Healthy
```

---

## 6. Safety Settings That Matter

One file controlling 28 Applications is powerful in both directions. A bad edit can also remove 28 Applications at once.

- **Deleting the ApplicationSet:** deletes every Application it generated, and their finalizers then delete the deployed objects. Treat it like deleting a namespace.
- **preserveResourcesOnDeletion: true:** keeps the deployed objects running if the generated Applications are deleted, for example when the ApplicationSet is removed by mistake.
- **applicationsSync: create-update:** lets the controller create and update Applications but never delete them. A folder renamed by accident then leaves an orphan instead of an outage. The default policy, `sync`, allows deletes.
- **missingkey=error:** fails generation when the template uses a parameter that does not exist, instead of rendering an empty string.
- **Fixed project:** never template `project` from a parameter, especially with Pull Request or SCM generators, or a repository could choose its own permissions.

---

## 7. Saanvi's Rollout, Replayed Properly

1. **Normalise the repo:** every service folder got the same `overlays/dev`, `overlays/staging` and `overlays/prod` layout, checked with `kustomize build` in CI.
2. **Label the clusters:** the Mumbai cluster Secret got `env=prod`, and the non production cluster got `env=nonprod`.
3. **Adopt, do not recreate:** the template produced the same names as the existing production Applications, so the ApplicationSet took them over without touching running pods. A second ApplicationSet, `payroll-nonprod`, did the same for dev and staging on the cluster labelled `env=nonprod`.
4. **Delete 42 files:** the old Application YAML was removed from Git in one reviewed pull request.
5. **Add Hyderabad:** `argocd cluster add` with `--label env=prod` created 14 new Applications within a few minutes, all Healthy after the first sync.

The DR cluster that would have needed 14 hand edited files needed one command. The next new service, `expense-api`, needed only its folder. Wrong production paths stopped being possible.

> 💡 **What changed**
> 
> Saanvi stopped writing Applications and started writing the rule that produces them. The repository layout and the cluster labels became the inputs, and Argo CD did the multiplication without typos.

---

## 8. Common Myths

**✅ Pros**

- Reality: generated Applications are ordinary Applications that sync and report health.
- Reality: deleting the ApplicationSet can cascade all the way to running pods.
- Reality: a list generator with two elements is a fine start; complex generators can wait.
- Reality: hand edits to generated Applications are overwritten, so change the template.

**❌ Cons**

- Myth: ApplicationSet is a different kind of deployment with its own sync engine.
- Myth: deleting an ApplicationSet only removes a template.
- Myth: ApplicationSets are only worth it with hundreds of clusters.
- Myth: you can fix one generated Application with oc edit.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting goTemplate: true | Go style {{.env}} is not replaced | Set goTemplate and missingkey=error |
| Duplicate generated names | Generation fails for the whole set | Include service and cluster in the name |
| Expecting the local cluster to match labels | No Applications for that cluster | Create a labelled cluster Secret |
| Default sync policy on a shared repo | A renamed folder deletes Applications | Use applicationsSync: create-update |
| Templating project from a PR | A pull request picks its own permissions | Keep project fixed |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an ApplicationSet? | Generators plus a template that produce and own Applications |
| Name some generators. | List, Git, Cluster, Matrix, Merge, Pull Request, SCM Provider |
| How do you deploy to every prod cluster? | Cluster generator with a label selector on cluster Secrets |
| What happens when you delete one? | Generated Applications go, and finalizers can delete resources |
| How do you make it safer? | create-update policy, preserveResourcesOnDeletion, missingkey=error |

#### A weak answer and a strong one

> ApplicationSet is used when you have many applications in Argo CD.

> An ApplicationSet has generators that produce parameter sets and a template that turns each set into an Application, which the controller then owns. We used a matrix of Git directories and a cluster generator on env=prod, so adding a DR cluster was one labelled cluster add. We set applicationsSync to create-update and preserveResourcesOnDeletion so a mistake could not wipe production.

The strong answer explains the mechanism, gives a real generator choice and shows awareness of the blast radius. Interviewers for platform roles often follow up with a scenario: a developer renamed a folder and production Applications vanished. Being able to say which policy would have prevented it, and how you would recover by reverting the rename in Git, is what separates someone who has run ApplicationSets from someone who has only read about them.

---

## 11. Try This Today

This works on a free kind cluster with upstream Argo CD, which includes the ApplicationSet controller, in about 30 minutes.

- **Prepare:** fork `argoproj/argocd-example-apps` and note folders such as `guestbook` and `helm-guestbook`.
- **List generator:** write an ApplicationSet with two elements that deploy guestbook into namespaces `gb-dev` and `gb-stage`, adding `CreateNamespace=true` for the lab.
- **Git generator:** switch to a Git directories generator over two folders and watch one Application per folder appear.
- **Break it:** rename a parameter in the template with missingkey=error set, and read the ErrorOccurred condition.
- **Clean up:** delete the ApplicationSet and watch every generated Application disappear with it.

---

## 12. Key Takeaways

- An ApplicationSet uses generators for parameters and a template to produce Applications it owns.
- List, Git directories and Cluster generators cover most needs; Matrix combines two of them.
- Cluster labels and repository folders become the inputs, so new clusters and services need no new YAML.
- Deleting an ApplicationSet can cascade to running workloads; use create-update and preserveResourcesOnDeletion.
- Keep project fixed and turn on missingkey=error so mistakes fail loudly.
- Next up is **Sync**, which looks closely at what happens during a sync: phases, waves, hooks and the options that control the order of changes.
