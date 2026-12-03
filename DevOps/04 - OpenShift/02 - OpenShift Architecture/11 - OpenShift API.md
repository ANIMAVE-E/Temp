# OpenShift API

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-api

Samar was a DevOps engineer at an edtech company in Bengaluru. Every pull request on the main learning app got its own preview environment on OpenShift: a project named like `preview-pr-1412` with the app, a PostgreSQL pod and a 5 GB volume. A nightly Jenkins job deleted previews older than three days. It was a short shell script, and nobody had looked at it in months.

One Monday the finance team asked why the AWS bill for the cluster had jumped. Samar found 140 preview projects still alive, some three weeks old. The cluster autoscaler had added 6 extra workers to fit them, about ₹45,000 of extra EC2 in nine days. The Jenkins job had been green the whole time. Its log, nine nights in a row, showed one line: `error: You must be logged in to the server (Unauthorized)`.

Someone had pasted Samar's own login token into Jenkins months earlier. OpenShift OAuth tokens expire after 24 hours by default, and the token had been refreshed by hand whenever someone noticed. Nine days ago nobody noticed. Fixing this properly meant understanding what the OpenShift API is, how clients authenticate to it and how to call it from code.

![Map of this topic. A black header node reads OpenShift API and points to six parts. One REST API: paths, verbs and status codes. What oc really sends: the -v=6 flag and discovery. OpenShift's own groups: routes, builds and config. Calling it from code: service account and token. The cleanup job: Samar's 401 errors. Interview questions: what they really ask.](../images/openshift-openshift-api/1796033469245-866171971.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the OpenShift API Is

> 💡 **In one line**
> 
> The OpenShift API is the single HTTPS REST API at api.CLUSTER.DOMAIN:6443 that combines the Kubernetes API with OpenShift's own API groups, and every client, from oc and the web console to operators and CI jobs, does all its work through it.

There is no separate secret channel for `oc` or the console. Each click and each command becomes an HTTPS request to the same endpoint. The API returns JSON, uses normal HTTP verbs and status codes, and checks who you are and what you may do on every single call.

Behind that one address there are several API servers. The `kube-apiserver` handles core Kubernetes objects and custom resources. It forwards OpenShift specific groups such as routes, builds and projects to the `openshift-apiserver`, and users and OAuth tokens to the `oauth-apiserver`. Clients never see this split.

![Request path for the OpenShift API in two rows. First row: clients such as oc, the console, curl and operators connect to api.cluster on port 6443 through a load balancer, then to the kube-apiserver, which runs authentication, authorization and admission, highlighted in yellow. Second row: the kube-apiserver forwards some groups to the openshift-apiserver, which serves routes, builds and projects, and to the oauth-apiserver, which serves users, groups and tokens. Both store data in etcd, shown at the bottom as the store for every object.](../images/openshift-openshift-api/1796033470301-385857518.png)

*One address on port 6443. The kube-apiserver checks every request and passes OpenShift groups to the aggregated API servers.*

---

## 2. The Shape of Every Request

Every object has a predictable URL. Core Kubernetes objects live under `/api/v1`. Everything else lives under `/apis/GROUP/VERSION`.

| What you want | HTTP request |
|---|---|
| List pods in shop | GET /api/v1/namespaces/shop/pods |
| Get one route | GET /apis/route.openshift.io/v1/namespaces/shop/routes/web |
| Create a project | POST /apis/project.openshift.io/v1/projectrequests |
| Patch an IngressController | PATCH /apis/operator.openshift.io/v1/namespaces/openshift-ingress-operator/ingresscontrollers/default |
| Watch pods for changes | GET /api/v1/namespaces/shop/pods?watch=true |
| Only preview namespaces | GET /api/v1/namespaces?labelSelector=type%3Dpreview |

The status code tells you what went wrong before you read a single log line.

| Code | Meaning | Typical cause |
|---|---|---|
| 200 or 201 | OK or Created | The request worked |
| 401 Unauthorized | Who are you? | Missing, wrong or expired token |
| 403 Forbidden | I know you, but no | RBAC does not allow this verb on this resource |
| 404 Not Found | No such object or path | Wrong namespace, name or API version |
| 409 Conflict | Someone changed it first | Update sent with an old resourceVersion |
| 429 Too Many Requests | Slow down | API Priority and Fairness is throttling the client |

---

## 3. Seeing What oc Really Sends

Add `-v=6` to any `oc` command to see the HTTP calls it makes. The output below is from an OpenShift 4.18 cluster; the exact log format differs slightly between `oc` versions.

```bash
oc get routes -n shop -v=6 2>&1 | grep -E 'GET|POST'
```

```plaintext
I1130 10:02:11.418203   48213 round_trippers.go:632] "Response" verb="GET" url="https://api.prod.learnapp.example.com:6443/apis/route.openshift.io/v1/namespaces/shop/routes?limit=500" status="200 OK" milliseconds=38
```

Notice `limit=500`. Clients fetch big lists in pages, and the API returns a `continue` token for the next page. Your own scripts should do the same on large clusters.

#### Discovery: what does this cluster serve?

```bash
oc api-resources --api-group=route.openshift.io
oc get --raw /apis/project.openshift.io/v1 | jq -r '.resources[].name'
```

*oc get --raw calls any API path with your current login, which is the easiest way to explore.*

```plaintext
NAME     SHORTNAMES   APIVERSION              NAMESPACED   KIND
routes                route.openshift.io/v1   true         Route
projectrequests
projects
```

---

## 4. OpenShift's Own API Groups

On top of standard Kubernetes, OpenShift adds groups ending in `openshift.io`. These are the ones you will touch most.

| API group | Main kinds | Used for |
|---|---|---|
| project.openshift.io | Project, ProjectRequest | Self service namespaces with a template |
| route.openshift.io | Route | Exposing apps through the router |
| build.openshift.io, image.openshift.io | BuildConfig, Build, ImageStream | Building and tracking images |
| config.openshift.io | ClusterVersion, Network, OAuth, Ingress | Cluster wide settings, one object named cluster or version |
| operator.openshift.io | IngressController, Network, Console | Tuning the cluster operators |
| user.openshift.io, oauth.openshift.io | User, Group, OAuthAccessToken | People, groups and login tokens |
| security.openshift.io | SecurityContextConstraints | What pods may do on a node |

`apps.openshift.io` with DeploymentConfig still exists but has been deprecated since 4.14. Use standard Deployments for anything new.

#### Which deprecated APIs are you still calling?

OpenShift counts every request per API version in the `APIRequestCount` resource. Before an upgrade, this shows whether any client still uses an API that the next release removes.

```bash
oc get apirequestcounts -o jsonpath='{range .items[?(@.status.removedInRelease!="")]}{.status.removedInRelease}{"\t"}{.status.requestCount}{"\t"}{.metadata.name}{"\n"}{end}'
```

```plaintext
1.32	0	flowschemas.v1beta3.flowcontrol.apiserver.k8s.io
1.32	14	prioritylevelconfigurations.v1beta3.flowcontrol.apiserver.k8s.io
```

Fourteen requests in the last day to an API removed in Kubernetes 1.32 means some tool will break after that upgrade. `oc get apirequestcount NAME -o yaml` shows which user and user agent made them.

---

## 5. Calling the API From Code, Properly

A script should never borrow a person's login. It should run as a **service account** with only the permissions it needs, and ideally run inside the cluster so its token is mounted and rotated automatically.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: preview-cleaner
  namespace: platform-jobs
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: preview-cleaner
rules:
  - apiGroups: [""]
    resources: ["namespaces"]
    verbs: ["list", "delete"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: preview-cleaner
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: preview-cleaner
subjects:
  - kind: ServiceAccount
    name: preview-cleaner
    namespace: platform-jobs
```

*rbac.yaml: an identity for the job that can list and delete namespaces, and nothing else.*

```bash
oc auth can-i delete namespaces --as=system:serviceaccount:platform-jobs:preview-cleaner
oc auth can-i delete deployments -n shop --as=system:serviceaccount:platform-jobs:preview-cleaner
```

```plaintext
yes
no
```

The cleanup logic is plain Python with only the standard library. It reads the token and CA that OpenShift mounts into every pod and talks to the API on `https://kubernetes.default.svc`.

```python
import json
import ssl
import sys
import urllib.error
import urllib.request
from datetime import datetime, timedelta, timezone

API = "https://kubernetes.default.svc"
SA = "/var/run/secrets/kubernetes.io/serviceaccount"
MAX_AGE = timedelta(days=3)

with open(f"{SA}/token") as f:
    TOKEN = f.read().strip()
CTX = ssl.create_default_context(cafile=f"{SA}/ca.crt")


def call(method, path):
    req = urllib.request.Request(API + path, method=method, headers={"Authorization": f"Bearer {TOKEN}"})
    try:
        with urllib.request.urlopen(req, context=CTX, timeout=30) as r:
            return r.status, json.load(r)
    except urllib.error.HTTPError as e:
        return e.code, {}


status, body = call("GET", "/api/v1/namespaces?labelSelector=type%3Dpreview")
if status != 200:
    print(f"list failed with HTTP {status}")
    sys.exit(1)

now = datetime.now(timezone.utc)
for ns in body["items"]:
    name = ns["metadata"]["name"]
    created = datetime.fromisoformat(ns["metadata"]["creationTimestamp"].replace("Z", "+00:00"))
    if now - created > MAX_AGE:
        code, _ = call("DELETE", f"/api/v1/namespaces/{name}")
        print(f"delete {name}: HTTP {code}")
        if code not in (200, 202):
            sys.exit(1)
```

*cleanup.py. Any status other than 200 fails the job loudly instead of hiding an error.*

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: preview-cleaner
  namespace: platform-jobs
spec:
  schedule: "30 1 * * *"
  timeZone: Asia/Kolkata
  concurrencyPolicy: Forbid
  jobTemplate:
    spec:
      backoffLimit: 1
      template:
        spec:
          serviceAccountName: preview-cleaner
          restartPolicy: Never
          containers:
            - name: cleaner
              image: registry.access.redhat.com/ubi9/python-312:latest
              command: ["python3", "/scripts/cleanup.py"]
              volumeMounts:
                - name: scripts
                  mountPath: /scripts
          volumes:
            - name: scripts
              configMap:
                name: preview-cleaner-script
```

*cronjob.yaml. Create the ConfigMap first with oc create configmap preview-cleaner-script -n platform-jobs --from-file=cleanup.py.*

![How the new cleanup job uses the API, in two rows. First row: a CronJob pod runs at 1:30 AM. It uses the mounted token of the preview-cleaner service account, highlighted in yellow. It sends GET namespaces with labelSelector type=preview. Second row: the script filters namespaces older than 3 days, highlighted in yellow, then sends DELETE for each namespace, which returns HTTP 200 and the namespace goes to Terminating, shown as the final outcome.](../images/openshift-openshift-api/1796033471198-251196860.png)

*The job runs inside the cluster as its own identity, with a token OpenShift mounts and rotates.*

> **Note**
> 
> If a tool must run outside the cluster, give it a short lived token with `oc create token preview-cleaner -n platform-jobs --duration=1h` from a trusted step, never a person's `oc whoami -t` token.

---

## 6. Samar's Cleanup Job, Replayed Properly

Here is how Samar fixed the job for good in one afternoon.

1. **Read the real error:** the Jenkins log line `Unauthorized` is an HTTP 401, so the token was the problem, not RBAC.
2. **Create an identity:** apply `rbac.yaml` and confirm with `oc auth can-i` that the service account can delete namespaces and nothing more.
3. **Label the previews:** the pipeline now adds `type=preview` to each new project, so the API can filter on the server.
4. **Move the job into the cluster:** apply the ConfigMap and CronJob, so the token is mounted and rotated by OpenShift.
5. **Fail loudly:** any non 200 status exits with code 1, and an alert fires on a failed Job.
6. **Test it now:** `oc create job --from=cronjob/preview-cleaner manual-1 -n platform-jobs` runs it once.

```bash
oc logs job/manual-1 -n platform-jobs | tail -3
```

```plaintext
delete preview-pr-1398: HTTP 200
delete preview-pr-1401: HTTP 200
delete preview-pr-1405: HTTP 200
```

The first run removed 131 stale projects. Within an hour the autoscaler had removed the 6 extra workers, and the job has run every night since without anyone touching a token.

> 💡 **What changed**
> 
> The script used to pretend to be Samar. Now it is its own API client with its own identity, its own narrow RBAC and a token OpenShift manages. Thinking of every tool as an API client with a status code to check is what turned a silent failure into a job that cannot fail quietly.

---

## 7. Common Myths

**✅ Pros**

- Reality: oc and the console are only API clients; anything they do, a script can do through the same REST calls.
- Reality: service accounts with narrow roles are the right identity for automation.
- Reality: the server filters with labelSelector, which is faster and cheaper than grep on full lists.
- Reality: OpenShift API groups sit beside the Kubernetes API on the same endpoint.

**❌ Cons**

- Myth: some things can only be done in the web console.
- Myth: a long lived personal token is fine for CI because it is convenient.
- Myth: piping oc get into grep and awk is a reliable way to automate.
- Myth: OpenShift has a separate API you must learn instead of Kubernetes.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using oc whoami -t in CI | The token expires after 24 hours and jobs fail | Use a service account and a mounted or short lived token |
| Giving automation cluster-admin | One bug can delete anything in the cluster | Grant only the verbs and resources it needs |
| Ignoring HTTP status codes | Jobs look green while doing nothing | Exit non zero on anything except success |
| Using curl -k against the API | Man in the middle attacks go unnoticed | Pass the cluster CA with --cacert |
| Listing everything, then filtering locally | Slow scripts and heavy API load | Use labelSelector, fieldSelector and limit |

---

## 9. Interview Questions on This Topic

Interviewers use this topic to check whether you can automate OpenShift safely, not just click around it.

| Question | What a strong answer includes |
|---|---|
| What happens when you run oc get pods? | HTTPS GET to /api/v1 on port 6443, authn, authz, JSON response |
| How is the OpenShift API different from Kubernetes? | Same endpoint plus openshift.io groups served by aggregated API servers |
| 401 versus 403? | 401 is identity or token; 403 is RBAC denying the action |
| How should a CI job authenticate? | Service account, least privilege role, mounted or short lived token |
| How do you find clients using removed APIs? | APIRequestCount and its removedInRelease field |

#### A weak answer and a strong one

> The OpenShift API is what oc uses to talk to the cluster.

> The OpenShift API is one REST endpoint on port 6443. The kube-apiserver handles core and custom resources and passes groups like route.openshift.io and user.openshift.io to the openshift and oauth API servers. Every client authenticates on every call, so automation should use a service account with a narrow role, not a personal token. I moved a cleanup job that kept failing with 401 into a CronJob with its own service account, and it has not failed since.

The strong answer explains the structure, gives the right identity model and ends with a real fix.

---

## 10. Try This Today

The free Red Hat Developer Sandbox is enough for everything here.

- **Watch the traffic:** run `oc get pods -v=6` and `oc get routes -v=6`, and write down each URL.
- **Explore:** run `oc api-resources | grep openshift.io` and `oc get --raw /apis/route.openshift.io/v1`.
- **Call it yourself:** use `curl -sS -H "Authorization: Bearer $(oc whoami -t)" "$(oc whoami --show-server)/api/v1/namespaces/YOUR_PROJECT/pods"` and read the JSON.
- **Then:** create a service account in your project, give it the `view` role and check `oc auth can-i` as that account for list and delete.

---

## 11. Key Takeaways

- The OpenShift API is one HTTPS REST endpoint on port 6443 used by every client.
- Core objects live under /api/v1; everything else under /apis/GROUP/VERSION, including the openshift.io groups.
- 401 means a token problem, 403 means RBAC, 409 means someone changed the object first.
- Automation should run as a service account with a narrow role and a managed token.
- APIRequestCount shows which clients still call APIs that an upgrade will remove.
- Next up is **Machine API**, which explains how OpenShift creates, replaces and scales the nodes themselves through API objects.
