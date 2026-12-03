# Cloud Controller Manager

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-cloud-controller-manager

Vanya was the only platform engineer at a logistics startup in Pune that tracked about 9,000 delivery trucks across Maharashtra. To save on managed Kubernetes fees, the team had built its own cluster with kubeadm on 12 EC2 instances in the Mumbai region. It worked well for months. Then, two days before a big festival sale, the team added 6 new worker nodes and exposed a new tracking API with a Service of type LoadBalancer.

Nothing happened. The Service showed `EXTERNAL-IP <pending>` for three hours. The 6 new nodes showed Ready, yet not a single pod landed on them, and 40 pods sat in Pending. Vanya restarted the kubelet, checked security groups, and even rebooted one node. The real cause was a component nobody on the team had ever installed: the cloud controller manager. This lesson explains what it does, so the same story never happens to you.

![Map of this topic. A black header node reads Cloud Controller Manager and points to six parts in a dashed box. What it is, the bridge to your cloud. Three cloud controllers, node, route and service. Node initialization, labels, providerID and taint. Running it yourself, the kubelet flag and a DaemonSet. Debugging it, pending IPs and stuck taints. Interview questions, what they really ask.](../images/kubernetes-cloud-controller-manager/1796028121588-610577709.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Cloud Controller Manager Is

> 💡 **In one line**
> 
> The cloud controller manager is a control plane component that runs the control loops which talk to a specific cloud provider's API, so that Kubernetes objects like Nodes and LoadBalancer Services turn into real cloud resources.

In the previous topic you met `kube-controller-manager`, which runs generic loops such as the Deployment and ReplicaSet controllers. Those loops only read and write Kubernetes objects. They never need to know whether the cluster runs on AWS, Azure, Google Cloud or a rack in a data centre.

Some jobs do need that knowledge. Creating an AWS Network Load Balancer, reading which availability zone a VM sits in, or noticing that a VM was terminated all need calls to a cloud API. Kubernetes moved exactly these loops into a separate binary, `cloud-controller-manager`, often shortened to **CCM**. Each cloud ships its own build of it, for example `cloud-provider-aws`, `cloud-provider-azure` and `cloud-provider-gcp`.

This split is called the **out of tree** model. The older **in tree** provider code that lived inside Kubernetes itself has been removed, so on current Kubernetes versions an external CCM is the only supported way to integrate with a cloud.

---

## 2. The Three Controllers Inside It

The CCM talks to the API server like every other controller. It watches objects, compares them with the cloud, and fixes the difference.

![Architecture of the cloud controller manager from top to bottom. The kube-apiserver, holding Nodes, Services and events, is a black node at the top. It connects to the cloud-controller-manager in yellow, which watches through the API. Below it, in a dashed box, are three controllers side by side: the Node controller for labels, addresses and cleanup, the Route controller for pod CIDR routes, and the Service controller for cloud load balancers. All three call the cloud provider API at the bottom, shown in black, with EC2, ELB and VPC route tables as examples.](../images/kubernetes-cloud-controller-manager/1796028122291-147758386.png)

*One binary, three cloud aware loops, one cloud API underneath.*

- **Node controller:** fills in cloud details on each new Node: the `spec.providerID`, internal and external IP addresses, and labels such as `topology.kubernetes.io/zone` and `node.kubernetes.io/instance-type`. It also deletes a Node object when the cloud says the VM no longer exists. A related loop in the same binary handles VMs that are shut down but not deleted.
- **Route controller:** programs routes in the cloud network so that pod IP ranges on one node are reachable from another. Many clusters turn this off because the CNI plugin, such as the AWS VPC CNI or Calico, handles pod routing itself.
- **Service controller:** watches Services of `type: LoadBalancer`, creates or updates a cloud load balancer that points at the nodes, writes its address into `status.loadBalancer`, and deletes it when the Service is deleted.

> **Note**
> 
> Storage is not on this list. Creating cloud disks for PersistentVolumes is the job of CSI drivers such as the Amazon EBS CSI driver, which you will meet in the storage module.

---

## 3. Node Initialization, Step by Step

This is the part that froze Vanya's 6 new nodes. When a kubelet starts with `--cloud-provider=external`, it promises that someone else will fill in the cloud details. Until that happens, the node carries a taint that keeps normal pods away.

![Node initialization flow in two rows. First row, left to right: the kubelet joins with the cloud provider set to external. A taint is added, uninitialized. The CCM node controller, in yellow, looks up the VM in the cloud. Second row: cloud details are set, providerID, zone and IPs, in yellow. Then the taint is removed so pods can schedule, shown in black.](../images/kubernetes-cloud-controller-manager/1796028123106-603204386.png)

*No CCM means the last two steps never happen, and the node stays tainted forever.*

You can see the taint yourself. The output below is from a kubeadm cluster on EC2 where no CCM is running; your node names will differ.

```bash
kubectl describe node ip-10-0-2-47.ap-south-1.compute.internal | grep -A1 Taints
```

*Shows the taints on one node.*

```plaintext
Taints:             node.cloudprovider.kubernetes.io/uninitialized=true:NoSchedule
Unschedulable:      false
```

Once a CCM is running, the same node gets real cloud metadata. These commands read it back.

```bash
kubectl get nodes -L topology.kubernetes.io/zone -L node.kubernetes.io/instance-type
kubectl get node ip-10-0-2-47.ap-south-1.compute.internal -o jsonpath='{.spec.providerID}{"\n"}'
```

*The first adds two label columns. The second prints the cloud ID of the VM behind the node.*

```plaintext
NAME                                         STATUS   ROLES           AGE   VERSION   ZONE          INSTANCE-TYPE
ip-10-0-1-15.ap-south-1.compute.internal     Ready    control-plane   92d   v1.31.4   ap-south-1a   m6i.large
ip-10-0-2-47.ap-south-1.compute.internal     Ready    <none>          41m   v1.31.4   ap-south-1b   m6i.xlarge
aws:///ap-south-1b/i-0c4e9a7d21f3b8e56
```

The zone label matters more than it looks. Topology spread constraints, zone aware storage and many autoscalers all read it. A cluster without a CCM loses all of that quietly.

---

## 4. Running a CCM on a Self Managed Cluster

On a kubeadm cluster you do two things: tell every kubelet that the cloud provider is external, and run the provider's CCM, usually as a DaemonSet on the control plane nodes. On Ubuntu with the kubeadm packages, kubelet extra flags go in `/etc/default/kubelet`.

```bash
echo 'KUBELET_EXTRA_ARGS=--cloud-provider=external' | sudo tee /etc/default/kubelet
sudo systemctl daemon-reload
sudo systemctl restart kubelet
```

*Do this on every node before it joins, or the node registers without the external provider setting.*

Next comes the CCM itself. The AWS project publishes manifests and a Helm chart; the trimmed DaemonSet below shows the parts that matter. Pin the image release that matches your Kubernetes minor version.

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: aws-cloud-controller-manager
  namespace: kube-system
spec:
  selector:
    matchLabels:
      k8s-app: aws-cloud-controller-manager
  template:
    metadata:
      labels:
        k8s-app: aws-cloud-controller-manager
    spec:
      serviceAccountName: cloud-controller-manager
      hostNetwork: true
      nodeSelector:
        node-role.kubernetes.io/control-plane: ""
      tolerations:
        - key: node.cloudprovider.kubernetes.io/uninitialized
          value: "true"
          effect: NoSchedule
        - key: node-role.kubernetes.io/control-plane
          effect: NoSchedule
      containers:
        - name: aws-cloud-controller-manager
          image: registry.k8s.io/provider-aws/cloud-controller-manager:v1.31.0
          args:
            - --cloud-provider=aws
            - --use-service-account-credentials=true
            - --configure-cloud-routes=false
            - --v=2
          resources:
            requests:
              cpu: 200m
```

*A trimmed CCM DaemonSet. The RBAC objects for the service account are left out here but are required.*

- **tolerations:** the CCM must tolerate the uninitialized taint, otherwise it cannot start on the very nodes it is meant to initialize. This chicken and egg problem catches many people.
- **hostNetwork: true:** lets the CCM run before any CNI plugin has given pods a network.
- **--cloud-provider=aws:** picks which cloud implementation inside the binary to use.
- **--use-service-account-credentials:** makes each internal controller use its own service account, so RBAC can be tight.
- **--configure-cloud-routes=false:** turns off the route controller because the CNI handles pod routing.

The CCM also needs permission to call the cloud. On AWS that means an IAM role on the control plane instances that allows EC2 describe calls and Elastic Load Balancing create and modify calls. Subnets and instances also need the `kubernetes.io/cluster/<cluster-name>` tag set to `owned` or `shared`, and public subnets need `kubernetes.io/role/elb` set to `1` so the CCM knows where to place internet facing load balancers.

---

## 5. LoadBalancer Services in Action

Here is Vanya's tracking API Service. The annotation asks the AWS CCM for a Network Load Balancer instead of the older Classic Load Balancer.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: tracking-api
  namespace: prod
  annotations:
    service.beta.kubernetes.io/aws-load-balancer-type: nlb
spec:
  type: LoadBalancer
  selector:
    app: tracking-api
  ports:
    - name: http
      port: 80
      targetPort: 8080
```

```bash
kubectl -n prod get svc tracking-api
kubectl -n prod describe svc tracking-api | tail -4
```

*Check the address, then the events the service controller wrote.*

With a working CCM, the output a minute or two later looks like this; your hostname will differ.

```plaintext
NAME           TYPE           CLUSTER-IP     EXTERNAL-IP                                                                  PORT(S)        AGE
tracking-api   LoadBalancer   10.96.141.22   a3f9c1e07b2d44e1a8c5f0d6e9b7a210-1d2c3b4a5e6f7a8b.elb.ap-south-1.amazonaws.com   80:31847/TCP   2m
Events:
  Type    Reason                Age   From                Message
  ----    ------                ----  ----                -------
  Normal  EnsuringLoadBalancer  2m    service-controller  Ensuring load balancer
  Normal  EnsuredLoadBalancer   88s   service-controller  Ensured load balancer
```

If the Events section is empty and the address stays pending, no service controller is watching. If you see `SyncLoadBalancerFailed`, a CCM is running but the cloud call failed, and the message usually names the missing permission or subnet tag.

---

## 6. Managed Clusters vs Self Managed Clusters

| Where the cluster runs | Who runs the CCM | What you see |
|---|---|---|
| Amazon EKS | AWS, inside the managed control plane | No CCM pod in kube-system; many teams add the AWS Load Balancer Controller for richer load balancing |
| Azure AKS | Microsoft, inside the managed control plane | No CCM pod; LoadBalancer Services create Azure Load Balancer rules |
| Google GKE | Google, inside the managed control plane | No CCM pod; LoadBalancer Services create Google Cloud load balancers |
| kubeadm on EC2, Azure VMs or GCE | You | A CCM DaemonSet or Deployment in kube-system that you install and upgrade |
| Bare metal or on premises | Usually nobody | No CCM; tools like MetalLB give LoadBalancer Services an address from your own network |

Managed services hide this component completely, which is why many engineers only discover it when they build a cluster by hand, exactly like Vanya.

---

## 7. Vanya's Sale Weekend, Fixed Properly

Here is how Vanya brought the cluster back in about 30 minutes once the cause was clear.

1. **Confirm the symptom:** `kubectl describe node` on a new node showed the `uninitialized` taint, and the tracking Service had no events at all.
2. **Confirm the cause:** `kubectl -n kube-system get pods` showed no cloud controller manager pod anywhere.
3. **Fix permissions first:** attached an IAM policy for EC2 describe and Elastic Load Balancing calls to the control plane instance role.
4. **Tag the network:** added the cluster tag to the VPC subnets and instances, and `kubernetes.io/role/elb=1` to the two public subnets.
5. **Install the CCM:** applied the AWS CCM manifests with the image tag matching the cluster's Kubernetes minor version.
6. **Verify:** taints disappeared within a minute, the 40 Pending pods scheduled, and the tracking API got its NLB hostname.

```bash
kubectl get pods -A --field-selector=status.phase=Pending --no-headers | wc -l
```

*Count Pending pods across all namespaces before and after the fix.*

```plaintext
0
```

> 💡 **What changed**
> 
> The cluster did not need more nodes or a bigger instance type. It needed the one component that translates Kubernetes intent into cloud API calls. On any self managed cloud cluster, the CCM is part of the checklist, right next to the CNI plugin.

---

## 8. Common Myths

**✅ Pros**

- Reality: the CCM only covers cloud specific loops; generic controllers stay in kube-controller-manager.
- Reality: on EKS, AKS and GKE the provider runs it for you, so you never see the pod.
- Reality: cloud disks for PersistentVolumes come from CSI drivers, not the CCM.
- Reality: a bare metal cluster works fine without a CCM; you just need another way to hand out load balancer addresses.

**❌ Cons**

- Myth: the CCM replaces kube-controller-manager.
- Myth: if there is no CCM pod in kube-system, the cluster has no cloud integration.
- Myth: the CCM creates and attaches EBS or Azure Disk volumes.
- Myth: every Kubernetes cluster must run a cloud controller manager.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting --cloud-provider=external but never installing a CCM | Nodes keep the uninitialized taint and pods stay Pending | Install the provider's CCM in the same change that sets the flag |
| CCM without the uninitialized toleration | The CCM pod cannot schedule, so nothing ever gets initialized | Keep the toleration from the provider's official manifest |
| Missing IAM permissions or subnet tags | LoadBalancer Services fail with SyncLoadBalancerFailed | Read the Service events and grant exactly what the message names |
| CCM version far from the cluster version | Odd errors or missing features after upgrades | Match the CCM release to the Kubernetes minor version |
| Forgetting unused LoadBalancer Services | Each one keeps a billed cloud load balancer alive | Audit with kubectl get svc -A and delete what nobody uses |

---

## 10. Interview Questions on This Topic

This comes up in Kubernetes architecture rounds, often right after the controller manager question.

| Question | What a strong answer includes |
|---|---|
| What does the cloud controller manager do? | Node, route and service controllers that call the cloud API; separate from kube-controller-manager |
| Why was it split out of the core? | Keeps Kubernetes cloud neutral; providers release on their own schedule; in tree code removed |
| A LoadBalancer Service stays pending. What do you check? | Service events, whether a CCM or load balancer controller runs, IAM permissions, subnet tags |
| New nodes are Ready but get no pods. Why? | uninitialized taint from cloud-provider=external with no working CCM |
| Does the CCM handle volumes? | No, CSI drivers handle cloud disks |

#### A weak answer and a strong one

> The cloud controller manager connects Kubernetes to the cloud and creates load balancers.

> The cloud controller manager runs the cloud specific control loops that were pulled out of kube-controller-manager. Its node controller sets providerID, zone labels and addresses and removes the uninitialized taint, the route controller programs pod routes when the CNI needs it, and the service controller creates cloud load balancers for LoadBalancer Services. On EKS or GKE the provider runs it. On a kubeadm cluster I once traced Pending pods to nodes stuck with the uninitialized taint because the CCM was never installed.

The strong answer names all three controllers, separates managed from self managed clusters, and ends with a real debugging story the interviewer can dig into.

---

## 11. Try This Today

You can see a cloud controller manager at work for free on your laptop with kind and the `cloud-provider-kind` project, which acts as a CCM for kind clusters.

- **Create a cluster:** install kind and run `kind create cluster --name ccm-lab`.
- **Start the fake cloud:** install it with `go install sigs.k8s.io/cloud-provider-kind@latest` and run `cloud-provider-kind` in a second terminal. On macOS it may need sudo.
- **Create a LoadBalancer:** run `kubectl create deployment web --image=nginx` and `kubectl expose deployment web --port=80 --type=LoadBalancer`.
- **Watch it:** run `kubectl get svc web -w` and see EXTERNAL-IP change from pending to a real address. Stop cloud-provider-kind, create a second LoadBalancer Service, and notice it stays pending.

---

## 12. Key Takeaways

- The cloud controller manager runs the cloud aware loops: node, route and service controllers.
- It turns Nodes into cloud aware objects with providerID, zone labels and addresses, and removes the uninitialized taint.
- LoadBalancer Services get real cloud load balancers only because the service controller creates them.
- Managed services run the CCM for you; on self managed cloud clusters you must install and upgrade it.
- Volumes are handled by CSI drivers, not by the CCM.
- Next up is **kubelet**, which explains the agent on every node that registers it with the cluster and actually starts your containers.
