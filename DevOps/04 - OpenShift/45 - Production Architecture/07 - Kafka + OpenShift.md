# Kafka + OpenShift

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-kafka-openshift

Kartik worked on the platform team of a parcel delivery company in Gurugram. About 2,000 hubs across India scanned parcels all day, and every scan became a Kafka event that updated the tracking page customers refreshed again and again. At peak the system handled around 6,000 events per second. The microservices already ran on OpenShift, but Kafka itself lived on three hand built virtual machines that only one senior engineer really understood.

One Saturday at 11 PM, the data disk on broker 2 filled up and the broker crashed. Recovery meant SSH sessions, editing properties files and restarting services in the right order, and it took almost three hours. About 1.8 lakh scans were delayed, and customers saw "Out for delivery" on parcels that had already been delivered. The Kafka version was two years old because nobody dared to upgrade it. Kartik proposed moving Kafka onto OpenShift and letting an operator do the careful work.

![Map of this topic. A black header node, Kafka + OpenShift, points to a dashed box with six parts in two rows. Kafka basics, topics, partitions and groups, in yellow. Topics and users, KafkaTopic and KafkaUser, in yellow. The operator, Streams for Apache Kafka. Apps and lag, connect then watch. A cluster in YAML, Kafka and node pools. Interview questions, what they really ask, in grey.](../images/openshift-kafka-openshift/1796028094041-228197107.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kafka on OpenShift Means

> 💡 **In one line**
> 
> Running Kafka on OpenShift means describing brokers, topics and users as Kubernetes custom resources and letting an operator, usually Red Hat's Streams for Apache Kafka which is built on the open source Strimzi project, create, configure, upgrade and heal the Kafka cluster for you.

Kafka is a distributed event log. Services write events to it, and other services read those events at their own pace. It is the usual backbone for asynchronous communication between microservices.

Kafka is stateful, so running it on Kubernetes by hand is hard. Brokers need stable identities, persistent disks, careful rolling restarts and certificates. An **operator** is a controller that knows these rules. You write a short YAML file, and the operator turns it into pods, Services, PersistentVolumeClaims, Secrets and configuration.

---

## 2. Kafka Basics in Two Minutes

- **Broker:** a Kafka server that stores data and serves clients. A production cluster has at least three.
- **Topic:** a named stream of events, such as `parcel-scans`.
- **Partition:** a topic is split into partitions so many consumers can read in parallel. Order is guaranteed only inside one partition.
- **Replication factor:** how many brokers keep a copy of each partition. Three is the usual production value.
- **Consumer group:** a set of consumer pods that share the partitions of a topic. Each partition goes to one member of the group.
- **Offset and lag:** the offset is a consumer's position in a partition. Lag is how far it is behind the newest event.
- **KRaft:** Kafka's built in metadata quorum. Kafka 4.0 removed ZooKeeper, so new clusters always use KRaft controllers.

| Setting | Typical value | What it protects |
|---|---|---|
| Replication factor | 3 | Data survives the loss of one broker |
| min.insync.replicas | 2 | A write with acks=all needs two copies before it is acknowledged |
| Partitions per busy topic | 12 to 24 | Enough parallelism for consumer pods to scale |
| retention.ms | 604800000 (7 days) | How long events stay for replay |

---

## 3. How the Operator Runs Kafka

You install the **Streams for Apache Kafka** operator from the operator catalog in the OpenShift web console (OperatorHub). It adds custom resources such as `Kafka`, `KafkaNodePool`, `KafkaTopic` and `KafkaUser`.

![How the operator works, from top to bottom. Your YAML, the Kafka and KafkaNodePool resources, in black, is watched by the Cluster Operator, which reconciles it, in yellow. The Cluster Operator creates broker pods tracking-dual-role-0 to 2, each with a PersistentVolumeClaim (PVC) of 200Gi, and the Entity Operator, one pod with two containers. The Entity Operator runs the Topic Operator, which turns a KafkaTopic into a real topic, and the User Operator, which turns a KafkaUser into a Secret with credentials, both in yellow.](../images/openshift-kafka-openshift/1796028094849-453829090.png)

*You describe the cluster. Three operators keep reality matching your YAML.*

- **Cluster Operator:** creates and updates the brokers. It restarts them one at a time and waits for partitions to be in sync before moving on.
- **Topic Operator:** creates, changes and deletes Kafka topics from `KafkaTopic` resources.
- **User Operator:** creates Kafka users, ACLs and a Secret with the password for each `KafkaUser`.

The operator also creates a cluster certificate authority, so every connection inside the cluster can use TLS without you running your own CA.

---

## 4. A Kafka Cluster in YAML

Kartik created a project called `kafka` and applied two resources. A `KafkaNodePool` describes a group of nodes, and the `Kafka` resource describes the cluster.

```yaml
apiVersion: kafka.strimzi.io/v1beta2
kind: KafkaNodePool
metadata:
  name: dual-role
  namespace: kafka
  labels:
    strimzi.io/cluster: tracking
spec:
  replicas: 3
  roles:
    - controller
    - broker
  storage:
    type: jbod
    volumes:
      - id: 0
        type: persistent-claim
        size: 200Gi
        deleteClaim: false
        kraftMetadata: shared
  resources:
    requests:
      cpu: "2"
      memory: 8Gi
    limits:
      memory: 8Gi
---
apiVersion: kafka.strimzi.io/v1beta2
kind: Kafka
metadata:
  name: tracking
  namespace: kafka
spec:
  kafka:
    listeners:
      - name: tls
        port: 9093
        type: internal
        tls: true
        authentication:
          type: scram-sha-512
    authorization:
      type: simple
    config:
      default.replication.factor: 3
      min.insync.replicas: 2
      offsets.topic.replication.factor: 3
      transaction.state.log.replication.factor: 3
      transaction.state.log.min.isr: 2
  entityOperator:
    topicOperator: {}
    userOperator: {}
  kafkaExporter:
    topicRegex: ".*"
    groupRegex: ".*"
```

*kafka.yaml: three nodes that act as both KRaft controllers and brokers, 200Gi disks kept even if the pool is deleted, a TLS listener with SCRAM login, and Kafka Exporter for lag metrics.*

- **roles:** small and medium clusters often run dual role nodes. Large clusters split controllers and brokers into separate node pools.
- **deleteClaim: false:** deleting the resource never deletes the data disks by accident.
- **listeners:** one internal listener on port 9093 with TLS and SCRAM-SHA-512 passwords. Apps inside the cluster connect here.
- **authorization: simple:** turns on Kafka ACLs, so a user can only touch the topics it is allowed to.

> **Note**
> 
> The examples use the `kafka.strimzi.io/v1beta2` API version. Recent operator releases also serve a newer `kafka.strimzi.io/v1` version, so check what your installed operator offers with `oc api-resources --api-group=kafka.strimzi.io` before you copy YAML from older blog posts.

```bash
oc apply -f kafka.yaml
oc get pods -n kafka
```

A few minutes later, on an OpenShift 4 cluster the output looks like this; your pod name suffixes will differ.

```plaintext
kafkanodepool.kafka.strimzi.io/dual-role created
kafka.kafka.strimzi.io/tracking created
NAME                                        READY   STATUS    RESTARTS   AGE
tracking-dual-role-0                        1/1     Running   0          4m
tracking-dual-role-1                        1/1     Running   0          4m
tracking-dual-role-2                        1/1     Running   0          4m
tracking-entity-operator-7c9d8b6f4d-qwz8k   2/2     Running   0          2m
tracking-kafka-exporter-6b8f5c9d7-m4tlp     1/1     Running   0          2m
```

---

## 5. Topics and Users as YAML

Nobody runs `kafka-topics.sh` by hand any more. Topics and users live in Git next to the apps that use them.

```yaml
apiVersion: kafka.strimzi.io/v1beta2
kind: KafkaTopic
metadata:
  name: parcel-scans
  namespace: kafka
  labels:
    strimzi.io/cluster: tracking
spec:
  partitions: 12
  replicas: 3
  config:
    retention.ms: 604800000
    min.insync.replicas: 2
---
apiVersion: kafka.strimzi.io/v1beta2
kind: KafkaUser
metadata:
  name: status-updater
  namespace: kafka
  labels:
    strimzi.io/cluster: tracking
spec:
  authentication:
    type: scram-sha-512
  authorization:
    type: simple
    acls:
      - resource:
          type: topic
          name: parcel-scans
          patternType: literal
        operations:
          - Read
          - Describe
      - resource:
          type: group
          name: status-updater
          patternType: literal
        operations:
          - Read
```

*The status-updater user can only read parcel-scans as part of its own consumer group. It cannot write or delete anything.*

```bash
oc apply -f topics-users.yaml
oc get kafkatopic parcel-scans -n kafka
oc get secret status-updater -n kafka -o jsonpath='{.data}' | jq 'keys'
```

```plaintext
kafkatopic.kafka.strimzi.io/parcel-scans created
kafkauser.kafka.strimzi.io/status-updater created
NAME           CLUSTER    PARTITIONS   REPLICATION FACTOR   READY
parcel-scans   tracking   12           3                    True
[
  "password",
  "sasl.jaas.config"
]
```

The User Operator generated a random password and a ready to use `sasl.jaas.config` line. Apps read these from the Secret, so no password ever sits in a Git repo.

---

## 6. Connecting Apps and Watching Lag

![Flow of one parcel scan. Top row: a hub scanner sends a parcel scan. The tracking-api pods act as the Kafka producer. The bootstrap Service on port 9093 with TLS, in yellow. Bottom row: the partition leader stores the event and copies it to two followers, in yellow. The status-updater consumer group of three pods reads it. The tracking page, in black, shows the new status.](../images/openshift-kafka-openshift/1796028095625-809398711.png)

*Producers and consumers find the brokers through one bootstrap Service, then talk to partition leaders directly.*

Apps connect to the bootstrap Service `tracking-kafka-bootstrap.kafka.svc:9093`. Here is the container part of the status-updater Deployment, a Spring Boot app.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: status-updater
  namespace: kafka
spec:
  replicas: 3
  selector:
    matchLabels:
      app: status-updater
  template:
    metadata:
      labels:
        app: status-updater
    spec:
      containers:
        - name: app
          image: quay.io/parcelco/status-updater:2.3.0
          env:
            - name: SPRING_KAFKA_BOOTSTRAP_SERVERS
              value: tracking-kafka-bootstrap.kafka.svc:9093
            - name: SPRING_KAFKA_SECURITY_PROTOCOL
              value: SASL_SSL
            - name: SPRING_KAFKA_PROPERTIES_SASL_MECHANISM
              value: SCRAM-SHA-512
            - name: SPRING_KAFKA_PROPERTIES_SASL_JAAS_CONFIG
              valueFrom:
                secretKeyRef:
                  name: status-updater
                  key: sasl.jaas.config
            - name: SPRING_KAFKA_SSL_TRUSTSTORETYPE
              value: PEM
            - name: SPRING_KAFKA_SSL_TRUSTSTORELOCATION
              value: file:/etc/kafka-ca/ca.crt
            - name: SPRING_KAFKA_CONSUMER_GROUPID
              value: status-updater
          volumeMounts:
            - name: kafka-ca
              mountPath: /etc/kafka-ca
              readOnly: true
      volumes:
        - name: kafka-ca
          secret:
            secretName: tracking-cluster-ca-cert
```

*The password comes from the User Operator's Secret and the CA certificate from the operator's cluster CA Secret.*

> **Note**
> 
> Secrets belong to one namespace. If your app runs in a different project from Kafka, copy the user Secret and the CA certificate into that project with your GitOps or secrets tool. Three consumer pods for 12 partitions means each pod reads 4 partitions; more than 12 pods would leave some idle.

#### Watching consumer lag

Kafka Exporter publishes lag as Prometheus metrics. With user workload monitoring enabled and a scrape config for the exporter, Kartik charts this query in the OpenShift console under Observe, Metrics:

```plaintext
sum by (consumergroup, topic) (kafka_consumergroup_lag{consumergroup="status-updater"})
```

*PromQL: total lag of the status-updater group per topic.*

```plaintext
{consumergroup="status-updater", topic="parcel-scans"}   184
```

A lag of a few hundred at 6,000 events per second is less than a tenth of a second of work. A lag that keeps growing for minutes means consumers are too slow or stuck, and that is what the alert should watch.

---

## 7. Kartik's Migration, Step by Step

1. **Install the operator** from the operator catalog into the cluster.
2. **Create the cluster** with the Kafka and KafkaNodePool YAML, on nodes with fast SSD storage.
3. **Declare topics and users** in Git, matching the old topic names and partition counts.
4. **Mirror the data** from the old VMs with MirrorMaker 2 until the new cluster caught up.
5. **Switch consumers, then producers** to the new bootstrap address, one service at a time.
6. **Add alerts** on consumer lag, disk usage above 75% and under replicated partitions, then switch off the VMs.

During the Diwali peak, traffic reached 14,000 events per second. A worker node was drained for a security patch in the middle of the evening. The operator moved one broker at a time, `min.insync.replicas: 2` kept every write safe, and lag peaked at about 9,000 events before clearing in under two minutes. Nobody was paged. The next Kafka upgrade was an operator update plus a reviewed pull request, rolled out pod by pod on a Tuesday afternoon.

> 💡 **What changed**
> 
> Kafka itself stayed the same. What changed was who does the risky steps: the operator restarts brokers in a safe order, renews certificates and creates users, while Kartik's team only reviews YAML in Git.

---

## 8. Kafka on VMs or on OpenShift?

|  | Kafka on hand built VMs | Kafka on OpenShift with the operator |
|---|---|---|
| Creating topics | kafka-topics.sh over SSH | KafkaTopic YAML in Git |
| Users and passwords | Edited by hand in config files | KafkaUser creates a Secret automatically |
| Rolling restart | Manual, one broker at a time | Operator waits for in sync replicas |
| Certificates | Your own CA and renewals | Cluster CA managed by the operator |
| Upgrades | Risky manual runbook | Operator update and a version change |
| Monitoring | Separate agents to install | Exporter and metrics in the same platform |

**✅ Pros**

- Reality: with an operator and persistent volumes, Kafka runs well on OpenShift in production.
- Reality: Kafka still needs fast disks, sensible partition counts and alerts on lag.
- Reality: Kafka keeps events for replay; it is not a database you query by key.
- Reality: more partitions help only up to the number of consumers you actually run.

**❌ Cons**

- Myth: stateful systems like Kafka should never run on Kubernetes.
- Myth: once the operator is installed, Kafka needs no care at all.
- Myth: Kafka can replace the main database of a service.
- Myth: more partitions always mean more speed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Replication factor 1 on topics | One broker restart loses data or blocks writes | Use 3 replicas and min.insync.replicas 2 |
| Creating topics by hand in a broker pod | The Topic Operator and Git disagree | Manage every topic with KafkaTopic YAML |
| Setting deleteClaim to true | Deleting the resource wipes all data | Keep deleteClaim false for production |
| More consumer pods than partitions | Extra pods sit idle and waste resources | Match pods to partitions or add partitions |
| No alert on lag or disk | You find out from customers, like Kartik's 11 PM crash | Alert on growing lag and disk above 75% |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you run Kafka on OpenShift? | Streams for Apache Kafka or Strimzi operator, Kafka and KafkaNodePool resources, persistent storage |
| What does the operator do during a rolling restart? | One broker at a time, waits for partitions to be back in sync |
| How are topics and users managed? | KafkaTopic and KafkaUser in Git, User Operator creates Secrets, ACLs per user |
| What is consumer lag and how do you monitor it? | Distance from newest offset; Kafka Exporter metrics and alerts on growth |
| Why min.insync.replicas 2 with replication factor 3? | Survive one broker loss while keeping acks=all writes safe |

#### A weak answer and a strong one

> We deploy Kafka on OpenShift using a Helm chart and it runs as pods.

> We run Kafka with the Streams for Apache Kafka operator. A Kafka resource and a KafkaNodePool define three KRaft nodes with 200Gi volumes, and topics and users are KafkaTopic and KafkaUser YAML in Git, so passwords come from operator made Secrets. Replication factor 3 with min.insync.replicas 2 let us drain a node at 14,000 events per second without losing a write, and we alert on consumer lag from Kafka Exporter.

The strong answer names the operator and its resources, explains the safety settings, and ends with a real result under load.

---

## 11. Try This Today

You can try the same operator for free on your laptop with Strimzi, the upstream project behind Streams for Apache Kafka.

- **Start a cluster:** create a local Kubernetes cluster with kind or minikube and run `kubectl create namespace kafka`.
- **Install Strimzi:** run `kubectl create -f 'https://strimzi.io/install/latest?namespace=kafka' -n kafka` and wait for the operator pod.
- **Create Kafka:** apply the single node example from the Strimzi quickstart, then a KafkaTopic with 3 partitions.
- **Send and read:** use the console producer and consumer commands from the quickstart, then delete a broker pod and watch the operator bring it back.

---

## 12. Key Takeaways

- On OpenShift, Kafka is usually run by the Streams for Apache Kafka operator, built on Strimzi.
- Kafka and KafkaNodePool resources describe the cluster; new clusters use KRaft, not ZooKeeper.
- KafkaTopic and KafkaUser keep topics, ACLs and passwords in Git, with Secrets made by the User Operator.
- Replication factor 3 with min.insync.replicas 2 survives one broker loss without losing acknowledged writes.
- Watch consumer lag and disk usage; growing lag is the earliest sign of trouble.
- Next up is **PostgreSQL + OpenShift**, which shows how to run a production database on the cluster with an operator, backups and failover.
