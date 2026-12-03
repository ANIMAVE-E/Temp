# Routes

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-routes-2

Esha is a platform engineer at a digital lending startup in Mumbai. The team runs 23 small services on OpenShift Serverless, and most of them sit at zero pods for hours because loan applications come in bursts. Life was good until the quarterly security audit. The auditor opened a laptop on the guest Wi Fi, typed `http://fraud-score-lending.apps.ocp.example.com/v1/score` and got a JSON reply with a risk score. The fraud scoring service was meant to be internal only. It had been reachable from the internet for 3 weeks.

The same week, a partner bank complained that its mobile app had the long cluster URL of the loan offers service hard coded. When the platform team rebuilt the cluster with a new base domain, the partner's app broke for 40 minutes on a Saturday morning. Both problems came from the same place: nobody on the team really understood how Knative decides which URL a service gets and who can reach it. Esha spent a weekend learning Knative Routes properly. This lesson follows that weekend.

![Map of this topic. A black header node named Routes in OpenShift Serverless points to six parts. What a Knative Route is, a URL plus traffic rules. How a request flows, through the router, Kourier and the pod. Traffic and tags, splits and test URLs. Private and custom URLs, cluster-local and DomainMapping. Esha's audit fix, one public URL less. And interview questions, what they really ask.](../images/openshift-routes-2/1796031561318-603020611.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Knative Route Is

> 💡 **In one line**
> 
> A Knative Route is the object in OpenShift Serverless that gives a Knative Service its URL and decides how incoming requests are split across that service's Revisions.

When you create a Knative Service, Knative Serving creates two child objects for you: a **Configuration**, which stamps out a new Revision each time you change the code or settings, and a **Route**, which points a stable URL at one or more of those Revisions. The full name of the resource is `routes.serving.knative.dev`, and its short name is `rt`.

You almost never write a Knative Route by hand. You change the `traffic` section of the Knative Service, and Knative updates the Route to match. If you edit the Route directly, the Service controller puts it back the way the Service says.

> The Configuration decides what code runs. The Route decides who gets to talk to it, and in what proportion.

---

## 2. How a Request Reaches Your Pod

OpenShift Serverless uses **Kourier**, an Envoy based gateway, as its default ingress for Knative. It runs as the `3scale-kourier-gateway` deployment in the `knative-serving-ingress` namespace. The Serverless Operator also creates an ordinary OpenShift Route for every public Knative Route, so the normal OpenShift router can send traffic to Kourier.

![Request flow from top to bottom. A client request for loan-offers-lending.apps reaches the OpenShift router, HAProxy, which terminates TLS at the edge. It goes to the Kourier gateway in the knative-serving-ingress namespace, in yellow. The Knative Route rules, also yellow, split traffic 90 percent to revision 3 and 10 percent to revision 4. The request then reaches the queue-proxy sidecar, or the activator if the revision is at zero pods. Finally your container, in black, answers on port 8080.](../images/openshift-routes-2/1796031562665-785781645.png)

*One request passes through two kinds of route: an OpenShift Route at the edge and a Knative Route inside Kourier.*

- **OpenShift router:** matches the host name, handles TLS with the cluster's wildcard certificate and forwards to the `kourier` service.
- **Kourier:** reads the Knative Route rules and picks a Revision based on the traffic percentages.
- **Activator:** if the chosen Revision has scaled to zero, the request waits in the activator while a pod starts.
- **queue-proxy:** the sidecar in every Knative pod. It counts requests for the autoscaler and enforces concurrency limits.

---

## 3. Reading Routes with kn and oc

The `kn` CLI gives the friendliest view. The outputs below are from an OpenShift 4.18 cluster with OpenShift Serverless installed; your host names and ages will differ.

```bash
kn route list -n lending
```

*Lists every Knative Route in the namespace with its URL.*

```plaintext
NAME          URL                                                READY
fraud-score   http://fraud-score-lending.apps.ocp.example.com    True
loan-offers   http://loan-offers-lending.apps.ocp.example.com    True
```

The URL follows the default OpenShift Serverless pattern: `{service}-{namespace}.{apps domain}`. That is exactly why a rebuilt cluster with a new base domain broke the partner's app.

```bash
kn route describe loan-offers -n lending
```

```plaintext
Name:       loan-offers
Namespace:  lending
Age:        6d
URL:        http://loan-offers-lending.apps.ocp.example.com
Service:    loan-offers

Traffic Targets:
   90%  loan-offers-00003
   10%  loan-offers-00004 #preview
        URL: http://preview-loan-offers-lending.apps.ocp.example.com

Conditions:
  OK TYPE                   AGE REASON
  ++ Ready                   2m
  ++ AllTrafficAssigned      6d
  ++ CertificateProvisioned  6d
  ++ IngressReady            2m
```

With plain `oc`, be careful. On OpenShift, `oc get routes` returns OpenShift Routes, not Knative ones, because both resources are called routes. Use the short name or the full name.

```bash
oc get rt -n lending
oc get routes.serving.knative.dev loan-offers -n lending -o yaml
```

---

## 4. Traffic Targets and Tags

The `traffic` section is where routing really happens. Each entry names a Revision (or the latest one), a percentage, and optionally a **tag**. A tag gives that Revision its own extra URL, which is perfect for testing a new version before it gets real users.

```yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: loan-offers
  namespace: lending
spec:
  template:
    spec:
      containers:
        - image: quay.io/lendkart/loan-offers:1.9.0
          ports:
            - containerPort: 8080
  traffic:
    - revisionName: loan-offers-00003
      percent: 90
    - revisionName: loan-offers-00004
      percent: 10
      tag: preview
    - latestRevision: true
      percent: 0
      tag: latest
```

*Percentages must add up to 100. A target with 0% and a tag still gets its own URL, so testers can reach it while customers cannot.*

The same change with `kn` takes one command. `@latest` means whichever Revision is newest and ready.

```bash
kn service update loan-offers -n lending \
  --traffic loan-offers-00003=90 \
  --traffic loan-offers-00004=10 \
  --tag loan-offers-00004=preview \
  --tag @latest=latest
```

```plaintext
Updating Service 'loan-offers' in namespace 'lending':

  0.041s The Route is still working to reflect the latest desired specification.
  0.112s Ingress has not yet been reconciled.
  0.389s Ready to serve.

Service 'loan-offers' with latest revision 'loan-offers-00004' (unchanged) is available at URL:
http://loan-offers-lending.apps.ocp.example.com
```

Tagged URLs follow the pattern `{tag}-{service}-{namespace}.{apps domain}`, so the preview build is at `preview-loan-offers-lending.apps.ocp.example.com`. Removing a tag with `--untag preview` removes that URL too.

---

## 5. The OpenShift Route Behind Every Knative Route

For each public Knative Route, the Serverless Operator creates an OpenShift Route in `knative-serving-ingress`, labelled with the Knative Route's name and namespace. Developers usually never see it, which is why it surprises people during debugging.

```bash
oc get routes -n knative-serving-ingress \
  -l serving.knative.openshift.io/ingressName=loan-offers
```

```plaintext
NAME                                                   HOST/PORT                                         PATH   SERVICES   PORT    TERMINATION   WILDCARD
route-5b2c81e4-0a7f-4d3e-9c61-2f8e47a1b9d0-363235366   loan-offers-lending.apps.ocp.example.com                 kourier    http2   edge/Allow    None
route-5b2c81e4-0a7f-4d3e-9c61-2f8e47a1b9d0-613464643   preview-loan-offers-lending.apps.ocp.example.com         kourier    http2   edge/Allow    None
```

The route names are generated, so yours will look different. Note that the termination is **edge**, so both `http` and `https` work by default using the router's wildcard certificate.

Sometimes you need router settings the generated Route does not have, such as a longer HAProxy timeout for a slow report endpoint. In that case you switch off the generated Route with an annotation on the Knative Service and create your own.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: loan-offers-reports
  namespace: knative-serving-ingress
  annotations:
    haproxy.router.openshift.io/timeout: 120s
spec:
  host: loan-offers-lending.apps.ocp.example.com
  port:
    targetPort: http2
  to:
    kind: Service
    name: kourier
    weight: 100
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
  wildcardPolicy: None
```

*Set serving.knative.openshift.io/disableRoute: "true" on the Knative Service first, or the operator keeps its own Route for the same host.*

|  | Knative Route | OpenShift Route | Kubernetes Service |
|---|---|---|---|
| API group | serving.knative.dev | route.openshift.io | core (v1) |
| Who creates it | Knative, from the Knative Service | You, or the Serverless Operator | You, or Knative per Revision |
| Main job | URL plus traffic split across Revisions | Expose a host name through the router | Stable virtual IP inside the cluster |
| Traffic splitting | Yes, by percentage and tag | Only with alternateBackends weights | No |
| Short name with oc | rt | route | svc |

---

## 6. Private Services and Custom Domains

Not every service should be public, and not every public service should use the cluster URL. Knative gives you a clean answer for each case.

![Decision diagram. A black header asks who calls this service. Three white branches: only other pods inside the cluster, browsers or apps on the internet, and a partner that needs a fixed domain. Below each, a yellow answer. Only other pods leads to the cluster-local label with an svc.cluster.local URL. Browsers or apps leads to the default public URL of the form name-namespace.apps. A partner leads to a DomainMapping such as offers.lendkart.in.](../images/openshift-routes-2/1796031563688-682570575.png)

*Pick the exposure from who calls the service, not from whatever the default happens to be.*

#### Keep a service inside the cluster

Add the label `networking.knative.dev/visibility: cluster-local`. Knative removes the public host, the operator deletes the OpenShift Route, and the URL becomes an in cluster address.

```bash
kn service update fraud-score -n lending --cluster-local
kn service describe fraud-score -n lending -o url
```

```plaintext
http://fraud-score.lending.svc.cluster.local
```

#### Give a partner a stable domain

A **DomainMapping** maps a domain you own to a Knative Service. The name of the object is the domain itself. You also need a DNS record that points the domain at the cluster's ingress, and depending on cluster settings an administrator may need to allow the domain first.

```yaml
apiVersion: serving.knative.dev/v1beta1
kind: DomainMapping
metadata:
  name: offers.lendkart.in
  namespace: lending
spec:
  ref:
    name: loan-offers
    kind: Service
    apiVersion: serving.knative.dev/v1
  tls:
    secretName: offers-lendkart-tls
```

*The TLS secret must exist in the same namespace and hold a certificate for offers.lendkart.in.*

```bash
kn domain create offers.lendkart.in --ref loan-offers -n lending
kn domain list -n lending
```

> **Note**
> 
> The partner should only ever see offers.lendkart.in. If the cluster is rebuilt, you recreate the DomainMapping and update DNS, and the partner's app never changes.

---

## 7. Esha's Setup, Done Properly

Here is what Esha changed on Monday morning. The whole thing took about an hour, most of it waiting for DNS.

1. **Inventory:** `kn route list -A` listed all 23 URLs. Esha marked 9 services that only other services call.
2. **Lock down:** `kn service update NAME --cluster-local` on those 9, starting with `fraud-score`.
3. **Verify from outside:** `curl -I http://fraud-score-lending.apps.ocp.example.com` from a laptop now returned a router 503 page instead of a score.
4. **Verify from inside:** a debug pod in `lending` could still call `http://fraud-score.lending.svc.cluster.local`.
5. **Stable partner URL:** created a DomainMapping for `offers.lendkart.in` with a TLS secret, and a CNAME in DNS.
6. **Stop it recurring:** added a review rule that every new Knative Service must state its visibility in Git.

> 💡 **What changed**
> 
> The services were the same. Esha simply stopped accepting the default URL for every service and chose the exposure on purpose: private by label, public by default URL, partners by DomainMapping. The next audit found nothing to report.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Knative Route and an OpenShift Route are different objects that work together.
- Reality: every Knative Service gets a public URL unless you mark it cluster-local.
- Reality: a tag with 0% traffic still gets its own working URL for testing.
- Reality: change traffic on the Knative Service; the Route follows it.

**❌ Cons**

- Myth: a Knative Route is just another name for an OpenShift Route.
- Myth: Knative services are private until you expose them.
- Myth: a Revision with 0% traffic cannot be reached at all.
- Myth: you should edit the Knative Route object to change traffic.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running oc get routes to find Knative Routes | You see OpenShift Routes or nothing in your namespace | Use oc get rt or kn route list |
| Leaving internal services on the default URL | Anyone on the internet can call them | Label them cluster-local from day one |
| Giving partners the cluster URL | A domain or cluster change breaks their app | Use a DomainMapping on a domain you own |
| Editing the generated OpenShift Route | The operator reverts your change | Set disableRoute and create your own Route |
| Traffic percentages that do not add to 100 | The Service update is rejected | Check the total before you apply |

---

## 10. Interview Questions on This Topic

Serverless roles on OpenShift often include one or two of these.

| Question | What a strong answer includes |
|---|---|
| What does a Knative Route do? | Gives the Service a URL and splits traffic across Revisions by percent and tag |
| Knative Route vs OpenShift Route? | Different API groups; the operator creates an OpenShift Route that sends traffic to Kourier |
| How do you make a Knative Service private? | networking.knative.dev/visibility: cluster-local label, URL becomes svc.cluster.local |
| How do you test a new Revision safely? | Give it a tag with 0% traffic and test on the tagged URL |
| How do you give a service a custom domain? | DomainMapping, DNS record to the ingress, TLS secret |

#### A weak answer and a strong one

> A Knative Route is like an OpenShift Route. It exposes the service to the internet.

> A Knative Route gives a Knative Service its URL and splits traffic across Revisions, for example 90% to the stable one and 10% to a tagged preview. On OpenShift, the Serverless Operator creates an OpenShift Route in knative-serving-ingress that sends requests to Kourier, which applies those rules. Internal services get the cluster-local label, and partners get a DomainMapping. I used exactly this to close an audit finding where a fraud service was public.

The strong answer separates the two kinds of route, explains the request path and ends with a real fix the candidate made.

---

## 11. Try This Today

You can practise all of this for free in about 30 minutes.

- **Get a cluster:** use the Developer Sandbox for Red Hat OpenShift if Serverless is available in your account, or run Knative locally with the `kn quickstart kind` plugin, which installs Knative Serving with Kourier on a kind cluster.
- **Deploy:** `kn service create hello --image ghcr.io/knative/helloworld-go:latest --env TARGET=v1`, then update it with `--env TARGET=v2` to get a second Revision.
- **Split and tag:** send 80% to the first Revision and 20% to the second, tag the second as `preview`, and curl both URLs a few times.
- **Go private:** run `kn service update hello --cluster-local` and confirm the public URL stops working.

---

## 12. Key Takeaways

- A Knative Route gives a Knative Service its URL and splits traffic across Revisions.
- You change traffic on the Knative Service; Knative keeps the Route in sync.
- On OpenShift, a generated OpenShift Route in knative-serving-ingress sends traffic to the Kourier gateway.
- Use oc get rt or kn route list, because oc get routes shows OpenShift Routes.
- cluster-local keeps a service private, tags give test URLs and DomainMapping gives a stable custom domain.
- Next up is **Autoscaling**, which shows how Knative adds and removes pods for each Revision based on concurrent requests.
