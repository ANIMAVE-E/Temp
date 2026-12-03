# What is OpenShift

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-what-is-openshift

Aadhya was a backend developer at a lending company in Mumbai. The loan application platform ran on 18 virtual machines in the company's data centre, and every Friday night two engineers released new code by following a 14 step document: copy the JAR, stop the service, edit a config file, restart, check the load balancer, repeat on the next VM. A release took about three hours.

One Friday a step was missed on two of the VMs. Half the servers ran the new code and half ran the old one, and the loan approval API returned errors for 50 minutes. Around 12,000 customers saw a failed application screen. The following Monday the CTO announced that the company had bought Red Hat OpenShift, and Aadhya was asked to move the loan API onto it first. Aadhya had used Docker once and had never heard the word OpenShift before that meeting.

![Map of this topic. A black header node reads What is OpenShift and points to six parts. The platform, Kubernetes packaged. Why pick it, security and support. What is inside, router, registry and console. First app, from Git to a Route. Where it runs, on premises and cloud. Interview questions, what they really ask.](../images/openshift-what-is-openshift/1796033649243-455497552.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Actually Is

> 💡 **In one line**
> 
> Red Hat OpenShift is an enterprise application platform built on Kubernetes: it bundles Kubernetes with its own operating system, networking, routing, image registry, monitoring, security rules, developer tools and a web console, and lets you run and upgrade all of it as one supported product on your own servers or in the cloud.

Containers package an app with everything it needs. Kubernetes runs those containers across many machines, restarts them when they fail and scales them up and down. But a bare Kubernetes cluster is like a car engine on a stand: powerful, but you still need to add the wheels, the dashboard and the seat belts yourself.

OpenShift is the whole car. Red Hat picks, tests and supports every part, and keeps them working together from one release to the next. Red Hat, now part of IBM, first launched OpenShift in 2011. Version 3 in 2015 rebuilt it on Docker and Kubernetes, and version 4 in 2019 added an immutable node OS and Operators that manage the platform itself. Every version 4 release is a certified Kubernetes distribution.

> Kubernetes gives you the building blocks. OpenShift gives you a platform that a bank or a telecom company is willing to run production on.

---

## 2. Why Companies Pick OpenShift

You will find OpenShift most often in banks, insurance, telecom, government and large IT services companies. The reasons are practical.

| Need | How OpenShift answers it |
|---|---|
| Run in our own data centre | Installs on bare metal, VMware vSphere and OpenStack as well as public clouds |
| Strict security and audits | Pods run as non root by default, with built in login and role based access |
| One vendor to call at 3 AM | Red Hat supports the whole stack, from node OS to Kubernetes to add ons |
| Same platform everywhere | The same oc commands and YAML work on premises, on AWS and on Azure |
| Developers who are not Kubernetes experts | Web console, Git to running app builds, and templates |
| Safe upgrades | The whole platform upgrades together through a tested update path |

The trade off is cost and opinions. OpenShift is a paid subscription, and it makes choices for you, such as which network plugin and which security rules. Smaller teams on a single cloud often prefer a managed Kubernetes service like EKS, AKS or GKE.

---

## 3. What Is Inside the Box

Here are the main parts you get on day one of a standard OpenShift Container Platform cluster.

- **Kubernetes:** the core scheduler and API, exactly as upstream.
- **RHCOS:** Red Hat Enterprise Linux CoreOS, a minimal OS for every node, with CRI-O as the container runtime.
- **OVN-Kubernetes:** the network plugin that connects all pods and enforces NetworkPolicies.
- **Router:** HAProxy based pods that publish apps on HTTPS URLs through Routes.
- **Internal image registry:** stores images built inside the cluster.
- **Monitoring:** Prometheus, Alertmanager and dashboards, preinstalled.
- **OAuth server:** logs users in through LDAP, Active Directory, OIDC or other identity providers.
- **Web console and OperatorHub:** a UI for admins and developers, and a catalogue of add ons such as GitOps and Pipelines.

![Layers of OpenShift from top to bottom. Developer experience, the web console, oc and builds. Platform services, the router, registry and monitoring. Operators that install and upgrade everything, in yellow. Kubernetes with scheduling, Pods and Services, in yellow. RHCOS nodes with CRI-O and the kubelet. At the bottom, a black node for any infrastructure, bare metal, VMware or cloud.](../images/openshift-what-is-openshift/1796033650325-561095295.png)

*Operators sit between Kubernetes and the platform services and keep every layer installed and up to date.*

---

## 4. Where OpenShift Runs

The same platform comes in several forms. The next module covers editions in detail; for now, know the names you will hear.

| Form | Who runs the cluster | Typical use |
|---|---|---|
| OpenShift Container Platform | Your team | Own data centre or your own cloud accounts |
| Red Hat OpenShift Service on AWS (ROSA) | Red Hat and AWS | Managed OpenShift billed through AWS |
| Azure Red Hat OpenShift (ARO) | Microsoft and Red Hat | Managed OpenShift on Azure |
| OpenShift Dedicated | Red Hat | Managed clusters on AWS or Google Cloud |
| OpenShift Local | You, on a laptop | Learning and local testing |
| OKD | You, with community support | Free community distribution |

---

## 5. Your First App on OpenShift

This is what Aadhya ran in the first week. OpenShift can take a Git repository, build an image with **Source to Image (S2I)** and deploy it, without a Dockerfile. The outputs below are from an OpenShift 4.19 cluster; image IDs, tags and names will differ on yours.

```bash
oc login --server=https://api.ocp.example.com:6443 --web
oc new-project loans-dev
oc new-app nodejs~https://github.com/sclorg/nodejs-ex.git --name=loan-api
```

*Log in, create a project, then build and deploy a Node.js app straight from Git. The part before the tilde names the builder image.*

```plaintext
--> Found image 3f9a1c2 (9 days old) in image stream "openshift/nodejs" under tag "22-ubi9" for "nodejs"

--> Creating resources ...
    imagestream.image.openshift.io "loan-api" created
    buildconfig.build.openshift.io "loan-api" created
    deployment.apps "loan-api" created
    service "loan-api" created
--> Success
    Build scheduled, use 'oc logs -f buildconfig/loan-api' to track its progress.
    Run 'oc status' to view your app.
```

```bash
oc get pods
oc create route edge loan-api --service=loan-api --port=8080-tcp
oc get route loan-api
```

*Once `oc logs -f buildconfig/loan-api` shows the push finished, check the pods, then publish the app on an HTTPS URL.*

```plaintext
NAME                        READY   STATUS      RESTARTS   AGE
loan-api-1-build            0/1     Completed   0          2m41s
loan-api-6b8d9f7c5d-7kq2m   1/1     Running     0          58s
route.route.openshift.io/loan-api created
NAME       HOST/PORT                                  PATH   SERVICES   PORT       TERMINATION   WILDCARD
loan-api   loan-api-loans-dev.apps.ocp.example.com           loan-api   8080-tcp   edge          None
```

Four objects did the work: a **BuildConfig** built the image, an **ImageStream** tracked it in the internal registry, a **Deployment** ran it and a **Service** gave it a stable name. The **Route** then put it on the internet with TLS handled by the router.

![Source to running app in two rows. First row: a Git repository holding the loan-api source code, then a yellow S2I build that combines a builder image with the code, then the internal registry where the new image is tagged. Second row: a Deployment rolls out new pods, then a Service gives a stable name on port 8080, then a black Route gives users an HTTPS URL.](../images/openshift-what-is-openshift/1796033651034-371436910.png)

*From a Git URL to a public HTTPS endpoint, all inside the cluster.*

For production, teams keep the Deployment in Git as YAML instead of relying on commands. This is the shape Aadhya's team committed, using the internal registry address.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: loan-api
  namespace: loans-dev
spec:
  replicas: 3
  selector:
    matchLabels:
      app: loan-api
  template:
    metadata:
      labels:
        app: loan-api
    spec:
      containers:
        - name: loan-api
          image: image-registry.openshift-image-registry.svc:5000/loans-dev/loan-api:latest
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
          readinessProbe:
            httpGet:
              path: /
              port: 8080
```

*Three replicas, resource requests, and a readiness probe so traffic only reaches pods that are ready. This is plain Kubernetes YAML, which OpenShift runs as is.*

> **Note**
> 
> Notice that nothing in that YAML is OpenShift specific. OpenShift adds the build, the registry, the router and the security around it, but your workloads stay standard Kubernetes.

---

## 6. Aadhya's Release, Replayed Properly

Six weeks later, the Friday release looked completely different.

1. **Merge to main:** a pull request is reviewed and merged in Git.
2. **Build:** a pipeline triggers a build that produces a new image in the registry.
3. **Roll out:** the Deployment replaces pods one at a time, and the readiness probe holds traffic until each new pod is healthy.
4. **Check:** `oc rollout status deployment/loan-api` confirms all 3 replicas are updated.
5. **Roll back if needed:** `oc rollout undo deployment/loan-api` returns to the previous version in under a minute.
6. **Watch:** the built in monitoring shows error rates and latency in the console.

> 💡 **What changed**
> 
> The 14 step document disappeared. Every pod now runs the same image, so the half old and half new problem cannot happen. A release takes about 6 minutes instead of three hours, and a bad release is undone with one command instead of a night of SSH sessions.

---

## 7. Common Myths

**✅ Pros**

- Reality: OpenShift runs standard Kubernetes, so the skills transfer both ways.
- Reality: it runs on premises, on AWS, Azure, Google Cloud and IBM Cloud.
- Reality: OKD, OpenShift Local and the Developer Sandbox let you learn for free.
- Reality: developers can deploy from Git without writing a Dockerfile or much YAML.

**❌ Cons**

- Myth: OpenShift is a separate technology that replaces Kubernetes.
- Myth: OpenShift only runs in a company's own data centre.
- Myth: you need a paid subscription before you can practise.
- Myth: only Kubernetes experts can deploy anything on it.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Treating OpenShift as just a VM host | Apps are deployed by hand and drift again | Keep Deployments in Git and let the platform roll out |
| Using images that need root | Pods crash with permission denied | Use images built to run as a non root user |
| Deploying everything into one project | Teams step on each other's resources | One project per app and environment |
| Skipping readiness probes | Users hit pods that are still starting | Add a readiness probe to every Deployment |
| Clicking changes in the console only | Nobody can see or repeat what changed | Use the console to learn, Git to change |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is OpenShift? | Red Hat's enterprise Kubernetes platform: Kubernetes plus OS, networking, router, registry, monitoring, security, console |
| Who uses it and why? | Regulated and large companies: on premises support, security defaults, one supported stack |
| What is a Route? | OpenShift object that exposes a Service on a host name through the built in router |
| What is S2I? | Source to Image: builds a runnable image from source code using a builder image |
| Managed options? | ROSA on AWS, ARO on Azure, OpenShift Dedicated; OKD is the community version |

#### A weak answer and a strong one

> OpenShift is a tool from Red Hat for running containers, kind of like Docker.

> OpenShift is Red Hat's Kubernetes platform. It packages certified Kubernetes with RHCOS nodes, OVN networking, a router for Routes, an internal registry, monitoring, OAuth and a console, all managed by Operators and upgraded as one product. It runs on premises or as ROSA and ARO. In my last project we moved a loan API from hand managed VMs to OpenShift and cut releases from three hours to about six minutes.

The strong answer separates OpenShift from Kubernetes, lists what it adds, knows where it runs, and closes with a measurable result.

---

## 10. Try This Today

Deploy your first app on OpenShift in about 20 minutes, for free.

- **Get access:** sign up for the Developer Sandbox for Red Hat OpenShift with a free Red Hat account. You get projects on a shared cluster for 30 days.
- **Log in:** open the web console, click your user name, choose *Copy login command*, and paste the `oc login` line into your terminal.
- **Deploy:** run `oc new-app nodejs~https://github.com/sclorg/nodejs-ex.git --name=hello` and follow the build with `oc logs -f buildconfig/hello`.
- **Publish:** run `oc create route edge hello --service=hello`, open the URL from `oc get route hello`, then scale with `oc scale deployment/hello --replicas=2`.

---

## 11. Key Takeaways

- OpenShift is Red Hat's enterprise platform built on certified Kubernetes.
- It adds RHCOS, networking, a router, a registry, monitoring, login, a console and Operators that manage it all.
- It runs on premises and in the cloud, including managed forms like ROSA and ARO.
- S2I and oc new-app take code from Git to a running app; a Route gives it an HTTPS URL.
- Your workloads stay standard Kubernetes YAML, so the skills carry over.
- Next up is **OpenShift vs Kubernetes**, which compares the two side by side and explains the security defaults that surprise most people on their first deploy.
