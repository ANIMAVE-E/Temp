# Neptune

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-neptune

Harsh was a platform engineer at a digital lending app in Gurugram that gave small personal loans in under ten minutes. One Monday the risk team found that 212 loans worth ₹38 lakh had gone to accounts that looked unrelated but were run by one group. They shared just 9 phones between them, swapping SIM cards and PAN details to look like different people.

The fraud check before every disbursal ran on PostgreSQL. Finding accounts linked through a shared device was one self join. Finding accounts linked through a device, then a phone number, then another device needed a recursive query that took 11 seconds per application on 2.1 million accounts. The approval flow had a budget of 2 seconds, so the team only ever checked one hop, and the fraud ring lived in the hops they never looked at. Harsh was asked to make a four hop check fast enough to run on every application. The tool was Amazon Neptune.

![Map of this topic. A black header node named Neptune points to six parts. Graph database, nodes and edges. Bulk loader, CSV files from S3. When graphs win, multi hop questions. Query languages, Gremlin and openCypher. Cluster design, writer, readers and storage. Interviews, what they ask.](../images/aws-neptune/1796033288651-142872759.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Neptune Actually Is

> 💡 **In one line**
> 
> Amazon Neptune is a fully managed graph database on AWS that stores data as nodes and the relationships between them, so questions like "who is connected to whom, through what, in how many steps" run in milliseconds instead of minutes.

In a graph, a **node** (also called a vertex) is a thing: an account, a device, a phone number. An **edge** is a relationship between two things: this account USED that device. Both can carry properties such as `city` or `firstSeen`.

Neptune supports two graph models. The **property graph** model is queried with **Gremlin** (from Apache TinkerPop) or **openCypher**. The **RDF** model, used for linked data and knowledge graphs, is queried with **SPARQL**. Everything is served over HTTPS on port `8182`, and clusters live inside your VPC.

---

## 2. When a Graph Beats Tables

Relational databases store relationships as foreign keys and rebuild them with joins at query time. Every extra hop is another join over a large table. A graph database stores each relationship as a direct pointer, so following one more hop only touches the neighbours.

| Question | Relational (PostgreSQL) | Graph (Neptune) |
|---|---|---|
| Accounts sharing a device | One self join, fine | One hop, fine |
| Accounts linked within 4 hops | Recursive CTE, seconds to minutes | Path traversal, milliseconds |
| Schema changes | ALTER TABLE and migrations | Add a new edge label any time |
| Best at | Totals, reports, transactions | Connections, paths, neighbourhoods |

Typical Neptune use cases are fraud rings, recommendations (people who bought this also bought), identity graphs, network and IT dependency maps, and knowledge graphs. If your questions are mostly about rows and totals, a graph database is the wrong tool.

---

## 3. How a Neptune Cluster Is Built

Neptune uses the same cluster idea as Aurora: compute instances sit on top of one shared storage volume.

![Neptune cluster architecture from top to bottom. The fraud service, running as ECS tasks in the VPC, talks to two endpoints: the cluster endpoint, where writes go, and the reader endpoint, which spreads reads. The cluster endpoint points to the writer instance, one per cluster. The reader endpoint points to the read replicas, up to 15. Both the writer and the replicas, shown in yellow, use the shared storage volume at the bottom, shown in black, which keeps 6 copies across 3 Availability Zones.](../images/aws-neptune/1796033290016-498324073.png)

*One writer, up to 15 readers, and one storage volume that all of them share.*

- **Writer instance:** the only instance that accepts writes. If it fails, Neptune automatically promotes a replica to be the new writer.
- **Read replicas:** up to 15, in any Availability Zone, serving read queries from the same storage.
- **Cluster storage:** six copies of your data across three Availability Zones, growing automatically up to 128 TiB.
- **Endpoints:** the **cluster endpoint** always points at the writer, the **reader endpoint** load balances across replicas, and each instance has its own endpoint too.
- **Neptune Serverless:** instances of class `db.serverless` that scale between a minimum and maximum number of Neptune Capacity Units (NCUs).

> **Note**
> 
> Neptune Analytics is a separate engine that loads a graph into memory for analytics, graph algorithms and vector search. This lesson covers Neptune Database, the one you run behind an application.

---

## 4. Creating a Cluster with the CLI

Harsh started with Serverless so the cluster would scale down at night when few loans are approved. A DB subnet group with private subnets in at least two Availability Zones must exist first.

```bash
aws neptune create-db-cluster \
  --db-cluster-identifier fraud-graph \
  --engine neptune \
  --db-subnet-group-name graph-private \
  --vpc-security-group-ids sg-0f1e2d3c \
  --enable-iam-database-authentication \
  --storage-encrypted \
  --backup-retention-period 7 \
  --serverless-v2-scaling-configuration MinCapacity=1,MaxCapacity=16

aws neptune create-db-instance \
  --db-instance-identifier fraud-graph-writer \
  --db-instance-class db.serverless \
  --engine neptune \
  --db-cluster-identifier fraud-graph

aws neptune describe-db-clusters \
  --db-cluster-identifier fraud-graph \
  --query 'DBClusters[0].[Status,Endpoint,ReaderEndpoint,Port]' \
  --output text
```

*The cluster holds storage and settings; it has no compute until you add an instance. IAM authentication means every request must be signed with AWS credentials.*

Once the instance is up, the last command prints something like this; the cluster id part of the hostname will differ.

```plaintext
available	fraud-graph.cluster-c1a2b3c4d5e6.ap-south-1.neptune.amazonaws.com	fraud-graph.cluster-ro-c1a2b3c4d5e6.ap-south-1.neptune.amazonaws.com	8182
```

#### The same cluster in Terraform

```hcl
resource "aws_neptune_cluster" "fraud" {
  cluster_identifier                  = "fraud-graph"
  engine                              = "neptune"
  neptune_subnet_group_name           = aws_neptune_subnet_group.graph.name
  vpc_security_group_ids              = [var.graph_sg_id]
  iam_database_authentication_enabled = true
  storage_encrypted                   = true
  backup_retention_period             = 7
  deletion_protection                 = true
  iam_roles                           = [var.load_role_arn]

  serverless_v2_scaling_configuration {
    min_capacity = 1
    max_capacity = 16
  }
}

resource "aws_neptune_cluster_instance" "writer" {
  identifier         = "fraud-graph-writer"
  cluster_identifier = aws_neptune_cluster.fraud.id
  instance_class     = "db.serverless"
  engine             = "neptune"
}

resource "aws_neptune_cluster_instance" "reader" {
  identifier         = "fraud-graph-reader-1"
  cluster_identifier = aws_neptune_cluster.fraud.id
  instance_class     = "db.serverless"
  engine             = "neptune"
}
```

*Validated with terraform validate on the AWS provider 6.x, alongside an aws_neptune_subnet_group and variables. The reader in a second AZ gives a failover target.*

---

## 5. Loading Data with the Bulk Loader

Inserting millions of nodes one query at a time is slow. Neptune has a **bulk loader** that reads files straight from S3. For property graphs the Gremlin CSV format uses special headers that start with a tilde.

```plaintext
accounts.csv
~id,~label,accountId:String,city:String
ACC-1042,Account,ACC-1042,Jaipur
ACC-2231,Account,ACC-2231,Indore

devices.csv
~id,~label,model:String
DEV-77,Device,Redmi Note 13

used.csv
~id,~from,~to,~label,firstSeen:Date
E-1,ACC-1042,DEV-77,USED,2026-10-02
E-2,ACC-2231,DEV-77,USED,2026-10-05
```

*Nodes need ~id and ~label. Edges need ~id, ~from, ~to and ~label. Property columns declare a type after the colon.*

The cluster needs an IAM role that can read the bucket, and the VPC needs an S3 gateway endpoint so the loader can reach S3 privately. The `aws neptunedata` commands sign requests with your AWS credentials, which IAM authentication requires.

```bash
NEPTUNE=https://fraud-graph.cluster-c1a2b3c4d5e6.ap-south-1.neptune.amazonaws.com:8182

aws neptune add-role-to-db-cluster \
  --db-cluster-identifier fraud-graph \
  --role-arn arn:aws:iam::123456789012:role/NeptuneLoadFromS3

aws neptunedata start-loader-job \
  --endpoint-url "$NEPTUNE" \
  --source s3://lendfast-graph-data/fraud/ \
  --format csv \
  --s3-bucket-region ap-south-1 \
  --iam-role-arn arn:aws:iam::123456789012:role/NeptuneLoadFromS3 \
  --parallelism MEDIUM \
  --no-fail-on-error
```

*Run from a machine inside the VPC. The loader reads every file under the prefix and returns a load id immediately.*

```plaintext
{
    "status": "200 OK",
    "payload": {
        "loadId": "3f6b1c2a-8d4e-4b7a-9e21-5c0d7a9f1b34"
    }
}
```

```bash
aws neptunedata get-loader-job-status \
  --endpoint-url "$NEPTUNE" \
  --load-id 3f6b1c2a-8d4e-4b7a-9e21-5c0d7a9f1b34
```

*Poll until the status is LOAD_COMPLETED.*

```plaintext
{
    "status": "200 OK",
    "payload": {
        "feedCount": [{"LOAD_COMPLETED": 3}],
        "overallStatus": {
            "fullUri": "s3://lendfast-graph-data/fraud/",
            "runNumber": 1,
            "retryNumber": 0,
            "status": "LOAD_COMPLETED",
            "totalTimeSpent": 96,
            "startTime": 1796001000,
            "totalRecords": 6400000,
            "totalDuplicates": 0,
            "parsingErrors": 0,
            "datatypeMismatchErrors": 0,
            "insertErrors": 0
        }
    }
}
```

Three files, 6.4 million records (2.1 million accounts, 0.9 million devices and 3.4 million USED edges) loaded in 96 seconds on Harsh's cluster. Your timing depends on capacity and file layout.

---

## 6. Querying: openCypher and Gremlin

Both languages work on the same property graph, so a team can pick whichever reads better. openCypher looks like ASCII art of the pattern. Gremlin is a chain of steps that walk the graph.

![The fraud check flow in two rows. First row, left to right: a loan application from a new account, then the fraud service, which sends an openCypher query, then the Neptune reader endpoint, highlighted in yellow, which walks up to 4 hops. Second row: the ring check, also yellow, which counts linked accounts, then the final approve or hold decision in black, made in under 2 seconds.](../images/aws-neptune/1796033291672-131877241.png)

*The check runs on the reader endpoint so it never slows down writes.*

```bash
NEPTUNE=https://fraud-graph.cluster-ro-c1a2b3c4d5e6.ap-south-1.neptune.amazonaws.com:8182

aws neptunedata execute-open-cypher-query \
  --endpoint-url "$NEPTUNE" \
  --open-cypher-query "MATCH (a:Account {accountId: 'ACC-1042'})-[:USED]->(:Device)<-[:USED]-(other:Account) RETURN DISTINCT other.accountId AS account LIMIT 5"

aws neptunedata execute-gremlin-query \
  --endpoint-url "$NEPTUNE" \
  --gremlin-query "g.V().has('Account','accountId','ACC-1042').out('USED').in('USED').dedup().count()"
```

*Note the `cluster-ro` host: these reads go to the reader endpoint. Both queries ask which accounts share a device with ACC-1042.*

On Harsh's data the openCypher call returns the first five linked accounts; the Gremlin response is trimmed to its result.

```plaintext
{
    "results": [
        {"account": "ACC-2231"},
        {"account": "ACC-3310"},
        {"account": "ACC-4108"},
        {"account": "ACC-5521"},
        {"account": "ACC-6093"}
    ]
}

"result": {"data": {"@type": "g:List", "@value": [{"@type": "g:Int64", "@value": 38}]}}
```

The Gremlin count is 38 because `out('USED').in('USED')` walks back to ACC-1042 too, so 37 other accounts share a device with it. In openCypher a pattern cannot reuse the same edge, so ACC-1042 does not appear in its own results.

---

## 7. Harsh's Fraud Check, Fixed Properly

1. **Model the graph:** Account, Device, Phone and PAN nodes, with USED, HAS_PHONE and HAS_PAN edges.
2. **Create the cluster:** Serverless, 1 to 16 NCUs, one writer and one reader in different AZs, IAM authentication on.
3. **Bulk load history:** 6.4 million records from S3 in under two minutes.
4. **Stream new data:** the onboarding service writes new accounts and edges to the cluster endpoint as they sign up.
5. **Check every loan:** a four hop openCypher query on the reader endpoint, holding the loan if more than 5 accounts are linked.
6. **Watch it:** CloudWatch alarms on query latency and NCU usage, and automated backups kept for 7 days.

> 💡 **What changed**
> 
> The data was the same accounts and devices that sat in PostgreSQL. What changed was storing the links as edges, so a four hop walk touches only neighbours instead of joining millions of rows. In load tests the check stayed under 100 ms, well inside the 2 second budget, and in the next month the team held 41 loans from two new rings before any money left the account.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: Neptune is a specialist store for connected data; keep orders and payments in a relational or key value database.
- Reality: openCypher reads much like SQL patterns, and most teams are productive within days.
- Reality: Serverless instances scale down when traffic is low, so small graphs need not cost much.

**❌ Cons**

- Myth: a graph database can replace your main transactional database.
- Myth: graph query languages take months to learn.
- Myth: Neptune is only affordable for very large companies.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sending read queries to the cluster endpoint | The writer does all the work and replicas sit idle | Send reads to the reader endpoint |
| Loading millions of nodes with single inserts | Loads take hours | Use the bulk loader from S3 |
| No S3 gateway endpoint in the VPC | The loader job fails to reach S3 | Add a gateway endpoint for S3 |
| Unbounded path queries like any length hops | Queries explode across the graph and time out | Limit hops, for example 1 to 4, and add LIMIT |
| Plain curl with IAM auth on | Requests fail with 403 errors | Sign requests with neptunedata, awscurl or SDKs |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Neptune and when do you use it? | Managed graph database for connected data, multi hop queries |
| Property graph or RDF? | Gremlin and openCypher for property graphs, SPARQL for RDF |
| How does Neptune stay available? | Shared storage with 6 copies in 3 AZs, replicas, automatic failover |
| How do you load a large graph? | Bulk loader from S3, CSV format, IAM role, S3 VPC endpoint |
| Why is a graph faster for 4 hop questions? | Edges are stored links, no repeated joins over big tables |

#### A weak answer and a strong one

> Neptune is the AWS graph database. It is good for social networks.

> Neptune is a managed graph database that supports property graphs with Gremlin and openCypher and RDF with SPARQL. It uses a writer and up to 15 replicas on shared storage with six copies across three AZs. I used it for fraud detection: a recursive PostgreSQL query took 11 seconds for four hops, and the same check on the Neptune reader endpoint stayed under 100 ms, so we could run it on every loan application.

The strong answer names the models and languages, explains availability and ties the choice to a measured problem that relational joins could not solve.

---

## 10. Try This Today

You can practise Gremlin on your laptop for free with the open source Apache TinkerPop Gremlin Server in Docker. Neptune itself has offered a free trial to new users; check the current offer before you create a cluster.

```bash
docker run -d --name gremlin -p 8182:8182 tinkerpop/gremlin-server:3.7.3
python3 -m venv graph
graph/bin/pip install gremlinpython==3.7.3
graph/bin/python ring.py
```

*Start a local Gremlin Server with an in memory graph, then run the script below.*

```python
from gremlin_python.driver.driver_remote_connection import DriverRemoteConnection
from gremlin_python.process.anonymous_traversal import traversal
from gremlin_python.process.graph_traversal import __
from gremlin_python.process.traversal import P

conn = DriverRemoteConnection("ws://localhost:8182/gremlin", "g")
g = traversal().with_remote(conn)

g.V().drop().iterate()
g.add_v("Device").property("deviceId", "DEV-77").iterate()
for acc in ["ACC-1042", "ACC-2231", "ACC-3310", "ACC-4108"]:
    g.add_v("Account").property("accountId", acc).iterate()

for acc in ["ACC-1042", "ACC-2231", "ACC-3310"]:
    g.V().has("Account", "accountId", acc).add_e("USED").to(
        __.V().has("Device", "deviceId", "DEV-77")
    ).iterate()

ring = (
    g.V().has("Account", "accountId", "ACC-1042")
    .out("USED").in_("USED")
    .has("accountId", P.neq("ACC-1042"))
    .dedup().values("accountId").to_list()
)
print("Accounts sharing a device with ACC-1042:", sorted(ring))
conn.close()
```

*ring.py builds a tiny fraud graph and finds the accounts sharing a device. ACC-4108 has no edge, so it must not appear.*

```plaintext
Accounts sharing a device with ACC-1042: ['ACC-2231', 'ACC-3310']
```

Then extend it: add Phone nodes and HAS_PHONE edges, and write a query that finds accounts linked through either a device or a phone number.

---

## 11. Key Takeaways

- Neptune is a managed graph database for data where relationships and multi hop paths matter most.
- Property graphs use Gremlin or openCypher; RDF graphs use SPARQL; everything runs on port 8182 inside your VPC.
- A cluster has one writer, up to 15 readers and shared storage with six copies across three AZs.
- Load big graphs with the bulk loader from S3, and send read queries to the reader endpoint.
- Always bound path queries with a hop limit and a LIMIT clause.
- Next up is **DocumentDB**, which covers the AWS managed document database that works with MongoDB drivers and tools.
