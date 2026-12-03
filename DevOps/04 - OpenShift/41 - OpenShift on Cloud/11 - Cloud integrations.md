# Cloud integrations

*OpenShift › OpenShift on Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cloud-integrations

Aadhya ran the platform team at an online grocery company in Hyderabad. Their OpenShift cluster on AWS handled about 2 lakh orders a day, and every festive sale needed a fresh staging environment for load tests. Getting one ready took three working days and 23 tickets to the cloud team: an S3 bucket here, a database password pasted into a Secret there, an IAM change, a log group, a DNS record.

Before the Diwali sale things went badly. The staging bucket was created in the wrong region, the database password was copied with a trailing space, and the auditors asked for 90 days of application logs when the cluster kept only 7. The load test started a day late. Aadhya realised the cluster already talked to AWS for nodes and disks. Why could it not handle the rest the same way? This lesson walks through how it can.

![Map of this topic. At the top is Cloud integrations. Below it are six parts: built in integrations, nodes, disks and balancers. Seeing them live, proof with oc. Cloud services as YAML, ACK style operators. Secrets and logs, vaults and log stores. Aadhya's sale week, 3 days to 40 minutes. And interview questions, what they really ask.](../images/openshift-cloud-integrations/1796028339957-477599151.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Integrations Means

> 💡 **In one line**
> 
> Cloud integrations are the operators and drivers that let an OpenShift cluster create and use cloud resources, such as machines, disks, load balancers, buckets, secrets and log stores, directly from Kubernetes objects instead of from tickets and consoles.

An OpenShift cluster on a cloud is never alone. Some integrations come with the installer and you use them without noticing. Others you add, usually as operators from OperatorHub. Both kinds follow the same pattern: you describe what you want in YAML, a controller in the cluster calls the cloud API, and the result shows up in the object's status.

Every integration needs a cloud identity, which is why the previous lesson on Cloud IAM came first. A controller that creates buckets needs a role that allows exactly that and nothing more.

---

## 2. Integrations Built Into Every Cloud Cluster

An installer provisioned cluster on AWS, Azure or Google Cloud wires these up on day one.

| Integration | What it does | AWS | Azure | Google Cloud |
|---|---|---|---|---|
| Machine API | Creates and deletes worker machines | EC2 instances | Virtual Machines | Compute Engine VMs |
| Ingress operator | Exposes routes and manages wildcard DNS | NLB or Classic LB, Route 53 | Azure Load Balancer, Azure DNS | Cloud Load Balancing, Cloud DNS |
| CSI storage driver | Creates and attaches persistent disks | EBS, plus EFS as an add on | Azure Disk, Azure File | Persistent Disk, Filestore as an add on |
| Image registry | Stores internal images | S3 bucket | Blob Storage container | Cloud Storage bucket |

![A black header, OpenShift on AWS, one cluster with many cloud links, points to two dashed groups. The first group has three yellow built in integrations: the Machine API managing EC2 worker nodes, the ingress operator managing an NLB and Route 53, and the EBS CSI driver creating gp3 volumes. The second group has the image registry on an S3 bucket in yellow, as it is also built in, plus two white add ons: a log forwarder to CloudWatch Logs and the Secrets CSI driver reading from Secrets Manager.](../images/openshift-cloud-integrations/1796028340712-498063962.png)

*Yellow boxes come with the installer. White boxes are integrations you add yourself.*

---

## 3. Seeing the Built In Integrations on a Live Cluster

You do not have to take this on trust. These read only commands show each integration at work. The outputs are from a self managed OpenShift 4.18 cluster on AWS in the Mumbai region; your names will differ.

```bash
oc get machinesets -n openshift-machine-api
oc get storageclass
oc get svc router-default -n openshift-ingress
oc get configs.imageregistry.operator.openshift.io cluster -o jsonpath='{.spec.storage.s3.bucket}{"\n"}'
```

*Machines, disks, the ingress load balancer and the registry bucket, one command each.*

```plaintext
NAME                                       DESIRED   CURRENT   READY   AVAILABLE   AGE
freshbasket-prod-7xk2p-worker-ap-south-1a   2         2         2       2           63d
freshbasket-prod-7xk2p-worker-ap-south-1b   2         2         2       2           63d
freshbasket-prod-7xk2p-worker-ap-south-1c   1         1         1       1           63d
NAME                PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2-csi             ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   63d
gp3-csi (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   63d
NAME             TYPE           CLUSTER-IP      EXTERNAL-IP                                                                  PORT(S)                      AGE
router-default   LoadBalancer   172.30.84.211   a3f9c1e2b7d64e8f9a0b1c2d3e4f5a6b-1234567890.ap-south-1.elb.amazonaws.com   80:31244/TCP,443:30651/TCP   63d
freshbasket-prod-7xk2p-image-registry-ap-south-1-qwhmtfkrbvmcy
```

- **MachineSets:** one per availability zone. Scaling one up makes the Machine API launch a new EC2 instance.
- **StorageClasses:** both use the EBS CSI driver. A PVC on `gp3-csi` becomes a real EBS volume.
- **router-default:** a LoadBalancer Service, so the cloud created a load balancer whose DNS name appears as the external IP.
- **Registry bucket:** the image registry operator created this S3 bucket during install.

---

## 4. Managing Cloud Services From YAML

Buckets, queues and databases are not built in. For those, each cloud offers operators that turn custom resources into real services.

| Cloud | Operator | Example resource |
|---|---|---|
| AWS | AWS Controllers for Kubernetes (ACK), one controller per service | Bucket, DBInstance, Queue |
| Azure | Azure Service Operator | StorageAccount, FlexibleServer |
| Google Cloud | Config Connector, built mainly for GKE | StorageBucket, SQLInstance |

ACK controllers are available in OperatorHub as community operators. The S3 controller runs with its own IAM role, set up the same way as pod roles in the previous lesson. Here is the bucket Aadhya used to request by ticket.

```yaml
apiVersion: s3.services.k8s.aws/v1alpha1
kind: Bucket
metadata:
  name: order-invoices
  namespace: staging
spec:
  name: freshbasket-staging-invoices
  tagging:
    tagSet:
      - key: env
        value: staging
      - key: team
        value: orders
```

*`metadata.name` is the Kubernetes name. `spec.name` is the real S3 bucket name, which must be unique across all of AWS.*

```bash
oc apply -f bucket.yaml
oc get bucket order-invoices -n staging -o jsonpath='{.status.conditions[?(@.type=="ACK.ResourceSynced")].status}{"\n"}'
```

```plaintext
bucket.s3.services.k8s.aws/order-invoices created
True
```

![Flow in two rows. First row, left to right: you apply the Bucket YAML, the ACK S3 controller sees the new object, highlighted, and AWS STS gives the controller its role. Second row: the controller calls the S3 API CreateBucket, highlighted, the status is updated to ResourceSynced True, and finally the app is ready and writes invoices.](../images/openshift-cloud-integrations/1796028341402-177553672.png)

*The bucket now lives in Git next to the app, and its status tells you when it is ready.*

---

## 5. Secrets and Logs: Two Integrations Worth Adding

#### Read secrets straight from the cloud

The **Secrets Store CSI Driver**, installed through its operator on OpenShift, mounts secrets from AWS Secrets Manager, Azure Key Vault or Google Secret Manager as files. The password never sits in Git or in a hand made Secret. On AWS the provider uses the pod's service account role to fetch it.

```yaml
apiVersion: secrets-store.csi.x-k8s.io/v1
kind: SecretProviderClass
metadata:
  name: orders-db
  namespace: staging
spec:
  provider: aws
  parameters:
    objects: |
      - objectName: "staging/orders/db"
        objectType: "secretsmanager"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: staging
spec:
  replicas: 2
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      serviceAccountName: orders-api
      containers:
        - name: api
          image: quay.io/freshbasket/orders-api:3.8.0
          volumeMounts:
            - name: db-creds
              mountPath: /mnt/secrets
              readOnly: true
      volumes:
        - name: db-creds
          csi:
            driver: secrets-store.csi.k8s.io
            readOnly: true
            volumeAttributes:
              secretProviderClass: orders-db
```

*The app reads the password from a file under /mnt/secrets. No trailing spaces from copy and paste.*

#### Send logs to the cloud log store

With the Red Hat OpenShift Logging operator, a `ClusterLogForwarder` ships logs to CloudWatch, Azure Monitor Logs or Google Cloud Logging, where retention is a setting on the log group. First a service account allowed to collect logs, and a Secret holding the forwarder's role ARN.

```bash
oc create sa logcollector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-application-logs -z logcollector -n openshift-logging
oc adm policy add-cluster-role-to-user collect-infrastructure-logs -z logcollector -n openshift-logging
oc create secret generic cw-sts -n openshift-logging \
  --from-literal=role_arn=arn:aws:iam::123456789012:role/freshbasket-log-forwarder
```

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: to-cloudwatch
  namespace: openshift-logging
spec:
  serviceAccount:
    name: logcollector
  outputs:
    - name: cw
      type: cloudwatch
      cloudwatch:
        region: ap-south-1
        groupName: 'freshbasket-prod.{.log_type||"unknown"}'
        authentication:
          type: iamRole
          iamRole:
            roleARN:
              secretName: cw-sts
              key: role_arn
            token:
              from: serviceAccount
  pipelines:
    - name: app-and-infra
      inputRefs:
        - application
        - infrastructure
      outputRefs:
        - cw
```

*This uses the Logging 6 API. The group name template gives separate log groups for application and infrastructure logs.*

> **Note**
> 
> Set the retention on the CloudWatch log groups to match your audit rule, for example 90 days. Without a retention setting, CloudWatch keeps logs forever and the storage bill grows every month.

---

## 6. Aadhya's New Environment, Step by Step

After the Diwali sale, Aadhya rebuilt the staging setup so that one Git folder described everything. Before the Republic Day sale the steps looked like this.

1. **Namespace and roles:** create the staging namespace and service accounts, each mapped to a narrow IAM role.
2. **Buckets as YAML:** apply the ACK Bucket objects and wait for ResourceSynced to be True.
3. **Secrets by reference:** store passwords once in Secrets Manager and point SecretProviderClass objects at them.
4. **Logs to CloudWatch:** the ClusterLogForwarder was already cluster wide, so staging logs flowed in with 90 day retention.
5. **Deploy apps:** Argo CD synced the app manifests from the same repo.
6. **Tear down after the test:** delete the namespace objects; ACK deletes the buckets it created, once they are empty, unless a retain deletion policy is set.

The whole environment came up in about 40 minutes with zero tickets. The auditors got their 90 days of logs from CloudWatch, and nobody pasted a password anywhere.

> 💡 **What changed**
> 
> Aadhya did not get new AWS powers. The same cloud resources were created, but now by controllers with narrow roles, from files reviewed in pull requests. The cluster became the single place where both the app and its cloud dependencies were described.

---

## 7. Common Myths

**✅ Pros**

- Reality: nodes, disks, load balancers, DNS and registry storage are integrated from the first install.
- Reality: cloud operators need their own narrow roles; they do not need admin keys.
- Reality: a resource managed by a controller is easier to audit, because its spec lives in Git.
- Reality: Terraform and operators can coexist; many teams use Terraform for the base and operators for app level resources.

**❌ Cons**

- Myth: OpenShift ignores the cloud and you must wire everything by hand.
- Myth: managing cloud services from the cluster means giving it full admin access.
- Myth: creating cloud resources from YAML makes them harder to track.
- Myth: once you use operators, Terraform has no place left.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting the registry bucket to save cost | Image pushes and pulls from the internal registry fail | Leave operator owned resources alone |
| Editing a load balancer the cluster created | The operator reverts it or the route breaks | Change the IngressController or Service instead |
| Giving ACK an admin role | A typo in YAML can delete production resources | Scope each controller role to its service and prefix |
| No retention on log groups | Log storage costs keep rising every month | Set retention when the forwarder goes live |
| Mixing manual console changes with YAML | The controller overwrites drift and surprises people | Change the custom resource, not the console |

---

## 9. Interview Questions on This Topic

Platform interviews often test whether you know what the cluster already does with the cloud and what you would add.

| Question | What a strong answer includes |
|---|---|
| Which cloud resources does an installer provisioned cluster manage? | Machines, persistent disks, load balancers, DNS records, registry storage |
| How would you provision S3 from the cluster? | ACK S3 controller, Bucket custom resource, narrow controller role, ResourceSynced status |
| How do apps read cloud secrets without Kubernetes Secrets in Git? | Secrets Store CSI Driver with a SecretProviderClass and a service account role |
| How do you keep 90 days of logs? | ClusterLogForwarder to a cloud log store with retention set on the log groups |
| Operators or Terraform? | Terraform for long lived base infrastructure, operators for app scoped resources, both in Git |

#### A weak answer and a strong one

> We ask the cloud team to create buckets and add the keys to a Secret for the app.

> Nodes, disks, load balancers and DNS are already handled by OpenShift operators. For app resources I use ACK on AWS: the Bucket object sits in the app repo, the controller has a role limited to buckets with our prefix, and I wait for ResourceSynced before deploying. Secrets come from Secrets Manager through the CSI driver, and logs go to CloudWatch with a ClusterLogForwarder and 90 day retention.

The strong answer separates built in from added integrations, names the exact objects and mentions a check before deploying. That shows the candidate has run this, not just read about it.

---

## 10. Try This Today

You can explore most of this for free with a trial cluster or a local one.

- **Trial cluster:** start a free Developer Sandbox for Red Hat OpenShift and browse OperatorHub for ACK, Secrets Store CSI and Logging operators to read their custom resources.
- **Read the built ins:** on any OpenShift cluster you can access, run `oc get storageclass` and `oc get clusteroperators` and note which ones mention a cloud.
- **AWS free tier:** create a Secrets Manager secret and a CloudWatch log group with 90 day retention in the console, then delete them so nothing is billed beyond the free tier.
- **Write it down:** for one app you know, list every cloud resource it needs and mark which ones you would describe in YAML.

---

## 11. Key Takeaways

- OpenShift on a cloud already manages machines, disks, load balancers, DNS and registry storage through built in operators.
- Cloud service operators such as ACK and Azure Service Operator let you request buckets and databases from YAML.
- The Secrets Store CSI Driver mounts cloud secrets as files, so passwords never live in Git.
- A ClusterLogForwarder sends logs to CloudWatch, Azure Monitor Logs or Google Cloud Logging, where retention is easy to set.
- Every integration runs with its own narrow cloud identity, built on the Cloud IAM setup.
- Next up is **OpenShift Virtualization**, which shows how the same cluster can run virtual machines next to containers.
