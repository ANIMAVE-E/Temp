# Webhooks

*OpenShift › Custom Resources*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-webhooks

Avni was a platform engineer at an insurance company in Mumbai. The OpenShift cluster had 9 worker nodes, about 40 namespaces, and a small in house webhook that Avni's team had written to stamp a `platform.example.in/team` label on new objects for cost reports. During testing someone had set its rules to match every resource in every API group, because it was easier than listing them. It worked for months, with a single replica and `failurePolicy: Fail`.

Then came the 4.19 to 4.20 upgrade on a Saturday night. When the upgrade drained the node running the webhook pod, its replacement could not be created, because creating a pod needed the webhook, and the webhook had no running pod. ReplicaSets across the cluster started failing too. For 70 minutes, 214 pods could not be recreated, the upgrade sat stuck, and the claims portal ran on half its capacity. One badly scoped webhook had taken the whole cluster hostage.

![Map of this topic. A black header node, Webhooks, points to six parts. Three kinds, mutate, validate and convert. Registering safely, with rules, failurePolicy and timeout. AdmissionReview, request in and verdict out. When it goes wrong, Avni's stuck upgrade. Running it on OpenShift, with the service CA and two replicas. And interview questions, what they really ask.](../images/openshift-webhooks/1796024118171-8664863.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Webhook Is in Kubernetes

> 💡 **In one line**
> 
> A webhook is an HTTPS service that the API server calls during a request, either to change or judge an object before it is saved (admission webhooks) or to translate a custom resource between API versions (conversion webhooks).

The last topic showed that schemas and CEL rules can check a lot inside the API server. Webhooks are for what they cannot do: look at other objects, call an outside system, or add fields based on who made the request. The price is that you now run a service that sits in the path of API requests.

| Kind | Registered with | What it does | Typical use |
|---|---|---|---|
| Mutating admission | MutatingWebhookConfiguration | Returns a JSON patch that changes the object | Add labels, inject sidecars, set defaults from policy |
| Validating admission | ValidatingWebhookConfiguration | Returns allowed true or false with a message | Quotas across objects, checks against outside systems |
| Conversion | spec.conversion on the CRD | Translates objects between CRD versions | Renamed or restructured fields between v1alpha1 and v1 |

> Every webhook you register becomes part of your cluster's control plane. Treat it like one.

---

## 2. Where Webhooks Sit in a Request

Admission webhooks run in a fixed order. Mutating webhooks go first, so they can change the object. Schema and CEL validation run on the result. Validating webhooks see the final object and can only accept or reject it.

![Request path in two rows. Top row: oc apply sends AppDatabase claims-db. The mutating webhook, in yellow, adds the team label. Schema and CEL checks the shape. Bottom row: the validating webhook, in yellow, checks the storage budget in GB. Allowed or denied, with a message back to the user. Finally, in black, etcd stores the object if allowed.](../images/openshift-webhooks/1796024118852-81902957.png)

*Mutation first, then schema checks, then validation, and only then storage.*

The API server sends each webhook an `AdmissionReview` object over HTTPS. Here is a trimmed request for a new AppDatabase, the custom resource from the last topic.

```json
{
  "apiVersion": "admission.k8s.io/v1",
  "kind": "AdmissionReview",
  "request": {
    "uid": "6f1c2b9e-0d7a-4c33-9a51-2f8e4b7d1a90",
    "kind": { "group": "platform.example.in", "version": "v1", "kind": "AppDatabase" },
    "namespace": "claims",
    "operation": "CREATE",
    "userInfo": { "username": "system:serviceaccount:claims:deployer" },
    "object": {
      "apiVersion": "platform.example.in/v1",
      "kind": "AppDatabase",
      "metadata": { "name": "claims-db", "namespace": "claims" },
      "spec": { "engine": "postgresql", "version": "16", "storageGB": 200 }
    },
    "dryRun": false
  }
}
```

*What the webhook receives. The uid must be copied into the response.*

The webhook answers with a response that has the same `uid`. This one denies the request because the namespace would go over its storage budget.

```json
{
  "apiVersion": "admission.k8s.io/v1",
  "kind": "AdmissionReview",
  "response": {
    "uid": "6f1c2b9e-0d7a-4c33-9a51-2f8e4b7d1a90",
    "allowed": false,
    "status": { "code": 403, "message": "namespace claims uses 380 of 500 GB; claims-db asks for 200" }
  }
}
```

*A validating webhook's denial. A mutating webhook would also send patchType JSONPatch and a base64 patch.*

---

## 3. Writing a Small Webhook Server

Avni's team rewrote the webhook with two narrow jobs. `/mutate` adds the team label to AppDatabase objects that lack one. `/validate` sums the storage of all AppDatabases in the namespace and denies anything over 500 GB, a rule CEL cannot express because it needs other objects.

```python
import base64
import json
import ssl
from http.server import BaseHTTPRequestHandler, HTTPServer

from kubernetes import client, config

GROUP = "platform.example.in"
BUDGET_GB = 500
TEAM_LABEL = "platform.example.in/team"

config.load_incluster_config()
api = client.CustomObjectsApi()


def used_storage(namespace, skip_name):
    items = api.list_namespaced_custom_object(GROUP, "v1", namespace, "appdatabases")["items"]
    return sum(i["spec"].get("storageGB", 0) for i in items if i["metadata"]["name"] != skip_name)


def validate(request):
    obj = request["object"]
    ns = request["namespace"]
    name = obj["metadata"]["name"]
    want = obj["spec"]["storageGB"]
    used = used_storage(ns, name)
    response = {"uid": request["uid"], "allowed": True}
    if used + want > BUDGET_GB:
        message = f"namespace {ns} uses {used} of {BUDGET_GB} GB; {name} asks for {want}"
        response["allowed"] = False
        response["status"] = {"code": 403, "message": message}
    return response


def mutate(request):
    labels = request["object"]["metadata"].get("labels") or {}
    patch = []
    if TEAM_LABEL not in labels:
        if not labels:
            patch.append({"op": "add", "path": "/metadata/labels", "value": {}})
        path = "/metadata/labels/" + TEAM_LABEL.replace("/", "~1")
        patch.append({"op": "add", "path": path, "value": request["namespace"]})
    response = {"uid": request["uid"], "allowed": True}
    if patch:
        response["patchType"] = "JSONPatch"
        response["patch"] = base64.b64encode(json.dumps(patch).encode()).decode()
    return response


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"ok")

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        request = body["request"]
        response = mutate(request) if self.path == "/mutate" else validate(request)
        review = {"apiVersion": "admission.k8s.io/v1", "kind": "AdmissionReview", "response": response}
        out = json.dumps(review).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(out)


server = HTTPServer(("0.0.0.0", 8443), Handler)
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain("/etc/tls/tls.crt", "/etc/tls/tls.key")
server.socket = ctx.wrap_socket(server.socket, server_side=True)
server.serve_forever()
```

*server.py, using only the standard library and the official kubernetes client. The service account needs get and list on appdatabases.*

A few details matter. The response always carries the request `uid`. The JSON patch path escapes the slash in the label key as `~1`. A plain GET returns 200 so the readiness probe works. TLS is required, because the API server only calls webhooks over HTTPS.

---

## 4. Running It on OpenShift With the Service CA

On plain Kubernetes, most teams use cert manager to issue the webhook's certificate. OpenShift has a built in answer: the service CA operator. Annotate the Service and OpenShift creates a signed certificate in a Secret, and rotates it for you.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: appdb-webhook
  namespace: platform-system
  annotations:
    service.beta.openshift.io/serving-cert-secret-name: appdb-webhook-tls
spec:
  selector:
    app: appdb-webhook
  ports:
    - name: https
      port: 443
      targetPort: 8443
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: appdb-webhook
  namespace: platform-system
spec:
  replicas: 2
  selector:
    matchLabels:
      app: appdb-webhook
  template:
    metadata:
      labels:
        app: appdb-webhook
    spec:
      serviceAccountName: appdb-webhook
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: appdb-webhook
      containers:
        - name: webhook
          image: quay.io/example/appdb-webhook:1.4.0
          ports:
            - containerPort: 8443
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8443
              scheme: HTTPS
          resources:
            requests:
              cpu: 50m
              memory: 64Mi
          volumeMounts:
            - name: tls
              mountPath: /etc/tls
              readOnly: true
      volumes:
        - name: tls
          secret:
            secretName: appdb-webhook-tls
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: appdb-webhook
  namespace: platform-system
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app: appdb-webhook
```

*Service with the serving cert annotation, a two replica Deployment spread across nodes, and a PodDisruptionBudget so a drain never removes both pods.*

Check that the certificate arrived before registering anything. The output below is from an OpenShift 4.20 cluster.

```bash
oc get secret appdb-webhook-tls -n platform-system
oc get pods -n platform-system -l app=appdb-webhook -o wide
```

```plaintext
NAME                TYPE                DATA   AGE
appdb-webhook-tls   kubernetes.io/tls   2      3m
NAME                             READY   STATUS    RESTARTS   AGE   IP             NODE
appdb-webhook-7c9d5b6f4d-2kq8x   1/1     Running   0          3m    10.128.2.41    worker-1
appdb-webhook-7c9d5b6f4d-v7mzn   1/1     Running   0          3m    10.131.0.18    worker-4
```

---

## 5. Registering the Webhook Safely

The configuration object decides which requests reach the webhook and what happens if it is down. This is where Avni's original setup went wrong.

```yaml
rules:
  - operations:
      - CREATE
      - UPDATE
    apiGroups:
      - "*"
    apiVersions:
      - "*"
    resources:
      - "*"
failurePolicy: Fail
```

*The original rules. Every create and update of every resource in the cluster went through one pod.*

```yaml
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingWebhookConfiguration
metadata:
  name: appdb-budget
  annotations:
    service.beta.openshift.io/inject-cabundle: "true"
webhooks:
  - name: budget.appdatabase.platform.example.in
    admissionReviewVersions:
      - v1
    sideEffects: None
    failurePolicy: Fail
    timeoutSeconds: 5
    matchPolicy: Equivalent
    clientConfig:
      service:
        namespace: platform-system
        name: appdb-webhook
        path: /validate
        port: 443
    rules:
      - operations:
          - CREATE
          - UPDATE
        apiGroups:
          - platform.example.in
        apiVersions:
          - v1
        resources:
          - appdatabases
        scope: Namespaced
    namespaceSelector:
      matchExpressions:
        - key: kubernetes.io/metadata.name
          operator: NotIn
          values:
            - platform-system
```

*The new validating registration. Only AppDatabase creates and updates, never the webhook's own namespace, and a 5 second timeout.*

| Field | What it controls | Safe choice |
|---|---|---|
| rules | Which groups, versions, resources and operations are sent | Only the resources you truly need |
| failurePolicy | Fail rejects the request if the webhook is unreachable; Ignore lets it through | Fail only with narrow rules and two or more replicas |
| timeoutSeconds | How long the API server waits, 1 to 30, default 10 | 5 or less so slow calls do not pile up |
| namespaceSelector | Which namespaces are in scope | Exclude the webhook's own namespace |
| sideEffects | Whether calling it changes anything outside the object | None, so dry run requests work |
| service.beta.openshift.io/inject-cabundle | OpenShift annotation that fills caBundle | Set it instead of pasting certificates |

> **Note**
> 
> The API server never calls admission webhooks for ValidatingWebhookConfiguration or MutatingWebhookConfiguration objects themselves. That is a deliberate escape hatch: you can always delete a broken webhook registration, even when the webhook blocks everything else.

---

## 6. Conversion Webhooks for CRD Versions

In the API versions topic, conversion strategy None worked because the fields stayed the same. When a field changes shape, the API server calls a conversion webhook with a `ConversionReview` holding a list of objects and the desired version, and expects the converted objects back in the same order.

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: appdatabases.platform.example.in
  annotations:
    service.beta.openshift.io/inject-cabundle: "true"
spec:
  conversion:
    strategy: Webhook
    webhook:
      conversionReviewVersions:
        - v1
      clientConfig:
        service:
          namespace: platform-system
          name: appdb-webhook
          path: /convert
          port: 443
```

*The conversion part of a CRD. The same annotation makes OpenShift inject the CA bundle into the CRD.*

A conversion webhook is called on reads as well as writes, because objects stored in one version may be requested in another. If it is down, even `oc get` on that resource fails. Run it with the same care as admission webhooks: two replicas, a disruption budget and a fast, side effect free code path.

---

## 7. Avni's Outage, Replayed Properly

First, the emergency fix that night. Because webhook registrations are never sent to webhooks, Avni could delete the bad one at once.

```bash
oc get events -n claims --field-selector reason=FailedCreate
oc delete mutatingwebhookconfiguration team-label
```

*Confirm the cause, then remove the registration. The upgrade resumed within minutes.*

```plaintext
LAST SEEN   TYPE      REASON         OBJECT                             MESSAGE
2m          Warning   FailedCreate   replicaset/claims-api-6d9f8c7b5    Error creating: Internal error occurred: failed calling webhook "team-label.platform.example.in": failed to call webhook: Post "https://appdb-webhook.platform-system.svc:443/mutate?timeout=10s": no endpoints available for service "appdb-webhook"
mutatingwebhookconfiguration.admissionregistration.k8s.io "team-label" deleted
```

![Failure chain in two rows. Top row: a node is drained during the upgrade. The pod is evicted, as there is only one replica. The new pod needs the webhook, highlighted in yellow. Bottom row: no endpoints while the policy is Fail, highlighted in yellow. Creates fail, 214 pods missing. Finally, in black, the upgrade is stuck for 70 minutes.](../images/openshift-webhooks/1796024119672-563425246.png)

*A webhook that admits its own pods, with one replica and failurePolicy Fail, can lock the cluster.*

Then the proper rebuild over the next week.

1. **Narrow the rules:** only `appdatabases` in `platform.example.in`, only CREATE and UPDATE.
2. **Exclude its own namespace:** the webhook can never block its own pods again.
3. **Run two replicas:** spread across nodes, with a PodDisruptionBudget of `minAvailable: 1`.
4. **Use the service CA:** certificates are issued and rotated by OpenShift, and the CA bundle is injected.
5. **Cut the timeout:** 5 seconds instead of the default 10.
6. **Watch it:** alert on webhook latency and rejection metrics from the API server, such as `apiserver_admission_webhook_rejection_count`.

> 💡 **What changed**
> 
> The webhook code barely changed. What changed was its blast radius. A webhook that sees only one resource, cannot block itself and survives a node drain is safe to leave on Fail. The next upgrade drained all 9 nodes without a single failed pod.

---

## 8. Common Myths

**✅ Pros**

- Reality: CEL handles most single object checks without any service to run.
- Reality: failurePolicy Ignore lets bad objects in whenever the webhook is down.
- Reality: webhooks are skipped for webhook registrations, so you can always delete them.
- Reality: conversion webhooks run on reads too, so an outage breaks oc get.

**❌ Cons**

- Myth: every validation rule needs a webhook.
- Myth: Ignore is the safe failure policy for every webhook.
- Myth: a broken webhook can lock you out with no way back in.
- Myth: conversion webhooks only matter when objects are written.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rules matching every resource | Every request in the cluster depends on one service | List exact groups, resources and operations |
| One replica with failurePolicy Fail | A node drain blocks pod creation | Two replicas, spread, with a PDB |
| Webhook admits its own namespace | It cannot recreate its own pods | Exclude it with namespaceSelector |
| Pasting caBundle by hand | Certificate expires and calls fail | Use the service CA inject annotation |
| Forgetting to copy the uid | The API server rejects the response | Always echo request.uid |

---

## 10. Interview Questions on This Topic

Senior platform interviews often include a webhook outage scenario, because it is a classic real world failure.

| Question | What a strong answer includes |
|---|---|
| Mutating vs validating webhook? | Order, JSON patch vs allow or deny, mutating runs first |
| When would you use a webhook instead of CEL? | Needs other objects or an outside system |
| What does failurePolicy control? | Fail rejects, Ignore admits when the webhook is unreachable |
| A webhook is blocking all pod creation. What do you do? | Read FailedCreate events, delete the registration, then fix scope and replicas |
| How do webhooks get TLS on OpenShift? | Service CA serving cert annotation and inject-cabundle |

#### A weak answer and a strong one

> I would restart the webhook pod and maybe set failurePolicy to Ignore so it does not happen again.

> First I confirm from FailedCreate events that the webhook is the cause, then delete its registration, which is safe because the API server never sends webhook configurations to webhooks. After recovery I narrow the rules to the resources that need it, exclude the webhook's namespace, run two replicas with a PDB, use the service CA for certificates and keep failurePolicy Fail with a short timeout.

The strong answer restores service fast, explains why the escape hatch works and fixes the blast radius instead of weakening the check.

---

## 11. Try This Today

Build a webhook and safely break it in about 45 minutes.

- **Get a cluster:** OpenShift Local with `crc start`, free with a Red Hat developer account, gives you the service CA.
- **Deploy:** build the Python server into an image, then apply the Service, Deployment and PDB from section 4 in a `platform-system` namespace.
- **Register:** apply the AppDatabase CRD from the last topic and the ValidatingWebhookConfiguration from section 5. Create databases until the 500 GB budget denies one.
- **Break it:** scale the Deployment to zero and create another AppDatabase. Read the error, then scale back up.
- **Recover:** practise `oc delete validatingwebhookconfiguration appdb-budget` and note that it works even while the webhook is down.

---

## 12. Key Takeaways

- Mutating webhooks change objects, validating webhooks accept or reject, and conversion webhooks translate CRD versions.
- Use CEL where it works; use a webhook when a check needs other objects or outside data.
- Narrow rules, two replicas, a PDB and a short timeout keep failurePolicy Fail safe.
- On OpenShift, the service CA issues webhook certificates and injects the CA bundle.
- Webhook registrations never go through webhooks, so deleting one is always the emergency exit.
- Next up is **Controllers**, which shows how the loop behind every custom resource watches objects and makes the real world match them.
