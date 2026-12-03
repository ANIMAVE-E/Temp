# User workload monitoring

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-user-workload-monitoring

Yuvan joined the platform team at a logistics company in Chennai that tracked about 2 lakh parcels a day across South India. The company ran one OpenShift cluster with 14 worker nodes, and eleven application teams shared it. Every team wanted graphs for its own services, so over two years each team had installed its own Prometheus with a Helm chart.

By the time Yuvan looked, those eleven private Prometheus servers were using about 60 GB of memory between them, more than four whole worker nodes. Two of them had lost their data when a pod moved to another node without a volume. One had a ClusterRole that let it scrape every namespace, so the billing team's salary service metrics were sitting in the tracking team's Grafana. Upgrades were nobody's job, and three instances were two years out of date.

Yuvan's proposal was short: switch on the monitoring stack that OpenShift already ships for user projects, give each team a ServiceMonitor, and delete the rest. This lesson walks through exactly that.

![Map of this topic. A black header node, User workload monitoring, points to a dashed box with six parts. What it is: a second, tenant stack. ServiceMonitor: scrape your own app. Switching it on: one ConfigMap flag. Access and roles: who can do what. Tuning the stack: retention, limits and storage. Interview questions: what they really ask.](../images/openshift-user-workload-monitoring/1796023390340-770772959.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What User Workload Monitoring Is

> 💡 **In one line**
> 
> User workload monitoring is a second, Red Hat supported Prometheus stack in the openshift-user-workload-monitoring namespace that scrapes metrics from your own projects, keeps each project's data separate, and shows it in the same console and query endpoint as the platform metrics.

Every OpenShift 4 cluster already runs a platform monitoring stack in `openshift-monitoring`. It watches nodes, the API server, etcd and the operators. It does not scrape your applications, and Red Hat does not support you adding your app targets to it.

User workload monitoring fills that gap. The Cluster Monitoring Operator deploys and upgrades it, so it moves forward with the cluster. Teams describe what to scrape with small custom resources in their own namespaces. They never touch Prometheus configuration directly.

---

## 2. How the Two Stacks Fit Together

![Architecture of OpenShift monitoring. A black node, the cluster-monitoring-config ConfigMap with enableUserWorkload set to true, controls two stacks. The openshift-monitoring namespace holds the platform Prometheus and Alertmanager. The openshift-user-workload-monitoring namespace, highlighted in yellow, holds a Prometheus and Thanos Ruler and scrapes your projects, which are pods exposing /metrics. Both stacks feed Thanos Querier, one query endpoint, also yellow. Thanos Querier feeds the console Observe menu with metrics, alerts and dashboards, shown in black.](../images/openshift-user-workload-monitoring/1796023391021-258275731.png)

*Two Prometheus stacks, one query endpoint, one console.*

|  | Platform monitoring | User workload monitoring |
|---|---|---|
| Namespace | openshift-monitoring | openshift-user-workload-monitoring |
| On by default | Yes | No, one flag |
| What it scrapes | Nodes, control plane, operators, kube-state-metrics | ServiceMonitors and PodMonitors in user projects |
| Who configures it | Cluster admins through cluster-monitoring-config | Admins tune it; developers add monitors and rules |
| Rule evaluation | Platform Prometheus | User workload Prometheus or Thanos Ruler |
| Default Alertmanager | Platform Alertmanager | Same platform one, unless a dedicated one is enabled |

Projects whose names start with `openshift-` are left to the platform stack. Everything else is fair game for user workload monitoring.

---

## 3. Switching It On

A cluster admin adds one key to the cluster monitoring ConfigMap. If the ConfigMap does not exist yet, create it with this content.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: cluster-monitoring-config
  namespace: openshift-monitoring
data:
  config.yaml: |
    enableUserWorkload: true
```

*The whole switch. Keep any keys that are already in config.yaml when you edit it.*

```bash
oc apply -f cluster-monitoring-config.yaml
oc -n openshift-user-workload-monitoring get pods
```

*Wait a minute or two for the operator to roll out the new stack.*

```plaintext
NAME                                   READY   STATUS    RESTARTS   AGE
prometheus-operator-6f7b748d5b-t7nbg   2/2     Running   0          94s
prometheus-user-workload-0             6/6     Running   0          71s
prometheus-user-workload-1             6/6     Running   0          71s
thanos-ruler-user-workload-0           4/4     Running   0          70s
thanos-ruler-user-workload-1           4/4     Running   0          70s
```

That output is from an OpenShift 4 cluster; the container counts in READY can differ between versions. What matters is two Prometheus replicas and two Thanos Ruler replicas, all Running.

> **Note**
> 
> If the cluster already has the config map with other settings, use `oc -n openshift-monitoring edit configmap cluster-monitoring-config` and add the line instead of replacing the file. Overwriting it can silently drop retention or storage settings for the platform stack.

---

## 4. Scraping Your App with a ServiceMonitor

Now the billing team can monitor their Spring Boot service, which exposes metrics at `/actuator/prometheus` on port 8080. They need a Service with a named port and a ServiceMonitor that selects it.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: billing-api
  namespace: billing
  labels:
    app: billing-api
spec:
  selector:
    app: billing-api
  ports:
    - name: http
      port: 8080
      targetPort: 8080
---
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: billing-api
  namespace: billing
spec:
  selector:
    matchLabels:
      app: billing-api
  endpoints:
    - port: http
      path: /actuator/prometheus
      interval: 30s
      scheme: http
```

*The ServiceMonitor finds Services labelled app: billing-api in its own namespace and scrapes the port named http every 30 seconds.*

- **selector.matchLabels:** must match the labels on the *Service*, not on the pods.
- **port:** is the port *name* from the Service. A port number here is a common reason for zero targets.
- **path and interval:** where the metrics live and how often to read them. 30 seconds is a sensible default.
- **PodMonitor:** does the same job without a Service, for pods such as batch workers that nobody calls over the network.

```bash
oc apply -f billing-monitoring.yaml
oc get servicemonitor -n billing
```

```plaintext
service/billing-api created
servicemonitor.monitoring.coreos.com/billing-api created
NAME          AGE
billing-api   6s
```

Within a minute, a developer can open the Observe menu in the console, pick the billing project and run `up{job="billing-api"}`. A value of 1 for each pod means the scrape works.

![Flow in two rows. Top row: the admin enables the flag, a developer creates a ServiceMonitor, then Prometheus scrapes every 30 seconds, highlighted in yellow. Bottom row: a namespace label is added to each series, Thanos Querier answers queries scoped to your project, also yellow, and the developer sees only their own data, shown in black.](../images/openshift-user-workload-monitoring/1796023391789-410962811.png)

*Every series carries its namespace, and queries from a project are limited to that namespace.*

---

## 5. Who Can Do What

Access is controlled with ordinary OpenShift roles. Admins hand them out per project, so nobody needs cluster admin to monitor their own app.

| Role | Scope | What it allows |
|---|---|---|
| monitoring-rules-view | A project | Read PrometheusRule objects |
| monitoring-rules-edit | A project | Create and edit PrometheusRule objects |
| monitoring-edit | A project | Create ServiceMonitor, PodMonitor and PrometheusRule objects |
| alert-routing-edit | A project | Create AlertmanagerConfig objects for alert routing |
| user-workload-monitoring-config-edit | openshift-user-workload-monitoring | Edit the user workload monitoring ConfigMap |

```bash
oc policy add-role-to-user monitoring-edit priya -n billing
```

*Gives one developer the right to manage monitors and rules in the billing project only.*

```plaintext
clusterrole.rbac.authorization.k8s.io/monitoring-edit added: "priya"
```

If a team wants a project left out completely, for example a scratch project full of noisy test pods, label it.

```bash
oc label namespace load-test openshift.io/user-monitoring=false
```

```plaintext
namespace/load-test labeled
```

---

## 6. Tuning the Stack

The defaults are fine for a lab. For a shared production cluster, admins set retention, storage and limits in a second ConfigMap that lives in the user workload namespace.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: user-workload-monitoring-config
  namespace: openshift-user-workload-monitoring
data:
  config.yaml: |
    prometheus:
      retention: 15d
      retentionSize: 40GB
      enforcedSampleLimit: 50000
      resources:
        requests:
          cpu: 500m
          memory: 2Gi
      volumeClaimTemplate:
        spec:
          storageClassName: gp3-csi
          resources:
            requests:
              storage: 50Gi
    thanosRuler:
      retention: 7d
    alertmanager:
      enabled: true
      enableAlertmanagerConfig: true
```

*Persistent storage, a 15 day or 40 GB retention, a per target sample limit, and a dedicated Alertmanager for user alerts.*

- **volumeClaimTemplate:** without it, Prometheus data lives in an emptyDir and is lost when the pod moves. `gp3-csi` is the default class on OpenShift on AWS; use the class your cluster has.
- **retention and retentionSize:** whichever limit is reached first wins, so the disk never fills.
- **enforcedSampleLimit:** a scrape that returns more than 50,000 samples is rejected. This protects everyone from one app that puts user IDs in labels.
- **alertmanager.enabled:** starts an Alertmanager just for user alerts, and `enableAlertmanagerConfig` lets teams route their own alerts with AlertmanagerConfig objects.

---

## 7. Yuvan's Migration, Step by Step

Yuvan moved all eleven teams in two weeks without losing a single dashboard. The order mattered.

1. **Enable and tune:** turn on user workload monitoring and set storage, retention and sample limits before any team moves.
2. **Grant roles:** give each team `monitoring-edit` in their own projects.
3. **Translate scrape configs:** turn each team's Helm values into ServiceMonitors and PodMonitors.
4. **Run both for a week:** compare `up` and a few key series between the old and new stacks.
5. **Move rules and dashboards:** copy alert rules into PrometheusRule objects and point Grafana at Thanos Querier.
6. **Delete the old Prometheus:** uninstall each Helm release and remove its ClusterRole.

> 💡 **What changed**
> 
> The eleven private Prometheus servers became one supported stack with two replicas. Memory used for monitoring fell from about 60 GB to under 12 GB, the salary metrics leak closed because every query is now scoped to its namespace, and upgrades happen with the cluster instead of never.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift ships a supported stack for app metrics; it is one flag away.
- Reality: each project only sees its own series through the console and Thanos Querier.
- Reality: developers need a project role, not cluster admin, to add monitors and rules.
- Reality: adding app targets to the platform Prometheus is unsupported and gets reverted.

**❌ Cons**

- Myth: every team must install its own Prometheus with Helm.
- Myth: a shared Prometheus means every team can read everyone's metrics.
- Myth: only cluster admins can monitor applications on OpenShift.
- Myth: you can just add your app to the platform Prometheus config.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Replacing cluster-monitoring-config with only the new flag | Existing platform storage and retention settings disappear | Edit the ConfigMap and add the line |
| No volumeClaimTemplate | Metrics vanish when the Prometheus pod restarts on another node | Set persistent storage before teams depend on it |
| ServiceMonitor selector matches pod labels | Zero targets, no error message | Match the Service's labels and use the port name |
| Using a port number in endpoints.port | Target never appears | Use the named port, or targetPort in a PodMonitor |
| No sample limit | One app with high cardinality labels slows the whole stack | Set enforcedSampleLimit |
| Monitoring openshift- namespaces from user stack | Nothing is scraped | Leave those to platform monitoring |

---

## 10. Interview Questions on This Topic

This topic comes up in OpenShift admin and SRE interviews, usually as "how would you let teams monitor their own apps?"

| Question | What a strong answer includes |
|---|---|
| How do you enable app monitoring on OpenShift? | enableUserWorkload: true in cluster-monitoring-config in openshift-monitoring |
| What runs in openshift-user-workload-monitoring? | Prometheus Operator, two Prometheus replicas, Thanos Ruler |
| ServiceMonitor vs PodMonitor? | ServiceMonitor selects Services by label and named port; PodMonitor selects pods directly |
| How is tenant data kept separate? | Namespace label on every series, queries scoped through Thanos Querier, project roles |
| Where do you set retention for user metrics? | user-workload-monitoring-config in openshift-user-workload-monitoring |
| Why not run your own Prometheus per team? | Duplicate cost, no support, upgrade drift, RBAC leaks |

#### A weak answer and a strong one

> I would install Prometheus and Grafana with Helm in each namespace so every team has its own monitoring.

> I would set enableUserWorkload to true in cluster-monitoring-config, tune storage, retention and sample limits in user-workload-monitoring-config, and give teams monitoring-edit in their projects. Teams add ServiceMonitors and PrometheusRules, and queries stay scoped to their namespace. We replaced eleven Helm installed Prometheus servers this way and cut monitoring memory from about 60 GB to under 12 GB.

The strong answer names the exact objects, covers tenancy and ends with a result from real work.

---

## 11. Try This Today

Try it on OpenShift Local, which is free. Give the VM enough memory, turn on cluster monitoring with `crc config set enable-cluster-monitoring true`, then start it.

- **Enable:** log in as kubeadmin and apply the cluster-monitoring-config shown above.
- **Deploy:** any app that exposes Prometheus metrics, such as a Spring Boot app with Actuator and the Micrometer Prometheus registry.
- **Monitor:** create the Service and ServiceMonitor, then run `up` in the Observe menu for your project.
- **Tune:** create user-workload-monitoring-config with `retention: 2d` and watch the Prometheus pods roll.

---

## 12. Key Takeaways

- User workload monitoring is a second, supported Prometheus stack for your own projects, switched on with enableUserWorkload: true.
- It runs in openshift-user-workload-monitoring with Prometheus, Thanos Ruler and its own Prometheus Operator.
- Teams scrape apps with ServiceMonitor or PodMonitor objects in their namespaces, using project roles like monitoring-edit.
- Every query from a project is scoped to that namespace, which keeps tenants apart.
- Set storage, retention and sample limits in user-workload-monitoring-config before teams depend on it.
- Next up is **Custom metrics**, which shows how to add your own business metrics to an app and use them in queries, alerts and autoscaling.
