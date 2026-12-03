# Developer Sandbox

*OpenShift › Developer Experience*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-developer-sandbox

Advik had spent three years as a QA engineer at an IT services company in Hyderabad, testing a banking app that ran on OpenShift. Advik could read the pod names in bug reports but had never deployed anything. A DevOps role opened in another team, with a technical round in 21 days, and the panel was known to ask candidates to share a screen and deploy something live.

The obvious options did not work. The client cluster was locked down, and trainees got no access. OpenShift Local needed about 10.5 GB of free memory, and Advik's office laptop had 8 GB in total. A friend suggested a managed cluster on AWS, but the estimate for three weeks came to more than ₹15,000, which Advik was not ready to spend on practice. Then a senior from the platform team mentioned the Red Hat Developer Sandbox: a real OpenShift project, free, ready in about two minutes.

![Map of this topic. At the top is Developer Sandbox. Below it are six parts: what it is, a free shared OpenShift. First app from Git, an S2I build and a Route. Limits to know, one project, a quota and idling. Practice routine, deploy, break and reset. Getting in, sign up and oc login. And interview questions, what they really ask.](../images/openshift-developer-sandbox/1796031171103-911117745.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Developer Sandbox Is

> 💡 **In one line**
> 
> The Red Hat Developer Sandbox is a free, time limited OpenShift environment on a shared cluster that Red Hat runs, where you get your own project with fixed resource limits to build, deploy and test apps without installing or paying for anything.

You sign up with a free Red Hat account at `developers.redhat.com/developer-sandbox`. Red Hat gives you a project (an OpenShift namespace) on a multi tenant cluster that other learners also use. You get the full web console, the `oc` command line, builder images, and developer services such as OpenShift Dev Spaces. Access lasts 30 days, and you can sign up again when it ends.

Think of it as a rented desk in a co working space, not your own office. You can do real work at the desk, but you cannot rewire the building.

---

## 2. What You Get, What You Do Not, and the Alternatives

Knowing the edges saves hours of confusion. Most "it does not work" moments in the Sandbox are really permission limits.

| You can | You cannot |
|---|---|
| Create Deployments, Services, Routes, ConfigMaps, Secrets | Create new projects with oc new-project |
| Run Source to Image builds with BuildConfig | Install Operators or cluster wide add ons |
| Use persistent volume claims within your storage quota | See or manage nodes, or run privileged pods |
| Open Dev Spaces workspaces in the browser | Get cluster-admin or change SCCs |
| Use the console Topology, logs, events and terminal | Keep apps running forever; they get idled |

Here is how the Sandbox compares with the other ways to practise OpenShift.

| Option | Cost | Setup time | Admin access | Best for |
|---|---|---|---|---|
| Developer Sandbox | Free | About 2 minutes | No | Developer workflows, demos, learning oc |
| OpenShift Local | Free | 30 to 60 minutes | Yes, single node | Operators and admin tasks on a strong laptop |
| OKD on your own VMs | Your hardware or cloud bill | Hours | Yes | Learning installs and cluster internals |
| ROSA or ARO | Paid per hour on AWS or Azure | About 40 minutes | Yes | Production like managed clusters |

> **Note**
> 
> OpenShift Local asks for at least 4 physical CPU cores, 10.5 GB of free memory and 35 GB of disk for the OpenShift preset. That is why it was not an option on Advik's 8 GB laptop.

---

## 3. Getting In: Sign Up and oc login

Sign up takes a Red Hat account and a one time code sent to your phone. Then you open the console and connect your terminal.

![Sign up and login flow in two rows. First row, left to right: create a free Red Hat account, verify your phone with a one time code, and the Sandbox is ready with the project advik-dev, highlighted in yellow. Second row: in the web console use Copy login command, then run oc login with the token and API URL, highlighted in yellow, and finally your terminal talks to the cluster, shown in black.](../images/openshift-developer-sandbox/1796031172830-136314812.png)

*Two minutes from sign up to a working terminal.*

1. Open the Sandbox page, click to start, and log in with your Red Hat account.
2. Verify your phone number with the code you receive.
3. Launch the OpenShift console from the Sandbox dashboard.
4. Click your user name at the top right, choose **Copy login command**, then **Display Token**.
5. Paste the `oc login` line into your terminal. Install `oc` from the console's help menu, under Command line tools, if you do not have it.

```bash
oc login --token=sha256~REDACTED --server=https://api.sandbox-m3.1530.p1.openshiftapps.com:6443
oc whoami
oc project
```

*The token is a personal secret that expires. Never paste it into chat groups or commit it to Git.*

```plaintext
Logged into "https://api.sandbox-m3.1530.p1.openshiftapps.com:6443" as "advik" using the token provided.

You have one project on this server: "advik-dev"

Using project "advik-dev".
advik
Using project "advik-dev" on server "https://api.sandbox-m3.1530.p1.openshiftapps.com:6443".
```

The cluster address above is an example; yours will name a different Sandbox cluster.

---

## 4. Checking Your Limits From the Terminal

Before deploying, Advik checked what the account could and could not do. `oc auth can-i` answers permission questions without trial and error.

```bash
oc auth can-i create deployments
oc auth can-i create buildconfigs
oc auth can-i list nodes
oc new-project advik-test
```

```plaintext
yes
yes
Warning: resource 'nodes' is not namespace scoped

no
Error from server (Forbidden): You may not request a new project via this API.
```

Resource limits come from a **ResourceQuota** and a **LimitRange** on your project. If a pod asks for more than is left, it is rejected or never created, and the reason shows up in events.

```bash
oc get resourcequota
oc describe limitrange
```

![How a Sandbox account is laid out, from top to bottom. A shared Sandbox cluster run by Red Hat, shown in black, holds your only project, advik-dev, highlighted in yellow, and other users' projects in grey. Your project has a ResourceQuota that caps CPU, memory and storage, and RBAC that gives edit rights but no admin. Both apply to your pods, which are idled after hours of running.](../images/openshift-developer-sandbox/1796031173814-195662376.png)

*Your project is fenced by a quota and by RBAC on a cluster many people share.*

Quota names and numbers change over time, so read them from your own project rather than from a blog post. Two rules matter most: keep requests small, and keep the replica count low.

---

## 5. Deploying Your First App From Git

The Sandbox ships the standard builder image streams in the `openshift` namespace, so Source to Image (S2I) works out of the box. Advik started with the public Node.js sample from the sclorg project. These outputs come from a Sandbox cluster in late 2026; your IDs and timings will differ.

```bash
oc new-app nodejs:20-ubi9~https://github.com/sclorg/nodejs-ex --name=hello-node
oc logs -f buildconfig/hello-node
```

*The part before `~` is the builder image; the part after is the Git repository. S2I builds an image without a Dockerfile.*

```plaintext
--> Found image 7a1e0c4 (5 days old) in image stream "openshift/nodejs" under tag "20-ubi9" for "nodejs:20-ubi9"

--> Creating resources ...
    imagestream.image.openshift.io "hello-node" created
    buildconfig.build.openshift.io "hello-node" created
    deployment.apps "hello-node" created
    service "hello-node" created
--> Success
    Build scheduled, use 'oc logs -f buildconfig/hello-node' to track its progress.
...
Successfully pushed image-registry.openshift-image-registry.svc:5000/advik-dev/hello-node@sha256:4be1...
Push successful
```

```bash
oc create route edge hello-node --service=hello-node
oc get route hello-node -o jsonpath='{.spec.host}{"\n"}'
```

```plaintext
route.route.openshift.io/hello-node created
hello-node-advik-dev.apps.sandbox-m3.1530.p1.openshiftapps.com
```

Open that host with `https://` in front, and the sample page loads with a valid certificate from the cluster's wildcard domain. The same app also appears in the console under Topology, where you can view logs and open a terminal in the pod.

---

## 6. A Practice Routine That Fits the Quota

Advik's real goal was a Spring Boot API for the interview demo. The Deployment below keeps requests small so two replicas fit comfortably inside the quota.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quotes-api
  labels:
    app: quotes-api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: quotes-api
  template:
    metadata:
      labels:
        app: quotes-api
    spec:
      containers:
        - name: quotes-api
          image: quay.io/advik/quotes-api:0.3.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            initialDelaySeconds: 10
          resources:
            requests:
              cpu: 50m
              memory: 256Mi
            limits:
              memory: 384Mi
          securityContext:
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            capabilities:
              drop:
                - ALL
            seccompProfile:
              type: RuntimeDefault
```

*quotes-api.yaml: small requests, a memory limit, a readiness probe and a security context that passes restricted-v2.*

```bash
oc apply -f quotes-api.yaml
oc expose deployment/quotes-api --port=8080
oc create route edge quotes-api --service=quotes-api
oc get pods -l app=quotes-api
```

```plaintext
deployment.apps/quotes-api created
service/quotes-api exposed
route.route.openshift.io/quotes-api created
NAME                          READY   STATUS    RESTARTS   AGE
quotes-api-5c9d7f6b8d-9wq2m   1/1     Running   0          41s
quotes-api-5c9d7f6b8d-tz4kp   1/1     Running   0          41s
```

Sandbox apps do not run forever. Deployments are scaled to zero after they have been running for a while, a limit that has stood at 12 hours for a long time. When you come back, scale them up again with `oc scale deployment/quotes-api --replicas=2`.

To practise again from a clean state without losing Secrets you created by hand, Advik kept a small reset script.

```bash
#!/bin/bash
set -euo pipefail

project="$(oc project -q)"
echo "Cleaning project ${project}"

oc delete all --selector app=quotes-api --ignore-not-found
oc delete all --selector app=hello-node --ignore-not-found

oc get all
oc describe quota | grep -E 'Name:|memory|cpu'
```

*reset-sandbox.sh: deletes the practice apps by label, then shows what is left and how much quota is in use.*

---

## 7. Advik's Interview Demo

On day 19 Advik ran the full flow twice from a clean project, timing each run. On interview day the panel asked for a live deploy, and Advik shared the Sandbox console.

1. **Log in:** copied a fresh token, because the old one had expired overnight.
2. **Deploy from Git:** cloned the quotes-api repository and ran `oc apply -f quotes-api.yaml`.
3. **Expose safely:** an edge Route, then opened the HTTPS URL in the browser.
4. **Break it on purpose:** set the memory limit to 64Mi and showed `OOMKilled` in `oc describe pod`.
5. **Fix and explain:** restored 384Mi, then walked through quota, limits and why the readiness probe matters.

> 💡 **What changed**
> 
> Advik did not need a bigger laptop or a cloud bill. A free shared project was enough to practise the developer side of OpenShift every evening for three weeks, and the routine of deploy, break and fix turned into a confident twelve minute demo. The offer letter came a week later.

---

## 8. Common Myths

**✅ Pros**

- Reality: it is a real OpenShift cluster with the same console, oc and APIs you meet at work.
- Reality: it costs nothing and needs no credit card, only a Red Hat account and phone check.
- Reality: it is great for developer workflows, but admin topics need OpenShift Local or a full cluster.
- Reality: when 30 days end you can sign up again, though your old project content is gone.

**❌ Cons**

- Myth: the Sandbox is a fake simulator that only looks like OpenShift.
- Myth: you need a paid subscription before you can touch OpenShift.
- Myth: you can practise installing Operators and managing nodes in the Sandbox.
- Myth: once the trial ends you can never use it again.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying big resource requests from blog posts | Pods are rejected because the quota is exceeded | Request small amounts and check oc get resourcequota |
| Running oc new-project | Forbidden error, then confusion | Work inside the one project you are given |
| Storing the only copy of YAML in the Sandbox | Everything is lost when access expires | Keep YAML and code in a Git repository |
| Sharing a screenshot with the login token | Anyone can act as you until it expires | Crop tokens out and log in again if leaked |
| Thinking a stopped app is broken | Hours lost debugging an idled Deployment | Check replicas and scale back up first |

---

## 10. Interview Questions on This Topic

Nobody asks "what is the Sandbox" in isolation. They ask about the ideas it shows you: multi tenancy, quotas and permissions.

| Question | What a strong answer includes |
|---|---|
| How did you practise OpenShift? | Developer Sandbox or OpenShift Local, what you built, what you broke and fixed |
| A pod is not created and events say exceeded quota. Why? | ResourceQuota on the project, requests too large, check oc describe quota |
| Why can a developer not create projects on some clusters? | Self provisioning is disabled through RBAC; admins create projects |
| Project vs namespace? | A project is a namespace with extra OpenShift metadata and request rules |
| How do you check your own permissions? | oc auth can-i, with the verb and resource |

#### A weak answer and a strong one

> I watched some videos on OpenShift and I know the basic commands.

> I practised on the Red Hat Developer Sandbox, which gives one project on a shared cluster with a ResourceQuota and no admin rights. I deployed a Spring Boot API with S2I and a Deployment, exposed it with an edge Route, and on purpose set a 64Mi memory limit to see OOMKilled and fix it. For admin topics like Operators I used OpenShift Local.

The strong answer is specific, shows real hands on work and knows where the Sandbox stops.

---

## 11. Try This Today

All of this is free and takes about 30 minutes.

- **Sign up:** create a Red Hat account and start the Developer Sandbox from `developers.redhat.com/developer-sandbox`.
- **Connect:** copy the login command from the console and run `oc whoami` and `oc project`.
- **Explore limits:** run `oc auth can-i list nodes`, `oc get resourcequota` and try `oc new-project` to see the error yourself.
- **Deploy:** build `https://github.com/sclorg/nodejs-ex` with `oc new-app`, add an edge Route and open it in the browser.
- **Break and fix:** set a tiny memory limit with `oc set resources deployment/hello-node --limits=memory=32Mi`, read the events, then restore it.

---

## 12. Key Takeaways

- The Developer Sandbox is a free, 30 day OpenShift project on a shared cluster that Red Hat runs.
- You get one project with a quota and edit rights, but no admin access, Operators or extra projects.
- Use oc auth can-i and oc get resourcequota to understand your limits before deploying.
- Apps are idled after hours of running, so scale them back up instead of debugging them.
- Keep everything in Git, because Sandbox content disappears when access ends.
- Next up is **Dev Spaces**, which gives you a full browser based IDE running inside OpenShift, and you can try it from the same Sandbox.
