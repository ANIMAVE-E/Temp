# CloudFront

*AWS › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudfront

Aarav was the only DevOps engineer at Rangrez, a handloom saree brand in Jaipur that sold online across India and to families in Dubai and Singapore. The React storefront and about 40,000 product photos sat in an S3 bucket in Mumbai, made public so browsers could load them directly. The product API ran on EC2 behind an Application Load Balancer.

On the first morning of the Diwali sale, things went badly. Shoppers in Guwahati and Dubai saw pages take 6 to 7 seconds to appear, because every image travelled all the way from Mumbai. The API servers were answering the same product list request about 900 times a second, so Aarav kept adding instances until there were 14 of them. Then a competitor's scraper started downloading the whole public bucket, night after night.

One AWS service fixed all three problems: slow pages far from Mumbai, an origin doing the same work again and again, and a bucket open to the world. This lesson walks through what Aarav built.

![Map of this topic. At the top is CloudFront. Below it are six parts: edges and origins, how a request travels. Behaviors, one path one rule. Cache keys and TTLs, what makes a hit. Private S3 with OAC, no public bucket. Deploys and invalidations, fresh files and a warm cache. And interview questions, what they really ask.](../images/aws-cloudfront/1796033891118-852717025.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CloudFront Actually Is

> 💡 **In one line**
> 
> Amazon CloudFront is AWS's content delivery network: a global set of edge locations that cache your content close to users and fetch from your origin, such as S3 or a load balancer, only when they do not already have a fresh copy.

You create a **distribution**, which gets a domain like `d1a2b3c4d5e6f7.cloudfront.net`. You point your own name, such as `www.rangrez.in`, at it with a Route 53 alias record. Users now connect to the nearest edge location instead of to Mumbai.

CloudFront has edge locations in many Indian cities, including Mumbai, New Delhi, Chennai, Bengaluru, Hyderabad and Kolkata, and hundreds more worldwide. Even for content that cannot be cached, users gain, because their TLS connection ends at a nearby edge and the trip to the origin runs over the AWS network.

---

## 2. How a Request Travels

![Request flow through CloudFront. A shopper in Guwahati requests the hero image. The request reaches the nearest CloudFront edge location, highlighted in yellow. On a hit, the image is served from the edge in tens of milliseconds, shown as the outcome. On a miss, the edge asks a regional edge cache, which is a bigger and longer lived cache. If that also misses, the regional cache fetches from the origin, S3 or the ALB in ap-south-1, and the response flows back and is cached on the way.](../images/aws-cloudfront/1796033891864-964329698.png)

*Most requests stop at the first box. Only misses travel all the way to the origin.*

- **Edge location:** also called a point of presence or POP. It terminates TLS and serves cached objects.
- **Regional edge cache:** a larger mid tier cache that several edge locations share, so a miss at one edge does not always reach your origin.
- **Origin Shield:** an optional extra caching layer in one Region you choose, which further cuts origin requests. It has an extra charge.
- **Origin:** where the real content lives: an S3 bucket, an ALB, API Gateway, or any HTTP server.

You can see which path a request took from the response headers. This was run from a laptop in Mumbai; the POP code and IDs will differ for you.

```bash
curl -sI https://www.rangrez.in/assets/hero-saree-7f3a91c2.webp
```

```plaintext
HTTP/2 200
content-type: image/webp
content-length: 84213
cache-control: public, max-age=31536000, immutable
last-modified: Fri, 27 Nov 2026 11:42:08 GMT
etag: "9c4e1a7b2f3d58e06a1b4c7d9e2f0a13"
x-cache: Hit from cloudfront
via: 1.1 5e3b0c9d4a2f61e8b7c3d2a1f0e9b8c7.cloudfront.net (CloudFront)
x-amz-cf-pop: BOM78-P1
x-amz-cf-id: q7Lk2Wv9XbT3nR8yZ1aF0cH6dJ4sM5pE2uG7iK9oN3wB1xV8tY0zQ==
age: 5231
```

`x-cache: Hit from cloudfront` means the edge served it without asking the origin. `x-amz-cf-pop` names the edge, where BOM is Mumbai. `age` shows the object has been in the edge cache for 5,231 seconds.

---

## 3. Distributions, Origins and Behaviors

One distribution can have several origins. **Cache behaviors** decide which origin handles a path and how it is cached. CloudFront checks ordered behaviors from top to bottom, takes the first matching path pattern, and falls back to the default behavior.

| Order | Path pattern | Origin | Cache policy | Why |
|---|---|---|---|---|
| 1 | /api/products* | ALB | Custom, 60 second TTL | Same list served to thousands of shoppers |
| 2 | /api/* | ALB | Managed CachingDisabled | Carts, login and orders must never be cached |
| Default | * | S3 | Managed CachingOptimized | Images, JS and CSS change rarely |

Order matters. If `/api/*` came first, product lists would never be cached, because CloudFront stops at the first match.

---

## 4. Cache Keys, TTLs and Policies

The **cache key** is what CloudFront uses to decide whether two requests are the same. By default it is the host and the path. Everything you add to it, such as query strings, headers or cookies, splits the cache into more copies and lowers your hit ratio.

| Setting | What it controls | Rangrez choice |
|---|---|---|
| Cache policy | What goes in the cache key, plus min, default and max TTL | Product list keys on category, page and sort only |
| Origin request policy | Extra values sent to the origin but not used in the key | Managed AllViewerExceptHostHeader for the API |
| Cache-Control from origin | How long objects stay, within the policy's min and max | One year for hashed assets, no-cache for index.html |
| Compression | Gzip and Brotli at the edge | On, which shrank the JS bundle by about 70% |

The managed **CachingOptimized** policy keeps nothing but the URL path in the key, supports Gzip and Brotli, and uses a default TTL of one day and a maximum of one year. The managed **CachingDisabled** policy sets every TTL to zero, so CloudFront acts as a fast proxy only.

> **Note**
> 
> A tracking parameter like `?utm_source=instagram` in the cache key creates a separate cached copy per campaign. Only allow the query strings that actually change the response.

---

## 5. Locking S3 Down with Origin Access Control

A public bucket lets anyone skip CloudFront entirely, which is how the scraper got in. **Origin Access Control** (OAC) lets CloudFront sign its requests to S3, so the bucket can block all public access and still serve the site. OAC replaces the older Origin Access Identity, and AWS recommends it for new setups.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowCloudFrontReadOnly",
      "Effect": "Allow",
      "Principal": {
        "Service": "cloudfront.amazonaws.com"
      },
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::rangrez-web/*",
      "Condition": {
        "StringEquals": {
          "AWS:SourceArn": "arn:aws:cloudfront::123456789012:distribution/E2QWRUHAPOMQZL"
        }
      }
    }
  ]
}
```

*Bucket policy for rangrez-web: only this one distribution may read objects. Block Public Access stays fully on.*

The `AWS:SourceArn` condition matters. Without it, any CloudFront distribution in any account could read the bucket.

#### The whole distribution in Terraform

```hcl
variable "bucket_regional_domain_name" {
  type = string
}

variable "alb_dns_name" {
  type = string
}

variable "acm_certificate_arn" {
  type = string
}

resource "aws_cloudfront_origin_access_control" "web" {
  name                              = "rangrez-web-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_cache_policy" "product_list" {
  name        = "product-list-60s"
  min_ttl     = 0
  default_ttl = 60
  max_ttl     = 300

  parameters_in_cache_key_and_forwarded_to_origin {
    enable_accept_encoding_brotli = true
    enable_accept_encoding_gzip   = true

    cookies_config {
      cookie_behavior = "none"
    }

    headers_config {
      header_behavior = "none"
    }

    query_strings_config {
      query_string_behavior = "whitelist"
      query_strings {
        items = ["category", "page", "sort"]
      }
    }
  }
}

resource "aws_cloudfront_distribution" "web" {
  enabled             = true
  aliases             = ["www.rangrez.in"]
  default_root_object = "index.html"
  http_version        = "http2and3"
  price_class         = "PriceClass_200"

  origin {
    origin_id                = "s3-web"
    domain_name              = var.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.web.id
  }

  origin {
    origin_id   = "alb-api"
    domain_name = var.alb_dns_name

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  ordered_cache_behavior {
    path_pattern             = "/api/products*"
    target_origin_id         = "alb-api"
    viewer_protocol_policy   = "redirect-to-https"
    allowed_methods          = ["GET", "HEAD", "OPTIONS"]
    cached_methods           = ["GET", "HEAD"]
    cache_policy_id          = aws_cloudfront_cache_policy.product_list.id
    origin_request_policy_id = "b689b0a8-53d0-40ab-baf2-68738e2966ac"
  }

  ordered_cache_behavior {
    path_pattern             = "/api/*"
    target_origin_id         = "alb-api"
    viewer_protocol_policy   = "redirect-to-https"
    allowed_methods          = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods           = ["GET", "HEAD"]
    cache_policy_id          = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"
    origin_request_policy_id = "b689b0a8-53d0-40ab-baf2-68738e2966ac"
  }

  default_cache_behavior {
    target_origin_id       = "s3-web"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    cache_policy_id        = "658327ea-f89d-4fab-a63d-7e88639e58f6"
    compress               = true
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = var.acm_certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}
```

*The three fixed IDs are AWS managed policies: AllViewerExceptHostHeader (origin request), CachingDisabled and CachingOptimized.*

- **viewer_certificate:** the ACM certificate for www.rangrez.in. CloudFront uses ACM certificates only from us-east-1, whatever Region your app runs in.
- **price_class:** PriceClass_200 serves from most locations, including India, at lower cost than PriceClass_All. PriceClass_100 would serve Indian shoppers from edges outside India.
- **http_version:** http2and3 turns on HTTP/3, which helps shoppers on patchy mobile networks.

---

## 6. Deploys and Invalidations

Caching for a year is great until you ship a fix. The trick is to never overwrite a cached asset. Build tools like Vite put a content hash in each file name, so a new release produces new names, and only `index.html` must change in place.

![Deploy flow in two rows. First row: npm run build produces hashed file names. Assets are uploaded with a one year cache. index.html is uploaded with no-cache, highlighted in yellow. Second row: invalidate /index.html only, highlighted in yellow. Edges refetch that one small file. Shoppers get the new release, shown as the final outcome.](../images/aws-cloudfront/1796033892844-716327382.png)

*Hashed assets never need invalidating. Only the entry file does.*

```bash
#!/usr/bin/env bash
set -euo pipefail

npm run build

aws s3 sync dist/assets s3://rangrez-web/assets \
  --cache-control "public, max-age=31536000, immutable"

aws s3 cp dist/index.html s3://rangrez-web/index.html \
  --cache-control "no-cache"

aws cloudfront create-invalidation \
  --distribution-id E2QWRUHAPOMQZL \
  --paths "/index.html"
```

*deploy.sh: assets get a one year immutable cache, index.html is always revalidated, and one path is invalidated.*

```plaintext
{
    "Location": "https://cloudfront.amazonaws.com/2020-05-31/distribution/E2QWRUHAPOMQZL/invalidation/I3MZ2D7Q0XK8VJ5RTB1C9EYHW",
    "Invalidation": {
        "Id": "I3MZ2D7Q0XK8VJ5RTB1C9EYHW",
        "Status": "InProgress",
        "CreateTime": "2026-11-30T06:41:19.774000+00:00",
        "InvalidationBatch": {
            "Paths": {
                "Quantity": 1,
                "Items": [
                    "/index.html"
                ]
            },
            "CallerReference": "cli-1795934478-512843"
        }
    }
}
```

An invalidation usually finishes within a few minutes. The first 1,000 invalidation paths each month are free, and a wildcard like `/*` counts as one path. Still, invalidating `/*` on every deploy empties the cache and sends a burst of misses to your origin.

---

## 7. Aarav's Sale, Replayed

1. **Request a certificate** for www.rangrez.in in ACM in us-east-1 and validate it with DNS.
2. **Create the distribution** with Terraform: S3 origin with OAC, ALB origin, three behaviors.
3. **Lock the bucket:** turn on Block Public Access and apply the OAC bucket policy.
4. **Fix the build:** hashed asset names with one year Cache-Control, index.html with no-cache.
5. **Switch DNS:** a Route 53 alias A record for www.rangrez.in pointing at the distribution.
6. **Measure:** watch the cache hit rate in the CloudFront console and origin requests on the ALB.

At the New Year sale six weeks later, the cache hit rate held at about 92%. Pages loaded in under 2 seconds in Guwahati and Dubai, the API ran on 4 instances instead of 14, and the scraper got nothing but `403 Forbidden` from S3.

> 💡 **The bigger win**
> 
> Speed was what shoppers noticed, but the deeper change was that the origin stopped scaling with users. Ten times more shoppers now mostly means ten times more edge hits, not ten times more servers in Mumbai.

---

## 8. Common Myths

**✅ Pros**

- Reality: CloudFront speeds up dynamic APIs too, through nearby TLS and the AWS network.
- Reality: hashed file names make invalidations rare and almost free.
- Reality: with OAC, the bucket stays fully private and only the distribution can read it.
- Reality: AWS origins to CloudFront transfer is free, and there is an always free tier.

**❌ Cons**

- Myth: a CDN only helps static images and files.
- Myth: every deploy needs an invalidation of /*.
- Myth: S3 must be public for CloudFront to serve it.
- Myth: CloudFront always adds a big extra bill.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forwarding all headers and cookies | Cache hit rate falls close to zero | Key only on what changes the response |
| Caching the cart or login API | One shopper sees another shopper's data | Use CachingDisabled for personal paths |
| ACM certificate in ap-south-1 | Distribution cannot use the certificate | Request it in us-east-1 |
| Overwriting app.js in place | Users get old and new files mixed | Hash file names and cache them for a year |
| Leaving the bucket public | Users and scrapers bypass CloudFront | Use OAC and block public access |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does CloudFront serve a request? | Edge, regional edge cache, origin, and what a hit or miss means |
| What is a cache key and why does it matter? | Path plus chosen values, more values means lower hit ratio |
| How do you keep S3 private behind CloudFront? | OAC, bucket policy with AWS:SourceArn, Block Public Access |
| How do you ship updates without stale files? | Hashed names, long TTL for assets, short or no-cache for index.html |
| Why must the certificate be in us-east-1? | CloudFront is global and reads certificates from ACM in us-east-1 |

#### A weak answer and a strong one

> CloudFront is a CDN that caches files so the website is faster.

> CloudFront caches content at edge locations close to users and goes back to the origin only on a miss, through regional edge caches. I split paths with behaviors: static assets on S3 with CachingOptimized, the product list cached for 60 seconds keyed only on category and page, and the cart with CachingDisabled. S3 stays private with OAC. Deploys use hashed file names, so we only invalidate index.html. At Rangrez that took our hit rate to about 92% and cut API servers from 14 to 4.

The strong answer shows the request path, makes caching decisions per path, covers security and ends with measured results.

---

## 11. Try This Today

This fits inside CloudFront's always free tier of 1 TB of data transfer and 10 million requests a month.

- **Create a private bucket:** upload an index.html and one image, with Block Public Access on.
- **Create a distribution:** S3 origin with a new OAC, CachingOptimized policy, default root object index.html, then apply the bucket policy the console offers.
- **Test caching:** run `curl -sI` on the image twice and watch `x-cache` change from Miss to Hit.
- **Invalidate:** change index.html, run `aws cloudfront create-invalidation` on /index.html, and confirm the new page. Disable and delete the distribution when done.

---

## 12. Key Takeaways

- CloudFront serves content from edges near users and asks the origin only on a miss.
- Behaviors map paths to origins and cache policies; the first matching pattern wins.
- Keep the cache key small, because every extra header, cookie or query string lowers the hit ratio.
- Keep S3 private with OAC, and request the ACM certificate in us-east-1.
- Hash asset names and invalidate only index.html on deploys.
- Next up is **Global Accelerator**, which speeds up traffic that cannot be cached by routing users onto the AWS network through fixed anycast IP addresses.
