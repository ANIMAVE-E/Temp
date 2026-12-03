# Scale an E-commerce Application

*AWS › Real-World Scenarios*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-scale-an-e-commerce-application

Harsh ran DevOps for a saree and ethnic wear brand in Surat that sold only online. On a normal day about 300 people were on the site at once. The whole store ran on one EC2 instance with the Django app and a single RDS MySQL database behind it. It had never been a problem.

Then came last year's Diwali sale. At 8 PM a famous influencer posted the link, and within ten minutes 9,000 people were on the site. CPU hit 100%, pages took 14 seconds, and the database started refusing connections with `Too many connections`. The store was effectively down for 46 minutes. The team later estimated ₹18 lakh in lost orders, and 212 orders were accepted for sarees that were already sold out. This year the marketing team expected 30,000 shoppers at once.

![Map of this topic. A black header node, Scale an E-commerce Application, points to six parts. Stateless app tier, ALB and Auto Scaling. Edge and static files, CloudFront and S3. Catalog cache, ElastiCache with cache aside. Database and stock, read replicas and no overselling. Orders via a queue, SQS and workers. And interview questions, what they really ask.](../images/aws-scale-an-e-commerce-application/1796033791089-793922866.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scaling an E-commerce App Means

> 💡 **In one line**
> 
> Scaling an e-commerce application means finding which tier breaks first under load and fixing each tier with the right tool, so the store serves many times its normal traffic without slowing down, failing or selling stock it does not have.

A shop is not one workload. Browsing is mostly reads and images. Checkout is a few writes that must be exactly right. Emails and invoices can wait a minute. Each part breaks differently, so each needs its own fix.

| Tier | What broke for Harsh | AWS fix |
|---|---|---|
| Images, JS, CSS | Served by the app server, eating CPU | S3 plus CloudFront |
| App servers | One instance, no room to grow | ALB plus an Auto Scaling group |
| Product pages | Same catalog query thousands of times | ElastiCache with cache aside |
| Database reads | Connections exhausted | Aurora read replicas and RDS Proxy |
| Stock | 212 orders oversold | Conditional updates on the writer |
| After order work | Emails and invoices slowed checkout | SQS queue and workers |

---

## 2. The Target Architecture

This is what Harsh built over six weeks. Requests go through CloudFront first, and only dynamic requests reach the app servers.

![Target architecture, top to bottom. Shoppers on web and app reach CloudFront, the edge cache with HTTPS. CloudFront sends static requests to an S3 bucket with images, JS and CSS, and dynamic requests to the Application Load Balancer, which spreads requests across an Auto Scaling group of 3 to 40 app servers. The app servers use ElastiCache for sessions and catalog data, Aurora MySQL with one writer plus readers, and an SQS queue for order events. A worker group, shown in black, reads the queue and handles invoices, SMS and the warehouse.](../images/aws-scale-an-e-commerce-application/1796033792497-336332236.png)

*Every tier can grow on its own. The app servers keep no state, so any server can serve any shopper.*

---

## 3. Stateless App Servers That Scale Out

You cannot add servers if each one holds its own sessions and uploaded files. A shopper whose cart lives in server A's memory loses it the moment the load balancer sends them to server B. So Harsh moved state out of the instances first.

```python
import os

CACHES = {
    "default": {
        "BACKEND": "django.core.cache.backends.redis.RedisCache",
        "LOCATION": os.environ["REDIS_URL"],
    }
}

SESSION_ENGINE = "django.contrib.sessions.backends.cache"

STORAGES = {
    "default": {
        "BACKEND": "storages.backends.s3.S3Storage",
        "OPTIONS": {"bucket_name": "shop-media-prod"},
    },
    "staticfiles": {
        "BACKEND": "django.contrib.staticfiles.storage.StaticFilesStorage",
    },
}
```

*Django settings: sessions go to ElastiCache for Valkey through a rediss:// URL, and uploaded files go to S3 through django-storages.*

With state gone, the instances become cattle. Harsh defined them in Terraform as a launch template and an Auto Scaling group across three Availability Zones, with a target tracking policy and a scheduled warm up before the sale. Variable blocks are left out here.

```hcl
resource "aws_launch_template" "web" {
  name_prefix            = "shop-web-"
  image_id               = var.ami_id
  instance_type          = "c7i.large"
  vpc_security_group_ids = [var.app_sg_id]
}

resource "aws_autoscaling_group" "web" {
  name                      = "shop-web"
  min_size                  = 3
  max_size                  = 40
  vpc_zone_identifier       = var.private_subnet_ids
  target_group_arns         = [var.target_group_arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }
}

resource "aws_autoscaling_policy" "cpu" {
  name                   = "cpu-50"
  autoscaling_group_name = aws_autoscaling_group.web.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50
  }
}

resource "aws_autoscaling_schedule" "sale_warmup" {
  scheduled_action_name  = "diwali-sale-warmup"
  autoscaling_group_name = aws_autoscaling_group.web.name
  min_size               = 12
  max_size               = 40
  desired_capacity       = 12
  start_time             = "2026-10-20T13:30:00Z"
}
```

- **health_check_type = "ELB":** replaces instances that fail the load balancer health check, not only ones whose hardware fails.
- **No desired_capacity on the group:** deliberate. If Terraform sets it, every apply resets the count the scaling policy chose.
- **target_value = 50:** keeps average CPU near 50%, leaving headroom while new instances boot.
- **start_time:** is UTC. 13:30 UTC is 7 PM IST, one hour before the sale, so 12 servers are already warm when the link goes out.

---

## 4. Static Files at the Edge

On the bad night, roughly 70% of requests to the app server were for product images, JavaScript and CSS. Moving them to S3 behind CloudFront takes that load away from the servers entirely.

```bash
aws s3 sync ./build/static s3://shop-assets-prod/static \
  --cache-control "public, max-age=31536000, immutable"
```

*File names carry a content hash, so a one year cache is safe. A new build gets new names.*

```plaintext
upload: build/static/app.3f9c1a.js to s3://shop-assets-prod/static/app.3f9c1a.js
upload: build/static/app.8b21d0.css to s3://shop-assets-prod/static/app.8b21d0.css
upload: build/static/logo.4e7a9c.svg to s3://shop-assets-prod/static/logo.4e7a9c.svg
```

In CloudFront, Harsh used separate cache behaviours: `/static/*` and `/images/*` go to S3 with long caching, while `/cart*`, `/checkout*` and `/account*` go to the ALB with caching disabled. Product listing pages were cached for 60 seconds, which nobody notices but which cuts origin traffic sharply during a sale.

---

## 5. Cache the Catalog in ElastiCache

Thousands of shoppers open the same 200 bestseller pages. Reading each one from MySQL every time is wasted work. The **cache aside** pattern checks the cache first and only goes to the database on a miss.

```python
import json
import os

import redis

cache = redis.Redis.from_url(os.environ["REDIS_URL"])


def get_product(db, sku):
    key = f"product:{sku}"
    hit = cache.get(key)
    if hit:
        return json.loads(hit)
    with db.cursor() as cur:
        cur.execute("SELECT sku, name, price, image_url FROM products WHERE sku = %s", (sku,))
        row = cur.fetchone()
    if row:
        cache.set(key, json.dumps(row, default=str), ex=300)
    return row
```

*A five minute TTL keeps prices fresh enough. Stock levels are never read from this cache at checkout.*

To check that the cache is earning its keep, look at hits and misses:

```bash
redis-cli -h master.shop-cache.abc123.aps1.cache.amazonaws.com -p 6379 --tls INFO stats | grep keyspace
```

During the sale the output looked like this, a hit ratio of about 96%. Your numbers will differ.

```plaintext
keyspace_hits:48213377
keyspace_misses:1902214
```

---

## 6. The Database and the Overselling Problem

Harsh moved from RDS MySQL to **Aurora MySQL** so readers could be added in minutes from shared storage. Reads use the cluster's reader endpoint, writes use the writer endpoint, and **RDS Proxy** pools connections so 40 app servers do not open thousands of them. Reader count scales on CPU:

```bash
aws application-autoscaling register-scalable-target \
  --service-namespace rds \
  --resource-id cluster:shop-aurora \
  --scalable-dimension rds:cluster:ReadReplicaCount \
  --min-capacity 1 \
  --max-capacity 5

aws application-autoscaling put-scaling-policy \
  --service-namespace rds \
  --resource-id cluster:shop-aurora \
  --scalable-dimension rds:cluster:ReadReplicaCount \
  --policy-name reader-cpu-60 \
  --policy-type TargetTrackingScaling \
  --target-tracking-scaling-policy-configuration file://reader-cpu.json
```

```json
{
  "TargetValue": 60.0,
  "PredefinedMetricSpecification": {
    "PredefinedMetricType": "RDSReaderAverageCPUUtilization"
  },
  "ScaleInCooldown": 300,
  "ScaleOutCooldown": 300
}
```

*reader-cpu.json: add readers when average reader CPU stays above 60%.*

A new reader still takes several minutes to come up, so for a known sale Harsh raised the minimum to 3 the afternoon before.

#### Never sell what you do not have

The 212 oversold orders came from code that read the stock, checked it in Python, then wrote the new value. Two shoppers could read "1 left" at the same moment. The fix is to let the database check and change stock in one atomic statement:

```python
def reserve_stock(db, sku, qty):
    with db.cursor() as cur:
        cur.execute(
            "UPDATE inventory SET stock = stock - %s WHERE sku = %s AND stock >= %s",
            (qty, sku, qty),
        )
        reserved = cur.rowcount == 1
    db.commit()
    return reserved
```

*If no row matched, stock was too low and the order is refused. This always runs on the writer, never on a cached or replica value.*

---

## 7. Orders Through a Queue

Checkout used to generate the GST invoice PDF, send an SMS and call the warehouse API before showing "Order placed". Any slow step slowed every shopper. Now checkout only reserves stock and saves the order, then drops a message on an SQS queue.

![Checkout flow in two rows. First row, left to right: the shopper pays with a checkout request, the app reserves stock with a conditional UPDATE, and the order is saved on the Aurora writer. Second row: a message goes to the order-events SQS queue, workers poll it at a steady pace, and the invoice, SMS and warehouse steps, shown in black, are done in the background.](../images/aws-scale-an-e-commerce-application/1796033796014-61694809.png)

*The shopper waits only for the steps that must be correct right now. Everything else catches up from the queue.*

```bash
aws sqs create-queue --queue-name order-events --attributes file://queue.json
```

```json
{
  "VisibilityTimeout": "120",
  "ReceiveMessageWaitTimeSeconds": "20",
  "RedrivePolicy": "{\"deadLetterTargetArn\":\"arn:aws:sqs:ap-south-1:123456789012:order-events-dlq\",\"maxReceiveCount\":\"5\"}"
}
```

*Long polling saves empty receives. A message that fails five times moves to a dead letter queue instead of looping forever.*

```plaintext
{
    "QueueUrl": "https://sqs.ap-south-1.amazonaws.com/123456789012/order-events"
}
```

The worker group scales on queue backlog per instance, so a burst of 20,000 orders is simply worked through a few minutes later.

---

## 8. Harsh's Sale Night, Replayed

1. **Load test early:** three weeks before, a k6 test from EC2 pushed 35,000 virtual users and found that RDS Proxy needed a higher connection limit.
2. **Raise quotas:** the On Demand vCPU quota for the instance family was checked in Service Quotas and raised in time.
3. **Warm up:** the scheduled action took the group to 12 servers at 7 PM, and Aurora had 3 readers.
4. **Watch four numbers:** ALB p95 latency, 5xx count, cache hit ratio and SQS backlog on one CloudWatch dashboard.
5. **Let it scale:** target tracking added servers to 31 by 8:20 PM, then removed them after midnight.

Peak traffic was 31,000 shoppers at once. p95 latency stayed under 450 ms, no order failed, and not a single saree was oversold. The order backlog touched 6,000 messages at 8:05 PM and was empty by 8:12 PM.

> 💡 **What changed**
> 
> Harsh did not buy one giant server. Each tier got the fix that matched how it breaks: edge caching for files, more servers for compute, a cache for repeated reads, an atomic update for stock and a queue for work that can wait.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a bigger instance only delays the wall; scaling out across AZs removes it.
- Reality: Auto Scaling reacts in minutes, so known sales need scheduled warm up.
- Reality: caches are for repeated reads; stock and payments need the database.
- Reality: the database is usually the last bottleneck, so plan it first.

**❌ Cons**

- Myth: just move to the largest EC2 instance for the sale.
- Myth: Auto Scaling handles any spike instantly.
- Myth: cache everything, including stock counts.
- Myth: adding app servers fixes every slowdown.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sessions in instance memory | Carts vanish when scaling in | Store sessions in ElastiCache or DynamoDB |
| Read, check, write stock in code | Two buyers get the last item | One conditional UPDATE on the writer |
| Setting desired_capacity in Terraform | Every apply undoes scaling | Leave it out and let policies decide |
| Sending invoices inside checkout | Slow vendors slow every order | Queue the work in SQS |
| Testing load on the sale day itself | Limits are found by customers | Load test weeks ahead and raise quotas |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you prepare a store for a flash sale? | Find bottlenecks per tier, CDN, stateless ASG, cache, replicas, queue, load test, warm up |
| Why must app servers be stateless? | Any server can serve any user, scale in is safe, sessions in a shared store |
| How do you prevent overselling? | Atomic conditional update or transaction on the primary, never cached stock |
| Read replica or cache for the catalog? | Cache for hot repeated reads, replicas for the remaining read load |
| What metric do you scale on? | CPU or ALB requests per target for web, backlog per instance for workers |

#### A weak answer and a strong one

> I would turn on Auto Scaling and use a bigger database so it can handle more traffic.

> I would look at each tier. Static files go to S3 and CloudFront. App servers become stateless with sessions in ElastiCache, then run in an Auto Scaling group on target tracking with a scheduled warm up before the sale. Hot catalog reads go through a cache, Aurora readers take the rest, and RDS Proxy protects connections. Stock is reserved with one conditional update on the writer, and slow work goes to SQS. I would load test weeks ahead and check service quotas.

---

## 11. Try This Today

See target tracking work in about 30 minutes using free tier eligible t3.micro instances or your free credits.

- **Create:** a launch template for Amazon Linux 2023 on t3.micro with `stress-ng` installed in user data.
- **Build:** an Auto Scaling group named `lab-asg` with min 1, max 3 and a target tracking policy on average CPU at 50%.
- **Load it:** by connecting to the instance and running `stress-ng --cpu 2 --timeout 600`.
- **Watch:** with `aws autoscaling describe-scaling-activities --auto-scaling-group-name lab-asg --max-items 3` as new instances launch, then delete the group.

---

## 12. Key Takeaways

- Each tier of a store breaks differently, so scale each one with its own tool.
- Stateless app servers in an Auto Scaling group are the base of everything else.
- CloudFront and caching remove most of the read load before it reaches the database.
- Stock must be changed atomically on the primary database, never from a cache.
- Queues let checkout stay fast while slow work catches up.
- Next up is **Process Millions of Messages**, which shows how to build queue and stream pipelines on AWS that keep up with very high message volumes.
