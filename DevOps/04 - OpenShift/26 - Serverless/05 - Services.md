# Services

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-services-2

Aadhya is a DevOps engineer at an edtech company in Pune that runs online exams for about 3 lakh students. The results API is quiet for most of the month. Then, on result day, traffic jumps to 40,000 requests a minute for a few hours and falls back to almost nothing. On OpenShift, the team ran it as a normal Deployment with 8 pods, 1 CPU and 2 GiB each, all day, every day, just in case.

Those idle pods kept two worker nodes busy, about ₹38,000 a month for capacity used maybe 30 hours a month. Shipping a change was slow too. The app needed a Deployment, a Service, an OpenShift Route and a Horizontal Pod Autoscaler, about 180 lines of YAML across four files, and on the last result day someone updated the Deployment but forgot the HPA, so it scaled on stale settings. When the company installed OpenShift Serverless, Aadhya was asked to move the results API onto it. The tool for that is the Knative Service.

![Map of this topic. A black header node named Knative Services points to six parts. What it is, one object for the whole app. What it creates, three child objects. YAML and kn, create, update and describe. Status, Ready and reasons. Aadhya's result day, 8 idle pods down to zero. And interview questions, what they really ask.](../images/openshift-services-2/1796031916885-447881014.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Knative Service Is

> 💡 **In one line**
> 
> A Knative Service is a single custom resource in OpenShift Serverless that describes a stateless HTTP app, and from which Knative Serving builds everything needed to run it: versioned Revisions, a URL with traffic rules and request based autoscaling that can go down to zero pods.

The full name is `services.serving.knative.dev`, and its short name is `ksvc`. Do not confuse it with a Kubernetes Service (`svc`), which is only a stable virtual IP in front of pods. A Knative Service sits at a much higher level. You give it a container image and a few settings, and it replaces the Deployment, Service, Route and autoscaler you would otherwise write yourself.

It suits apps that answer HTTP or gRPC requests and keep no state on local disk: APIs, webhooks, image resizers, notification senders. Databases, message brokers and long running workers belong in normal Deployments or StatefulSets. In the OpenShift web console you will find Knative Services in the Developer view under Topology, drawn with a dashed border around their Revisions, and under the Serverless section of the Administrator view.

> A Deployment says how many pods to run. A Knative Service says what app to run and lets the traffic decide how many pods.

---

## 2. What One Knative Service Creates

When you apply a Knative Service, the Knative Serving controller creates child objects and keeps them in sync. You should change the Service, never the children.

![Object tree. The Knative Service results-api, in black, creates two children: a Configuration that holds the latest template, and a Route that holds the URL and traffic split. The Configuration creates Revision 00001, a frozen snapshot, in yellow. A dotted arrow labelled sends traffic to goes from the Route to the Revision. The Revision runs a Deployment and pods, also yellow, each with the app plus a queue-proxy sidecar.](../images/openshift-services-2/1796031917798-468083531.png)

*One object in, a full serving setup out. The Configuration and Route are the two halves of every Knative Service.*

- **Configuration:** stores the current `spec.template`. Every template change produces a new Revision.
- **Revision:** an immutable snapshot with its own Deployment and autoscaler, named `results-api-00001`, `-00002` and so on.
- **Route:** gives the service its URL and splits traffic across Revisions.
- **Pods:** run your container beside a `queue-proxy` sidecar that measures in flight requests for the autoscaler.

---

## 3. Writing a Knative Service in YAML

This is the whole results API, replacing four files with one. Every field here is commonly used in production.

```yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: results-api
  namespace: exams
  labels:
    app.kubernetes.io/part-of: exam-portal
spec:
  template:
    metadata:
      annotations:
        autoscaling.knative.dev/min-scale: "0"
        autoscaling.knative.dev/max-scale: "40"
        autoscaling.knative.dev/target: "40"
    spec:
      containerConcurrency: 80
      timeoutSeconds: 30
      containers:
        - image: quay.io/learnpune/results-api:3.2.0
          ports:
            - containerPort: 8080
          env:
            - name: CACHE_TTL_SECONDS
              value: "300"
          envFrom:
            - secretRef:
                name: results-db
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
          readinessProbe:
            httpGet:
              path: /healthz
            initialDelaySeconds: 2
```

*Knative injects the PORT environment variable, so the app should listen on PORT (8080 here).*

- **min-scale and max-scale:** the floor and ceiling for pods per Revision. 0 lets it scale to zero when idle.
- **target:** how many requests at the same time each pod should handle before Knative adds pods.
- **containerConcurrency:** the hard limit per pod. Requests above it queue in queue-proxy instead of overloading the app.
- **timeoutSeconds:** how long one request may run. The default is 300 seconds.
- **readinessProbe:** no port needed. Knative fills it in from the container port.

> **Note**
> 
> A Knative Service allows only one container port for incoming traffic. You can add sidecar containers, but exactly one container receives requests.

---

## 4. Creating and Managing It with kn

You can apply the YAML with `oc apply -f results-api.yaml`, or do the same with the `kn` CLI. The outputs below are from an OpenShift 4.18 cluster with OpenShift Serverless; your timings and host names will differ.

```bash
kn service create results-api -n exams \
  --image quay.io/learnpune/results-api:3.2.0 \
  --port 8080 \
  --env CACHE_TTL_SECONDS=300 \
  --env-from secret:results-db \
  --request cpu=250m,memory=256Mi \
  --limit memory=512Mi \
  --scale-max 40 \
  --concurrency-limit 80
```

```plaintext
Creating service 'results-api' in namespace 'exams':

  0.046s The Route is still working to reflect the latest desired specification.
  0.093s Configuration "results-api" is waiting for a Revision to become ready.
  7.218s ...
  7.402s Ingress has not yet been reconciled.
  7.611s Waiting for load balancer to be ready
  7.804s Ready to serve.

Service 'results-api' created to latest revision 'results-api-00001' is available at URL:
http://results-api-exams.apps.ocp.example.com
```

![Flow in two rows. First row, left to right: kn service create, or oc apply of the YAML. Then the Knative controller makes the Configuration and Route. Then Revision 00001, in yellow, where the image tag is resolved to a digest. Second row: the Deployment starts pods and the readiness probe passes, then Route Ready, in black, where the URL is printed and traffic flows.](../images/openshift-services-2/1796031918610-314640681.png)

*The seven seconds in the output above are mostly the first pod pulling the image and passing its readiness probe.*

#### Day to day commands

```bash
kn service list -n exams
kn service describe results-api -n exams
kn service update results-api -n exams --image quay.io/learnpune/results-api:3.2.1
kn service delete results-api -n exams
```

```plaintext
Name:       results-api
Namespace:  exams
Age:        6m
URL:        http://results-api-exams.apps.ocp.example.com

Revisions:
  100%  @latest (results-api-00001) [1] (6m)
        Image:     quay.io/learnpune/results-api:3.2.0 (pinned to 9f2ab4)
        Replicas:  0/0

Conditions:
  OK TYPE                   AGE REASON
  ++ Ready                   6m
  ++ ConfigurationsReady     6m
  ++ RoutesReady             6m
```

That is the `describe` output. `Replicas: 0/0` means nobody has called the API for a while, so it has scaled to zero. The image is pinned to a digest, so a moved tag never changes what this Revision runs.

---

## 5. Reading Status When Something Breaks

A Knative Service has three main conditions. **ConfigurationsReady** says the latest Revision is healthy, **RoutesReady** says the URL works, and **Ready** is true only when both are.

```bash
oc get ksvc -n exams
```

```plaintext
NAME          URL                                            LATESTCREATED       LATESTREADY         READY   REASON
results-api   http://results-api-exams.apps.ocp.example.com  results-api-00003   results-api-00002   False   RevisionFailed
```

Read it left to right. Revision 00003 was created but never became ready, so traffic stays on 00002 and users are unaffected. That is a big safety feature: a broken deploy does not take the service down. To find out why, describe the failing Revision.

```bash
kn revision describe results-api-00003 -n exams
```

```plaintext
Conditions:
  OK TYPE                  AGE REASON
  !! Ready                  2m ContainerMissing
  !! ContainerHealthy       2m ContainerMissing
  ?? Active                 2m

Unable to fetch image "quay.io/learnpune/results-api:3.2.2": failed to resolve image to digest: MANIFEST_UNKNOWN
```

Here the tag `3.2.2` was never pushed. Other common reasons are a failing readiness probe, an app listening on the wrong port, or a missing secret named in `envFrom`.

|  | Knative Service | Deployment + Service + Route + HPA |
|---|---|---|
| Objects you write | One | Four or more |
| Scale to zero | Yes, by default | No, the HPA minimum is normally 1 |
| Scales on | Requests in flight per pod | CPU, memory or custom metrics |
| Version history | Every change is a Revision you can send traffic to | ReplicaSet history, rollout undo |
| Traffic splitting | Built in, by percent and tag | Needs extra setup |
| Best for | Stateless HTTP or gRPC apps with uneven traffic | Steady services, workers, anything stateful |

---

## 6. Aadhya's Results Day, Done Properly

Here is how the move went, and how the next result day looked.

1. **Check the fit:** the API is stateless, answers HTTP on one port and keeps sessions in Redis, so it suits a Knative Service.
2. **Make the app listen on PORT:** one line changed in the server start up code.
3. **Write one YAML:** the file from section 3, with max-scale 40 and a target of 40 requests per pod from a load test.
4. **Deploy beside the old setup:** test on the new `results-api-exams` URL while the old Deployment still serves users.
5. **Switch the front end:** point the exam portal at the Knative URL, then delete the old Deployment, Service, Route and HPA.
6. **Watch result day:** pods went from 0 to 31 within two minutes of results going live and back to 0 that night.

> 💡 **What changed**
> 
> Aadhya stopped describing pods and started describing the app. The idle cost disappeared because nothing runs when nobody calls the API, and a forgotten HPA cannot happen when autoscaling lives in the same object as the image. The two spare worker nodes were removed, saving about ₹38,000 a month.

---

## 7. Common Myths

**✅ Pros**

- Reality: a Knative Service is a full app definition; a Kubernetes Service is just a virtual IP.
- Reality: min-scale can keep warm pods for latency sensitive APIs.
- Reality: a failed new Revision leaves traffic on the last ready one.
- Reality: Knative Services run on normal OpenShift worker nodes as ordinary pods.

**❌ Cons**

- Myth: a Knative Service is just a Kubernetes Service with a new name.
- Myth: serverless always means a cold start on every request.
- Myth: a bad deploy of a Knative Service takes the app down.
- Myth: serverless on OpenShift needs a special cloud function runtime.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| App hard codes port 3000 | Readiness fails and the Revision never becomes ready | Listen on the PORT environment variable |
| Editing the Deployment Knative created | Changes are reverted by the controller | Change the Knative Service template |
| Running stateful work in a Knative Service | Data on local disk vanishes when pods scale to zero | Use a Deployment or StatefulSet |
| No max-scale on a public API | A traffic spike exhausts the cluster or the database | Set max-scale from a load test |
| Typing oc get svc to find Knative Services | You see plain Kubernetes Services | Use oc get ksvc or kn service list |

---

## 9. Interview Questions on This Topic

Any OpenShift Serverless or Knative interview starts with these.

| Question | What a strong answer includes |
|---|---|
| What is a Knative Service? | One resource that defines a stateless app; Knative creates Configuration, Route and Revisions |
| Knative Service vs Kubernetes Service? | ksvc is a full app definition with autoscaling; svc is a virtual IP |
| What does Ready False with RevisionFailed mean? | Latest Revision failed; traffic stays on the last ready one; describe the Revision |
| What is queue-proxy? | Sidecar that counts in flight requests and enforces containerConcurrency |
| When would you not use a Knative Service? | Stateful apps, long running workers, multiple ports |

#### A weak answer and a strong one

> A Knative Service is a serverless service that scales automatically.

> A Knative Service is one serving.knative.dev resource that describes a stateless HTTP app. Knative creates a Configuration, which produces an immutable Revision per change, and a Route for the URL and traffic split. Pods carry a queue-proxy sidecar, and the autoscaler scales on requests in flight, down to zero. I moved a results API from a Deployment with an HPA to one Knative Service and dropped idle cost to zero between result days.

The strong answer names the child objects, explains how scaling works and ends with a real migration.

---

## 10. Try This Today

You can do this for free in about 30 minutes.

- **Get a cluster:** use the Developer Sandbox for Red Hat OpenShift if Serverless is available in your account, or install Knative locally with `kn quickstart kind`.
- **Create:** `kn service create hello --image ghcr.io/knative/helloworld-go:latest --env TARGET=Pune` and curl the URL it prints.
- **Watch it scale:** run `oc get pods -w` (or `kubectl get pods -w`), stop sending requests and see the pod terminate after about a minute or two.
- **Break it safely:** update the image to a tag that does not exist, then read `oc get ksvc` and `kn revision describe` and confirm the URL still answers.

---

## 11. Key Takeaways

- A Knative Service (ksvc) is one resource that defines a stateless HTTP app on OpenShift Serverless.
- It creates a Configuration, which makes Revisions, and a Route, which gives the URL and traffic split.
- Autoscaling, concurrency, timeouts and scale to zero all live in the same object as the image.
- Ready, ConfigurationsReady and RoutesReady tell you what is wrong, and a failed Revision never replaces a working one.
- Use Deployments or StatefulSets for stateful apps and background workers.
- Next up is **Revisions**, which shows how every change becomes a snapshot you can roll back to in seconds.
