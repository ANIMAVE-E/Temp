# Dev/Staging/Production

*OpenShift › GitOps*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-dev-staging-production

Harsh ran DevOps for a travel booking startup in Gurugram. The booking API handled about 30,000 bookings every evening between 6 PM and 11 PM, when people plan weekend trips after work. The team had just moved to OpenShift GitOps with a folder per environment: `overlays/dev`, `overlays/staging` and `overlays/prod`, all on one branch. It felt clean and modern.

There was one problem nobody had thought about. All three Argo CD Applications had automated sync turned on, with the same permissions and the same rules. At 7:40 PM on a Friday, a developer merged a pull request that bumped the image to `3.5.0` in staging and, by a copy and paste slip, in prod as well. Argo CD did exactly its job and rolled it out to production within three minutes. Version 3.5.0 had a connection pool bug that had been in dev for one hour. Checkout failed for 26 minutes, about 2,100 bookings were lost, and the finance team estimated roughly ₹9 lakh of revenue gone.

Git and Argo CD worked perfectly. What was missing was the idea that dev, staging and production are not three copies of the same thing. They have different jobs, so they need different rules.

![Map of this topic. A black header node reads Dev/Staging/Production and points to six parts. Three stages, what each one is for. Sync windows, no deploys at peak. Where they run, namespaces or clusters. Who can sync, Argo CD RBAC. AppProjects, guardrails per stage. Promotion flow, Harsh's safer release.](../images/openshift-dev-staging-production/1796032155108-498914021.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Each Stage Is For

> 💡 **In one line**
> 
> Dev, staging and production are the same application deployed three times from Git, where each stage has a different job and therefore different sync rules, permissions and safety checks.

The overlays you built in the previous topic decide *what* runs in each environment. This topic decides *how* changes are allowed to reach it.

|  | Dev | Staging | Production |
|---|---|---|---|
| Job | Fast feedback on every change | Rehearsal that looks like prod | Real customers and real money |
| Who changes it | CI pipeline, any developer | Developers through a pull request | Pull request with release approval |
| Argo CD sync | Automated, prune, self heal | Automated, prune, self heal | Manual, or automated inside windows |
| Data | Fake or seeded data | Masked copy or realistic test data | Real customer data |
| Size | 1 replica, small requests | Same shape as prod, fewer replicas | Full replicas, autoscaling |
| Breaking it | Normal, part of the work | A warning sign, fix before prod | An incident |

The rule of thumb is simple. Speed goes down and safety goes up as you move right. Dev should feel instant. Production should feel deliberate.

---

## 2. Where the Stages Run

You can put the three stages in namespaces on one OpenShift cluster, or on separate clusters. The Git layout stays the same either way; only the Application `destination` changes.

| Setup | How it looks | Good for | Watch out for |
|---|---|---|---|
| One cluster, three namespaces | booking-dev, booking-staging, booking-prod | Small teams, low cost | A noisy dev workload can hurt prod nodes |
| Non prod cluster plus prod cluster | Dev and staging share one, prod is alone | Most growing teams | Two clusters to upgrade and patch |
| Cluster per stage | Three clusters | Regulated work, strict isolation | Highest cost and most upkeep |

Harsh's company chose the middle option. Dev and staging share a non prod cluster, and production has its own cluster in the Mumbai region. The Argo CD instance registers the prod cluster with `argocd cluster add` using a kubeconfig context, and the prod Application points at its API server:

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: booking-api-prod
  namespace: openshift-gitops
spec:
  project: prod
  source:
    repoURL: https://github.com/example/booking-config.git
    targetRevision: main
    path: overlays/prod
  destination:
    server: https://api.prod.example.com:6443
    namespace: booking-prod
  syncPolicy:
    syncOptions:
      - PruneLast=true
```

*No automated block under syncPolicy, so Argo CD only reports drift and waits for a person to sync.*

> **Note**
> 
> Staging is only useful if it looks like production. Same OpenShift version, same operators, same Route and TLS setup, same overlay shape. Differences should be in size and data, not in how things are wired.

---

## 3. Sync Policy Per Stage

The biggest single lever is the sync policy. Compare the three side by side:

| Setting | Dev | Staging | Production |
|---|---|---|---|
| automated | Yes | Yes | No, a person syncs |
| prune | Yes, delete removed objects | Yes | Only when the person syncing chooses it |
| selfHeal | Yes, undo manual edits | Yes | Not needed, drift shows as OutOfSync |
| Sync window | None | None | Deny during peak hours |
| Project | dev | staging | prod |

Some mature teams do run automated sync in production. They earn it with strong staging tests, progressive delivery and sync windows. If you are starting out, manual sync in prod is the honest choice, because it puts one human look at the diff between merge and rollout.

After a merge, the cluster tells you the state of each stage:

```bash
oc get applications -n openshift-gitops
```

```plaintext
NAME                  SYNC STATUS   HEALTH STATUS
booking-api-dev       Synced        Healthy
booking-api-prod      OutOfSync     Healthy
booking-api-staging   Synced        Healthy
```

That is what Harsh now sees right after a prod pull request merges. Prod is *OutOfSync* but still *Healthy*: Git has moved ahead, and the running version is untouched until someone syncs.

---

## 4. AppProjects as Guardrails

An Argo CD **AppProject** groups Applications and limits what they may do. Give each stage its own project, and the prod project can only deploy from the config repo, only into the prod cluster and namespace, and only at allowed times.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: prod
  namespace: openshift-gitops
spec:
  description: Production apps for the booking platform
  sourceRepos:
    - https://github.com/example/booking-config.git
  destinations:
    - server: https://api.prod.example.com:6443
      namespace: booking-prod
  syncWindows:
    - kind: deny
      schedule: '0 18 * * *'
      duration: 5h
      timeZone: Asia/Kolkata
      applications:
        - '*'
      manualSync: false
```

*The prod AppProject. Similar dev and staging projects point only at the non prod cluster.*

![A black node, AppProject prod with guardrails for production, points to three checks. sourceRepos allows only booking-config. destinations allows only booking-prod. syncWindows, in yellow, denies syncs from 6 PM to 11 PM. All three checks lead to the yellow node booking-api-prod, which is allowed to sync only when every check passes.](../images/openshift-dev-staging-production/1796032156317-59004308.png)

*Every sync of a prod Application is checked against its project first.*

- **sourceRepos:** a prod Application cannot pull manifests from a random fork or test repo.
- **destinations:** a prod Application cannot land in a dev namespace, and a dev Application cannot reach the prod cluster, because the dev project does not list it.
- **syncWindows:** a cron schedule plus a duration. Here, from 6 PM for 5 hours, India time.

---

## 5. Sync Windows: No Deploys at Peak

A `deny` window blocks automated syncs while it is active. With `manualSync: false` it blocks manual syncs as well, so even a well meaning engineer clicking Sync at 8 PM is stopped. Setting `manualSync: true` would let people sync by hand during the window, which some teams keep for emergencies.

You can also use `allow` windows, which work the other way: syncs happen only inside them, for example weekday mornings between 10 AM and 1 PM. Teams in India often add an extra deny window around big sale days or festival traffic, then remove it with a pull request afterwards.

> 💡 **Not a replacement for review**
> 
> Sync windows protect timing. They do not judge whether a change is correct. Harsh's 3.5.0 bug would still reach customers the next morning if nobody looked at it, which is why windows sit alongside approvals and staging tests, not instead of them.

---

## 6. Who Can Sync Production

OpenShift GitOps reads Argo CD RBAC from the `ArgoCD` custom resource. When users log in through OpenShift, their OpenShift groups become Argo CD groups. Harsh applied this patch, kept in the platform team's own repo:

```yaml
spec:
  rbac:
    defaultPolicy: role:readonly
    scopes: '[groups]'
    policy: |
      g, system:cluster-admins, role:admin
      p, role:developers, applications, sync, dev/*, allow
      p, role:developers, applications, sync, staging/*, allow
      p, role:release-managers, applications, sync, prod/*, allow
      g, booking-developers, role:developers
      g, booking-release, role:release-managers
```

*rbac-patch.yaml. The object in each p line is project/application.*

```bash
oc patch argocd openshift-gitops -n openshift-gitops --type merge --patch-file rbac-patch.yaml
```

- **defaultPolicy role:readonly:** everyone who logs in can see every Application, which helps during incidents.
- **developers:** can sync anything in the dev and staging projects.
- **release-managers:** are the only group that can sync Applications in the prod project.

Pair this with Git rules: branch protection on `main` and a `CODEOWNERS` entry so changes under `overlays/prod/` need a release manager's approval. Now there are two gates, one in Git and one in Argo CD.

---

## 7. The Promotion Flow, End to End

![Two rows. Top row from left to right: CI build of image 3.5.0. Dev, where a CI commit updates the tag and Argo CD syncs automatically. Staging, in yellow, where a pull request promotes the tag, Argo CD syncs and tests run. Second row: the prod PR, in yellow, which needs release approval. A manual sync in allowed hours. Production, in black, healthy and live.](../images/openshift-dev-staging-production/1796032157612-656344753.png)

*Each step to the right adds a check. Nothing reaches production without a reviewed commit and a deliberate sync.*

1. **Build:** CI builds and pushes `booking-api:3.5.0` to the registry.
2. **Dev:** the same pipeline commits the new tag into `overlays/dev`. Argo CD syncs within minutes.
3. **Staging:** a developer opens a pull request for `overlays/staging`. After merge, smoke and load tests run against staging.
4. **Prod pull request:** only after staging passes, a pull request changes `overlays/prod`, and a release manager approves it.
5. **Check the diff:** the release manager runs `argocd app diff booking-api-prod` to see exactly what will change.
6. **Sync and watch:** outside the deny window, `argocd app sync` then `argocd app wait` until healthy.

```bash
#!/usr/bin/env bash
set -euo pipefail
TAG="$1"
git clone https://github.com/example/booking-config.git
cd booking-config/overlays/dev
kustomize edit set image "quay.io/example/booking-api:${TAG}"
git commit -am "dev: booking-api ${TAG}"
git push origin main
```

*bump-dev.sh, the last step of the CI pipeline. The pipeline's Git credentials come from a secret, never from the script.*

```bash
argocd app diff booking-api-prod
argocd app sync booking-api-prod
argocd app wait booking-api-prod --health --timeout 300
```

*The release manager's three commands. app diff exits with code 1 when there are differences, which is expected here.*

```plaintext
===== apps/Deployment booking-prod/booking-api ======
142c142
<         image: quay.io/example/booking-api:3.4.1
---
>         image: quay.io/example/booking-api:3.5.0
```

That is the kind of diff the release manager sees for a pure image promotion; line numbers depend on the live object. If the diff shows anything else, such as a changed ConfigMap or replica count, it is a reason to stop and ask.

Here is how Harsh's Friday plays out now. The same slip merges at 7:40 PM. The prod project's deny window blocks any sync, and prod simply shows *OutOfSync*. The next morning the release manager reads the diff, sees 3.5.0 has had only an hour in dev and has not passed staging load tests, and reverts the prod line with a pull request. Customers never notice.

---

## 8. Common Myths

**✅ Pros**

- Reality: staging only helps when it matches prod in versions, operators and wiring.
- Reality: manual sync in prod is a valid GitOps choice; Git is still the source of truth.
- Reality: AppProjects and RBAC stop the wrong person or app reaching prod, not just slow them.
- Reality: separate clusters for prod are common, and Argo CD can manage them from one instance.

**❌ Cons**

- Myth: any staging is good enough, even a smaller and different setup.
- Myth: if prod is not on automated sync, you are not really doing GitOps.
- Myth: approvals in Git alone are enough protection for production.
- Myth: one Argo CD instance can only deploy to the cluster it runs on.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Same sync policy everywhere | A bad merge rolls to prod in minutes | Manual sync or sync windows for prod |
| All Applications in the default project | Any app can target any namespace or cluster | One AppProject per stage with limited destinations |
| Staging that differs from prod | Bugs pass staging and appear in prod | Match versions and wiring, change only size and data |
| Everyone can sync prod | Accidental or rushed syncs at peak time | RBAC: only release managers sync the prod project |
| Skipping staging for small fixes | Small fixes cause big incidents too | Every change passes through staging, even quickly |
| Prod data copied into dev | Personal data leaks into a weakly guarded place | Use seeded or masked data outside prod |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do dev, staging and prod differ in your GitOps setup? | Purpose, sync policy, approvals, data, size, cluster placement |
| Would you use automated sync in production? | Trade offs; manual or windows first, automated only with strong tests and progressive delivery |
| What is an Argo CD AppProject for? | Limits source repos, destinations, cluster resources, sync windows and roles |
| How do you stop deploys during peak traffic? | A deny sync window with a cron schedule, duration, time zone and manualSync choice |
| How do you restrict who can deploy to prod? | CODEOWNERS on the prod overlay plus Argo CD RBAC on the prod project |

#### A weak answer and a strong one

> We have three environments and Argo CD deploys to all of them automatically when we merge.

> Each stage has its own overlay and its own AppProject. Dev and staging auto sync with prune and self heal. Prod is manual, its project only allows the prod cluster and namespace, and a deny window blocks syncs from 6 PM to 11 PM IST when traffic peaks. Only the release group can sync prod in Argo CD RBAC, and CODEOWNERS makes them approve prod overlay changes. We added this after an accidental prod bump went live at peak time.

The strong answer shows that the candidate treats each stage differently and knows the exact Argo CD features that enforce it.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. If you cannot install the GitOps operator there, the YAML work still teaches the ideas.

- **Write three projects:** create dev, staging and prod AppProjects with different destinations, and a deny window on prod.
- **Write three Applications:** automated sync on dev and staging, no automated block on prod.
- **Check them:** run `kubeconform -strict -ignore-missing-schemas` and a YAML linter on every file.
- **If GitOps is installed:** change the image tag in all three overlays, merge, and watch dev and staging sync while prod shows OutOfSync.

---

## 12. Key Takeaways

- Dev, staging and production run the same app from Git but have different jobs, so they need different rules.
- Automated sync with prune and self heal suits dev and staging; production starts with manual sync or sync windows.
- One AppProject per stage limits which repos, clusters, namespaces and times each Application may use.
- Argo CD RBAC plus CODEOWNERS gives production two gates: who can approve and who can sync.
- Harsh's team now promotes 3.5.0 style releases through dev, staging and a reviewed prod sync, with no deploys during the evening peak.
- Next up is **Rollbacks**, which shows how to undo a bad release quickly when something still slips through to production.
