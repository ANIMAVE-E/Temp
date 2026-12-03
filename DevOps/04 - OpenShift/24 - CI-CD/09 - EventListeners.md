# EventListeners

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-eventlisteners

Aadhya was a platform engineer at a digital lending company in Chennai that disburses around 2,500 small loans a day. The CI setup had grown one repository at a time, and by mid year there were 26 EventListeners in the `lending-ci` namespace, one per repo. Each had its own pod, its own Route over plain HTTP and its own webhook in GitHub.

Then two things happened in the same week. A security audit flagged 26 public HTTP endpoints that accepted POST requests. And during a Saturday node maintenance window, every listener pod on the drained node was restarting when developers merged fixes. GitHub waits about 10 seconds for a webhook reply and then gives up, so 11 merges never started a pipeline. Two of them were urgent fixes for the loan repayment service, and nobody noticed until Monday. Aadhya had to make event delivery boring, secure and reliable.

![Map of this topic. A black header node says EventListeners and points to six parts. What a listener is, the HTTP front door. What gets created, a Deployment and a Service. Writing the YAML, with selectors, replicas and RBAC. Exposing it safely with a TLS Route and a network policy. Tracing one event, Aadhya's missed deploys. And interview questions, what they really ask.](../images/openshift-eventlisteners/1796032485442-616304554.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an EventListener Is

> 💡 **In one line**
> 
> An EventListener is a Tekton Triggers resource that runs an HTTP server inside your namespace, receives events such as webhooks, passes each one through the matching Triggers and their interceptors, and creates the resulting resources like PipelineRuns using its own service account.

In the last topic you built the pieces that decide what happens to an event: interceptors, bindings and templates. The EventListener is the part that actually exists as running software. It is the only piece with a pod, an IP address and a URL.

That makes it different from the other Triggers resources. A TriggerBinding is just configuration. An EventListener needs capacity, health, network access and permissions, just like any other service you run on OpenShift.

---

## 2. What Gets Created in the Cluster

When you create an EventListener named `platform-listener`, the Triggers controller creates two ordinary Kubernetes objects for it, both with an `el-` prefix:

- **Deployment el-platform-listener:** runs the listener process, often called the sink, which receives events and processes Triggers.
- **Service el-platform-listener:** a ClusterIP Service with port 8080, named `http-listener`, for events, and port 9000 for metrics.

Nothing outside the cluster can reach it yet. On OpenShift you add a Route yourself.

```bash
oc get deploy/el-platform-listener svc/el-platform-listener -n lending-ci
```

On an OpenShift 4 cluster the output looks like this; your IPs and ages will differ:

```plaintext
NAME                                   READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/el-platform-listener   2/2     2            2           3d

NAME                           TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)             AGE
service/el-platform-listener   ClusterIP   172.30.84.117   <none>        8080/TCP,9000/TCP   3d
```

```bash
oc get eventlistener platform-listener -n lending-ci \
  -o jsonpath='{.status.address.url}{"\n"}'
```

```plaintext
http://el-platform-listener.lending-ci.svc.cluster.local:8080
```

![Path of one webhook, in two rows. First row: the GitHub webhook sends an HTTPS POST, then the Route terminates edge TLS at the router, then the Service el-platform-listener on port 8080, highlighted in yellow. Second row: the listener pods, two replicas running the sink process, highlighted in yellow. Then the matching Triggers, picked by labelSelector. Finally the PipelineRun, created through the API, shown in black.](../images/openshift-eventlisteners/1796032486158-841591900.png)

*Outside traffic reaches the listener only through the Route. The listener then talks to the API server to create runs.*

---

## 3. Writing an EventListener

Aadhya replaced the 26 listeners with one shared listener. Instead of listing every Trigger inside it, the listener picks up any Trigger in the namespace that carries a label:

```yaml
apiVersion: triggers.tekton.dev/v1beta1
kind: EventListener
metadata:
  name: platform-listener
  namespace: lending-ci
spec:
  serviceAccountName: el-platform
  labelSelector:
    matchLabels:
      ci.example.in/listener: platform
  resources:
    kubernetesResource:
      replicas: 2
      spec:
        template:
          spec:
            containers:
              - resources:
                  requests:
                    cpu: 50m
                    memory: 64Mi
                  limits:
                    memory: 256Mi
```

*labelSelector finds Triggers by label. kubernetesResource sets replicas and container resources on the generated Deployment.*

- **serviceAccountName:** the identity used to read Triggers and create PipelineRuns. Every action the listener takes is checked against this account.
- **triggers:** an inline list, using `triggerRef` or full Trigger specs. Fine for one or two Triggers.
- **labelSelector:** selects separate Trigger resources by label, so teams add Triggers without editing the listener.
- **namespaceSelector:** with `matchNames`, lets one listener use Triggers from other namespaces. That needs cluster wide read permissions.
- **resources.kubernetesResource:** controls replicas, the Service type and the pod template of the generated Deployment.

Each team's Trigger then carries the label and filters on its own repository, so one push starts only that repo's pipeline:

```yaml
apiVersion: triggers.tekton.dev/v1beta1
kind: Trigger
metadata:
  name: loan-api-push
  namespace: lending-ci
  labels:
    ci.example.in/listener: platform
spec:
  interceptors:
    - ref:
        name: github
      params:
        - name: secretRef
          value:
            secretName: github-webhook-secret
            secretKey: token
        - name: eventTypes
          value:
            - push
    - ref:
        name: cel
      params:
        - name: filter
          value: >-
            body.repository.name == 'loan-api' &&
            body.ref == 'refs/heads/main'
  bindings:
    - ref: github-push-binding
  template:
    ref: build-deploy-template
```

#### Service account and RBAC

The `pipeline` service account the operator creates in each namespace is often used in examples. Aadhya preferred a dedicated account with only the listener roles. Tekton Triggers ships two ClusterRoles for this:

```bash
oc create serviceaccount el-platform -n lending-ci
oc create rolebinding el-platform-roles -n lending-ci \
  --clusterrole=tekton-triggers-eventlistener-roles \
  --serviceaccount=lending-ci:el-platform
oc create clusterrolebinding el-platform-clusterroles \
  --clusterrole=tekton-triggers-eventlistener-clusterroles \
  --serviceaccount=lending-ci:el-platform
```

*The first role lets the listener read Triggers and create Tekton resources in its namespace. The second covers cluster scoped reads such as ClusterInterceptors and ClusterTriggerBindings.*

---

## 4. Exposing It Safely

A listener only does useful work when GitHub can reach it, and that is exactly what makes it a target. Aadhya used three layers.

#### 1. An HTTPS Route

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: platform-listener
  namespace: lending-ci
spec:
  to:
    kind: Service
    name: el-platform-listener
  port:
    targetPort: http-listener
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*Edge termination: the OpenShift router handles TLS with the cluster's default certificate, and plain HTTP is redirected.*

#### 2. A NetworkPolicy, when the namespace denies by default

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-router-to-listener
  namespace: lending-ci
spec:
  podSelector:
    matchLabels:
      eventlistener: platform-listener
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              network.openshift.io/policy-group: ingress
      ports:
        - protocol: TCP
          port: 8080
```

*Only the OpenShift router may reach the listener pods on 8080. Without this rule, a default deny policy makes every webhook time out.*

#### 3. A signed webhook

The github interceptor from the last topic checks the HMAC signature on every request. In GitHub's webhook settings, Aadhya set the payload URL to the Route's HTTPS address, the content type to `application/json`, the same secret as the cluster Secret, and only the push event.

---

## 5. Tracing One Event End to End

Every accepted event gets an `eventID`, returned in the 202 reply. The listener writes it into its logs and labels every resource it creates with `triggers.tekton.dev/triggers-eventid`. That gives you a thread to pull from GitHub all the way to the run.

```bash
oc get pipelinerun -n lending-ci \
  -l triggers.tekton.dev/triggers-eventid=4f2a9c1e-8d3b-4a7e-b6f0-1c5d9e2a7b38
oc logs -l eventlistener=platform-listener -n lending-ci \
  --since=10m --prefix | grep 4f2a9c1e
```

*With two replicas, oc logs deploy/... shows only one pod. The label selector with --prefix searches both and shows which pod handled the event.*

The first command finds the run that this event created. Your names will differ:

```plaintext
NAME                      SUCCEEDED   REASON    STARTTIME   COMPLETIONTIME
loan-api-7c41d2e-m4qzt    Unknown     Running   41s
```

Other labels the listener adds, `triggers.tekton.dev/eventlistener` and `triggers.tekton.dev/trigger`, let you list every run that came from one listener or one Trigger.

![Troubleshooting flow from top to bottom. Start by checking the GitHub delivery in the Recent Deliveries tab. Then ask what came back, a status code or a timeout, highlighted in yellow. If it timed out, look at the Route or pods, replicas and NetworkPolicy, in grey. If it was 202 Accepted, search the listener logs for the eventID, in yellow. If it was 503, there are no ready pods, so check oc get deploy el-, in grey. From the listener logs, fix the Trigger: filter, binding or RBAC, shown in black.](../images/openshift-eventlisteners/1796032486747-525233721.png)

*GitHub's delivery log tells you which half of the path failed: getting to the listener, or what the listener did next.*

> **Note**
> 
> A 503 from the router usually means the Route exists but no listener pod is ready. A timeout usually means traffic never reached a pod at all. A 202 means the network is fine and the problem is inside the Trigger.

---

## 6. Aadhya's Fix, Step by Step

1. **Inventory:** listed the 26 listeners with `tkn eventlistener list` and exported each Trigger's filter and template.
2. **One listener:** created `platform-listener` with a dedicated service account, a `labelSelector` and 2 replicas.
3. **Labelled Triggers:** turned each old inline trigger into a `Trigger` resource with the shared label and a CEL filter on the repository name.
4. **Secured the path:** one edge TLS Route with HTTP redirect, a NetworkPolicy for the router, and the github interceptor on every Trigger.
5. **Spread the pods:** added a PodDisruptionBudget with `minAvailable: 1` so a node drain never takes both replicas at once.
6. **Switched GitHub:** updated the 26 webhooks to the single HTTPS URL, used Redeliver on a recent push for each repo, and deleted the old listeners and Routes.

> 💡 **What changed**
> 
> Aadhya stopped treating EventListeners as a small config file per repo and started running one as a real production service: replicas, a disruption budget, resource requests, TLS and a narrow network path. The Triggers stayed per team, but the front door became shared and dependable.

The next maintenance window drained three nodes. GitHub's delivery logs showed every push answered with 202 in under 200 milliseconds, the audit finding was closed with one HTTPS endpoint instead of 26 HTTP ones, and memory used by listener pods dropped from roughly 1.6 GiB to under 200 MiB.

---

## 7. One Listener or Many

|  | One listener per repo | One shared listener | Pipelines as Code |
|---|---|---|---|
| Pods to run | One per repo | A few replicas in total | Managed by the operator |
| Public endpoints | One per repo | One | One controller endpoint |
| Adding a repo | New listener and Route | New labelled Trigger | A Repository resource |
| Blast radius of a bad change | One repo | Every repo using it | Every repo on the shared controller |
| Good for | Small, isolated teams | A platform team serving many repos | Plain Git based workflows |

A shared listener puts more eggs in one basket, so it deserves the same care as any shared service: replicas, monitoring of its metrics port and changes reviewed in Git.

---

## 8. Common Myths

**✅ Pros**

- Reality: the listener is a normal Deployment and can be scaled, limited and protected like one.
- Reality: it creates a ClusterIP Service only; on OpenShift you add a Route for outside callers.
- Reality: the listener acts with its own service account, so missing RBAC silently stops runs.
- Reality: one listener can serve many Triggers through labelSelector and namespaceSelector.

**❌ Cons**

- Myth: an EventListener is just config, so it never needs replicas or resources.
- Myth: creating an EventListener gives you a public URL automatically.
- Myth: the listener uses the permissions of whoever sent the webhook.
- Myth: you need one EventListener for every repository.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a single replica | A node drain or restart drops webhooks, and GitHub gives up after about 10 seconds | Use 2 replicas and a PodDisruptionBudget |
| Plain HTTP Route | Payloads and signatures travel unencrypted | Use an edge TLS Route with Redirect |
| Reading logs from one pod only | The event you want was handled by the other replica | Use oc logs -l eventlistener=NAME --prefix |
| Forgetting NetworkPolicy | Default deny namespaces make every webhook time out | Allow ingress from the router namespace on 8080 |
| Custom service account with no role bindings | Events return 202 but no runs appear | Bind the two tekton-triggers-eventlistener ClusterRoles |

---

## 10. Interview Questions on This Topic

Expect these after the Triggers questions, especially for platform or SRE roles.

| Question | What a strong answer includes |
|---|---|
| What does an EventListener create? | A Deployment and a ClusterIP Service named el-NAME on port 8080 |
| How do you expose it on OpenShift? | An edge TLS Route to the http-listener port, plus a signed webhook |
| Whose permissions does it use? | Its own service account and the listener ClusterRoles |
| How do you trace one webhook? | eventID in the reply, listener logs, triggers-eventid label on runs |
| How do you make it reliable? | Replicas, PodDisruptionBudget, resource requests, monitoring |

#### A weak answer and a strong one

> The EventListener listens for webhooks from GitHub and starts the pipeline.

> An EventListener is the running part of Tekton Triggers: the controller creates an el- Deployment and a ClusterIP Service on port 8080, and I expose it with an edge TLS Route. It processes Triggers selected by label, acting as its own service account, so RBAC matters. I consolidated 26 per repo listeners into one with two replicas and a PodDisruptionBudget, and we stopped losing webhooks during node drains.

The strong answer treats the listener as a production service and backs it with a concrete reliability result.

---

## 11. Try This Today

This fits in about 30 minutes on the free Developer Sandbox for Red Hat OpenShift, reusing the Trigger from the last topic.

- **Create the listener:** with a `labelSelector`, then run `oc get deploy,svc` and find the `el-` objects.
- **Expose it:** with `oc create route edge --service=el-NAME --port=http-listener` and note the HTTPS host.
- **Send an event:** with curl to the HTTPS host and copy the eventID from the 202 reply.
- **Trace it:** find the run with `-l triggers.tekton.dev/triggers-eventid=...` and the log line with `oc logs -l eventlistener=NAME --prefix`.
- **Scale it:** set `replicas: 2`, delete one pod while sending events, and confirm nothing is lost.

---

## 12. Key Takeaways

- An EventListener is the running HTTP front door of Tekton Triggers, backed by an el- Deployment and Service on port 8080.
- It acts with its own service account, so missing role bindings show up as 202 replies with no runs.
- On OpenShift, expose it with an edge TLS Route, allow router traffic in NetworkPolicy and keep signed webhooks.
- One shared listener with labelSelector, replicas and a PodDisruptionBudget scales better than one listener per repo.
- The eventID links GitHub's delivery, the listener logs and the PipelineRun through the triggers-eventid label.
- Next up is **Git integration**, which covers connecting OpenShift Pipelines to your Git host: credentials, clone tasks, commit status and pull request flows.
