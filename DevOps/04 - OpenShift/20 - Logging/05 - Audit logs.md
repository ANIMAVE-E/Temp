# Audit logs

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-audit-logs

Esha was a platform engineer at a health insurance claims processor in Chennai. The company ran two OpenShift clusters with 38 namespaces, and the most sensitive one was `claims-prod`, where the database credentials for 4 million policyholder records lived in a Secret. Every audit log from both clusters went to Splunk: about 62 GB a day, costing roughly ₹3.8 lakh a month in licence fees.

In March, finance asked for cuts, and a teammate simply removed the audit pipeline. Nobody noticed until August, when the insurer's compliance team asked two questions: who read the `claims-db` Secret in July, and were any connections to the database namespace blocked? There was no answer. Node level files had rotated away months earlier. The review recorded a finding, and Esha spent three weeks writing explanations instead of fixing anything.

The real problem was never that audit logs cost money. It was that nobody knew which audit events mattered. This lesson fixes that.

![Map of this topic. A black header node reads Audit logs and points to a dashed box with six parts. Four audit sources: APIs, auditd and OVN. The audit input in ClusterLogForwarder. Where to keep them: Loki and a SIEM. Reading one event, field by field. Cutting the noise with the kubeAPIAudit filter. Interview questions: what they really ask.](../images/openshift-audit-logs/1796023557984-12267832.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Audit Logs Are in OpenShift Logging

> 💡 **In one line**
> 
> Audit logs are the security record of a cluster: every request the API servers handled, every system event the node auditd recorded and, when enabled, every allowed or denied network connection, collected as the third log type next to application and infrastructure.

Application logs tell you what your code did. Infrastructure logs tell you what the platform did. Audit logs tell you **who** did something, and whether they were allowed to. Red Hat OpenShift Logging collects them from four sources.

| Source name | What it records | Where it starts on the node |
|---|---|---|
| kubeAPI | Requests to the Kubernetes API server: Pods, Secrets, RBAC | /var/log/kube-apiserver/audit.log |
| openshiftAPI | Requests to the OpenShift API server: Routes, Builds, Projects | /var/log/openshift-apiserver/audit.log |
| auditd | Linux audit events on the node itself | /var/log/audit/audit.log |
| ovn | Network policy ACL decisions, when a namespace turns it on | /var/log/ovn/acl-audit-log.log |

The API server files exist only on control plane nodes. The auditd and OVN files exist on every node. API auditing is on by default with the `Default` profile, which records metadata for every request but not request bodies.

---

## 2. Reading One Audit Event

Before collecting anything, learn to read a single event. `oc adm node-logs` fetches the file through the API, and `jq` picks out one event. This needs cluster admin rights.

```bash
oc adm node-logs master-1 --path=kube-apiserver/audit.log | jq -c 'select(.objectRef.resource=="secrets" and .objectRef.name=="claims-db")' | tail -1 | jq .
```

*Finds the latest event that touched the claims-db Secret on one control plane node. Repeat for each node, because each API server writes its own file.*

```plaintext
{
  "kind": "Event",
  "apiVersion": "audit.k8s.io/v1",
  "level": "Metadata",
  "auditID": "7c1e5a20-3f4b-4d8e-9a61-0b2f7d93c4e8",
  "stage": "ResponseComplete",
  "requestURI": "/api/v1/namespaces/claims-prod/secrets/claims-db",
  "verb": "get",
  "user": {
    "username": "ravi.k@claimsco.in",
    "groups": ["claims-support", "system:authenticated:oauth", "system:authenticated"]
  },
  "sourceIPs": ["10.40.12.87"],
  "userAgent": "oc/4.20.0 (linux/amd64) kubernetes/a1b2c3d",
  "objectRef": {
    "resource": "secrets",
    "namespace": "claims-prod",
    "name": "claims-db",
    "apiVersion": "v1"
  },
  "responseStatus": { "metadata": {}, "code": 200 },
  "requestReceivedTimestamp": "2026-11-30T06:12:44.103211Z",
  "stageTimestamp": "2026-11-30T06:12:44.109874Z",
  "annotations": {
    "authorization.k8s.io/decision": "allow",
    "authorization.k8s.io/reason": "RBAC: allowed by RoleBinding \"support-edit/claims-prod\" of ClusterRole \"edit\" to Group \"claims-support\""
  }
}
```

*A trimmed event from an OpenShift 4.20 cluster; IDs and names will differ on yours.*

| Field | What it answers |
|---|---|
| user.username and groups | Who made the request, person or service account |
| verb and objectRef | What they did, to which resource, in which namespace |
| sourceIPs and userAgent | From where, and with which tool: oc, the console, a controller |
| responseStatus.code | Whether it worked: 200 succeeded, 403 was denied |
| annotations decision and reason | Which RoleBinding allowed it, which is how you find over wide access |
| level | How much detail was kept: Metadata, Request or RequestResponse |

Read the reason annotation above. A support engineer could read a database Secret because the whole support group had the `edit` role in `claims-prod`. That one line is often worth more than the rest of the event.

---

## 3. Network Audit Logs With OVN

OVN-Kubernetes can log every connection that a NetworkPolicy allows or denies, but only for namespaces that ask for it. The annotation sets a syslog severity for each verdict.

```bash
oc annotate namespace claims-db k8s.ovn.org/acl-logging='{"deny": "alert"}'
oc adm node-logs worker-4 --path=ovn/acl-audit-log.log | tail -1
```

*Log denied connections in the database namespace at alert severity, then read the latest line on a node. Adding `"allow": "notice"` would log allowed ones too.*

```plaintext
2026-11-30T06:31:08.442Z|00019|acl_log(ovn_pinctrl0)|INFO|name="NP:claims-db:Ingress", verdict=drop, severity=alert, direction=to-lport: tcp,vlan_tci=0x0000,nw_src=10.129.2.41,nw_dst=10.131.0.18,nw_tos=0,nw_ecn=0,nw_ttl=63,tp_src=50412,tp_dst=5432,tcp_flags=syn
```

*A trimmed denied connection to PostgreSQL on port 5432. The exact ACL name format varies between OpenShift versions.*

> **Note**
> 
> Turn on allow logging only where you need it. A busy namespace can write thousands of allow lines a second, while deny lines are rare and much more interesting.

---

## 4. Collecting Audit Logs With the Audit Input

In Logging 6, audit logs are collected only when a ClusterLogForwarder pipeline uses the reserved `audit` input or a custom input of type audit. The collector's service account needs the `collect-audit-logs` cluster role, and `logging-collector-logs-writer` if it writes to LokiStack.

```bash
oc create sa audit-collector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-audit-logs -z audit-collector -n openshift-logging
oc adm policy add-cluster-role-to-user logging-collector-logs-writer -z audit-collector -n openshift-logging
oc create secret generic splunk-hec -n openshift-logging --from-literal=hecToken="$SPLUNK_HEC_TOKEN"
```

*The HEC token comes from an environment variable, so the token itself is never typed into the command or saved in a file.*

![Audit collection flow from top to bottom. Three sources in a row: the API servers, kubeAPI and openshiftAPI. Node auditd under /var/log/audit. The OVN ACL log of allowed and denied traffic. All three feed the collector, shown in yellow, using the audit input on every node. It passes through the kubeAPIAudit filter, also yellow, which keeps what matters. Then it splits into two outputs: the LokiStack audit tenant, kept 30 days for daily search, and in black, a Splunk index kept 180 days for auditors.](../images/openshift-audit-logs/1796023558746-732588438.png)

*One input, one filter, two destinations with different retention.*

---

## 5. Cutting the Noise With the kubeAPIAudit Filter

Most of Esha's 62 GB a day was machines talking to the API: nodes and monitoring service accounts running `get`, `list` and `watch` thousands of times a minute. The `kubeAPIAudit` filter applies Kubernetes audit policy rules to API events inside the collector, so noise is dropped before it ever leaves the node. The first rule that matches decides the level.

![Decision flow for each API audit event, from top. An API audit event arrives at the filter. Rule 1, in yellow: is it a read request from nodes or monitoring? If yes, level None, shown in grey, and it is dropped. If no, rule 2, in yellow: is it a Secret or ConfigMap? If yes, it is kept at Metadata only, never the values. If no, rule 3, in yellow: is it a write verb such as create, patch or delete? If yes, it is kept at Request level with the body, shown in black. If no, rule 4 keeps it at Metadata, which covers everything else.](../images/openshift-audit-logs/1796023559531-433129887.png)

*Rules run top to bottom, and the first match wins.*

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: audit
  namespace: openshift-logging
spec:
  serviceAccount:
    name: audit-collector
  inputs:
    - name: all-audit
      type: audit
      audit:
        sources:
          - kubeAPI
          - openshiftAPI
          - auditd
          - ovn
  filters:
    - name: audit-policy
      type: kubeAPIAudit
      kubeAPIAudit:
        omitStages:
          - RequestReceived
        rules:
          - level: None
            userGroups:
              - system:nodes
              - system:serviceaccounts:openshift-monitoring
            verbs: ["get", "list", "watch"]
          - level: Metadata
            resources:
              - group: ""
                resources: ["secrets", "configmaps"]
          - level: Request
            verbs: ["create", "update", "patch", "delete", "deletecollection"]
          - level: Metadata
  outputs:
    - name: audit-lokistack
      type: lokiStack
      lokiStack:
        target:
          name: logging-loki
          namespace: openshift-logging
        authentication:
          token:
            from: serviceAccount
      tls:
        ca:
          key: service-ca.crt
          configMapName: openshift-service-ca.crt
    - name: splunk-audit
      type: splunk
      splunk:
        url: https://splunk-hec.claimsco.in:8088
        index: openshift_audit
        authentication:
          token:
            from: secret
            secretName: splunk-hec
            key: hecToken
  pipelines:
    - name: audit-everywhere
      inputRefs:
        - all-audit
      filterRefs:
        - audit-policy
      outputRefs:
        - audit-lokistack
        - splunk-audit
```

*kubeAPIAudit only changes API events. auditd and OVN lines pass through unchanged.*

- **omitStages RequestReceived:** every request otherwise produces two events, one when received and one when complete. Keeping only the final stage halves the count.
- **The None rule:** drops reads by nodes and the monitoring stack, the biggest and least useful stream.
- **Metadata for Secrets and ConfigMaps:** records who touched them without ever storing their contents in a log.
- **Request for writes:** keeps the body of changes, so you can see what a patch actually changed.

This filter does not change what the API servers write to their own node files. That is set separately by the audit profile in `oc edit apiserver cluster`.

---

## 6. Where to Keep Audit Logs and Who Can Read Them

| Destination | Good for | Typical retention |
|---|---|---|
| Control plane node files | A quick look during a live incident | Hours to days, then rotated away |
| LokiStack audit tenant | Daily searches by the platform and security teams | 30 to 90 days, set per tenant |
| External SIEM such as Splunk | Alerts, correlation and auditor requests | Whatever your regulator or contract asks |
| Object storage archive | Cheap long term evidence | Years, if required |

Audit logs show who accessed what, so reading them is itself sensitive. Grant `cluster-logging-audit-view` only to the security group.

```bash
oc create clusterrolebinding secops-audit-view --clusterrole=cluster-logging-audit-view --group=secops
```

In **Observe**, then **Logs**, pick the audit tenant. LogQL's `json` parser flattens nested fields with underscores, so `objectRef.resource` becomes `objectRef_resource`.

```plaintext
{log_type="audit"} | json | objectRef_resource="secrets" | objectRef_namespace="claims-prod" | verb=~"get|update|patch|delete"
```

*Every read or change of a Secret in claims-prod in the chosen time range.*

```plaintext
{log_type="audit"} |= "verdict=drop" |= "NP:claims-db"
```

*Every denied connection into the database namespace.*

---

## 7. Esha's Audit, Replayed Properly

1. **Measure first:** count events per username for a day and find that nodes and monitoring made 81% of them.
2. **Write the filter:** drop machine reads, keep Secrets at Metadata and writes at Request.
3. **Turn on OVN deny logging:** annotate `claims-db` with deny at alert and allow off.
4. **Split retention:** 30 days in LokiStack, 180 days in Splunk as the contract requires.
5. **Restrict access:** bind `cluster-logging-audit-view` to the security group only.
6. **Prove it works:** run the Secret query and hand the result to the compliance team as a sample.

> 💡 **What changed**
> 
> Daily audit volume fell from 62 GB to about 11 GB, and the Splunk bill fell to around ₹70,000 a month. At the next review, the question about the claims-db Secret took one query and four minutes. The audit also showed the whole support group had edit rights in claims-prod, and that was cut to a single on call role.

---

## 8. Common Myths

**✅ Pros**

- Reality: Logging 6 collects audit logs only when a pipeline uses the audit input.
- Reality: a filter that drops machine reads cuts volume sharply and keeps the evidence.
- Reality: Secret events kept at Metadata never contain the Secret values.
- Reality: OVN ACL logs record allowed and denied connections when a namespace opts in.

**❌ Cons**

- Myth: installing OpenShift Logging stores audit logs automatically.
- Myth: the only way to save money is to stop forwarding audit logs.
- Myth: auditing Secrets puts passwords into your logs.
- Myth: audit logs only cover API calls, never network traffic.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Removing the audit pipeline to save cost | No evidence when auditors or attackers show up | Filter with kubeAPIAudit instead of switching off |
| RequestResponse level for Secrets | Secret contents can end up in log storage | Keep Secrets and ConfigMaps at Metadata |
| Searching one control plane node file | The request may have hit another API server | Search the forwarded copy, or every node |
| Giving everyone audit view | Access patterns leak to people who should not see them | Bind cluster-logging-audit-view to security only |
| Allow logging on every namespace | OVN logs flood storage | Log denies widely, allows only where needed |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What sources make up audit logs? | kubeAPI, openshiftAPI, auditd and OVN ACL logs |
| How do you find who changed a Secret? | Filter on objectRef and verb, read user, sourceIPs and the reason annotation |
| How do you reduce audit log volume? | kubeAPIAudit rules, omitStages, drop machine reads, keep writes |
| Why Metadata for Secrets? | Records access without storing values in logs |
| How long should you keep them? | As your regulator or contract says, usually in a SIEM or archive |

#### A weak answer and a strong one

> Audit logs track everything users do. We send all of them to Splunk.

> OpenShift audit logs come from the API servers, node auditd and OVN ACL logging. I collect them with the audit input of a ClusterLogForwarder and apply a kubeAPIAudit filter: reads by nodes and monitoring are dropped, Secrets stay at Metadata so values never reach the logs, and writes keep the request body. We keep 30 days in LokiStack and 180 in Splunk. That cut our volume from 62 GB to 11 GB a day without losing any evidence.

The strong answer names the sources, explains how noise is cut safely and backs it with numbers.

---

## 11. Try This Today

Use OpenShift Local, free with a Red Hat developer account, where you are cluster admin.

- **Make an event:** `oc new-project audit-lab`, then `oc create secret generic demo --from-literal=k=v -n audit-lab`.
- **Find it:** `oc get nodes`, then `oc adm node-logs NODE --path=kube-apiserver/audit.log | jq -c 'select(.objectRef.name=="demo")' | tail -2`.
- **Read it:** note the user, verb, responseStatus code and the reason annotation.
- **Try a denial:** `oc get secret demo -n audit-lab --as=system:anonymous`, then find the event with code 403.
- **Write a policy:** draft kubeAPIAudit rules for your own team on paper, with a reason for every rule.

---

## 12. Key Takeaways

- Audit logs record who did what: API server requests, node auditd events and opted in OVN network decisions.
- Each event's user, verb, objectRef, responseStatus and reason annotation answer most questions.
- In Logging 6, collect them with the audit input, a service account with collect-audit-logs and a pipeline.
- The kubeAPIAudit filter cuts machine noise while keeping Secrets at Metadata and writes at Request.
- Keep audit logs off the cluster for as long as your rules require, and limit who can read them.
- Next up is **Vector**, which looks inside the collector that reads all these logs on every node and ships them out.
