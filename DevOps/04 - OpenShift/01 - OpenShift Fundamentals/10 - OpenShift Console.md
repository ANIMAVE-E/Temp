# OpenShift Console

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-console

Saanvi was a platform engineer at a logistics company in Pune. Its shipment, billing and driver apps ran on one OpenShift 4.18 cluster on AWS, used by six teams and about 45 developers. Everyone had a console URL. Almost nobody used it. Instead, Saanvi's Slack filled up with the same questions all day: is my pod up, what is the route URL, can you send me the last 200 log lines.

Saanvi counted for one week. It was 30 messages a day on average, each taking 5 to 10 minutes, which came to roughly three hours a day spent being a human console. Then a Saturday upgrade from 4.17 to 4.18 went wrong. Two developers who had not read the maintenance email pushed new deployments in the middle of it, a rollout got stuck behind a node that was rebooting, and the window ran 50 minutes over. On Monday the ask was simple: let people help themselves, and make sure everyone knows when the cluster is under maintenance.

![Map of this topic. In the centre is the OpenShift Console. Around it are six parts: what it is, a web app in the cluster. How it works, with a token, the API and RBAC. Daily tasks such as logs, events and the terminal. Customising it with banners and links. Console versus oc and when to use which. And interview questions, what they really ask.](../images/openshift-openshift-console/1796033187594-546848167.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the OpenShift Console Is

> 💡 **In one line**
> 
> The OpenShift web console is a browser interface that runs as pods inside the cluster and lets each user see and change cluster objects through the same Kubernetes API that `oc` uses, limited by that user's own RBAC permissions.

Plain Kubernetes leaves the user interface to you. Some teams install a dashboard, some buy a product, many just use `kubectl`. OpenShift ships a full web console as part of every cluster. It is installed, upgraded and kept healthy by the **console operator**, one of the cluster operators you meet in `oc get clusteroperators`.

The console is not a separate system with its own database. It reads and writes the same objects you see from the command line. A deployment you scale in the console is the same deployment `oc get deployment` shows a second later.

> The console is a window onto the API. It never gives anyone more power than their token already has.

---

## 2. How the Console Works Under the Hood

When you open the console URL, the request reaches the OpenShift router on the `*.apps` wildcard domain, which forwards it to the console pods. If you are not logged in, the console sends you to the cluster's OAuth server, which checks your password or company SSO and gives back an access token. From then on, every page you open is an API request made with your token, and the API server checks RBAC before it answers.

![Request flow in two rows. First row: the browser opens the console URL, the router sends it through the reencrypt console route, and it reaches the console pods in openshift-console, highlighted in yellow. Second row: the OAuth server issues your token, the API server checks RBAC for that token, highlighted in yellow, and the result shown is only what you are allowed to see.](../images/openshift-openshift-console/1796033188819-243795212.png)

*Every click becomes an API call made with your own token.*

You can see every piece of this from the command line. Any logged in user can ask where the console lives.

```bash
oc whoami --show-console
```

*Prints the console URL for the cluster you are logged in to.*

```plaintext
https://console-openshift-console.apps.ocp-prod.example.com
```

A cluster admin can check the operator and the pods. On an OpenShift 4.18 cluster the output looks like this; your names, versions and ages will differ.

```bash
oc get clusteroperator console
oc get pods -n openshift-console
oc get route console -n openshift-console
```

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
console   4.18.9    True        False         False      12d

NAME                         READY   STATUS    RESTARTS   AGE
console-6d8f9c7b54-7kq2m     1/1     Running   0          12d
console-6d8f9c7b54-x9wtr     1/1     Running   0          12d
downloads-5b7c6d9f8d-4hzlp   1/1     Running   0          12d
downloads-5b7c6d9f8d-pq8vn   1/1     Running   0          12d

NAME      HOST/PORT                                             PATH   SERVICES   PORT    TERMINATION          WILDCARD
console   console-openshift-console.apps.ocp-prod.example.com          console    https   reencrypt/Redirect   None
```

Two console pods serve the web app, so one can restart without downtime. The downloads pods serve the `oc` binaries on the Command Line Tools page. The reencrypt route ends TLS at the router and encrypts again to the pods.

---

## 3. Finding Your Way Around

Older releases had separate Administrator and Developer perspectives. From OpenShift 4.19 they are unified into one navigation, and an admin can turn the Developer perspective back on. Menu names move a little between releases, so use the search box if a link is not where you expect.

| Area | What you find there | Who uses it most |
|---|---|---|
| Home | Overview dashboard, Search, API Explorer, Events | Everyone, especially for events |
| Topology | Your apps drawn as boxes with pods, routes and builds | Developers |
| Workloads | Pods, Deployments, StatefulSets, Jobs, ConfigMaps, Secrets | Developers and support |
| Networking | Services, Routes, NetworkPolicies | Developers and platform |
| Builds | BuildConfigs and Builds, with live build logs | Developers |
| Observe | Metrics, dashboards, alerts and silences | On call engineers |
| Operators | OperatorHub and installed operators | Cluster admins |
| Compute | Nodes, Machines, MachineSets | Cluster admins |
| User Management | Users, Groups, ServiceAccounts, RoleBindings | Cluster and project admins |
| Administration | Cluster Settings, Namespaces, ResourceQuotas, CRDs | Cluster admins |

The **API Explorer** under Home is the browser version of `oc explain`, and every object page has a **YAML** tab showing exactly what a form produced.

---

## 4. Who Sees What: RBAC in the Console

New users often see an empty project list. That is not a bug. The console shows only projects where the user has a role, and Saanvi's developers had none.

The fix is a role binding per team. The built in `view` role reads almost everything except secrets, `edit` changes workloads, and `admin` also manages role bindings in that project.

```bash
oc adm policy add-role-to-group view shipment-devs -n shipment-prod
oc adm policy add-role-to-group edit shipment-devs -n shipment-dev
```

*Gives the shipment-devs group read access in production and edit access in dev.*

```plaintext
clusterrole.rbac.authorization.k8s.io/view added: "shipment-devs"
clusterrole.rbac.authorization.k8s.io/edit added: "shipment-devs"
```

In Git, the first binding looks like this.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: shipment-devs-view
  namespace: shipment-prod
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: view
subjects:
  - apiGroup: rbac.authorization.k8s.io
    kind: Group
    name: shipment-devs
```

*A RoleBinding that gives the shipment-devs group the view role in the shipment-prod project.*

Now a developer from that team sees exactly two projects. In production they can read pods, logs and events, but the API refuses any edit.

---

## 5. Everyday Tasks Without Slack

These five questions made up most of Saanvi's 30 daily messages.

- **Is my pod up?:** Workloads, then Pods. The status column shows Running, Pending or CrashLoopBackOff, plus restarts.
- **Why did it fail?:** the pod's **Events** tab shows scheduling, image pull and probe failures.
- **Send me the logs:** the pod's **Logs** tab streams live logs per container, the same data as `oc logs`.
- **What is my URL?:** Networking, then Routes. The Location column is a clickable link to the app.
- **Can I run a command inside?:** the pod's **Terminal** tab opens a shell in the container, like `oc exec -it`, if your role allows exec.

- **Copy login command:** in the user menu at the top right. It shows an `oc login` line with a fresh token, so developers never need a password on the command line.
- **Web Terminal:** after a cluster admin installs the Web Terminal operator from OperatorHub, a terminal icon appears in the top bar. It starts a small pod with `oc`, `kubectl` and `helm`, already logged in as you.

```plaintext
oc login --token=sha256~Xk3pQ9vT0aZ5mN7rB2cL8yW4eH6jD1fG0sU5iO3kRqE --server=https://api.ocp-prod.example.com:6443
```

*What the Copy login command page shows. The token is personal and expires, so never paste it into a ticket or chat.*

---

## 6. Customising the Console for Your Company

The console reads a small set of custom resources in the `console.openshift.io` API group. Cluster admins create them like any other object, and the console picks them up without a restart.

![Flow from top to bottom: a cluster admin runs oc apply with a ConsoleNotification. The API server stores the custom resource. The console pods read console.openshift.io objects, highlighted in yellow. Every browser shows the banner on every page.](../images/openshift-openshift-console/1796033189942-585304275.png)

*Console customisation is just more YAML that the console watches.*

#### A maintenance banner

This is the one that would have saved Saanvi's Saturday. A `ConsoleNotification` shows a coloured strip on every page for every user until you delete it.

```yaml
apiVersion: console.openshift.io/v1
kind: ConsoleNotification
metadata:
  name: upgrade-window
spec:
  text: "Cluster upgrade on Saturday 10 PM to 2 AM IST. Do not deploy during this window."
  location: BannerTop
  color: "#FFFFFF"
  backgroundColor: "#B91C1C"
  link:
    href: "https://wiki.example.com/platform/upgrade-4-19"
    text: "Upgrade plan"
```

*location can be BannerTop, BannerBottom or BannerTopBottom. The link is optional.*

```bash
oc apply -f upgrade-window.yaml
oc get consolenotifications
```

*Run as a cluster admin. Delete the object after the window to remove the banner.*

```plaintext
consolenotification.console.openshift.io/upgrade-window created
NAME             TEXT                                                                               LOCATION    AGE
upgrade-window   Cluster upgrade on Saturday 10 PM to 2 AM IST. Do not deploy during this window.   BannerTop   4s
```

#### Links to the tools your teams use

A `ConsoleLink` adds a link in the application launcher, the help menu, the user menu or on a project's dashboard. Saanvi used it to put the team runbook right on the production project page.

```yaml
apiVersion: console.openshift.io/v1
kind: ConsoleLink
metadata:
  name: shipment-runbook
spec:
  href: "https://wiki.example.com/runbooks/shipment"
  text: "Shipment on call runbook"
  location: NamespaceDashboard
  namespaceDashboard:
    namespaces:
      - shipment-prod
```

*This link appears only on the shipment-prod project dashboard.*

The same group also has ConsoleCLIDownload, ConsoleYAMLSample, ConsoleQuickStart and ConsolePlugin, for download links, YAML samples, guided tutorials and whole new pages.

---

## 7. Console vs oc: When to Use Which

| Task | Console is better | oc is better |
|---|---|---|
| First look at a broken app | Topology, events and logs on one screen |  |
| Repeating the same change on 20 projects |  | A loop in a script |
| Learning what fields a resource has | API Explorer and the YAML tab | oc explain works too |
| Changes that must be reviewed |  | YAML in Git applied by a pipeline |
| Watching metrics during an incident | Observe dashboards with graphs |  |

A good rule: use the console to look, and use Git plus `oc` to change anything that matters.

---

## 8. Saanvi's Fix, Step by Step

1. **Map teams to groups:** the company SSO already had a group per team, synced into OpenShift.
2. **Grant roles:** view in each production project and edit in dev and staging, written as RoleBinding YAML in the platform Git repo.
3. **Add runbook links:** one ConsoleLink per production project on the project dashboard.
4. **Install Web Terminal:** so developers without `oc` on their laptop could still run commands as themselves.
5. **Run a 30 minute session:** how to find pods, events, logs and routes, and how to copy the login command.
6. **Make banners part of the upgrade checklist:** create the ConsoleNotification two days before every window and delete it after.

Three weeks later the Slack questions had dropped from 30 a day to about 4, and those 4 were real problems worth Saanvi's time. The next upgrade window had a red banner on every page for two days. Nobody deployed during it, and it finished 20 minutes early.

> 💡 **What changed**
> 
> The cluster was the same. The console was already there. What changed was giving people the right roles, putting the information they needed where they already looked, and using the console's own resources to talk to every user at once.

---

## 9. Common Myths

**✅ Pros**

- Reality: the console uses your own token, so it can never do more than oc can do for you.
- Reality: every page has a YAML tab, so the console is a good way to learn real manifests.
- Reality: banners, links, samples and plugins let you shape it for your company.
- Reality: an empty project list means missing role bindings, not a broken console.

**❌ Cons**

- Myth: the console is an admin backdoor that bypasses RBAC.
- Myth: real engineers never use the console, only beginners do.
- Myth: the console is fixed and cannot be customised.
- Myth: if a user sees no projects, the console must be broken.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing production YAML in the console | The next pipeline run overwrites it and nobody knows why | Change Git and let the pipeline apply it |
| Giving everyone cluster-admin so they can see things | Anyone can delete anything in any project | Grant view or edit per project to team groups |
| Pasting the copied login token into chat | Anyone with the token can act as you until it expires | Treat it like a password and log out when done |
| Scaling the console deployment by hand | The console operator puts it back | Change the operator configuration instead |
| Leaving maintenance banners up forever | People stop reading banners at all | Delete the ConsoleNotification right after the window |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does the console enforce permissions? | OAuth token per user, every action is an API call, RBAC on the API server decides |
| Where does the console run and who manages it? | Pods in openshift-console, managed by the console operator, exposed by a reencrypt route |
| A new developer sees no projects. Why? | No role binding in any project; grant view or edit to their group |
| How do you announce maintenance to all users? | A ConsoleNotification with a banner location, removed after the window |
| Console or oc for production changes? | Console to inspect, Git and oc or a pipeline to change, so changes are reviewed |

#### A weak answer and a strong one

> The OpenShift console is a GUI where admins can manage the cluster and create resources.

> The console runs as pods in openshift-console, managed by the console operator. Users log in through the OAuth server, and every page is an API call with their own token, so RBAC decides what they see. I use it to inspect topology, events and logs, and I keep real changes in Git. At my last job I cut our support questions by granting view roles per team and adding a ConsoleNotification before every upgrade.

The second answer explains how it works, shows the candidate understands it cannot bypass RBAC, and ends with a concrete improvement the candidate made.

---

## 12. Try This Today and Key Takeaways

#### Try This Today

- **Get a cluster:** sign up for the free Red Hat Developer Sandbox, or install OpenShift Local with `crc setup` and `crc start` on a laptop with enough memory.
- **Explore:** deploy a sample app, then open a pod's Logs, Events, Terminal and YAML tabs.
- **Use oc:** click Copy login command, log in from your terminal and run `oc whoami --show-console`.
- **On OpenShift Local only:** log in as kubeadmin and create the ConsoleNotification from this lesson, then delete it. The Sandbox does not allow cluster scoped objects.

#### Key Takeaways

- The console is a web app running as pods in openshift-console, kept healthy by the console operator.
- Every action uses your own OAuth token, so RBAC decides what each person sees and can change.
- Empty project lists are fixed with role bindings per team, not with cluster-admin.
- Logs, events, routes, YAML and a terminal are all one click away for developers with the right role.
- ConsoleNotification and ConsoleLink let admins talk to every user and link to runbooks.
- Next up is **Projects vs Kubernetes Namespaces**, which explains what OpenShift adds on top of a plain namespace and why it matters for access and self service.
