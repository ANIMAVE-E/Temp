# OpenShift API integration

*OpenShift › API Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-api-integration

Aadhya worked on the platform team of an insurance tech company in Pune. The company ran one OpenShift cluster for 38 development namespaces, and every one of those dev apps kept running all night even though nobody tested anything after 9 PM. Aadhya wrote a quick shell script on a jump host: log in with `oc login`, scale every dev Deployment to zero at night, scale it back at 8 AM. The cluster autoscaler then removed six idle worker nodes, and the first month saved about ₹80,000 of night time compute.

Then the savings quietly stopped. The script used Aadhya's personal login token, and OpenShift OAuth tokens expire after 24 hours by default. For eleven nights the job failed with `401 Unauthorized`, nobody noticed, and the six nodes stayed up. Worse, the security team found that the jump host held a token with cluster admin rights. Aadhya had to rebuild the integration the proper way: a machine identity, the smallest set of permissions, and code that talks to the OpenShift API directly.

![Map of this topic. A black header node, OpenShift API integration, points to six parts. How a call travels, through authentication, RBAC and admission. Calling with curl, REST paths and verbs. Machine identity, service accounts and tokens. Clients and CronJobs, Python running inside the cluster. Least privilege RBAC, only the verbs needed. And interview questions, what they really ask.](../images/openshift-openshift-api-integration/1796030925806-335509858.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift API Integration Means

> 💡 **In one line**
> 
> OpenShift API integration means letting a script, tool or service read and change cluster objects by calling the same REST API that `oc` and the web console use, with its own identity and only the permissions it needs.

Everything in OpenShift is an API object: Deployments, Routes, BuildConfigs, Projects, Secrets. The `oc` client is just a friendly program that sends HTTPS requests to the API server, which listens at `https://api.<cluster_name>.<base_domain>:6443`. Anything `oc` can do, your own code can do too.

Teams integrate with the API for many reasons: an internal developer portal that lists apps and their Routes, a chatops bot that restarts a Deployment, a cost job like Aadhya's, a CI system that starts builds, or a compliance tool that reports which pods run as which service account. The rules are the same for all of them.

---

## 2. How One API Call Travels

Every request, whether it comes from `oc`, curl or Python, passes through the same checkpoints inside the API server.

![Path of one API request in two rows. Top row: the client, which is oc, curl or a script, sends a request to the API server on port 6443, which first runs authentication to find out whose token it is. Bottom row: authorization, where RBAC checks the verb, then admission, which applies SCC and quota rules, and finally the object is saved in etcd and JSON is sent back.](../images/openshift-openshift-api-integration/1796030927023-207410425.png)

*Authentication answers who you are. Authorization answers what you may do.*

- **Authentication:** the API server reads the bearer token and maps it to a user such as `aadhya` or `system:serviceaccount:platform-tools:night-scaler`. A missing or expired token gives `401 Unauthorized`.
- **Authorization:** RBAC checks whether that identity may use this verb (get, list, watch, create, patch, delete) on this resource in this namespace. A valid token without permission gives `403 Forbidden`.
- **Admission:** plugins such as security context constraints and resource quotas can still reject or change the object.
- **Storage:** accepted objects are written to etcd and the response comes back as JSON.

Knowing this path makes errors easy to read. Aadhya's eleven failed nights were all 401s, a pure authentication problem.

---

## 3. A Machine Identity: Service Accounts and Tokens

A person's token belongs to a person. It expires, it carries that person's rights, and it leaves the company when they do. Integrations should use a **service account**, an identity that lives in a namespace and exists only for software.

```bash
oc new-project platform-tools
oc create serviceaccount night-scaler -n platform-tools
oc create token night-scaler -n platform-tools --duration=1h
```

*Create a project for platform tooling, a service account inside it, and a short lived token for testing from a laptop.*

`oc create token` asks the API for a **bound token**: signed, tied to the service account and valid only for the duration you ask for. Pods get the same kind of token automatically, mounted at `/var/run/secrets/kubernetes.io/serviceaccount/token` and refreshed by the kubelet. Current OpenShift releases do not create a long lived token Secret for every service account, so a token that never expires is something you must create on purpose, and you should rarely need one.

| Token type | Lifetime | Good for |
|---|---|---|
| Your own `oc whoami -t` token | 24 hours by default | Quick manual tests only |
| `oc create token` bound token | What you set with `--duration` | Tests and external tools that can fetch a fresh token |
| Projected token inside a pod | Short, refreshed automatically | Anything that runs in the cluster |
| Secret of type `kubernetes.io/service-account-token` | No expiry until deleted | Old tools that cannot refresh; avoid if you can |

---

## 4. Least Privilege RBAC

The service account starts with almost no rights. Aadhya gave it exactly what the job does: read and patch Deployments, and patch their scale subresource. A ClusterRole defines the rules once, and a RoleBinding in each dev namespace grants it there and nowhere else.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: dev-night-scaler
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "patch"]
  - apiGroups: ["apps"]
    resources: ["deployments/scale"]
    verbs: ["get", "patch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: dev-night-scaler
  namespace: claims-dev
subjects:
  - kind: ServiceAccount
    name: night-scaler
    namespace: platform-tools
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: dev-night-scaler
```

*night-scaler-rbac.yaml: one ClusterRole as a reusable rule set, bound only inside claims-dev. Repeat the RoleBinding for each dev namespace.*

```bash
oc apply -f night-scaler-rbac.yaml
oc auth can-i patch deployments --subresource=scale -n claims-dev --as=system:serviceaccount:platform-tools:night-scaler
oc auth can-i delete deployments -n claims-dev --as=system:serviceaccount:platform-tools:night-scaler
oc auth can-i patch deployments --subresource=scale -n claims-prod --as=system:serviceaccount:platform-tools:night-scaler
```

*`oc auth can-i --as` tests permissions as the service account before any code runs.*

```plaintext
yes
no
no
```

The answers are exactly right: it can scale in `claims-dev`, cannot delete anything, and cannot touch production at all. Using a RoleBinding instead of a ClusterRoleBinding is what keeps `claims-prod` safe.

---

## 5. Calling the API With curl

Before writing code, Aadhya explored the API by hand. Two tricks show the real REST paths. `oc api-resources` lists resources per API group, and raising the log level makes `oc` print every request it sends.

```bash
oc api-resources --api-group=route.openshift.io
oc get routes -n claims-dev -v=6 2>&1 | grep round_trippers
```

*OpenShift specific objects live in groups like route.openshift.io, build.openshift.io and apps.openshift.io.*

```plaintext
NAME     SHORTNAMES   APIVERSION              NAMESPACED   KIND
routes                route.openshift.io/v1   true         Route
I1130 21:04:12.418203   48211 round_trippers.go:553] GET https://api.ocp1.example.com:6443/apis/route.openshift.io/v1/namespaces/claims-dev/routes?limit=500 200 OK in 38 milliseconds
```

The exact log format changes a little between `oc` versions, but the method, URL and status code are always there. Now the same calls with curl. If the API certificate comes from a private CA, take the CA from your kubeconfig instead of switching off TLS checks with `-k`.

```bash
oc config view --raw --minify -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' | base64 -d > api-ca.crt
TOKEN=$(oc create token night-scaler -n platform-tools --duration=1h)
API=$(oc whoami --show-server)
curl -sS --cacert api-ca.crt -H "Authorization: Bearer $TOKEN" \
  "$API/apis/apps/v1/namespaces/claims-dev/deployments?labelSelector=env%3Ddev" \
  | jq -r '.items[] | "\(.metadata.name) \(.spec.replicas)"'
```

*List dev Deployments as the service account. The label selector is URL encoded: env%3Ddev means env=dev.*

```plaintext
quote-api 3
claims-worker 2
document-ocr 4
```

```bash
curl -sS --cacert api-ca.crt -X PATCH \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/merge-patch+json" \
  -d '{"spec":{"replicas":0}}' \
  "$API/apis/apps/v1/namespaces/claims-dev/deployments/quote-api/scale" \
  | jq '{kind, spec, status}'
```

*PATCH the scale subresource. The Content-Type header tells the API which patch format you are sending.*

```plaintext
{
  "kind": "Scale",
  "spec": {
    "replicas": 0
  },
  "status": {
    "replicas": 3,
    "selector": "app=quote-api"
  }
}
```

`spec.replicas` is already 0 while `status.replicas` still shows 3, because the pods are only now being terminated. The API records what you want; controllers then make it happen.

---

## 6. Ways to Integrate, Compared

| Approach | Best for | Watch out for |
|---|---|---|
| `oc` in a shell script | Simple jobs and CI steps | Parsing text output; use `-o json` or `-o jsonpath` |
| curl against REST paths | Learning, debugging, tiny tools | Handling tokens, CA files and pagination yourself |
| Client libraries (client-go, Python kubernetes, Fabric8 for Java) | Real tools and portals | Pin library versions close to your cluster version |
| Watches and informers | Reacting to changes as they happen | Tight polling loops overload the API server |
| Operators | Managing an app through custom resources | More code to build and maintain |

For the scaler, Aadhya picked the official Python client. Inside a pod, `config.load_incluster_config()` finds the API at `https://kubernetes.default.svc` and reads the mounted token and CA by itself, so the script holds no secrets at all.

```python
import os
import sys

from kubernetes import client, config

ANNOTATION = "platform.example.com/day-replicas"


def scale_down(apps, namespace):
    for d in apps.list_namespaced_deployment(namespace, label_selector="env=dev").items:
        replicas = d.spec.replicas or 0
        if replicas == 0:
            continue
        apps.patch_namespaced_deployment(
            d.metadata.name, namespace,
            {"metadata": {"annotations": {ANNOTATION: str(replicas)}}},
        )
        apps.patch_namespaced_deployment_scale(
            d.metadata.name, namespace, {"spec": {"replicas": 0}}
        )
        print(f"{namespace}/{d.metadata.name}: {replicas} -> 0")


def scale_up(apps, namespace):
    for d in apps.list_namespaced_deployment(namespace, label_selector="env=dev").items:
        saved = (d.metadata.annotations or {}).get(ANNOTATION)
        if not saved:
            continue
        apps.patch_namespaced_deployment_scale(
            d.metadata.name, namespace, {"spec": {"replicas": int(saved)}}
        )
        print(f"{namespace}/{d.metadata.name}: 0 -> {saved}")


def main():
    config.load_incluster_config()
    apps = client.AppsV1Api()
    action = sys.argv[1]
    for namespace in os.environ["TARGET_NAMESPACES"].split(","):
        if action == "down":
            scale_down(apps, namespace)
        else:
            scale_up(apps, namespace)


if __name__ == "__main__":
    main()
```

*night_scaler.py: run with down at night and up in the morning. The day replica count is saved as an annotation so the morning run restores each app to its own size.*

---

## 7. Aadhya's Scaler, Running Inside the Cluster

![Flow of the nightly scaler in two rows. Top row: the CronJob fires at 9 PM IST on weekdays, the scaler pod starts with a mounted service account token, and it lists Deployments with the label env=dev. Bottom row: it saves the day replica count as an annotation, patches the scale to set replicas to 0, and finally the cluster nodes scale in and the night bill drops.](../images/openshift-openshift-api-integration/1796030928485-834627474.png)

*No jump host, no personal token, nothing that expires silently.*

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: night-scale-down
  namespace: platform-tools
spec:
  schedule: "0 21 * * 1-5"
  timeZone: Asia/Kolkata
  concurrencyPolicy: Forbid
  jobTemplate:
    spec:
      backoffLimit: 2
      template:
        spec:
          serviceAccountName: night-scaler
          restartPolicy: Never
          containers:
            - name: scaler
              image: image-registry.openshift-image-registry.svc:5000/platform-tools/night-scaler:1.2
              args: ["down"]
              env:
                - name: TARGET_NAMESPACES
                  value: claims-dev,quotes-dev,payments-dev
              resources:
                requests:
                  cpu: 50m
                  memory: 64Mi
                limits:
                  memory: 128Mi
```

*night-scale-down CronJob. A second CronJob named night-scale-up runs at 0 8 * * 1-5 with args ["up"].*

1. **Build the image:** a small UBI Python image with `night_scaler.py`, pushed to the internal registry in `platform-tools`.
2. **Create the identity:** service account `night-scaler` with the ClusterRole bound in each dev namespace.
3. **Prove the limits:** run the three `oc auth can-i` checks and keep their output in the pull request.
4. **Schedule it:** apply both CronJobs with `timeZone: Asia/Kolkata` so 9 PM means 9 PM in Pune.
5. **Alert on failure:** a failed Job raises an alert instead of failing quietly for eleven nights.

```bash
oc get jobs -n platform-tools
oc logs job/night-scale-down-29934210 -n platform-tools
```

*Check the latest run. CronJob names each Job with its scheduled time in minutes since the Unix epoch.*

```plaintext
NAME                        STATUS     COMPLETIONS   DURATION   AGE
night-scale-down-29934210   Complete   1/1           9s         3m
claims-dev/quote-api: 3 -> 0
claims-dev/claims-worker: 2 -> 0
claims-dev/document-ocr: 4 -> 0
quotes-dev/rating-engine: 2 -> 0
```

> 💡 **What changed**
> 
> The commands did the same job as the old script. What changed was the identity: a service account whose token refreshes by itself, rights limited to scaling dev apps, and a schedule that lives in the cluster where failures are visible. The ₹80,000 a month came back and the security finding was closed.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc is only one client; every action is a plain HTTPS call your code can make.
- Reality: a service account with a narrow Role is safer and never expires with a person.
- Reality: 401 means the token is bad; 403 means the token is fine but RBAC said no.
- Reality: in cluster code needs no stored secret because the token is mounted for it.

**❌ Cons**

- Myth: you need oc installed to automate OpenShift.
- Myth: copying an admin's token into a script is fine for internal tools.
- Myth: 401 and 403 are the same error.
- Myth: every integration must keep a token in a Secret or a vault.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a personal `oc login` token | It expires in 24 hours and the job fails quietly | Use a service account and a bound or mounted token |
| Granting cluster-admin to make it work | One leaked token can change the whole cluster | Write a Role with only the verbs needed and test with `oc auth can-i` |
| Using `curl -k` | TLS checks are off, so a fake server can steal the token | Pass the cluster CA with `--cacert` |
| Polling every second | Hundreds of LIST calls slow the API for everyone | Use watches or informers, or poll slowly |
| Scaling apps an HPA or Argo CD also manages | They put the replicas straight back | Pause the HPA or GitOps sync, or exclude those apps |

---

## 10. Interview Questions on This Topic

Platform and SRE interviews like this topic because it mixes security, RBAC and practical debugging.

| Question | What a strong answer includes |
|---|---|
| How would a script call the OpenShift API? | Bearer token over HTTPS to port 6443, REST paths per API group, CA checking |
| Why not use your own token? | 24 hour expiry, personal rights, audit trail points at a person |
| 401 versus 403? | Authentication failed versus authenticated but not authorized |
| How do you give a tool access to only dev namespaces? | ClusterRole with narrow verbs, RoleBinding per dev namespace, verify with auth can-i |
| How does code in a pod authenticate? | Mounted projected token, in cluster config, kubernetes.default.svc |

#### A weak answer and a strong one

> I would run oc login in the script with an admin user and then run oc commands.

> I give the tool a service account with a Role that allows only the verbs it needs, bound per namespace, and I prove it with oc auth can-i --as. If it runs in the cluster it uses the mounted token and in cluster config; if it runs outside it gets a short lived bound token. It calls the REST API over 6443 with the cluster CA. I replaced a nightly scale down script that kept failing with 401s this way.

The strong answer covers identity, permissions, verification and transport, and finishes with a real problem the candidate solved.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox, which gives you an OpenShift project for 30 days at no cost.

- **Find the API:** log in with `oc`, then run `oc whoami --show-server` and `oc api-resources --api-group=route.openshift.io`.
- **See real requests:** run `oc get pods -v=6` and copy one URL from the output.
- **Call it yourself:** run `curl -sS -H "Authorization: Bearer $(oc whoami -t)" "$(oc whoami --show-server)/api/v1/namespaces/$(oc project -q)/pods" | jq '.items | length'`.
- **Try a service account:** create one with `oc create serviceaccount reader`, get a token with `oc create token reader`, repeat the curl and read the 403 message.

---

## 12. Key Takeaways

- oc and the web console are just clients of the OpenShift REST API on port 6443; your code can call it too.
- Every request goes through authentication, RBAC authorization and admission before it is stored.
- Integrations use service accounts with bound or mounted tokens, never a person's 24 hour login token.
- Grant only the verbs needed with a Role or ClusterRole plus RoleBindings, and verify with oc auth can-i --as.
- Run integrations inside the cluster when you can, so the token and CA are mounted and nothing is stored.
- Next up is **3scale API Management**, which shows how Red Hat's API manager puts keys, plans and rate limits in front of the APIs you run on OpenShift.
