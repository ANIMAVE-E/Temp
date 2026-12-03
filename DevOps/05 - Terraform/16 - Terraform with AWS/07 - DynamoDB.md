# DynamoDB

*Terraform › Terraform with AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-dynamodb

Esha was a backend engineer at a food delivery startup in Chennai, and the person everyone pinged when the order tracking screen froze. Every status change for an order (placed, accepted, picked up, delivered) was written to a DynamoDB table that someone had created in the console a year earlier with provisioned capacity of 25 write units, because that was what the form suggested.

On the night of a cricket final, orders jumped to six times a normal Sunday at about 9:40 PM. Writes started failing with `ProvisionedThroughputExceededException`, and for 18 minutes around 11,000 status updates were delayed or retried. Customers saw "Preparing" while riders were already at the door. Support counted more than 600 complaints that night.

The post mortem found more. Staging and production tables had different keys, nobody knew who had raised the capacity once in March, and the table held 380 GB of order events from 2024 that nobody would ever read. Esha's fix was to put the table in Terraform, and this lesson builds it line by line.

![Map of this topic. At the top is a black header node, DynamoDB with Terraform. It points to six parts. Keys and attributes, design for your queries. Capacity modes, on demand or provisioned. Indexes, TTL and streams, more ways in and out. Safety settings, backups and protection. Esha's match night, 18 minutes of throttling. And interview questions, what they really ask.](../images/terraform-dynamodb/1796031384409-520968883.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a DynamoDB Table Is in Terraform

> 💡 **In one line**
> 
> DynamoDB is AWS's fully managed key value and document database, and in Terraform a table is one aws_dynamodb_table resource that declares the keys, indexes, capacity mode, TTL, backups and protection settings, while every other field in your items stays schemaless.

There are no servers, versions or patches to manage. You choose a table name, a **partition key** (Terraform calls it `hash_key`) and optionally a **sort key** (`range_key`). Items with the same partition key are stored together and sorted by the sort key, which is what makes queries like "all events for order ORD-55821, newest last" fast.

Unlike a SQL table, you do not list every column. You only declare attributes that are used as keys, either on the table or on an index. A rider name, a price or an address can be added to any item at any time without changing Terraform at all.

---

## 2. Keys First: Design Around Your Queries

In DynamoDB you design the keys from the questions the app will ask, not from the shape of the data. Esha listed the three queries the tracking service actually ran.

| Query the app runs | Key that serves it | Why it is fast |
|---|---|---|
| All events for one order, in time order | Partition key order_id, sort key event_ts | One partition, already sorted |
| Latest event for one order | Same keys, ScanIndexForward false, Limit 1 | Reads a single item from the end |
| All events for one rider today | GSI by-rider: rider_id plus event_ts | The index stores a second copy keyed by rider |
| Every order across the city | None; this needs a Scan | Reads the whole table, so keep it for reports |

Each partition can serve up to 3,000 read units and 1,000 write units per second. A key with many distinct values, like `order_id`, spreads load well. A key like today's date sends every write to one place and creates a **hot partition**, which throttles no matter how much capacity the table has.

![How a write lands, in two rows. First row, left to right: the app writes an item with PutItem for one order. The partition key order_id picks the partition, in yellow. The sort key event_ts orders the events, in yellow. Second row, left to right: the global secondary index by-rider gets a copy in the background. A stream record is produced with the old and new image. The result, in black, is fast reads by order or by rider.](../images/terraform-dynamodb/1796031387655-244793772.png)

*One write lands in its partition first. Index copies and stream records follow a moment later.*

---

## 3. The Table, Written in Terraform

Here is the table Esha shipped. Every block maps to a lesson from the incident.

```hcl
resource "aws_dynamodb_table" "order_events" {
  name         = "order-events-prod"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "order_id"
  range_key    = "event_ts"

  attribute {
    name = "order_id"
    type = "S"
  }

  attribute {
    name = "event_ts"
    type = "N"
  }

  attribute {
    name = "rider_id"
    type = "S"
  }

  global_secondary_index {
    name            = "by-rider"
    projection_type = "ALL"

    key_schema {
      attribute_name = "rider_id"
      key_type       = "HASH"
    }

    key_schema {
      attribute_name = "event_ts"
      key_type       = "RANGE"
    }
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }

  point_in_time_recovery {
    enabled                 = true
    recovery_period_in_days = 35
  }

  server_side_encryption {
    enabled = true
  }

  deletion_protection_enabled = true

  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  tags = {
    team = "orders"
    env  = "prod"
  }

  lifecycle {
    prevent_destroy = true
  }
}
```

*table.tf: validated with the AWS provider 6.x.*

- **attribute:** only the three attributes used as keys. Types are `S` (string), `N` (number) and `B` (binary).
- **global_secondary_index:** a second view of the data keyed by `rider_id`. In recent 6.x provider versions, index keys are written as `key_schema` blocks; the older `hash_key` and `range_key` arguments inside the index now show a deprecation warning.
- **projection_type:** `ALL` copies every attribute into the index. `KEYS_ONLY` and `INCLUDE` store less and cost less.
- **ttl:** items whose `expires_at` (epoch seconds) is in the past get deleted by DynamoDB for free.
- **point_in_time_recovery:** continuous backups you can restore to any second inside the recovery period, as a new table.
- **server_side_encryption:** with `enabled = true` and no key ARN, DynamoDB uses the AWS managed KMS key. Tables are always encrypted at rest; this choice only changes which key.
- **deletion_protection_enabled:** AWS itself refuses to delete the table, even from the console, until this is turned off.

---

## 4. On Demand or Provisioned Capacity

`billing_mode` defaults to `PROVISIONED` in Terraform. That default is what bit Esha's team.

|  | PAY_PER_REQUEST (on demand) | PROVISIONED |
|---|---|---|
| You pay for | Each read and write request | Read and write units per hour, used or not |
| Handles spikes | Adapts to traffic; a jump far above earlier peaks can still throttle briefly | Throttles above the set units unless auto scaling catches up |
| Setup in Terraform | billing_mode only | read_capacity, write_capacity, often auto scaling resources |
| Best for | New tables, spiky or unknown load | Steady, predictable load with known numbers |
| Switching | Allowed, with limits on how often you switch | Allowed, with limits on how often you switch |

![Decision flow for capacity mode. At the top, in yellow: new table or spiky traffic, such as launches, sales and match nights? If yes, choose PAY_PER_REQUEST, pay per read and write, in black. If no, a second yellow question: steady, well known load, backed by weeks of CloudWatch data? If yes, choose PROVISIONED plus auto scaling, in black. If not sure, stay on demand and review again next quarter, in white.](../images/terraform-dynamodb/1796031388641-252615568.png)

*When in doubt, start on demand. Move to provisioned only with real numbers in hand.*

For a table that really is steady, provisioned capacity with auto scaling can be cheaper. Here is the pattern Esha used for a small `riders-prod` lookup table.

```hcl
resource "aws_dynamodb_table" "riders" {
  name           = "riders-prod"
  billing_mode   = "PROVISIONED"
  read_capacity  = 50
  write_capacity = 20
  hash_key       = "rider_id"

  attribute {
    name = "rider_id"
    type = "S"
  }

  lifecycle {
    ignore_changes = [read_capacity, write_capacity]
  }
}

resource "aws_appautoscaling_target" "riders_read" {
  service_namespace  = "dynamodb"
  resource_id        = "table/${aws_dynamodb_table.riders.name}"
  scalable_dimension = "dynamodb:table:ReadCapacityUnits"
  min_capacity       = 50
  max_capacity       = 500
}

resource "aws_appautoscaling_policy" "riders_read" {
  name               = "riders-read-target"
  policy_type        = "TargetTrackingScaling"
  service_namespace  = aws_appautoscaling_target.riders_read.service_namespace
  resource_id        = aws_appautoscaling_target.riders_read.resource_id
  scalable_dimension = aws_appautoscaling_target.riders_read.scalable_dimension

  target_tracking_scaling_policy_configuration {
    target_value = 70

    predefined_metric_specification {
      predefined_metric_type = "DynamoDBReadCapacityUtilization"
    }
  }
}
```

*Auto scaling keeps read usage near 70% of provisioned units.*

> **Note**
> 
> The ignore_changes line matters. Auto scaling changes read_capacity behind Terraform's back. Without ignore_changes, every terraform apply would reset capacity to 50, possibly in the middle of a busy evening.

---

## 5. Applying and Checking the Table

Esha ran plan and apply from the orders infrastructure repository. The output below is trimmed; your IDs and timings will differ.

```bash
terraform plan -out=ddb.tfplan
terraform apply ddb.tfplan
```

```plaintext
Plan: 1 to add, 0 to change, 0 to destroy.
...
aws_dynamodb_table.order_events: Creating...
aws_dynamodb_table.order_events: Still creating... [10s elapsed]
aws_dynamodb_table.order_events: Creation complete after 24s [id=order-events-prod]

Apply complete! Resources: 1 added, 0 changed, 0 destroyed.

Outputs:

order_events_table_arn = "arn:aws:dynamodb:ap-south-1:123456789012:table/order-events-prod"
```

Then a check with the AWS CLI, using `--query` to pick only the fields worth reading.

```bash
aws dynamodb describe-table --table-name order-events-prod \
  --query 'Table.{Status:TableStatus,Billing:BillingModeSummary.BillingMode,Indexes:GlobalSecondaryIndexes[].IndexName,DeletionProtection:DeletionProtectionEnabled}'
aws dynamodb describe-time-to-live --table-name order-events-prod
```

```plaintext
{
    "Status": "ACTIVE",
    "Billing": "PAY_PER_REQUEST",
    "Indexes": [
        "by-rider"
    ],
    "DeletionProtection": true
}
{
    "TimeToLiveDescription": {
        "TimeToLiveStatus": "ENABLED",
        "AttributeName": "expires_at"
    }
}
```

And a real query, the one the tracking screen runs: every event for one order.

```bash
aws dynamodb query --table-name order-events-prod \
  --key-condition-expression 'order_id = :o' \
  --expression-attribute-values '{":o":{"S":"ORD-55821"}}' \
  --query 'Items[].status.S'
```

```plaintext
[
    "PLACED",
    "ACCEPTED",
    "PICKED_UP",
    "DELIVERED"
]
```

---

## 6. The Changes That Replace a Table

This is the most dangerous part of DynamoDB in Terraform. Some changes are in place, and some make Terraform destroy the table and create a new, empty one.

| Change in code | What Terraform does | Data risk |
|---|---|---|
| Change name, hash_key or range_key | Destroys and recreates the table | All items lost unless you migrate first |
| Add or change a local secondary index | Destroys and recreates the table | Same; LSIs exist only from creation |
| Add or remove a global secondary index | Updates in place; new index backfills | None, but backfill takes time |
| Switch billing_mode | Updates in place | None |
| Turn on TTL, PITR or streams | Updates in place | None |

Esha's table has two guards. `prevent_destroy` makes Terraform refuse any plan that replaces the table, and `deletion_protection_enabled` makes AWS refuse the delete call. Plan output gives the warning too: look for `must be replaced` next to the table.

> 💡 **Why two guards**
> 
> prevent_destroy only protects against Terraform. deletion_protection_enabled protects against everyone, including a tired engineer in the console at 2 AM. Production tables deserve both.

---

## 7. Esha's Fix, Step by Step

1. **Import the old table:** an `import` block with the existing table name brought it into state so plan could show every difference.
2. **Match keys exactly:** the code used the same `order_id` and `event_ts` keys, so the plan showed changes, not a replacement.
3. **Switch to on demand:** `billing_mode = "PAY_PER_REQUEST"` applied in place in under a minute.
4. **Add TTL:** new events carry `expires_at` set to 180 days ahead, and a one time job set it on old items.
5. **Turn on PITR and deletion protection:** both in place, both cheap insurance.
6. **Use the same module for staging:** one module, two variable files, so the tables can never drift again.

The next big match night, orders peaked at seven times a normal Sunday. There was no throttling, the tracking screen stayed live, and the TTL had already cleared the table from 380 GB down to about 70 GB, which cut its storage cost by roughly 80%.

---

## 8. Common Myths

**✅ Pros**

- Reality: you declare only key attributes; every other field stays flexible per item.
- Reality: on demand removes capacity planning, but bad keys still create hot partitions.
- Reality: TTL deletes expired items in the background, usually within a few days, so filter them in reads.
- Reality: GSIs can be added later in place; only LSIs and key changes need a new table.

**❌ Cons**

- Myth: you must declare every column in Terraform, like a SQL schema.
- Myth: on demand mode means throttling can never happen.
- Myth: TTL deletes items at the exact second they expire.
- Myth: you can never add an index once the table exists.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Declaring attributes that are not keys | Apply fails because all attributes must be indexed | Declare only table and index key attributes |
| Leaving billing_mode unset | Table is PROVISIONED with low units and throttles | Set billing_mode explicitly |
| Changing hash_key on a live table | Plan replaces the table and data is lost | Create a new table and migrate, with prevent_destroy on |
| Auto scaling without ignore_changes | Every apply resets capacity to the code value | Add ignore_changes for read and write capacity |
| Low cardinality partition key like a date | Hot partition throttles even with spare capacity | Use a key with many distinct values |
| TTL attribute stored as a string | Items never expire | Store epoch seconds as type N |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Partition key versus sort key? | Partition key spreads data; sort key orders items inside a partition and enables range queries |
| Why are only some attributes declared? | Only key attributes for the table and indexes; the rest is schemaless |
| On demand or provisioned? | Spiky or unknown load versus steady load with auto scaling and ignore_changes |
| GSI versus LSI? | GSI has its own keys, can be added later, eventually consistent; LSI shares the partition key and exists only at creation |
| How do you protect a production table? | PITR, deletion_protection_enabled, prevent_destroy, and watching plans for must be replaced |
| What causes throttling with spare capacity? | Hot partitions from a poor partition key |

#### A weak answer and a strong one

> DynamoDB is a NoSQL database. I create the table in Terraform with a hash key and it scales automatically.

> I design keys from the access patterns first, then write aws_dynamodb_table with only key attributes, a GSI in key_schema blocks for the second access pattern, TTL for old data, PITR and deletion protection. I start on PAY_PER_REQUEST and move to provisioned with auto scaling and ignore_changes only when the load is steady. After we did this for an order events table, a sevenfold spike caused no throttling.

The strong answer starts from access patterns, names the real arguments, covers safety and cost, and finishes with a measured result.

---

## 11. Try This Today

This stays inside the DynamoDB free tier if you keep the table small.

- **Write:** a table `notes-lab` with `billing_mode = "PAY_PER_REQUEST"`, `hash_key = "user_id"`, `range_key = "created_at"` and TTL on `expires_at`.
- **Apply:** run `terraform init`, `terraform plan` and `terraform apply`.
- **Add data:** use `aws dynamodb put-item` to add three items for one user, then read them back with `aws dynamodb query`.
- **See a replacement:** change `range_key` in the code and run `terraform plan`. Read the `must be replaced` line, then revert the change.
- **Clean up:** run `terraform destroy`. It works because this lab table has no deletion protection.

---

## 12. Key Takeaways

- Design partition and sort keys from the queries the app runs, and declare only key attributes in Terraform.
- Set billing_mode explicitly; start with PAY_PER_REQUEST and move to provisioned with auto scaling only for steady load.
- In recent 6.x provider versions, write GSI keys as key_schema blocks; use TTL, streams and projections deliberately.
- Changing the table name, keys or LSIs replaces the table, so use prevent_destroy and deletion_protection_enabled on production.
- PITR gives restore to any second within the recovery period, into a new table.
- Next up is **Load Balancer**, which uses Terraform to put an Application Load Balancer, target groups and listeners in front of your EC2 instances.
