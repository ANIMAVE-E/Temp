# Kubernetes

Pods, Deployments, Services, storage, scheduling, security, observability and cluster internals.

Group: Containers & Orchestration

## 01. Kubernetes Fundamentals

- [What is Kubernetes?](01%20-%20Kubernetes%20Fundamentals/01%20-%20What%20is%20Kubernetes-.md)
- [Why Kubernetes?](01%20-%20Kubernetes%20Fundamentals/02%20-%20Why%20Kubernetes-.md)
- [Problems Kubernetes Solves](01%20-%20Kubernetes%20Fundamentals/03%20-%20Problems%20Kubernetes%20Solves.md)
- [Container Orchestration](01%20-%20Kubernetes%20Fundamentals/04%20-%20Container%20Orchestration.md)
- [Kubernetes Features](01%20-%20Kubernetes%20Fundamentals/05%20-%20Kubernetes%20Features.md)
- [Kubernetes Architecture Overview](01%20-%20Kubernetes%20Fundamentals/06%20-%20Kubernetes%20Architecture%20Overview.md)
- [Kubernetes Workflow](01%20-%20Kubernetes%20Fundamentals/07%20-%20Kubernetes%20Workflow.md)
- [Kubernetes vs Docker](01%20-%20Kubernetes%20Fundamentals/08%20-%20Kubernetes%20vs%20Docker.md)
- [Kubernetes Use Cases](01%20-%20Kubernetes%20Fundamentals/09%20-%20Kubernetes%20Use%20Cases.md)

## 02. Kubernetes Architecture

- [Control Plane](02%20-%20Kubernetes%20Architecture/01%20-%20Control%20Plane.md)
- [Worker Nodes](02%20-%20Kubernetes%20Architecture/02%20-%20Worker%20Nodes.md)
- [API Server](02%20-%20Kubernetes%20Architecture/03%20-%20API%20Server.md)
- [etcd](02%20-%20Kubernetes%20Architecture/04%20-%20etcd.md)
- [Scheduler](02%20-%20Kubernetes%20Architecture/05%20-%20Scheduler.md)
- [Controller Manager](02%20-%20Kubernetes%20Architecture/06%20-%20Controller%20Manager.md)
- [Cloud Controller Manager](02%20-%20Kubernetes%20Architecture/07%20-%20Cloud%20Controller%20Manager.md)
- [kubelet](02%20-%20Kubernetes%20Architecture/08%20-%20kubelet.md)
- [kube-proxy](02%20-%20Kubernetes%20Architecture/09%20-%20kube-proxy.md)
- [Container Runtime](02%20-%20Kubernetes%20Architecture/10%20-%20Container%20Runtime.md)
- [Node Registration](02%20-%20Kubernetes%20Architecture/11%20-%20Node%20Registration.md)
- [Cluster Communication](02%20-%20Kubernetes%20Architecture/12%20-%20Cluster%20Communication.md)

## 03. Pods

- [What is a Pod?](03%20-%20Pods/01%20-%20What%20is%20a%20Pod-.md)
- [Pod Lifecycle](03%20-%20Pods/02%20-%20Pod%20Lifecycle.md)
- [Multi-Container Pods](03%20-%20Pods/03%20-%20Multi-Container%20Pods.md)
- [Init Containers](03%20-%20Pods/04%20-%20Init%20Containers.md)
- [Sidecar Containers](03%20-%20Pods/05%20-%20Sidecar%20Containers.md)
- [Ephemeral Containers](03%20-%20Pods/06%20-%20Ephemeral%20Containers.md)
- [Pod Phases](03%20-%20Pods/07%20-%20Pod%20Phases.md)
- [Pod Restart Policy](03%20-%20Pods/08%20-%20Pod%20Restart%20Policy.md)
- [Static Pods](03%20-%20Pods/09%20-%20Static%20Pods.md)
- [Pod Scheduling Basics](03%20-%20Pods/10%20-%20Pod%20Scheduling%20Basics.md)
- [Pod Manifest](03%20-%20Pods/11%20-%20Pod%20Manifest.md)
- [Labels](03%20-%20Pods/12%20-%20Labels.md)
- [Selectors](03%20-%20Pods/13%20-%20Selectors.md)
- [Annotations](03%20-%20Pods/14%20-%20Annotations.md)

## 04. Deployments

- [What is Deployment?](04%20-%20Deployments/01%20-%20What%20is%20Deployment-.md)
- [ReplicaSet](04%20-%20Deployments/02%20-%20ReplicaSet.md)
- [Desired State](04%20-%20Deployments/03%20-%20Desired%20State.md)
- [Rolling Updates](04%20-%20Deployments/04%20-%20Rolling%20Updates.md)
- [Rollback](04%20-%20Deployments/05%20-%20Rollback.md)
- [Scaling](04%20-%20Deployments/06%20-%20Scaling.md)
- [Deployment Strategy](04%20-%20Deployments/07%20-%20Deployment%20Strategy.md)
- [Revision History](04%20-%20Deployments/08%20-%20Revision%20History.md)
- [Deployment Manifest](04%20-%20Deployments/09%20-%20Deployment%20Manifest.md)

## 05. ReplicaSet & Replication

- [Replication Controller](05%20-%20ReplicaSet%20&%20Replication/01%20-%20Replication%20Controller.md)
- [Scaling Replicas](05%20-%20ReplicaSet%20&%20Replication/02%20-%20Scaling%20Replicas.md)
- [Self-Healing](05%20-%20ReplicaSet%20&%20Replication/03%20-%20Self-Healing.md)
- [Pod Replacement](05%20-%20ReplicaSet%20&%20Replication/04%20-%20Pod%20Replacement.md)

## 06. Services

- [Why Services?](06%20-%20Services/01%20-%20Why%20Services-.md)
- [ClusterIP](06%20-%20Services/02%20-%20ClusterIP.md)
- [NodePort](06%20-%20Services/03%20-%20NodePort.md)
- [LoadBalancer](06%20-%20Services/04%20-%20LoadBalancer.md)
- [ExternalName](06%20-%20Services/05%20-%20ExternalName.md)
- [Headless Service](06%20-%20Services/06%20-%20Headless%20Service.md)
- [Service Discovery](06%20-%20Services/07%20-%20Service%20Discovery.md)
- [DNS](06%20-%20Services/08%20-%20DNS.md)
- [Endpoint](06%20-%20Services/09%20-%20Endpoint.md)
- [EndpointSlice](06%20-%20Services/10%20-%20EndpointSlice.md)

## 07. Ingress

- [What is Ingress?](07%20-%20Ingress/01%20-%20What%20is%20Ingress-.md)
- [Ingress Controller](07%20-%20Ingress/02%20-%20Ingress%20Controller.md)
- [Path-Based Routing](07%20-%20Ingress/03%20-%20Path-Based%20Routing.md)
- [Host-Based Routing](07%20-%20Ingress/04%20-%20Host-Based%20Routing.md)
- [TLS](07%20-%20Ingress/05%20-%20TLS.md)
- [Default Backend](07%20-%20Ingress/06%20-%20Default%20Backend.md)
- [Ingress vs LoadBalancer](07%20-%20Ingress/07%20-%20Ingress%20vs%20LoadBalancer.md)

## 08. Configuration

- [ConfigMap](08%20-%20Configuration/01%20-%20ConfigMap.md)
- [Secrets](08%20-%20Configuration/02%20-%20Secrets.md)
- [Environment Variables](08%20-%20Configuration/03%20-%20Environment%20Variables.md)
- [Volume Configuration](08%20-%20Configuration/04%20-%20Volume%20Configuration.md)
- [Secret Types](08%20-%20Configuration/05%20-%20Secret%20Types.md)
- [ConfigMap vs Secret](08%20-%20Configuration/06%20-%20ConfigMap%20vs%20Secret.md)

## 09. Storage

- [Volumes](09%20-%20Storage/01%20-%20Volumes.md)
- [Persistent Volume (PV)](09%20-%20Storage/02%20-%20Persistent%20Volume%20(PV).md)
- [Persistent Volume Claim (PVC)](09%20-%20Storage/03%20-%20Persistent%20Volume%20Claim%20(PVC).md)
- [StorageClass](09%20-%20Storage/04%20-%20StorageClass.md)
- [Dynamic Provisioning](09%20-%20Storage/05%20-%20Dynamic%20Provisioning.md)
- [Access Modes](09%20-%20Storage/06%20-%20Access%20Modes.md)
- [Reclaim Policies](09%20-%20Storage/07%20-%20Reclaim%20Policies.md)
- [Stateful Storage Concepts](09%20-%20Storage/08%20-%20Stateful%20Storage%20Concepts.md)

## 10. Namespaces & Resource Management

- [Namespaces](10%20-%20Namespaces%20&%20Resource%20Management/01%20-%20Namespaces.md)
- [ResourceQuota](10%20-%20Namespaces%20&%20Resource%20Management/02%20-%20ResourceQuota.md)
- [LimitRange](10%20-%20Namespaces%20&%20Resource%20Management/03%20-%20LimitRange.md)
- [Resource Requests](10%20-%20Namespaces%20&%20Resource%20Management/04%20-%20Resource%20Requests.md)
- [Resource Limits](10%20-%20Namespaces%20&%20Resource%20Management/05%20-%20Resource%20Limits.md)
- [CPU Requests](10%20-%20Namespaces%20&%20Resource%20Management/06%20-%20CPU%20Requests.md)
- [Memory Requests](10%20-%20Namespaces%20&%20Resource%20Management/07%20-%20Memory%20Requests.md)

## 11. Scheduling

- [Node Selector](11%20-%20Scheduling/01%20-%20Node%20Selector.md)
- [Node Affinity](11%20-%20Scheduling/02%20-%20Node%20Affinity.md)
- [Pod Affinity](11%20-%20Scheduling/03%20-%20Pod%20Affinity.md)
- [Pod Anti-Affinity](11%20-%20Scheduling/04%20-%20Pod%20Anti-Affinity.md)
- [Taints](11%20-%20Scheduling/05%20-%20Taints.md)
- [Tolerations](11%20-%20Scheduling/06%20-%20Tolerations.md)
- [Priority Classes](11%20-%20Scheduling/07%20-%20Priority%20Classes.md)
- [Pod Topology Spread Constraints](11%20-%20Scheduling/08%20-%20Pod%20Topology%20Spread%20Constraints.md)

## 12. Stateful Applications

- [StatefulSet](12%20-%20Stateful%20Applications/01%20-%20StatefulSet.md)
- [Stable Network Identity](12%20-%20Stateful%20Applications/02%20-%20Stable%20Network%20Identity.md)
- [Persistent Storage](12%20-%20Stateful%20Applications/03%20-%20Persistent%20Storage.md)
- [Ordered Deployment](12%20-%20Stateful%20Applications/04%20-%20Ordered%20Deployment.md)
- [Ordered Scaling](12%20-%20Stateful%20Applications/05%20-%20Ordered%20Scaling.md)
- [Ordered Termination](12%20-%20Stateful%20Applications/06%20-%20Ordered%20Termination.md)

## 13. DaemonSet & Jobs

- [DaemonSet](13%20-%20DaemonSet%20&%20Jobs/01%20-%20DaemonSet.md)
- [Job](13%20-%20DaemonSet%20&%20Jobs/02%20-%20Job.md)
- [CronJob](13%20-%20DaemonSet%20&%20Jobs/03%20-%20CronJob.md)
- [Use Cases](13%20-%20DaemonSet%20&%20Jobs/04%20-%20Use%20Cases.md)
- [Completion Policy](13%20-%20DaemonSet%20&%20Jobs/05%20-%20Completion%20Policy.md)
- [Parallel Jobs](13%20-%20DaemonSet%20&%20Jobs/06%20-%20Parallel%20Jobs.md)

## 14. Networking

- [Pod-to-Pod Communication](14%20-%20Networking/01%20-%20Pod-to-Pod%20Communication.md)
- [Pod-to-Service Communication](14%20-%20Networking/02%20-%20Pod-to-Service%20Communication.md)
- [Service-to-Service Communication](14%20-%20Networking/03%20-%20Service-to-Service%20Communication.md)
- [CNI](14%20-%20Networking/04%20-%20CNI.md)
- [Network Policies](14%20-%20Networking/05%20-%20Network%20Policies.md)
- [Cluster DNS](14%20-%20Networking/06%20-%20Cluster%20DNS.md)
- [CoreDNS](14%20-%20Networking/07%20-%20CoreDNS.md)

## 15. Security

- [RBAC](15%20-%20Security/01%20-%20RBAC.md)
- [Service Accounts](15%20-%20Security/02%20-%20Service%20Accounts.md)
- [Roles](15%20-%20Security/03%20-%20Roles.md)
- [ClusterRoles](15%20-%20Security/04%20-%20ClusterRoles.md)
- [RoleBindings](15%20-%20Security/05%20-%20RoleBindings.md)
- [ClusterRoleBindings](15%20-%20Security/06%20-%20ClusterRoleBindings.md)
- [Security Context](15%20-%20Security/07%20-%20Security%20Context.md)
- [Pod Security Standards](15%20-%20Security/08%20-%20Pod%20Security%20Standards.md)

## 16. Health Checks

- [Liveness Probe](16%20-%20Health%20Checks/01%20-%20Liveness%20Probe.md)
- [Readiness Probe](16%20-%20Health%20Checks/02%20-%20Readiness%20Probe.md)
- [Startup Probe](16%20-%20Health%20Checks/03%20-%20Startup%20Probe.md)
- [Health Check Strategies](16%20-%20Health%20Checks/04%20-%20Health%20Check%20Strategies.md)
- [Restart Policies](16%20-%20Health%20Checks/05%20-%20Restart%20Policies.md)

## 17. Autoscaling

- [Horizontal Pod Autoscaler (HPA)](17%20-%20Autoscaling/01%20-%20Horizontal%20Pod%20Autoscaler%20(HPA).md)
- [Vertical Pod Autoscaler (Concept)](17%20-%20Autoscaling/02%20-%20Vertical%20Pod%20Autoscaler%20(Concept).md)
- [Cluster Autoscaler (Concept)](17%20-%20Autoscaling/03%20-%20Cluster%20Autoscaler%20(Concept).md)
- [Metrics Server](17%20-%20Autoscaling/04%20-%20Metrics%20Server.md)
- [Scaling Strategies](17%20-%20Autoscaling/05%20-%20Scaling%20Strategies.md)

## 18. Rolling Updates

- [Rolling Update](18%20-%20Rolling%20Updates/01%20-%20Rolling%20Update.md)
- [Recreate](18%20-%20Rolling%20Updates/02%20-%20Recreate.md)
- [Blue-Green Deployment (Concept)](18%20-%20Rolling%20Updates/03%20-%20Blue-Green%20Deployment%20(Concept).md)
- [Canary Deployment (Concept)](18%20-%20Rolling%20Updates/04%20-%20Canary%20Deployment%20(Concept).md)
- [Zero-Downtime Deployment](18%20-%20Rolling%20Updates/05%20-%20Zero-Downtime%20Deployment.md)

## 19. Observability

- [kubectl logs](19%20-%20Observability/01%20-%20kubectl%20logs.md)
- [kubectl describe](19%20-%20Observability/02%20-%20kubectl%20describe.md)
- [kubectl exec](19%20-%20Observability/03%20-%20kubectl%20exec.md)
- [kubectl top](19%20-%20Observability/04%20-%20kubectl%20top.md)
- [Events](19%20-%20Observability/05%20-%20Events.md)
- [Debugging Pods](19%20-%20Observability/06%20-%20Debugging%20Pods.md)
- [Prometheus (Concept)](19%20-%20Observability/07%20-%20Prometheus%20(Concept).md)
- [Grafana (Concept)](19%20-%20Observability/08%20-%20Grafana%20(Concept).md)

## 20. kubectl

- [get](20%20-%20kubectl/01%20-%20get.md)
- [describe](20%20-%20kubectl/02%20-%20describe.md)
- [apply](20%20-%20kubectl/03%20-%20apply.md)
- [create](20%20-%20kubectl/04%20-%20create.md)
- [delete](20%20-%20kubectl/05%20-%20delete.md)
- [edit](20%20-%20kubectl/06%20-%20edit.md)
- [patch](20%20-%20kubectl/07%20-%20patch.md)
- [exec](20%20-%20kubectl/08%20-%20exec.md)
- [logs](20%20-%20kubectl/09%20-%20logs.md)
- [top](20%20-%20kubectl/10%20-%20top.md)
- [cp](20%20-%20kubectl/11%20-%20cp.md)
- [port-forward](20%20-%20kubectl/12%20-%20port-forward.md)
- [expose](20%20-%20kubectl/13%20-%20expose.md)
- [rollout](20%20-%20kubectl/14%20-%20rollout.md)
- [scale](20%20-%20kubectl/15%20-%20scale.md)
- [drain](20%20-%20kubectl/16%20-%20drain.md)
- [cordon](20%20-%20kubectl/17%20-%20cordon.md)
- [uncordon](20%20-%20kubectl/18%20-%20uncordon.md)

## 21. Kubernetes Internals

- [Kubernetes Control Loop](21%20-%20Kubernetes%20Internals/01%20-%20Kubernetes%20Control%20Loop.md)
- [Reconciliation](21%20-%20Kubernetes%20Internals/02%20-%20Reconciliation.md)
- [Desired State vs Current State](21%20-%20Kubernetes%20Internals/03%20-%20Desired%20State%20vs%20Current%20State.md)
- [Scheduler Workflow](21%20-%20Kubernetes%20Internals/04%20-%20Scheduler%20Workflow.md)
- [API Server Request Flow](21%20-%20Kubernetes%20Internals/05%20-%20API%20Server%20Request%20Flow.md)
- [etcd Data Storage](21%20-%20Kubernetes%20Internals/06%20-%20etcd%20Data%20Storage.md)
- [kubelet Workflow](21%20-%20Kubernetes%20Internals/07%20-%20kubelet%20Workflow.md)
- [kube-proxy Internals](21%20-%20Kubernetes%20Internals/08%20-%20kube-proxy%20Internals.md)
- [CNI Workflow](21%20-%20Kubernetes%20Internals/09%20-%20CNI%20Workflow.md)
- [Pod Creation Flow](21%20-%20Kubernetes%20Internals/10%20-%20Pod%20Creation%20Flow.md)
- [Service Discovery Flow](21%20-%20Kubernetes%20Internals/11%20-%20Service%20Discovery%20Flow.md)

## 22. Troubleshooting

- [Pending Pods](22%20-%20Troubleshooting/01%20-%20Pending%20Pods.md)
- [CrashLoopBackOff](22%20-%20Troubleshooting/02%20-%20CrashLoopBackOff.md)
- [ImagePullBackOff](22%20-%20Troubleshooting/03%20-%20ImagePullBackOff.md)
- [OOMKilled](22%20-%20Troubleshooting/04%20-%20OOMKilled.md)
- [Failed Scheduling](22%20-%20Troubleshooting/05%20-%20Failed%20Scheduling.md)
- [Node Not Ready](22%20-%20Troubleshooting/06%20-%20Node%20Not%20Ready.md)
- [Service Not Reachable](22%20-%20Troubleshooting/07%20-%20Service%20Not%20Reachable.md)
- [DNS Issues](22%20-%20Troubleshooting/08%20-%20DNS%20Issues.md)
- [PVC Pending](22%20-%20Troubleshooting/09%20-%20PVC%20Pending.md)
- [Probe Failures](22%20-%20Troubleshooting/10%20-%20Probe%20Failures.md)
- [Resource Exhaustion](22%20-%20Troubleshooting/11%20-%20Resource%20Exhaustion.md)

## 23. YAML & Manifest Files

- [API Version](23%20-%20YAML%20&%20Manifest%20Files/01%20-%20API%20Version.md)
- [Kind](23%20-%20YAML%20&%20Manifest%20Files/02%20-%20Kind.md)
- [Metadata](23%20-%20YAML%20&%20Manifest%20Files/03%20-%20Metadata.md)
- [Spec](23%20-%20YAML%20&%20Manifest%20Files/04%20-%20Spec.md)
- [Status](23%20-%20YAML%20&%20Manifest%20Files/05%20-%20Status.md)
- [Templates](23%20-%20YAML%20&%20Manifest%20Files/06%20-%20Templates.md)
- [Common Manifest Patterns](23%20-%20YAML%20&%20Manifest%20Files/07%20-%20Common%20Manifest%20Patterns.md)
- [Best Practices](23%20-%20YAML%20&%20Manifest%20Files/08%20-%20Best%20Practices.md)

## Top Interview Questions

- [What is Kubernetes and what problem does it solve](00%20-%20Top%20Questions/001%20-%20What%20is%20Kubernetes%20and%20what%20problem%20does%20it%20solve.md) · Easy
- [What is the difference between Docker and Kubernetes](00%20-%20Top%20Questions/002%20-%20What%20is%20the%20difference%20between%20Docker%20and%20Kubernetes.md) · Easy
- [What is a Pod in Kubernetes](00%20-%20Top%20Questions/003%20-%20What%20is%20a%20Pod%20in%20Kubernetes.md) · Easy
- [Why does Kubernetes use Pods instead of running containers directly](00%20-%20Top%20Questions/004%20-%20Why%20does%20Kubernetes%20use%20Pods%20instead%20of%20running%20containers%20directly.md) · Easy
- [What is the difference between a Pod and a container](00%20-%20Top%20Questions/005%20-%20What%20is%20the%20difference%20between%20a%20Pod%20and%20a%20container.md) · Easy
- [What happens when a container inside a Pod crashes](00%20-%20Top%20Questions/006%20-%20What%20happens%20when%20a%20container%20inside%20a%20Pod%20crashes.md) · Easy
- [What is a multi container Pod and when would you use one](00%20-%20Top%20Questions/007%20-%20What%20is%20a%20multi%20container%20Pod%20and%20when%20would%20you%20use%20one.md) · Easy
- [What is a sidecar container](00%20-%20Top%20Questions/008%20-%20What%20is%20a%20sidecar%20container.md) · Easy
- [What is the difference between a sidecar and an init container](00%20-%20Top%20Questions/009%20-%20What%20is%20the%20difference%20between%20a%20sidecar%20and%20an%20init%20container.md) · Easy
- [What is an init container used for](00%20-%20Top%20Questions/010%20-%20What%20is%20an%20init%20container%20used%20for.md) · Easy
- [What is a ReplicaSet](00%20-%20Top%20Questions/011%20-%20What%20is%20a%20ReplicaSet.md) · Easy
- [What is the difference between a ReplicaSet and a Deployment](00%20-%20Top%20Questions/012%20-%20What%20is%20the%20difference%20between%20a%20ReplicaSet%20and%20a%20Deployment.md) · Easy
- [What is a Deployment and how does it manage rollouts](00%20-%20Top%20Questions/013%20-%20What%20is%20a%20Deployment%20and%20how%20does%20it%20manage%20rollouts.md) · Easy
- [What is the difference between a rolling update and a recreate strategy](00%20-%20Top%20Questions/014%20-%20What%20is%20the%20difference%20between%20a%20rolling%20update%20and%20a%20recreate%20strategy.md) · Easy
- [How do you roll back a Deployment to a previous revision](00%20-%20Top%20Questions/015%20-%20How%20do%20you%20roll%20back%20a%20Deployment%20to%20a%20previous%20revision.md) · Easy
- [What is a DaemonSet and when would you use one](00%20-%20Top%20Questions/016%20-%20What%20is%20a%20DaemonSet%20and%20when%20would%20you%20use%20one.md) · Easy
- [What is the difference between a DaemonSet and a Deployment](00%20-%20Top%20Questions/017%20-%20What%20is%20the%20difference%20between%20a%20DaemonSet%20and%20a%20Deployment.md) · Easy
- [What is a StatefulSet and how is it different from a Deployment](00%20-%20Top%20Questions/018%20-%20What%20is%20a%20StatefulSet%20and%20how%20is%20it%20different%20from%20a%20Deployment.md) · Easy
- [Why do StatefulSets need stable network identities](00%20-%20Top%20Questions/019%20-%20Why%20do%20StatefulSets%20need%20stable%20network%20identities.md) · Easy
- [What is a headless Service and how does it relate to StatefulSets](00%20-%20Top%20Questions/020%20-%20What%20is%20a%20headless%20Service%20and%20how%20does%20it%20relate%20to%20StatefulSets.md) · Easy
- [What is a Kubernetes Service](00%20-%20Top%20Questions/021%20-%20What%20is%20a%20Kubernetes%20Service.md) · Easy
- [What is the difference between ClusterIP NodePort and LoadBalancer Services](00%20-%20Top%20Questions/022%20-%20What%20is%20the%20difference%20between%20ClusterIP%20NodePort%20and%20LoadBalancer%20Services.md) · Easy
- [How does a Service find the Pods it should route to](00%20-%20Top%20Questions/023%20-%20How%20does%20a%20Service%20find%20the%20Pods%20it%20should%20route%20to.md) · Easy
- [What are Labels and Selectors used for](00%20-%20Top%20Questions/024%20-%20What%20are%20Labels%20and%20Selectors%20used%20for.md) · Easy
- [What is the difference between a Label and an Annotation](00%20-%20Top%20Questions/025%20-%20What%20is%20the%20difference%20between%20a%20Label%20and%20an%20Annotation.md) · Easy
- [What is an Ingress and how is it different from a Service](00%20-%20Top%20Questions/026%20-%20What%20is%20an%20Ingress%20and%20how%20is%20it%20different%20from%20a%20Service.md) · Easy
- [What is an Ingress Controller](00%20-%20Top%20Questions/027%20-%20What%20is%20an%20Ingress%20Controller.md) · Easy
- [What is the difference between Ingress and a LoadBalancer Service](00%20-%20Top%20Questions/028%20-%20What%20is%20the%20difference%20between%20Ingress%20and%20a%20LoadBalancer%20Service.md) · Easy
- [What is a ConfigMap used for](00%20-%20Top%20Questions/029%20-%20What%20is%20a%20ConfigMap%20used%20for.md) · Easy
- [What is a Secret and how is it different from a ConfigMap](00%20-%20Top%20Questions/030%20-%20What%20is%20a%20Secret%20and%20how%20is%20it%20different%20from%20a%20ConfigMap.md) · Easy
- [How are Kubernetes Secrets stored and are they encrypted by default](00%20-%20Top%20Questions/031%20-%20How%20are%20Kubernetes%20Secrets%20stored%20and%20are%20they%20encrypted%20by%20default.md) · Easy
- [What is the difference between mounting a ConfigMap as a volume versus an env variable](00%20-%20Top%20Questions/032%20-%20What%20is%20the%20difference%20between%20mounting%20a%20ConfigMap%20as%20a%20volume%20versus%20an%20env%20va.md) · Easy
- [What is a PersistentVolume](00%20-%20Top%20Questions/033%20-%20What%20is%20a%20PersistentVolume.md) · Easy
- [What is a PersistentVolumeClaim and how does it relate to a PersistentVolume](00%20-%20Top%20Questions/034%20-%20What%20is%20a%20PersistentVolumeClaim%20and%20how%20does%20it%20relate%20to%20a%20PersistentVolume.md) · Easy
- [What is a StorageClass and how does dynamic provisioning work](00%20-%20Top%20Questions/035%20-%20What%20is%20a%20StorageClass%20and%20how%20does%20dynamic%20provisioning%20work.md) · Easy
- [What is the difference between access modes ReadWriteOnce and ReadWriteMany](00%20-%20Top%20Questions/036%20-%20What%20is%20the%20difference%20between%20access%20modes%20ReadWriteOnce%20and%20ReadWriteMany.md) · Easy
- [What is a Namespace in Kubernetes and why would you use one](00%20-%20Top%20Questions/037%20-%20What%20is%20a%20Namespace%20in%20Kubernetes%20and%20why%20would%20you%20use%20one.md) · Easy
- [What is the difference between a cluster scoped and a namespaced resource](00%20-%20Top%20Questions/038%20-%20What%20is%20the%20difference%20between%20a%20cluster%20scoped%20and%20a%20namespaced%20resource.md) · Easy
- [What are Kubernetes Workloads](00%20-%20Top%20Questions/039%20-%20What%20are%20Kubernetes%20Workloads.md) · Easy
- [What is a Job and how is it different from a Deployment](00%20-%20Top%20Questions/040%20-%20What%20is%20a%20Job%20and%20how%20is%20it%20different%20from%20a%20Deployment.md) · Easy
- [What is a CronJob used for](00%20-%20Top%20Questions/041%20-%20What%20is%20a%20CronJob%20used%20for.md) · Easy
- [What is the difference between a Job's completions and parallelism fields](00%20-%20Top%20Questions/042%20-%20What%20is%20the%20difference%20between%20a%20Job's%20completions%20and%20parallelism%20fields.md) · Easy
- [What is the Horizontal Pod Autoscaler](00%20-%20Top%20Questions/043%20-%20What%20is%20the%20Horizontal%20Pod%20Autoscaler.md) · Easy
- [How does HPA decide when to scale Pods up or down](00%20-%20Top%20Questions/044%20-%20How%20does%20HPA%20decide%20when%20to%20scale%20Pods%20up%20or%20down.md) · Easy
- [What is the difference between HPA and the Cluster Autoscaler](00%20-%20Top%20Questions/045%20-%20What%20is%20the%20difference%20between%20HPA%20and%20the%20Cluster%20Autoscaler.md) · Easy
- [What is the Vertical Pod Autoscaler and how is it different from HPA](00%20-%20Top%20Questions/046%20-%20What%20is%20the%20Vertical%20Pod%20Autoscaler%20and%20how%20is%20it%20different%20from%20HPA.md) · Medium
- [What are resource requests and limits](00%20-%20Top%20Questions/047%20-%20What%20are%20resource%20requests%20and%20limits.md) · Medium
- [What happens if a Pod exceeds its memory limit](00%20-%20Top%20Questions/048%20-%20What%20happens%20if%20a%20Pod%20exceeds%20its%20memory%20limit.md) · Medium
- [What is the difference between a CPU limit being throttled versus a memory limit being OOM killed](00%20-%20Top%20Questions/049%20-%20What%20is%20the%20difference%20between%20a%20CPU%20limit%20being%20throttled%20versus%20a%20memory%20limit.md) · Medium
- [What is Quality of Service class in Kubernetes](00%20-%20Top%20Questions/050%20-%20What%20is%20Quality%20of%20Service%20class%20in%20Kubernetes.md) · Medium
- [What is the difference between Guaranteed Burstable and BestEffort QoS classes](00%20-%20Top%20Questions/051%20-%20What%20is%20the%20difference%20between%20Guaranteed%20Burstable%20and%20BestEffort%20QoS%20classes.md) · Medium
- [What is RBAC in Kubernetes](00%20-%20Top%20Questions/052%20-%20What%20is%20RBAC%20in%20Kubernetes.md) · Medium
- [What is the difference between a Role and a ClusterRole](00%20-%20Top%20Questions/053%20-%20What%20is%20the%20difference%20between%20a%20Role%20and%20a%20ClusterRole.md) · Medium
- [What is the difference between a RoleBinding and a ClusterRoleBinding](00%20-%20Top%20Questions/054%20-%20What%20is%20the%20difference%20between%20a%20RoleBinding%20and%20a%20ClusterRoleBinding.md) · Medium
- [What is a ServiceAccount and how do Pods use it](00%20-%20Top%20Questions/055%20-%20What%20is%20a%20ServiceAccount%20and%20how%20do%20Pods%20use%20it.md) · Medium
- [What is a NetworkPolicy and what does it control](00%20-%20Top%20Questions/056%20-%20What%20is%20a%20NetworkPolicy%20and%20what%20does%20it%20control.md) · Medium
- [What happens to Pod to Pod traffic if no NetworkPolicy is defined](00%20-%20Top%20Questions/057%20-%20What%20happens%20to%20Pod%20to%20Pod%20traffic%20if%20no%20NetworkPolicy%20is%20defined.md) · Medium
- [What are Probes in Kubernetes](00%20-%20Top%20Questions/058%20-%20What%20are%20Probes%20in%20Kubernetes.md) · Medium
- [What is the difference between a liveness and a readiness probe](00%20-%20Top%20Questions/059%20-%20What%20is%20the%20difference%20between%20a%20liveness%20and%20a%20readiness%20probe.md) · Medium
- [What is a startup probe and when would you need one](00%20-%20Top%20Questions/060%20-%20What%20is%20a%20startup%20probe%20and%20when%20would%20you%20need%20one.md) · Medium
- [What happens when a liveness probe fails repeatedly](00%20-%20Top%20Questions/061%20-%20What%20happens%20when%20a%20liveness%20probe%20fails%20repeatedly.md) · Medium
- [What happens when a readiness probe fails](00%20-%20Top%20Questions/062%20-%20What%20happens%20when%20a%20readiness%20probe%20fails.md) · Medium
- [What is the control plane in Kubernetes and what components make it up](00%20-%20Top%20Questions/063%20-%20What%20is%20the%20control%20plane%20in%20Kubernetes%20and%20what%20components%20make%20it%20up.md) · Medium
- [What does the kube-apiserver do](00%20-%20Top%20Questions/064%20-%20What%20does%20the%20kube-apiserver%20do.md) · Medium
- [What does etcd store in a Kubernetes cluster](00%20-%20Top%20Questions/065%20-%20What%20does%20etcd%20store%20in%20a%20Kubernetes%20cluster.md) · Medium
- [What does the kube-scheduler do](00%20-%20Top%20Questions/066%20-%20What%20does%20the%20kube-scheduler%20do.md) · Medium
- [What does the kube-controller-manager do](00%20-%20Top%20Questions/067%20-%20What%20does%20the%20kube-controller-manager%20do.md) · Medium
- [What does the kubelet do on a worker node](00%20-%20Top%20Questions/068%20-%20What%20does%20the%20kubelet%20do%20on%20a%20worker%20node.md) · Medium
- [What does kube-proxy do](00%20-%20Top%20Questions/069%20-%20What%20does%20kube-proxy%20do.md) · Medium
- [What is the difference between the control plane and the data plane in Kubernetes](00%20-%20Top%20Questions/070%20-%20What%20is%20the%20difference%20between%20the%20control%20plane%20and%20the%20data%20plane%20in%20Kubernete.md) · Medium
- [How does the scheduler decide which node to place a Pod on](00%20-%20Top%20Questions/071%20-%20How%20does%20the%20scheduler%20decide%20which%20node%20to%20place%20a%20Pod%20on.md) · Medium
- [What are node affinity and anti affinity used for](00%20-%20Top%20Questions/072%20-%20What%20are%20node%20affinity%20and%20anti%20affinity%20used%20for.md) · Medium
- [What is the difference between affinity and a nodeSelector](00%20-%20Top%20Questions/073%20-%20What%20is%20the%20difference%20between%20affinity%20and%20a%20nodeSelector.md) · Medium
- [What are taints and tolerations](00%20-%20Top%20Questions/074%20-%20What%20are%20taints%20and%20tolerations.md) · Medium
- [How do taints and tolerations differ from node affinity](00%20-%20Top%20Questions/075%20-%20How%20do%20taints%20and%20tolerations%20differ%20from%20node%20affinity.md) · Medium
- [What is a PodDisruptionBudget used for](00%20-%20Top%20Questions/076%20-%20What%20is%20a%20PodDisruptionBudget%20used%20for.md) · Medium
- [What is the difference between a voluntary and an involuntary disruption](00%20-%20Top%20Questions/077%20-%20What%20is%20the%20difference%20between%20a%20voluntary%20and%20an%20involuntary%20disruption.md) · Medium
- [How does kubectl communicate with the cluster](00%20-%20Top%20Questions/078%20-%20How%20does%20kubectl%20communicate%20with%20the%20cluster.md) · Medium
- [What is the difference between kubectl apply and kubectl create](00%20-%20Top%20Questions/079%20-%20What%20is%20the%20difference%20between%20kubectl%20apply%20and%20kubectl%20create.md) · Medium
- [What is a manifest file in Kubernetes](00%20-%20Top%20Questions/080%20-%20What%20is%20a%20manifest%20file%20in%20Kubernetes.md) · Medium
- [What is the difference between imperative and declarative management in Kubernetes](00%20-%20Top%20Questions/081%20-%20What%20is%20the%20difference%20between%20imperative%20and%20declarative%20management%20in%20Kubernet.md) · Medium
- [What is Helm and why would you use it over raw manifests](00%20-%20Top%20Questions/082%20-%20What%20is%20Helm%20and%20why%20would%20you%20use%20it%20over%20raw%20manifests.md) · Medium
- [What is a Helm chart](00%20-%20Top%20Questions/083%20-%20What%20is%20a%20Helm%20chart.md) · Medium
- [What is the difference between a Helm chart and a Kustomize overlay](00%20-%20Top%20Questions/084%20-%20What%20is%20the%20difference%20between%20a%20Helm%20chart%20and%20a%20Kustomize%20overlay.md) · Medium
- [What is Kustomize and how does it differ from Helm](00%20-%20Top%20Questions/085%20-%20What%20is%20Kustomize%20and%20how%20does%20it%20differ%20from%20Helm.md) · Medium
- [What is an Operator in Kubernetes](00%20-%20Top%20Questions/086%20-%20What%20is%20an%20Operator%20in%20Kubernetes.md) · Medium
- [What is a Custom Resource Definition and how does it relate to Operators](00%20-%20Top%20Questions/087%20-%20What%20is%20a%20Custom%20Resource%20Definition%20and%20how%20does%20it%20relate%20to%20Operators.md) · Medium
- [What is the difference between a CRD and a built in Kubernetes resource](00%20-%20Top%20Questions/088%20-%20What%20is%20the%20difference%20between%20a%20CRD%20and%20a%20built%20in%20Kubernetes%20resource.md) · Medium
- [How would you debug a Pod stuck in Pending state](00%20-%20Top%20Questions/089%20-%20How%20would%20you%20debug%20a%20Pod%20stuck%20in%20Pending%20state.md) · Medium
- [How would you debug a Pod stuck in CrashLoopBackOff](00%20-%20Top%20Questions/090%20-%20How%20would%20you%20debug%20a%20Pod%20stuck%20in%20CrashLoopBackOff.md) · Medium
- [How would you debug a Pod stuck in ImagePullBackOff](00%20-%20Top%20Questions/091%20-%20How%20would%20you%20debug%20a%20Pod%20stuck%20in%20ImagePullBackOff.md) · Medium
- [What does kubectl describe pod show that kubectl get pod does not](00%20-%20Top%20Questions/092%20-%20What%20does%20kubectl%20describe%20pod%20show%20that%20kubectl%20get%20pod%20does%20not.md) · Medium
- [How would you view logs from a previous crashed container in a Pod](00%20-%20Top%20Questions/093%20-%20How%20would%20you%20view%20logs%20from%20a%20previous%20crashed%20container%20in%20a%20Pod.md) · Medium
- [What is the difference between kubectl logs and kubectl logs --previous](00%20-%20Top%20Questions/094%20-%20What%20is%20the%20difference%20between%20kubectl%20logs%20and%20kubectl%20logs%20--previous.md) · Medium
- [How would you debug a Service that is not routing traffic to any Pods](00%20-%20Top%20Questions/095%20-%20How%20would%20you%20debug%20a%20Service%20that%20is%20not%20routing%20traffic%20to%20any%20Pods.md) · Medium
- [How would you check if a Service's Endpoints are populated correctly](00%20-%20Top%20Questions/096%20-%20How%20would%20you%20check%20if%20a%20Service's%20Endpoints%20are%20populated%20correctly.md) · Medium
- [What is the difference between a Service's selector mismatch and a readiness probe failure](00%20-%20Top%20Questions/097%20-%20What%20is%20the%20difference%20between%20a%20Service's%20selector%20mismatch%20and%20a%20readiness%20pro.md) · Medium
- [How does DNS resolution work for Services inside a cluster](00%20-%20Top%20Questions/098%20-%20How%20does%20DNS%20resolution%20work%20for%20Services%20inside%20a%20cluster.md) · Medium
- [What is CoreDNS and its role in a Kubernetes cluster](00%20-%20Top%20Questions/099%20-%20What%20is%20CoreDNS%20and%20its%20role%20in%20a%20Kubernetes%20cluster.md) · Medium
- [What is the Container Network Interface and what does it standardize](00%20-%20Top%20Questions/100%20-%20What%20is%20the%20Container%20Network%20Interface%20and%20what%20does%20it%20standardize.md) · Medium
- [What is the difference between CNI plugins like Calico and Flannel](00%20-%20Top%20Questions/101%20-%20What%20is%20the%20difference%20between%20CNI%20plugins%20like%20Calico%20and%20Flannel.md) · Medium
- [How does Pod to Pod networking work across different nodes](00%20-%20Top%20Questions/102%20-%20How%20does%20Pod%20to%20Pod%20networking%20work%20across%20different%20nodes.md) · Hard
- [What is the Container Storage Interface](00%20-%20Top%20Questions/103%20-%20What%20is%20the%20Container%20Storage%20Interface.md) · Hard
- [How would you perform a zero downtime rolling update for a Deployment](00%20-%20Top%20Questions/104%20-%20How%20would%20you%20perform%20a%20zero%20downtime%20rolling%20update%20for%20a%20Deployment.md) · Hard
- [What is the maxSurge and maxUnavailable setting in a rolling update](00%20-%20Top%20Questions/105%20-%20What%20is%20the%20maxSurge%20and%20maxUnavailable%20setting%20in%20a%20rolling%20update.md) · Hard
- [How would you safely drain a node for maintenance](00%20-%20Top%20Questions/106%20-%20How%20would%20you%20safely%20drain%20a%20node%20for%20maintenance.md) · Hard
- [What is the difference between cordon and drain](00%20-%20Top%20Questions/107%20-%20What%20is%20the%20difference%20between%20cordon%20and%20drain.md) · Hard
- [How does the Cluster Autoscaler decide to add or remove nodes](00%20-%20Top%20Questions/108%20-%20How%20does%20the%20Cluster%20Autoscaler%20decide%20to%20add%20or%20remove%20nodes.md) · Hard
- [What is a Pod eviction and what triggers it](00%20-%20Top%20Questions/109%20-%20What%20is%20a%20Pod%20eviction%20and%20what%20triggers%20it.md) · Hard
- [How does Kubernetes handle node failure for scheduled Pods](00%20-%20Top%20Questions/110%20-%20How%20does%20Kubernetes%20handle%20node%20failure%20for%20scheduled%20Pods.md) · Hard
- [What is etcd's role in cluster high availability](00%20-%20Top%20Questions/111%20-%20What%20is%20etcd's%20role%20in%20cluster%20high%20availability.md) · Hard
- [How would you back up and restore etcd](00%20-%20Top%20Questions/112%20-%20How%20would%20you%20back%20up%20and%20restore%20etcd.md) · Hard
- [What is the difference between a single control plane and a highly available control plane setup](00%20-%20Top%20Questions/113%20-%20What%20is%20the%20difference%20between%20a%20single%20control%20plane%20and%20a%20highly%20available%20con.md) · Hard
- [How would you design multi tenancy in a shared Kubernetes cluster](00%20-%20Top%20Questions/114%20-%20How%20would%20you%20design%20multi%20tenancy%20in%20a%20shared%20Kubernetes%20cluster.md) · Hard
- [What is the difference between soft and hard multi tenancy in Kubernetes](00%20-%20Top%20Questions/115%20-%20What%20is%20the%20difference%20between%20soft%20and%20hard%20multi%20tenancy%20in%20Kubernetes.md) · Hard
- [What is a ResourceQuota and how does it differ from a LimitRange](00%20-%20Top%20Questions/116%20-%20What%20is%20a%20ResourceQuota%20and%20how%20does%20it%20differ%20from%20a%20LimitRange.md) · Hard
- [How would you enforce that every container specifies resource requests and limits](00%20-%20Top%20Questions/117%20-%20How%20would%20you%20enforce%20that%20every%20container%20specifies%20resource%20requests%20and%20limit.md) · Hard
- [What is Pod Security Admission and what does it replace](00%20-%20Top%20Questions/118%20-%20What%20is%20Pod%20Security%20Admission%20and%20what%20does%20it%20replace.md) · Hard
- [What is the difference between Pod Security Standards baseline and restricted](00%20-%20Top%20Questions/119%20-%20What%20is%20the%20difference%20between%20Pod%20Security%20Standards%20baseline%20and%20restricted.md) · Hard
- [How would you secure the Kubernetes API server from unauthorized access](00%20-%20Top%20Questions/120%20-%20How%20would%20you%20secure%20the%20Kubernetes%20API%20server%20from%20unauthorized%20access.md) · Hard
- [What is an admission controller and what role does it play](00%20-%20Top%20Questions/121%20-%20What%20is%20an%20admission%20controller%20and%20what%20role%20does%20it%20play.md) · Hard
- [What is the difference between a mutating and a validating admission webhook](00%20-%20Top%20Questions/122%20-%20What%20is%20the%20difference%20between%20a%20mutating%20and%20a%20validating%20admission%20webhook.md) · Hard
- [How would you troubleshoot high latency between two Pods in different namespaces](00%20-%20Top%20Questions/123%20-%20How%20would%20you%20troubleshoot%20high%20latency%20between%20two%20Pods%20in%20different%20namespaces.md) · Hard
- [What is the difference between vertical scaling and horizontal scaling of a cluster](00%20-%20Top%20Questions/124%20-%20What%20is%20the%20difference%20between%20vertical%20scaling%20and%20horizontal%20scaling%20of%20a%20clus.md) · Hard
- [How would you design a canary deployment strategy in Kubernetes](00%20-%20Top%20Questions/125%20-%20How%20would%20you%20design%20a%20canary%20deployment%20strategy%20in%20Kubernetes.md) · Hard
- [What is the difference between a canary release and a blue green release in Kubernetes](00%20-%20Top%20Questions/126%20-%20What%20is%20the%20difference%20between%20a%20canary%20release%20and%20a%20blue%20green%20release%20in%20Kube.md) · Hard
- [How would you debug a cluster wide DNS resolution outage](00%20-%20Top%20Questions/127%20-%20How%20would%20you%20debug%20a%20cluster%20wide%20DNS%20resolution%20outage.md) · Hard
- [What is a Pod's restart count and what does a high value usually indicate](00%20-%20Top%20Questions/128%20-%20What%20is%20a%20Pod's%20restart%20count%20and%20what%20does%20a%20high%20value%20usually%20indicate.md) · Hard
- [How would you design resource limits for a noisy neighbor problem in a shared cluster](00%20-%20Top%20Questions/129%20-%20How%20would%20you%20design%20resource%20limits%20for%20a%20noisy%20neighbor%20problem%20in%20a%20shared%20cl.md) · Hard
