# Audit logging

*OpenShift › Security & Compliance Advanced*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-audit-logging

Myra was an SRE at a lending startup in Gurugram. The company ran three self managed OpenShift clusters on AWS, and the busiest service was loan disbursal, which sent money to borrowers' bank accounts through a partner bank API. At 11:42 PM one Thursday, every disbursal call started failing with a 401 from the bank. For 26 minutes, about 1,900 approved loans sat stuck while customers kept refreshing the app.

The cause was simple: someone had replaced the Kubernetes Secret holding the bank API key with an old value. Finding out who was not simple. Fourteen people had cluster admin rights, and nobody remembered touching it. Myra spent four hours pulling audit files from three control plane nodes and grepping through about 3 GB of JSON on a laptop. The answer turned out to be a forgotten sync job, but the compliance team asked a harder question the next morning: if a node had been rebuilt that night, would the evidence still exist at all?

That question is the heart of audit logging. OpenShift records every API request, but recording is only the first step.

![Map of this topic. A black header node reads Audit logging and points to six parts. What gets recorded: who, what, when and from where. Where logs live: files on the control plane nodes. Searching with jq: find the change fast. Audit profiles: how much detail to keep. Forwarding off cluster with ClusterLogForwarder. Interview questions: what they really ask.](../images/openshift-audit-logging/1796022801140-941184989.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Audit Logging Is on OpenShift

> 💡 **In one line**
> 
> Audit logging is the API server's own record of every request made to the cluster: who made it, what they did to which object, when, from which IP, and whether it was allowed, written as one JSON event per request.

Everything in OpenShift goes through an API server. `oc apply`, the web console, Argo CD, an operator reconciling its resources, a pod reading a ConfigMap: all of them are API calls. Auditing is on by default, so every one of those calls leaves an event.

Audit logs are different from the other logs you already know.

| Log type | What it tells you | Example question it answers |
|---|---|---|
| Application logs | What your code printed | Why did the disbursal call return 401? |
| Kubernetes events | Short lived status changes, kept for about an hour | Why is this pod in CrashLoopBackOff? |
| API audit logs | Every request to the API servers, with identity | Who patched the bank-api Secret at 11:40 PM? |
| Node audit logs (auditd) | Linux level actions on the node itself | Who ran a command as root on this node? |

---

## 2. Where the Audit Logs Live

OpenShift runs more than one API server, and each writes its own audit log on every control plane node.

| Path under /var/log | Written by | What you find there |
|---|---|---|
| kube-apiserver/audit.log | Kubernetes API server | Pods, Secrets, ConfigMaps, Deployments, RBAC |
| openshift-apiserver/audit.log | OpenShift API server | Routes, BuildConfigs, ImageStreams, Projects |
| oauth-apiserver/audit.log | OAuth API server | Users, groups, OAuth access tokens |
| oauth-server/audit.log | OAuth server | Login attempts, successful and failed |
| audit/audit.log | Linux auditd on the node | Node level system activity |

Here is the path a single request takes before it lands in one of those files.

![Flow of one audited request from top to bottom. A request arrives, oc patch secret bank-api. The API server authenticates and authorizes it. The audit policy, in yellow, decides how much detail to record based on the profile. An audit event is written, in yellow, with user, verb, object and result. At the bottom, in black, the event lands in audit.log on each control plane node.](../images/openshift-audit-logging/1796022802204-689161740.png)

*Every request is audited, including the ones that get denied.*

You do not need SSH to read these files. `oc adm node-logs` fetches them through the API, as long as you have cluster admin rights.

```bash
oc adm node-logs --role=master --path=kube-apiserver/
```

*Lists the kube-apiserver audit files on every control plane node.*

On a three node control plane the output looks like this; file names and timestamps will differ.

```plaintext
cp-0.prod.example.com audit-2026-11-27T22-41-07.113.log
cp-0.prod.example.com audit.log
cp-1.prod.example.com audit-2026-11-27T23-02-55.484.log
cp-1.prod.example.com audit.log
cp-2.prod.example.com audit-2026-11-27T22-58-31.902.log
cp-2.prod.example.com audit.log
```

The current file is `audit.log`; rotated files carry a timestamp. Requests are load balanced, so one person's actions can be spread across all three nodes.

---

## 3. Reading an Audit Event

Each line is a JSON event of kind `Event` from `audit.k8s.io/v1`. This is the event Myra was hunting for, formatted for reading.

```json
{
  "kind": "Event",
  "apiVersion": "audit.k8s.io/v1",
  "level": "Metadata",
  "auditID": "5d2e8c1a-7f43-4b9e-9a10-3c6f2b8e41d7",
  "stage": "ResponseComplete",
  "requestURI": "/api/v1/namespaces/disbursal/secrets/bank-api",
  "verb": "patch",
  "user": {
    "username": "system:serviceaccount:platform-tools:secret-sync",
    "groups": ["system:serviceaccounts", "system:serviceaccounts:platform-tools", "system:authenticated"]
  },
  "sourceIPs": ["10.128.4.37"],
  "userAgent": "secret-sync/1.3",
  "objectRef": {
    "resource": "secrets",
    "namespace": "disbursal",
    "name": "bank-api",
    "apiVersion": "v1"
  },
  "responseStatus": { "code": 200 },
  "requestReceivedTimestamp": "2026-11-27T18:10:04.218Z",
  "stageTimestamp": "2026-11-27T18:10:04.231Z",
  "annotations": {
    "authorization.k8s.io/decision": "allow",
    "authorization.k8s.io/reason": "RBAC: allowed by ClusterRoleBinding \"secret-sync-admin\" of ClusterRole \"cluster-admin\" to ServiceAccount \"secret-sync/platform-tools\""
  }
}
```

*One request, one event. Timestamps are in UTC, so 18:10 UTC is 11:40 PM IST.*

- **user.username:** who made the call. A `system:serviceaccount:` prefix means a pod, not a person.
- **verb and objectRef:** what was done to which object: here a `patch` on Secret `bank-api` in `disbursal`.
- **sourceIPs and userAgent:** where it came from. 10.128.x.x is a pod IP, not a laptop.
- **responseStatus.code:** whether it worked. 403 means it was denied, which is just as interesting in an investigation.
- **annotations:** why it was allowed. This one shows the service account had been bound to cluster-admin.

> **Note**
> 
> Secrets, Routes and OAuthClient objects are only ever logged at the metadata level, whatever profile you pick. Audit logs tell you who changed a Secret, never its value. That is deliberate.

---

## 4. Searching Audit Logs with oc and jq

Pipe a file through `jq` and filter on the fields you just learned. This finds every write to Secrets in the disbursal namespace.

```bash
for node in cp-0.prod.example.com cp-1.prod.example.com cp-2.prod.example.com; do
  oc adm node-logs "$node" --path=kube-apiserver/audit.log |
    jq -c 'select(.objectRef.resource == "secrets"
      and .objectRef.namespace == "disbursal"
      and (.verb == "patch" or .verb == "update" or .verb == "delete"))
      | {time: .requestReceivedTimestamp, user: .user.username, verb: .verb, name: .objectRef.name, code: .responseStatus.code}'
done
```

*Loops over all three control plane nodes, because the request could have hit any of them.*

```plaintext
{"time":"2026-11-27T18:10:04.218Z","user":"system:serviceaccount:platform-tools:secret-sync","verb":"patch","name":"bank-api","code":200}
```

Other searches worth keeping in a notes file:

- **Everything one person did:** `select(.user.username == "myra.s")`
- **Denied requests:** `select(.responseStatus.code == 403)`, useful for spotting probing or broken RBAC.
- **Deleted namespaces:** `select(.verb == "delete" and .objectRef.resource == "namespaces")`
- **Failed logins:** read `oauth-server/audit.log` and filter on the authentication decision annotation.

For a support case or an offline investigation, `oc adm must-gather -- /usr/bin/gather_audit_logs` collects the audit files from every node into a local folder.

---

## 5. Audit Profiles: How Much Detail to Keep

OpenShift does not ask you to write a raw Kubernetes audit policy. You pick a profile on the cluster wide `APIServer` resource, and it applies to the Kubernetes, OpenShift and OAuth API servers.

| Profile | What it records | When to use it |
|---|---|---|
| Default | Metadata for all read and write requests; no request bodies except OAuth access token requests | Most clusters, and the starting point |
| WriteRequestBodies | Default plus request bodies for writes (create, update, patch) | When you must see what changed, not just who changed it |
| AllRequestBodies | WriteRequestBodies plus bodies for reads (get, list) | Short investigations; it produces much more data |
| None | Nothing | Not recommended; you lose the evidence trail |

You can also give one group a stronger profile with `customRules`. Myra's team kept Default for everyone and recorded write bodies for humans who log in through OAuth.

```yaml
apiVersion: config.openshift.io/v1
kind: APIServer
metadata:
  name: cluster
spec:
  audit:
    profile: Default
    customRules:
      - group: system:authenticated:oauth
        profile: WriteRequestBodies
```

*Applied with `oc edit apiserver cluster` or `oc apply`. The first matching rule wins, and the top level profile covers everyone else.*

The change rolls out new revisions of the API servers one node at a time. Check progress with this command.

```bash
oc get kubeapiserver -o=jsonpath='{range .items[0].status.conditions[?(@.type=="NodeInstallerProgressing")]}{.reason}{"\n"}{.message}{"\n"}{end}'
```

```plaintext
AllNodesAtLatestRevision
3 nodes are at revision 14
```

---

## 6. Forwarding Audit Logs Off the Cluster

Files on control plane nodes rotate, and they disappear when a node is replaced. They also sit on the same cluster an attacker might control. For real retention, forward them to a system outside the cluster. On OpenShift that is the job of the Red Hat OpenShift Logging Operator.

![Audit forwarding pipeline in two rows. Top row: audit.log files on the control plane nodes are read by collector pods running Vector on every node, which feed the ClusterLogForwarder in yellow with the audit input. An arrow leads to the second row: Splunk or CloudWatch outside the cluster, then retention where logs are kept for a year, and finally search and alerts in black, giving answers in minutes.](../images/openshift-audit-logging/1796022803089-476795939.png)

*The cluster produces the evidence; a separate system keeps it safe and searchable.*

Audit logs are never forwarded unless you ask for them. The collector service account first needs permission to read them.

```bash
oc create serviceaccount audit-collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-audit-logs -z audit-collector -n openshift-logging
```

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: audit-forwarder
  namespace: openshift-logging
spec:
  serviceAccount:
    name: audit-collector
  outputs:
    - name: splunk-audit
      type: splunk
      splunk:
        url: https://splunk-hec.example.com:8088
        index: openshift_audit
        authentication:
          token:
            from: secret
            secretName: splunk-hec
            key: hecToken
  pipelines:
    - name: audit-to-splunk
      inputRefs:
        - audit
      outputRefs:
        - splunk-audit
```

*The `audit` input covers the API server audit logs and the node auditd logs. The HEC token lives in a Secret, never in this file.*

Once it is running, `oc get pods -n openshift-logging` shows one collector pod per node, and events start appearing in the Splunk index within seconds.

---

## 7. Myra's Incident, Replayed Properly

A month later the same kind of Secret change happened in staging. This time the investigation went like this.

1. **Note the time window:** failures started at 11:42 PM IST, so search from 18:00 to 18:15 UTC.
2. **Search the forwarded index:** filter on `objectRef.resource=secrets` and the namespace, no node access needed.
3. **Read the identity:** the user was the `secret-sync` service account, not a person.
4. **Read the reason annotation:** it was allowed through a ClusterRoleBinding to cluster-admin.
5. **Fix the cause:** scope the service account to a Role in only the namespaces it syncs, and fix its source of truth.
6. **Add an alert:** any write to Secrets in `disbursal` by a non approved identity pages the on call engineer.

> 💡 **What changed**
> 
> The answer took three minutes instead of four hours, and it would have survived a node rebuild. Myra also used the same audit data to show that only 3 of the 14 cluster admins had used those rights in 90 days, so the other 11 were removed.

---

## 8. Common Myths

**✅ Pros**

- Reality: auditing is on by default with the Default profile; you tune it, you do not turn it on.
- Reality: Secret values never appear in audit logs, only who touched the Secret and when.
- Reality: node files rotate and vanish with the node, so they are not long term storage.
- Reality: service accounts make most API calls, so audits cover machines as well as people.

**❌ Cons**

- Myth: you must enable auditing after installing OpenShift.
- Myth: AllRequestBodies lets you recover a deleted Secret's value from the logs.
- Myth: the audit logs on the control plane nodes are enough for compliance.
- Myth: audit logs are only about what human users did.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Searching only one control plane node | The request landed on another node and you miss it | Loop over every node or search the forwarded copy |
| Setting AllRequestBodies cluster wide for good | Log volume and storage cost jump sharply | Use Default plus customRules for the groups that matter |
| Setting the profile to None to save disk | No evidence trail when something goes wrong | Keep Default and forward logs off the cluster |
| Forgetting timestamps are UTC | You search the wrong window and find nothing | Convert IST to UTC first (subtract 5:30) |
| Forwarding without the collect-audit-logs role | The audit input is rejected and nothing ships | Bind collect-audit-logs to the collector service account |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where are API audit logs stored on OpenShift? | Control plane nodes, per API server path, read with oc adm node-logs |
| What audit profiles exist? | Default, WriteRequestBodies, AllRequestBodies, None, and customRules per group |
| How do you find who deleted a resource? | Filter on verb, objectRef and time with jq, check user and annotations |
| Can audit logs show a Secret's value? | No, Secrets are metadata only by design |
| How do you keep audit logs for a year? | ClusterLogForwarder with the audit input to an external store |

#### A weak answer and a strong one

> OpenShift has audit logs on the master nodes, and you can check them if something goes wrong.

> Every API request is audited by default with the Default profile. Each API server writes JSON events under /var/log on the control plane nodes, and I read them with oc adm node-logs and jq, filtering on verb, objectRef and user. I use customRules to record write bodies for OAuth users, and a ClusterLogForwarder ships the audit input to Splunk, because node files rotate. That setup cut one of our investigations from four hours to three minutes.

The strong answer covers where the logs live, how to search them, how to tune them and why forwarding matters, then ends with a real result.

---

## 11. Try This Today

This takes about 20 minutes on a free Red Hat Developer account.

- **Get a cluster:** run OpenShift Local (`crc start`) on a laptop with enough RAM, so you have cluster admin rights.
- **Make some noise:** create a project, add a Secret, patch it, then delete it.
- **Find yourself:** use `oc adm node-logs --role=master --path=kube-apiserver/audit.log` with the jq filter from section 4 and find each of your three actions.
- **Look at a denial:** run `oc get secrets -n openshift-config --as=system:anonymous` and find the 403 event it produced.

---

## 12. Key Takeaways

- OpenShift audits every API request by default, as one JSON event per request.
- Each API server writes its own audit.log on every control plane node; read them with oc adm node-logs.
- user, verb, objectRef, responseStatus and annotations answer who, what, whether and why.
- Pick a profile on the APIServer resource, and use customRules for groups that need more detail.
- Forward the audit input with a ClusterLogForwarder so evidence outlives the nodes.
- Next up is **Network isolation**, which shows how to control which pods and projects can talk to each other on OpenShift.
