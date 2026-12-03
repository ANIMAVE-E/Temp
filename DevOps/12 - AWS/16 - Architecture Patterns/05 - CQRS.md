# CQRS

*AWS › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cqrs

Vanya was the site reliability engineer at a B2B ordering platform in Gurugram. About 60,000 kirana stores used its app to order stock from 12,000 distributors, and every order landed in one DynamoDB table called `orders`. The same table powered the distributor dashboard: today's orders, revenue this month, top selling items.

The dashboard was the problem. It had no table shaped for its questions, so the code ran a `Scan` with filters over 40 million order items and added up the totals in memory. Each dashboard load took 8 to 12 seconds. Distributors kept the page open and it refreshed every minute. The read bill alone touched ₹2.6 lakh a month, and between 7 and 10 AM, when stores place most orders, the order API's own reads were throttled and checkout p99 latency jumped from 250 ms to 2.8 seconds.

The team's first idea was a bigger table and more capacity. Vanya argued that the table was not too small, it was the wrong shape for half its users. Writing an order and showing a monthly summary are two different jobs. The fix was CQRS.

![Map of this topic. A black header node, CQRS, points to six parts. Two models, one truth, for commands and queries. Why one model struggles, because reads and writes differ. CQRS on AWS, where streams feed read tables. The projector, a Lambda that builds read views. When to use it, and when it is overkill. And interview questions, what they really ask.](../images/aws-cqrs/1796034064080-267942002.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CQRS Actually Is

> 💡 **In one line**
> 
> CQRS, Command Query Responsibility Segregation, splits an application into a write side that handles commands and owns the source of truth, and a read side that serves queries from separate views shaped exactly for each screen, kept in sync by events.

- **Command:** a request to change something: place order, cancel order, mark delivered. It is validated and written once to the write model.
- **Query:** a request to read something: today's orders for distributor D1042. It never changes data.
- **Write model:** the source of truth, shaped for correct and fast writes.
- **Read model:** one or more copies of the data, denormalized and shaped for one query each. Also called views or projections.
- **Projection:** the process that turns each change on the write side into updates on the read side.

CQRS is a pattern, not an AWS service. On AWS it is usually built from DynamoDB or Aurora on the write side, a change feed such as DynamoDB Streams or EventBridge, a Lambda function that projects changes, and a read store such as another DynamoDB table, Amazon OpenSearch Service or ElastiCache.

---

## 2. Why One Model Struggles

Writes and reads pull a data model in opposite directions.

| Concern | The write side wants | The read side wants |
|---|---|---|
| Shape | One item per order, no duplication | Precomputed totals per distributor per day |
| Rules | Validation, stock checks, idempotency | No rules, just fast answers |
| Volume | Steady, about 40 orders a second at peak | Hundreds of dashboard loads a second |
| Consistency | Strong, the order must be correct | A second of delay is fine |
| Scaling | Scale writes | Scale reads, add caches, add search |

When one table tries to serve both, you either make writes slow with extra indexes and duplicated fields, or make reads slow with scans and joins. Vanya's team had the second problem.

---

## 3. How CQRS Works on AWS

![CQRS flow in three rows. First row: the kirana app sends POST /orders to the Command API, a black node that validates and writes once, into the orders table, the write model, in yellow. Second row: the orders table feeds a DynamoDB Stream with every change in order, which triggers the Projector Lambda, yellow, which updates the dashboard view table, the read model, also yellow. Third row: the dashboard view is read by the Query API, a black node that makes one Query call, which returns totals to the distributor dashboard in about 40 ms.](../images/aws-cqrs/1796034069793-197930018.png)

*Commands go to the write model. A stream carries every change to a projector, which keeps the read model ready for queries.*

1. The **Command API** validates the order and writes one item to `orders`. It never touches the dashboard table.
2. **DynamoDB Streams** records every insert, update and delete on `orders`, in order per item, and keeps each record for 24 hours.
3. Lambda polls the stream through an **event source mapping** and calls the projector with a batch of records.
4. The **projector** updates `dashboard-view`: one item per distributor per day with order count and revenue.
5. The **Query API** answers the dashboard with a single `Query` on a partition key. No scans.

---

## 4. Building the Write Side and the Stream

On the existing table, Vanya first turned on the stream. `NEW_AND_OLD_IMAGES` puts both the old and new versions of an item in each record, so the projector can handle updates too.

```bash
aws dynamodb update-table \
  --table-name orders \
  --stream-specification StreamEnabled=true,StreamViewType=NEW_AND_OLD_IMAGES

aws dynamodb describe-table \
  --table-name orders \
  --query "Table.LatestStreamArn" \
  --output text
```

*Turn on DynamoDB Streams for the orders table, then fetch the stream ARN.*

The second command prints the stream ARN. This one is from a test account in Mumbai, ap-south-1; your account ID and timestamp will differ.

```plaintext
arn:aws:dynamodb:ap-south-1:111122223333:table/orders/stream/2026-11-18T06:12:44.519
```

For the full stack the team used AWS SAM, with both tables, the projector and a dead letter queue in one template.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Transform: AWS::Serverless-2016-10-31
Description: Orders write model and dashboard read model

Resources:
  OrdersTable:
    Type: AWS::DynamoDB::Table
    Properties:
      TableName: orders
      BillingMode: PAY_PER_REQUEST
      AttributeDefinitions:
        - AttributeName: order_id
          AttributeType: S
      KeySchema:
        - AttributeName: order_id
          KeyType: HASH
      StreamSpecification:
        StreamViewType: NEW_AND_OLD_IMAGES

  DashboardTable:
    Type: AWS::DynamoDB::Table
    Properties:
      TableName: dashboard-view
      BillingMode: PAY_PER_REQUEST
      AttributeDefinitions:
        - AttributeName: pk
          AttributeType: S
        - AttributeName: sk
          AttributeType: S
      KeySchema:
        - AttributeName: pk
          KeyType: HASH
        - AttributeName: sk
          KeyType: RANGE

  ProjectorDLQ:
    Type: AWS::SQS::Queue

  ProjectorFunction:
    Type: AWS::Serverless::Function
    Properties:
      CodeUri: src/
      Handler: projector.handler
      Runtime: python3.13
      Timeout: 30
      Environment:
        Variables:
          READ_TABLE: !Ref DashboardTable
      Policies:
        - DynamoDBCrudPolicy:
            TableName: !Ref DashboardTable
      Events:
        OrderChanges:
          Type: DynamoDB
          Properties:
            Stream: !GetAtt OrdersTable.StreamArn
            StartingPosition: TRIM_HORIZON
            BatchSize: 100
            MaximumRetryAttempts: 5
            BisectBatchOnFunctionError: true
            FunctionResponseTypes:
              - ReportBatchItemFailures
            DestinationConfig:
              OnFailure:
                Type: SQS
                Destination: !GetAtt ProjectorDLQ.Arn
```

*template.yaml: the write model, the read model and the projector wired to the stream.*

- **StartingPosition: TRIM_HORIZON:** start from the oldest record still in the stream, so nothing from the last 24 hours is missed.
- **BisectBatchOnFunctionError:** on failure, split the batch in two and retry, to isolate one bad record.
- **ReportBatchItemFailures:** the function reports which record failed, so Lambda retries from there instead of the whole batch.
- **OnFailure destination:** after 5 retries, details of the failed batch go to an SQS queue instead of blocking the shard forever.

---

## 5. The Projector

A stream delivers records **at least once**. If the function times out after updating totals, the same record arrives again. A projector that simply adds 1 would count that order twice. Vanya made it idempotent with a DynamoDB transaction: write a marker item for the order only if it does not exist yet, and add to the totals in the same transaction.

```python
import os

import boto3
from botocore.exceptions import ClientError

ddb = boto3.client("dynamodb")
READ_TABLE = os.environ["READ_TABLE"]


def project(order):
    day = order["created_at"]["S"][:10]
    ddb.transact_write_items(
        TransactItems=[
            {
                "Put": {
                    "TableName": READ_TABLE,
                    "Item": {
                        "pk": {"S": "SEEN#" + order["order_id"]["S"]},
                        "sk": {"S": "INSERT"},
                    },
                    "ConditionExpression": "attribute_not_exists(pk)",
                }
            },
            {
                "Update": {
                    "TableName": READ_TABLE,
                    "Key": {
                        "pk": {"S": "DIST#" + order["distributor_id"]["S"]},
                        "sk": {"S": "DAY#" + day},
                    },
                    "UpdateExpression": "ADD order_count :one, revenue_paise :amt",
                    "ExpressionAttributeValues": {
                        ":one": {"N": "1"},
                        ":amt": {"N": order["total_paise"]["N"]},
                    },
                }
            },
        ]
    )


def already_done(err):
    reasons = err.response.get("CancellationReasons", [])
    return any(r.get("Code") == "ConditionalCheckFailed" for r in reasons)


def handler(event, context):
    failures = []
    for record in event["Records"]:
        if record["eventName"] != "INSERT":
            continue
        try:
            project(record["dynamodb"]["NewImage"])
        except ClientError as err:
            if not already_done(err):
                failures.append({"itemIdentifier": record["dynamodb"]["SequenceNumber"]})
    return {"batchItemFailures": failures}
```

*src/projector.py. If the marker already exists the transaction is cancelled and the record is skipped as already done.*

The query side then becomes one cheap call. The output below is what the CLI prints for distributor D1042 in a test account; your numbers will differ.

```bash
aws dynamodb query \
  --table-name dashboard-view \
  --key-condition-expression "pk = :p AND begins_with(sk, :m)" \
  --expression-attribute-values '{":p":{"S":"DIST#D1042"},":m":{"S":"DAY#2026-11"}}' \
  --projection-expression "sk, order_count, revenue_paise" \
  --output json
```

*Read November's daily totals for one distributor from the read model.*

```plaintext
{
    "Items": [
        {
            "sk": {"S": "DAY#2026-11-28"},
            "order_count": {"N": "214"},
            "revenue_paise": {"N": "48215000"}
        },
        {
            "sk": {"S": "DAY#2026-11-29"},
            "order_count": {"N": "198"},
            "revenue_paise": {"N": "44730500"}
        }
    ],
    "Count": 2,
    "ScannedCount": 2,
    "ConsumedCapacity": null
}
```

`Count` equals `ScannedCount`: DynamoDB read exactly the two items it returned. The old scan read 40 million items to return the same answer.

> 💡 **The read model is disposable**
> 
> The write model is the truth. A read model is just a cache with a schema. If a projector bug corrupts it, you fix the code, build a fresh read table from the write side, and switch the Query API over. Design for that rebuild from day one.

---

## 6. When to Use It and Which Read Store

CQRS adds moving parts: a stream, a function, a second table and a little lag. Use it where it pays for itself, screen by screen.

![Decision flow from top to bottom. A yellow question asks: do reads and writes need different shapes or scale? If no, keep one model and add an index, cache or replica. If yes, a second yellow question asks: can this screen accept a delay of about a second? If no, read from the write side for this screen only. If yes, use CQRS with projections into read views, shown as the black final outcome.](../images/aws-cqrs/1796034070782-750130142.png)

*Ask these two questions for each screen, not once for the whole app.*

Once a screen earns a read model, pick the store that fits its queries.

| Read store | Good for | Watch out for |
|---|---|---|
| DynamoDB table | Known access patterns, totals, lists by key | Every new query shape needs a new view or index |
| Amazon OpenSearch Service | Full text search, filters, facets | Cluster sizing, or use the serverless option |
| Amazon ElastiCache | Leaderboards, hot counters, very low latency | Data in memory, plan for rebuilds |
| Aurora reader with summary tables | Teams already on SQL | Replica lag, and it is still one shape |
| S3 with Athena | Reports and analytics, not live screens | Seconds of query time, priced per data scanned |

> **Note**
> 
> Adding Aurora read replicas is read scaling, not CQRS. Replicas copy the same schema. CQRS gives the read side a different shape, built for its own queries.

---

## 7. Vanya's Rollout, Step by Step

1. **List the queries:** the dashboard needed 4 query shapes. Each got a key design in `dashboard-view`.
2. **Turn on the stream and deploy the projector** with retries, bisect and a dead letter queue.
3. **Backfill history:** a one time script read old orders from an export and wrote totals through the same project function, so the logic stayed in one place.
4. **Compare:** for a week a job compared old scan totals with the new view for 200 random distributors. Two mismatches led to one bug in refund handling, fixed before launch.
5. **Switch reads:** the dashboard moved to the Query API behind a feature flag, 10% of distributors first, then everyone.
6. **Alarm on lag:** a CloudWatch alarm on the function's `IteratorAge` metric warns when the read side falls more than 60 seconds behind.

The results after a month: dashboard loads dropped from 8 to 12 seconds to about 40 ms, the read bill fell from ₹2.6 lakh to around ₹22,000, and checkout p99 went back to 250 ms during the morning rush. Typical projection lag stayed under one second.

---

## 8. Common Myths

**✅ Pros**

- Reality: CQRS works fine without event sourcing; most teams keep a normal write table.
- Reality: two tables in one database and a Lambda is a perfectly good CQRS setup.
- Reality: only screens that need it get a read model; the rest can query the write side.
- Reality: lag is usually under a second and you can measure it with IteratorAge.

**❌ Cons**

- Myth: CQRS always means event sourcing.
- Myth: CQRS needs separate databases and microservices.
- Myth: once you adopt CQRS, every read in the app must use it.
- Myth: eventual consistency means data can be wrong for minutes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Projector that is not idempotent | Retries double count orders | Use a condition, a marker item or overwrite whole items |
| No failure destination on the stream | One bad record blocks the shard and lag grows | Set retries, bisect and an OnFailure queue |
| Showing the read model right after a write | User places an order and does not see it | Return the new order from the command, or read that item from the write side |
| No plan to rebuild views | A projector bug corrupts data with no way back | Keep a backfill script that replays from the write model |
| Using CQRS for a simple CRUD screen | Two models and lag for no gain | Start with one model and split only where it hurts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is CQRS? | Separate write and read models, synced by events, each shaped for its job |
| CQRS versus event sourcing? | Different patterns; event sourcing stores events as the truth, CQRS just splits reads and writes |
| How do you keep the read side in sync on AWS? | DynamoDB Streams or EventBridge into a Lambda projector |
| How do you handle duplicates? | At least once delivery, idempotent projections with conditions or markers |
| How do you handle read your own writes? | Return data from the command, or read that one item from the write side |

#### A weak answer and a strong one

> CQRS means we use two databases, one for reading and one for writing, so it is faster.

> CQRS splits commands and queries into separate models. The write model stays the source of truth and the read models are denormalized views for each screen, fed by a change stream. On AWS I built it with DynamoDB Streams and a Lambda projector that used a conditional transaction, so retries never double counted. Dashboards went from seconds to about 40 ms, and we alarmed on IteratorAge to watch lag.

The strong answer explains both sides, names the sync mechanism, handles duplicates and gives a measured result. It also avoids claiming CQRS needs two databases.

---

## 11. Try This Today

Build a tiny CQRS setup in the AWS free tier in about 40 minutes.

- **Create:** two on demand DynamoDB tables, `orders` and `dashboard-view`, and turn on a stream for `orders` with the command above.
- **Deploy:** the projector from this lesson with the SAM template, using `sam build` and `sam deploy --guided`.
- **Write:** five orders with `aws dynamodb put-item` for two distributors, then run the query command and check the totals.
- **Break it:** put the same order twice and confirm the totals do not change.
- **Clean up:** run `sam delete` and delete any tables you created by hand.

---

## 12. Key Takeaways

- CQRS splits commands and queries into a write model and one or more read models.
- The write model is the truth; read models are disposable views you can rebuild.
- On AWS, DynamoDB Streams and a Lambda projector are the most common way to keep views in sync.
- Streams deliver at least once, so projections must be idempotent.
- Use CQRS only where reads and writes truly need different shapes or scale.
- Next up is **API Gateway Pattern**, which puts one front door in front of many services so clients never depend on how the backend is split.
