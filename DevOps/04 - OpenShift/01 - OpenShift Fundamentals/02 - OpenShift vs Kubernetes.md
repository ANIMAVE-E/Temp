# OpenShift vs Kubernetes

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-vs-kubernetes

Yuvan was a DevOps engineer at a health insurance company in Chennai. For three years the claims platform ran on Amazon EKS: 12 microservices, a React frontend and about 60 pods handling 9,000 claims a day. Then the compliance team decided that patient data had to stay in the company's own data centre, and the platform team there already ran Red Hat OpenShift. Yuvan was given one week to move everything across.

The plan sounded simple. OpenShift is Kubernetes, the Helm charts already existed, so it should be a copy and paste job. On the first deploy, 7 of the 12 services went into `CrashLoopBackOff`. The frontend logged *Permission denied*, two Node.js services could not write temp files, and none of the Ingress objects used the controller the charts expected. Three days of the week were gone before Yuvan understood that OpenShift is Kubernetes, but with very different defaults.

![Map of this topic. A black header node reads OpenShift vs Kubernetes and points to six parts. The real difference, a distribution, not a fork. What stays the same, Pods, Services and kubectl. Security defaults, SCCs and random UIDs. Routes vs Ingress, exposing apps. oc and Projects, tools and extras. Interview questions, what they really ask.](../images/openshift-openshift-vs-kubernetes/1796033511156-516337331.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Difference Actually Is

> 💡 **In one line**
> 
> Kubernetes is the open source container orchestration engine, while OpenShift is a Kubernetes distribution from Red Hat that packages a certified Kubernetes with its own OS, stricter security defaults, built in networking, ingress, registry, monitoring, developer tools and paid enterprise support.

Think of Kubernetes as an engine. It schedules containers, restarts them and connects them, but it leaves many choices to you: which network plugin, which ingress controller, how users log in, where images are stored, how the cluster is upgraded. Managed services like EKS, AKS and GKE make some of those choices for you.

OpenShift makes nearly all of them, and makes them in a security first way. It is not a fork. Every OpenShift release is built on a specific upstream Kubernetes version and passes the CNCF conformance tests. Its free community version is called **OKD**.

> Everything you know about Kubernetes still works on OpenShift. Some things you got away with on Kubernetes do not.

---

## 2. What Stays Exactly the Same

Most of Yuvan's knowledge carried over without changes.

- **Core objects:** Pods, Deployments, StatefulSets, Services, ConfigMaps, Secrets, Jobs and PersistentVolumeClaims work exactly as upstream.
- **kubectl:** works against an OpenShift cluster. The `oc` client also includes every kubectl command.
- **Helm and GitOps:** Helm charts and Argo CD apps deploy the same way, as long as the pods respect the security rules.
- **Scheduling:** requests, limits, taints, tolerations, affinity and autoscaling behave the same.

![Layers of OpenShift from top to bottom. Developer tools, the web console, builds and oc new-app. Platform services, the router, registry and monitoring. Security defaults, SCCs, OAuth and Projects, in yellow. Certified Kubernetes with Pods, Deployments and Services, in yellow. At the bottom, a black node for RHCOS nodes managed by Operators.](../images/openshift-openshift-vs-kubernetes/1796033512530-522443571.png)

*Everything above the Kubernetes layer is what OpenShift adds.*

---

## 3. Side by Side

| Area | Plain Kubernetes | OpenShift |
|---|---|---|
| Node OS | Any Linux you choose | RHCOS, managed by the Machine Config Operator |
| Pod security | Pod Security Admission, not enforced unless you label namespaces | SCCs enforced by default; pods get restricted-v2 |
| Network plugin | You pick one, such as Calico, Cilium or Flannel | OVN-Kubernetes installed by default |
| Exposing apps | Install an ingress controller yourself | Router built in; Routes and Ingress both work |
| Login | Certificates or your cloud's IAM | Built in OAuth server with LDAP, OIDC and other providers |
| Image registry | External, such as ECR or Docker Hub | Internal registry plus ImageStreams |
| Monitoring | Add Prometheus yourself | Prometheus and Alertmanager preinstalled |
| Web console | None built in | Admin and developer console included |
| Upgrades | Upgrade control plane, nodes and add ons separately | One click or one command upgrades the whole stack |
| Cost | Free; you pay for infrastructure and your time | Subscription with Red Hat support; OKD is free |

---

## 4. Security Defaults: SCCs and Random UIDs

This is the difference that broke Yuvan's week. OpenShift uses **Security Context Constraints (SCCs)** to decide what a pod may do. Unless someone grants more, pods get the `restricted-v2` SCC: no root user, all Linux capabilities dropped, no privilege escalation and the default seccomp profile.

Even stranger for newcomers, the container does not run as the user in the image. Each namespace has a UID range, and the pod gets an arbitrary UID from it, with the root *group* (GID 0) as its group. Here is what the frontend logged. The output is from the nginx image on OpenShift 4.19; your timestamps will differ.

```bash
oc logs deploy/claims-frontend --tail=2
```

```plaintext
2026/11/18 10:42:07 [emerg] 1#1: mkdir() "/var/cache/nginx/client_temp" failed (13: Permission denied)
nginx: [emerg] mkdir() "/var/cache/nginx/client_temp" failed (13: Permission denied)
```

```bash
oc get pod claims-api-6d9c7b8f5-q4xkz -o jsonpath='{.metadata.annotations.openshift\.io/scc}{"\n"}{.spec.containers[0].securityContext.runAsUser}{"\n"}'
```

*Shows which SCC admitted the pod and which UID it was given.*

```plaintext
restricted-v2
1000680000
```

The fix is not to grant the `anyuid` or `privileged` SCC. The fix is to build images that work with any UID: listen on a port above 1024, and give the root group the same rights as the owner on every folder the app writes to.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
RUN chgrp -R 0 /app && chmod -R g=u /app
USER 1001
EXPOSE 8080
CMD ["node", "server.js"]
```

*chgrp and chmod g=u let any UID in group 0 write to /app. The app listens on 8080, so no root is needed.*

For the frontend, Yuvan switched to the `nginxinc/nginx-unprivileged` image, which listens on 8080 and is built to run with an arbitrary UID.

![Why a pod fails on OpenShift, in two rows. First row: a pod is created with the same YAML as EKS, then the yellow SCC admission step picks restricted-v2, then the pod gets a random UID like 1000680000. Second row: the image expects root and writes to /app, then a grey node shows permission denied and CrashLoopBackOff, then a black node says fix the image with group 0 permissions and port 8080.](../images/openshift-openshift-vs-kubernetes/1796033514160-303472315.png)

*The same manifest behaves differently because OpenShift changes who the container runs as.*

---

## 5. Exposing Apps: Ingress vs Route

On EKS, Yuvan's charts created Ingress objects for a controller installed separately. OpenShift has a router built in and its own object called a **Route**, which existed before Kubernetes Ingress was stable. OpenShift also accepts standard Ingress objects and turns them into Routes for you, as long as the ingress class matches or is left out.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: claims-api
  namespace: claims
spec:
  host: claims-api.apps.ocp.example.com
  to:
    kind: Service
    name: claims-api
  port:
    targetPort: 8080
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*An edge Route: the router ends TLS and forwards plain HTTP to the Service on port 8080, redirecting any HTTP visitor to HTTPS.*

You can also create the same thing in one command: `oc create route edge claims-api --service=claims-api --port=8080`. Without a host, OpenShift builds one from the route name, the namespace and the cluster's apps domain.

---

## 6. oc, Projects and the Built In Extras

The `oc` client is kubectl plus OpenShift commands. The ones Yuvan used most in the first week:

```bash
oc login --server=https://api.ocp.example.com:6443 --web
oc new-project claims
oc get route -n claims
oc adm policy who-can create pods -n claims
```

*Log in through the OAuth server, create a project, list routes, and check who has a permission.*

- **Projects:** a Project is a namespace with extra metadata and access rules. Regular users can create one with `oc new-project` if the cluster allows self provisioning.
- **Builds and ImageStreams:** OpenShift can build images inside the cluster with BuildConfigs and track image tags with ImageStreams, though many teams build in CI instead.
- **OperatorHub:** add ons like GitOps, Pipelines and logging install as Operators from the console.
- **Support lifecycle:** Red Hat supports each minor release for a fixed period, with longer Extended Update Support on even numbered releases, which matters to banks and insurers.

> **Note**
> 
> A useful rule: if a Kubernetes tutorial needs root, a privileged container or a hostPath volume, expect it to fail on OpenShift until someone grants an SCC. Ask why before asking for the grant.

---

## 7. Yuvan's Migration, Done Properly

With the differences clear, the remaining services moved in two days.

1. **Scan the images:** list every container that runs as root, binds a port below 1024 or writes outside a volume.
2. **Fix the Dockerfiles:** port 8080, `chgrp -R 0` and `chmod -R g=u` on writable folders, a numeric `USER`.
3. **Remove hard coded UIDs:** delete `runAsUser: 0` and fixed UIDs from the Helm values so OpenShift can assign one.
4. **Swap the ingress:** drop the old ingress class from the charts so the router serves them, or template Routes directly.
5. **Use the built ins:** point dashboards at the preinstalled monitoring stack instead of a separate Prometheus.
6. **Test in a project first:** deploy to a staging project under `restricted-v2` and fix every crash before production.

> 💡 **What changed**
> 
> The Kubernetes knowledge was never the problem. The images assumed root and the charts assumed a specific ingress controller. Once Yuvan treated OpenShift as Kubernetes with security switched on, all 12 services ran under restricted-v2 with no special SCC, which also made the compliance review much easier.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift is certified Kubernetes, and your YAML mostly works unchanged.
- Reality: Ingress objects work on OpenShift; the router turns them into Routes.
- Reality: OKD is the free community distribution, and Developer Sandbox is free to try.
- Reality: kubectl works fine; oc simply adds OpenShift commands.

**❌ Cons**

- Myth: OpenShift is a fork, so Kubernetes skills do not transfer.
- Myth: you must rewrite every Ingress as a Route before moving.
- Myth: you cannot learn OpenShift without paying for a subscription.
- Myth: you must stop using kubectl on an OpenShift cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting anyuid to make a pod start | Containers run as root and the audit flags it | Fix the image to work with any UID |
| Hard coding runAsUser in manifests | Pod is rejected because the UID is outside the range | Leave runAsUser unset and let OpenShift pick |
| Listening on port 80 inside the container | Bind fails without root | Listen on 8080 and map it in the Service |
| Keeping an ingress class the cluster lacks | No Route is created, app is unreachable | Remove the class or use a Route |
| Installing a second Prometheus by habit | Double resource use and confusing alerts | Use the built in monitoring stack |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Is OpenShift a fork of Kubernetes? | No, a certified distribution built on upstream Kubernetes with added components |
| Why do some images fail on OpenShift? | restricted-v2 SCC, arbitrary UID with GID 0, no root, ports below 1024 need privileges |
| Route vs Ingress? | Route is OpenShift's object served by the built in router; Ingress also works and becomes a Route |
| oc vs kubectl? | oc includes kubectl and adds login, projects, builds and admin commands |
| When choose plain Kubernetes? | Small teams, cloud native managed services, cost limits, full control over each component |

#### A weak answer and a strong one

> OpenShift is Red Hat's version of Kubernetes with a nicer UI.

> OpenShift is a certified Kubernetes distribution. It keeps all the core objects, and adds RHCOS nodes, enforced SCCs, OAuth, a built in router with Routes, an internal registry, monitoring and whole stack upgrades. The practical difference is security: pods run as a random non root UID by default. When I moved 12 services from EKS, I fixed the images for group 0 permissions and port 8080 instead of granting anyuid.

The strong answer names concrete additions, points to the security default that matters most, and shows a real migration decision.

---

## 11. Try This Today

See the security difference yourself in about 30 minutes, for free.

- **Get a cluster:** sign up for the Developer Sandbox for Red Hat OpenShift, which gives you a free project in a shared cluster, or run OpenShift Local on your laptop.
- **Break it:** run `oc create deployment web --image=nginx:1.27` and watch `oc logs deploy/web` show the permission error.
- **Fix it:** run `oc create deployment web2 --image=nginxinc/nginx-unprivileged:1.27`, then `oc expose deployment web2 --port=8080` and `oc create route edge web2 --service=web2`.
- **Compare:** run the same nginx image on kind or minikube, where it starts as root without complaint, and note why.

---

## 12. Key Takeaways

- OpenShift is a certified Kubernetes distribution, not a fork; core objects and kubectl work the same.
- It adds RHCOS, OVN-Kubernetes, a router, a registry, monitoring, OAuth, a console and whole stack upgrades.
- The biggest practical difference is security: restricted-v2 and an arbitrary UID with group 0.
- Build images that listen above port 1024 and grant group 0 write access, instead of granting anyuid.
- Routes are OpenShift's way to expose apps, and standard Ingress objects are converted into Routes.
- Next up is **OpenShift architecture**, which opens up the control plane, nodes and Operators so you know exactly which component does what.
