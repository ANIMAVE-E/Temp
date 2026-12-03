# Developer Console

*OpenShift › Developer Experience*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-developer-console

Esha led a backend team at an edtech company in Hyderabad. In July, 14 fresh graduates joined to build the course and quiz services, which ran on OpenShift. The platform team gave each of them a kubeconfig and a one page `oc` cheat sheet, and then the questions started. Where are my pods? Why is my build stuck? Which URL is my app on? In the first month the platform team's Slack channel got about 70 questions a week from the new joiners alone.

The worst moment came on a Thursday. A fresher's change made `course-api` crash in the dev project, and it took two hours and three people to find the cause, which was one wrong value in a Secret. One fresher even asked for cluster admin "to see what is going on". Esha realised the freshers were fighting the tools, not the problem. The fix was to teach them the OpenShift web console view built for developers, with the right access, before teaching them every `oc` flag.

![Map of this topic. A black header node, Developer Console, points to six parts. What it is, the web view for people who build apps. Debugging a crash with logs, events and a fix. Getting in, the URL, login and perspectives. Project access with the view, edit and admin roles. The main pages, Topology, Add and Observe. And interview questions, what they really ask.](../images/openshift-developer-console/1796031392583-548190611.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Developer Console Is

> 💡 **In one line**
> 
> The Developer Console is the part of the OpenShift web console built for people who ship applications: it shows your projects as running apps, lets you add new ones from Git, images or Helm charts, and puts logs, events and metrics one click away.

The OpenShift web console has always had two views. The **Administrator** view is organised around cluster objects: nodes, operators, storage, every resource type. The **Developer** view is organised around your application: what is running, how the parts connect, how to add more, and how it is behaving.

> **Note**
> 
> From OpenShift 4.19, Red Hat merged the two into one navigation by default, and the developer pages such as Topology and Add live inside it. Cluster admins can still switch the separate Developer perspective back on. Whichever way your cluster is set up, the pages in this lesson are the same.

The console never does anything special. Every button sends the same API calls that `oc` would send, as you, with your permissions. That is why it is safe to hand to freshers.

---

## 2. Getting In

Any logged in user can ask `oc` for the console address.

```bash
oc whoami --show-console
```

*Prints the web console URL of the cluster you are logged in to.*

```plaintext
https://console-openshift-console.apps.ocp1.example.com
```

You log in through the cluster's identity provider, such as the company SSO. The console then works on your behalf, as this picture shows.

![How the console works in two rows. Top row: your browser opens the console URL, which is served by console pods in the openshift-console namespace, and the OAuth login gives you a token. Bottom row: the API server is called with your token, RBAC decides what you may see, and finally the pages you see show only your projects.](../images/openshift-developer-console/1796031393452-238753881.png)

*The console has no powers of its own. It shows what your token is allowed to see.*

If your cluster runs 4.19 or later and the team wants the separate Developer perspective back, a cluster admin changes the Console operator configuration.

```yaml
apiVersion: operator.openshift.io/v1
kind: Console
metadata:
  name: cluster
spec:
  customization:
    perspectives:
      - id: dev
        visibility:
          state: Enabled
```

*console-dev-perspective.yaml: the cluster wide Console operator resource is always named cluster.*

```bash
oc patch console.operator.openshift.io cluster --type=merge -p '{"spec":{"customization":{"perspectives":[{"id":"dev","visibility":{"state":"Enabled"}}]}}}'
```

*The same change as a one line patch. The console pods restart and the perspective switcher appears at the top of the side menu.*

---

## 3. The Main Pages

Esha's first training session was a 30 minute tour of these pages, each paired with the `oc` command it replaces.

| Page | What a developer uses it for | Closest oc command |
|---|---|---|
| Topology | See every app in the project, its pods, Routes and links | `oc get all` plus a lot of reading |
| Add (+Add) | Import from Git, deploy an image, Helm charts, Import YAML | `oc new-app`, `oc apply -f` |
| Observe | Project dashboards, metrics, alerts and events | `oc adm top pods`, `oc get events` |
| Builds | Build history and logs for BuildConfigs | `oc logs -f bc/name` |
| Helm | Installed releases, upgrade and roll back | `helm list`, `helm rollback` |
| Search | Find any resource by type and label | `oc get <type> -l key=value` |
| Project | Details, quotas and the Project access tab | `oc describe project`, `oc get rolebindings` |

Topology, Add and the Developer Catalog each get their own lesson next in this module. Here the aim is knowing where things are.

---

## 4. Project Access: Who Sees What

The console shows only projects where you have a role. The three roles developers meet most are **view** (read only), **edit** (change apps but not access), and **admin** (everything in the project, including who else gets access). The Project access tab manages these with a form; the same thing from the CLI looks like this.

```bash
oc adm groups new learnhub-freshers riya.k arjun.m sana.p
oc adm policy add-role-to-group edit learnhub-freshers -n learnhub-dev
oc adm policy add-role-to-group view learnhub-freshers -n learnhub-qa
```

*One group for the freshers: edit in dev, read only in QA, nothing in production.*

```plaintext
group.user.openshift.io/learnhub-freshers created
clusterrole.rbac.authorization.k8s.io/edit added: "learnhub-freshers"
clusterrole.rbac.authorization.k8s.io/view added: "learnhub-freshers"
```

When Riya logs in, the console project list shows exactly two projects. The request for cluster admin disappeared, because everything a fresher needed was now visible without it.

---

## 5. Making Apps Look Right in the Console

The console reads a few standard labels and annotations to draw your apps clearly. They change nothing about how the app runs; they only help people understand it.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: course-api
  namespace: learnhub-dev
  labels:
    app: course-api
    app.kubernetes.io/part-of: learnhub
    app.openshift.io/runtime: nodejs
  annotations:
    app.openshift.io/connects-to: '[{"apiVersion":"apps/v1","kind":"Deployment","name":"course-db"}]'
    app.openshift.io/vcs-uri: https://github.com/example/course-api
    app.openshift.io/vcs-ref: main
spec:
  replicas: 2
  selector:
    matchLabels:
      app: course-api
  template:
    metadata:
      labels:
        app: course-api
    spec:
      containers:
        - name: course-api
          image: image-registry.openshift-image-registry.svc:5000/learnhub-dev/course-api:1.8.0
          ports:
            - containerPort: 8080
          env:
            - name: DATABASE_URL
              valueFrom:
                secretKeyRef:
                  name: course-db-credentials
                  key: url
```

*course-api Deployment with console friendly metadata.*

- **app.kubernetes.io/part-of:** groups related workloads into one application box in Topology, here *learnhub*.
- **app.openshift.io/runtime:** picks the icon, such as nodejs, python, java or golang.
- **app.openshift.io/connects-to:** draws an arrow from course-api to course-db, so a newcomer sees the dependency.
- **app.openshift.io/vcs-uri and vcs-ref:** add an Edit source code link that opens the right repository and branch.

---

## 6. Debugging a Crash From the Console

Here is the Thursday incident again, done the way Esha now teaches it. The whole path takes a few minutes.

![Debug flow in two rows. Top row: Topology shows a red ring on course-api, the pod details page says CrashLoopBackOff, and the Logs tab shows the previous run's error. Bottom row: the Events tab shows BackOff restarting, then the fix is to correct the Secret and restart the rollout, and finally the ring turns blue with pods running.](../images/openshift-developer-console/1796031394817-652536760.png)

*Logs say why the app died. Events say what OpenShift did about it.*

Every console step has a CLI twin, and freshers learn both side by side. These outputs are from the dev project on an OpenShift 4.17 cluster; your names and ages will differ.

```bash
oc get pods -n learnhub-dev
```

```plaintext
NAME                         READY   STATUS             RESTARTS      AGE
course-api-7d9f6c8b5-4kxqz   0/1     CrashLoopBackOff   6 (41s ago)   9m
course-api-7d9f6c8b5-p2rtw   0/1     CrashLoopBackOff   6 (35s ago)   9m
course-db-5b8c7d9f6-hm4vn    1/1     Running            0             2d
```

```bash
oc logs deploy/course-api --previous -n learnhub-dev --tail=3
```

*The console Logs tab has the same previous container switch. Without it you read the new container, which may have printed nothing yet.*

```plaintext
Starting course-api on port 8080
Connecting to database...
Error: getaddrinfo ENOTFOUND course-db-qa
```

```bash
oc get events -n learnhub-dev --field-selector involvedObject.kind=Pod --sort-by=.lastTimestamp
```

*Output trimmed to the last two events.*

```plaintext
LAST SEEN   TYPE      REASON    OBJECT                           MESSAGE
2m          Normal    Pulled    pod/course-api-7d9f6c8b5-4kxqz   Container image "image-registry.openshift-image-registry.svc:5000/learnhub-dev/course-api:1.8.0" already present on machine
41s         Warning   BackOff   pod/course-api-7d9f6c8b5-4kxqz   Back-off restarting failed container course-api in pod course-api-7d9f6c8b5-4kxqz_learnhub-dev
```

The log line gives it away: the URL in the Secret points at `course-db-qa`, a host that does not exist in dev. The fresher fixes the value from Secrets, then runs Restart rollout from the Deployment's Actions menu, the same as `oc rollout restart deployment/course-api`.

---

## 7. Esha's Onboarding, Done Properly

1. **Access first:** one group per batch, edit on dev, view on QA, nothing on production.
2. **A 30 minute tour:** Topology, Add, Observe, Builds and Project access, each next to its `oc` twin.
3. **Labels in every template:** part-of, runtime, connects-to and vcs-uri, so Topology tells the story.
4. **One debug drill:** a deliberately broken app the freshers fix using Logs and Events.
5. **The runbook where they look:** the platform team added a ConsoleLink so it shows on the project dashboard.

```yaml
apiVersion: console.openshift.io/v1
kind: ConsoleLink
metadata:
  name: learnhub-runbook
spec:
  href: https://wiki.example.com/learnhub/runbook
  location: NamespaceDashboard
  text: LearnHub on call runbook
  namespaceDashboard:
    namespaces:
      - learnhub-dev
      - learnhub-qa
```

*learnhub-runbook ConsoleLink. Other locations are HelpMenu, UserMenu and ApplicationMenu. Creating it needs cluster admin.*

Six weeks later the freshers' questions in the platform channel were down to about 10 a week, and the next crash in dev was fixed by a fresher in under ten minutes.

> 💡 **What changed**
> 
> The cluster and the apps were the same. What changed was that each fresher could see their own project as a picture of running apps, with logs and events one click away, and with access that matched their job. Good visibility removed most of the questions.

---

## 8. Common Myths

**✅ Pros**

- Reality: the console calls the same API as oc, so what you do there is just as real.
- Reality: it shows only what your RBAC allows, so it is safe to give to new joiners.
- Reality: senior engineers use Topology and Observe daily because they are faster to read.
- Reality: changes you click are stored as normal YAML you can view and copy into Git.

**❌ Cons**

- Myth: the web console is a toy and real work happens only in oc.
- Myth: giving freshers console access means they can see the whole cluster.
- Myth: experienced engineers never open the console.
- Myth: changes made in the console are hidden and cannot be exported.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading logs of the new container only | The crash message was in the previous run | Switch to the previous container log |
| Ignoring the Events tab | Image pull and scheduling errors never reach app logs | Check Events whenever a pod is not Running |
| Asking for cluster admin to see more | Huge risk, and the console gets cluttered | Get the right role in the right projects |
| Editing production by hand in the console | Changes drift from Git and get overwritten | Fix in Git and let the pipeline or GitOps apply it |
| Skipping console labels | Topology shows a pile of unrelated boxes | Add part-of, runtime and connects-to |

---

## 10. Interview Questions on This Topic

Developer experience questions are common for OpenShift platform roles, because platform teams are judged by how quickly developers can work.

| Question | What a strong answer includes |
|---|---|
| Developer versus Administrator view? | App centred versus cluster centred, merged navigation from 4.19, same API underneath |
| How does the console decide what a user sees? | OAuth login token, API calls as that user, RBAC filters projects and actions |
| How would you debug CrashLoopBackOff in the console? | Topology, pod details, previous logs, Events, fix config, restart rollout |
| How do you onboard new developers safely? | Groups with view and edit per project, no production edit, a guided tour |
| How do labels help the console? | part-of grouping, runtime icons, connects-to arrows, vcs links |

#### A weak answer and a strong one

> The Developer Console is the GUI of OpenShift where developers can deploy apps.

> It is the app centred part of the web console: Topology, Add, Observe, Builds and Helm. It calls the same API as oc using the user's OAuth token, so RBAC decides what each person sees. I onboarded 14 freshers with a group that had edit on dev and view on QA, added part-of and connects-to labels so Topology was readable, and taught a CrashLoopBackOff drill with previous logs and Events. Questions to the platform team fell from about 70 a week to 10.

The strong answer explains how the console works, links it to safe access, and ends with a measured result.

---

## 11. Try This Today

The free Red Hat Developer Sandbox gives you an OpenShift project and the web console for 30 days.

- **Open the console:** log in to the sandbox and find Topology and Add in the menu.
- **Deploy a sample:** use Add, Import from Git with one of the sample repositories, and wait for the build to finish in Builds.
- **Break it on purpose:** in the Deployment's Environment tab, add a variable your app needs with a wrong value, or change the container port, and watch Topology.
- **Debug it:** open the pod, read the previous logs and the Events tab, fix the value, and check the ring turns blue. Then repeat each step with `oc`.

---

## 12. Key Takeaways

- The Developer Console is the app centred part of the OpenShift web console; from 4.19 its pages live in one merged navigation by default.
- It acts with your OAuth token, so RBAC decides which projects and actions you see.
- Topology, Add, Observe, Builds, Helm and Project access cover most daily developer work, each with an oc twin.
- For a crashing pod, read the previous logs and the Events tab before changing anything.
- Standard labels and annotations such as part-of, runtime and connects-to make the console far easier to read.
- Next up is **Topology**, which goes deep into the graph view of your applications and everything you can do from it.
