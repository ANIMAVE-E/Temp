# Host a React App on S3 + CloudFront

*AWS › Real-World Scenarios*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-host-a-react-app-on-s3-cloudfront

Yuvan was the only DevOps engineer at a direct to consumer ethnic wear brand in Jaipur. The storefront was a React app built with Vite, and it was served by nginx from a single t3.medium EC2 instance. The same instance also ran the Node.js orders API. It cost about ₹3,400 a month and had never caused trouble.

Then came the Navratri sale. The brand's Instagram post went out at 8 PM and about 30,000 people opened the site in the first 10 minutes. Every visitor pulled 2.1 MB of JavaScript, CSS and images from that one machine in Mumbai. CPU hit 100%, the home page took 9 seconds to load, and at 8:14 PM the instance stopped answering health checks. The site was down for 25 minutes. The founders estimated about ₹4 lakh in lost orders.

Yuvan had 5 weeks before the Diwali sale. The fix was not a bigger server. A React build is just static files, and static files belong on a storage service with a global cache in front of it: **Amazon S3 and Amazon CloudFront**.

![Map of this topic. A black header node, React on S3 plus CloudFront, points to six parts in a dashed box. How a request flows: edge cache and private bucket. Routing and caching: deep links and cache headers. Build the app: npm ci and vite build. Yuvan's Diwali sale: no crash this time. Bucket and distribution: Terraform, OAC and ACM. And interview questions: what they really ask.](../images/aws-host-a-react-app-on-s3-cloudfront/1796034460023-213194800.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What This Setup Is

> 💡 **In one line**
> 
> You build the React app into static files, store them in a private S3 bucket, and put a CloudFront distribution in front that serves them over HTTPS from edge locations near your users, with Origin Access Control so only CloudFront can read the bucket.

A React single page app has no server side code once it is built. `npm run build` produces one `index.html` and a folder of JavaScript and CSS files. The browser downloads them and runs the app; the app then calls your API for data. So hosting the frontend is really a file delivery problem, and that is exactly what S3 and CloudFront are good at.

| Option | HTTPS on your domain | Global cache | Ops work | Fit |
|---|---|---|---|---|
| nginx on one EC2 instance | Yes, you manage certificates | No | Patching, scaling, uptime | Small internal tools |
| S3 static website endpoint alone | No, HTTP only | No | Low, but the bucket must be public | Quick demos |
| S3 + CloudFront with OAC | Yes, free ACM certificate | Yes, edge locations worldwide | Very low | Production SPAs |
| AWS Amplify Hosting | Yes | Yes, uses CloudFront | Lowest, more opinionated | Teams wanting a managed workflow |

This lesson builds the third row by hand, because it is what most companies run and what interviewers expect you to explain.

---

## 2. How a Request Flows

![Request flow from top to bottom. A browser in Pune opens shop.example.in. The request reaches a CloudFront edge location in Mumbai, highlighted in yellow, which checks its cache. On a cache hit, the file is served from the edge in a few milliseconds, shown as the black box. On a cache miss, CloudFront sends a signed request using Origin Access Control with SigV4, which reaches the S3 bucket. The bucket is private with Block Public Access turned on.](../images/aws-host-a-react-app-on-s3-cloudfront/1796034460640-718981045.png)

*Most requests never reach S3. The bucket stays private and only answers CloudFront.*

- **Edge location:** one of CloudFront's points of presence. India has several, including Mumbai, Chennai, Delhi, Bengaluru and Hyderabad, so Indian users get files from nearby.
- **Origin:** where CloudFront fetches a file on a cache miss. Here it is the S3 bucket's regional endpoint, not the website endpoint.
- **Origin Access Control (OAC):** CloudFront signs each request to S3 with SigV4. A bucket policy allows only that one distribution. OAC replaced the older Origin Access Identity and is what AWS recommends today.
- **ACM certificate:** a free public TLS certificate from AWS Certificate Manager. For CloudFront it must be requested in the `us-east-1` Region, whatever Region your bucket is in.

---

## 3. Build the App

```bash
npm ci
npm run build
ls dist dist/assets
```

*`npm ci` installs exactly what the lock file says. The Vite build writes everything to `dist/`.*

```plaintext
vite v7.1.7 building for production...
✓ 412 modules transformed.
dist/index.html                   0.62 kB │ gzip:  0.38 kB
dist/assets/index-BxT3k9aQ.css   18.40 kB │ gzip:  4.21 kB
dist/assets/index-D8fK2mPq.js   246.73 kB │ gzip: 79.12 kB
✓ built in 3.84s
dist:
assets  favicon.svg  index.html  robots.txt

dist/assets:
index-BxT3k9aQ.css  index-D8fK2mPq.js
```

*Output on a Mac with Node 22. Your Vite version, sizes and hashes will differ.*

Look at the file names. `index-D8fK2mPq.js` has a content hash in it. If the code changes, the name changes. That one fact drives the whole caching strategy later: hashed files can be cached for a year, but `index.html`, which points to them, must always be fresh.

> **Note**
> 
> Anything in a React build is public. Never put API secrets in VITE_ environment variables; they are baked into the JavaScript that every visitor downloads.

---

## 4. The Bucket, OAC and Distribution in Terraform

Yuvan wrote the infrastructure in Terraform so the setup could be reviewed and rebuilt. The ACM certificate for `shop.example.in` was already issued in `us-east-1` and is passed in as a variable.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

variable "certificate_arn" {
  type        = string
  description = "ACM certificate in us-east-1 for shop.example.in"
}

resource "aws_s3_bucket" "site" {
  bucket = "shop-web-prod"
}

resource "aws_s3_bucket_public_access_block" "site" {
  bucket                  = aws_s3_bucket.site.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_cloudfront_origin_access_control" "site" {
  name                              = "shop-web-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "site" {
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"
  aliases             = ["shop.example.in"]
  price_class         = "PriceClass_200"

  origin {
    domain_name              = aws_s3_bucket.site.bucket_regional_domain_name
    origin_id                = "s3-site"
    origin_access_control_id = aws_cloudfront_origin_access_control.site.id
  }

  default_cache_behavior {
    target_origin_id       = "s3-site"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  }

  custom_error_response {
    error_code            = 403
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 10
  }

  custom_error_response {
    error_code            = 404
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 10
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = var.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}

data "aws_iam_policy_document" "site" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.site.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.site.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "site" {
  bucket = aws_s3_bucket.site.id
  policy = data.aws_iam_policy_document.site.json
}

output "distribution_domain" {
  value = aws_cloudfront_distribution.site.domain_name
}
```

*`main.tf`*

- **bucket_regional_domain_name:** the S3 REST endpoint. OAC works with this, not with the static website endpoint.
- **cache_policy_id:** the AWS managed *CachingOptimized* policy. It respects the Cache-Control headers you set on each file and enables gzip and Brotli.
- **price_class PriceClass_200:** includes edge locations in India. PriceClass_100 covers only North America, Europe and Israel, so Indian users would be served from farther away.
- **The bucket policy:** allows `s3:GetObject` only to the CloudFront service and only when the request comes from this distribution's ARN.

Finally, a Route 53 alias record points `shop.example.in` at the distribution's `d1a2b3c4d5e6f7.cloudfront.net` domain. First deployment of a new distribution usually takes a few minutes.

---

## 5. Making Deep Links Work

Yuvan's first test passed on the home page and failed on everything else. Opening `https://shop.example.in/orders/1042` directly showed an XML page saying `AccessDenied`.

Here is why. `/orders/1042` is a route inside React Router; there is no such file in S3. And because the bucket policy does not grant `s3:ListBucket`, S3 answers a missing key with 403, not 404. The two `custom_error_response` blocks fix this: on 403 or 404, CloudFront returns `/index.html` with status 200, React loads, and the router shows the right page.

This approach has one side effect: a truly missing file, like a mistyped image path, also returns the app with 200. Teams that care about that use a small CloudFront Function on viewer request that rewrites paths without a file extension to `/index.html`, and leave real 404s alone.

---

## 6. Deploying With the Right Cache Headers

The upload order and headers matter more than anything else in this lesson.

```bash
aws s3 sync dist/assets s3://shop-web-prod/assets \
  --cache-control "public,max-age=31536000,immutable"

aws s3 sync dist s3://shop-web-prod \
  --exclude "assets/*" --exclude "index.html" \
  --cache-control "public,max-age=3600"

aws s3 cp dist/index.html s3://shop-web-prod/index.html \
  --cache-control "no-cache"

aws cloudfront create-invalidation --distribution-id E2QWRUHAPOMQZL --paths "/index.html"
```

*Hashed assets first with a one year cache, other files with one hour, `index.html` last with no-cache, then invalidate only `index.html`.*

```plaintext
upload: dist/assets/index-BxT3k9aQ.css to s3://shop-web-prod/assets/index-BxT3k9aQ.css
upload: dist/assets/index-D8fK2mPq.js to s3://shop-web-prod/assets/index-D8fK2mPq.js
upload: dist/favicon.svg to s3://shop-web-prod/favicon.svg
upload: dist/robots.txt to s3://shop-web-prod/robots.txt
upload: dist/index.html to s3://shop-web-prod/index.html
{
    "Location": "https://cloudfront.amazonaws.com/2020-05-31/distribution/E2QWRUHAPOMQZL/invalidation/I2J0I21PCUYOIK",
    "Invalidation": {
        "Id": "I2J0I21PCUYOIK",
        "Status": "InProgress",
        "CreateTime": "2026-11-02T09:14:07.512000+00:00",
        "InvalidationBatch": {
            "Paths": {
                "Quantity": 1,
                "Items": [
                    "/index.html"
                ]
            },
            "CallerReference": "cli-1793610847-412311"
        }
    }
}
```

*First deploy output. IDs and times will differ.*

Why this order? If `index.html` went up first, a visitor could load it and ask for a new JavaScript file that is not uploaded yet. Assets first, pointer last. And no `--delete` on assets: a visitor with the old page open still needs the old files, so Yuvan removed stale assets later with an S3 lifecycle rule.

Yuvan then put the same steps into GitHub Actions. The workflow assumes an IAM role through OIDC, so no AWS access keys are stored in GitHub.

![Deploy pipeline in two rows. Top row: git push to main starts the workflow, then build with npm ci and vite build, then assume an IAM role through OIDC with no stored keys, highlighted in yellow. Bottom row: sync assets first, hashed and cached for 1 year, then upload index.html last with no-cache, highlighted in yellow, and finally invalidate /index.html so users get the new build, shown as the black box.](../images/aws-host-a-react-app-on-s3-cloudfront/1796034461460-812556549.png)

*Every push to main ships the site in about two minutes, in the safe order.*

```yaml
name: deploy-web

on:
  push:
    branches: [main]

permissions:
  id-token: write
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run build
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/github-deploy-shop-web
          aws-region: ap-south-1
      - name: Upload hashed assets
        run: aws s3 sync dist/assets s3://shop-web-prod/assets --cache-control "public,max-age=31536000,immutable"
      - name: Upload other files
        run: aws s3 sync dist s3://shop-web-prod --exclude "assets/*" --exclude "index.html" --cache-control "public,max-age=3600"
      - name: Upload index.html
        run: aws s3 cp dist/index.html s3://shop-web-prod/index.html --cache-control "no-cache"
      - name: Invalidate index.html
        run: aws cloudfront create-invalidation --distribution-id E2QWRUHAPOMQZL --paths "/index.html"
```

*`.github/workflows/deploy-web.yml`*

---

## 7. Yuvan's Diwali Sale, Done Properly

1. **Week 1:** request the ACM certificate in us-east-1 and validate it with a DNS record.
2. **Week 2:** apply the Terraform, upload a build and test on the CloudFront domain, including deep links.
3. **Week 3:** set up the GitHub Actions role with OIDC and run ten real deploys.
4. **Week 4:** switch the Route 53 record for shop.example.in to the distribution, keeping nginx running for a week as fallback.
5. **Sale day:** watch the CloudFront cache hit rate and 5xx error rate in the console.

```bash
curl -sI https://shop.example.in/assets/index-D8fK2mPq.js | grep -iE '^(HTTP|cache-control|x-cache)'
```

```plaintext
HTTP/2 200
cache-control: public,max-age=31536000,immutable
x-cache: Hit from cloudfront
```

*A hashed asset served straight from the edge. The first request to an edge would show Miss from cloudfront.*

At the Diwali sale, about 52,000 people arrived in the first 15 minutes. The cache hit rate stayed above 97%, the home page loaded in about 1.3 seconds on 4G, and nothing went down. The EC2 instance now served only the orders API, and its CPU peaked at 41%. The frontend hosting bill for November was under ₹1,000, most of it data transfer.

> 💡 **What changed**
> 
> The JavaScript did not get smaller. It simply stopped coming from one machine in Mumbai. CloudFront edges near each user served the files, S3 stayed private behind OAC, and the one server left could spend all its CPU on orders.

---

## 8. Common Myths

**✅ Pros**

- Reality: with OAC the bucket stays fully private and only CloudFront can read it.
- Reality: hashed assets can be cached for a year because a new build gets new file names.
- Reality: deep links work once 403 and 404 return index.html, or a CloudFront Function rewrites routes.
- Reality: a small SPA often costs only a few hundred rupees a month on CloudFront.

**❌ Cons**

- Myth: hosting on S3 means making the bucket public.
- Myth: long cache times mean users get stuck on old code.
- Myth: React Router cannot work on static hosting.
- Myth: a CDN is only worth it for huge sites.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Requesting the ACM certificate in ap-south-1 | CloudFront cannot see it | Request it in us-east-1 |
| Using the S3 website endpoint as origin with OAC | Requests fail or the bucket must be public | Use the bucket's regional REST endpoint |
| Caching index.html for a day | Users load old pages after a deploy | Send no-cache on index.html and invalidate it |
| Uploading index.html before assets, or deleting old assets | Blank pages for some users mid deploy | Assets first, index.html last, clean up later |
| Same distribution serves the API with SPA error pages | API 404s come back as HTML with 200 | Keep the API on its own domain or behaviour |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you host a React app on AWS? | Private S3, CloudFront with OAC, ACM in us-east-1, Route 53 alias |
| Why does a deep link return AccessDenied? | No such key, no ListBucket so 403, map 403 and 404 to index.html |
| How do you avoid stale code after deploys? | Hashed assets cached long, index.html no-cache, invalidate index.html |
| OAC vs OAI? | OAC is newer, uses SigV4, supports SSE-KMS and all Regions; OAI is legacy |
| How would you automate deploys? | CI build, OIDC role, ordered upload, invalidation |

#### A weak answer and a strong one

> I upload the build folder to S3, turn on static website hosting and make the bucket public.

> I keep the bucket private and put CloudFront in front with Origin Access Control, so a bucket policy lets only that distribution read objects. The certificate comes from ACM in us-east-1. Hashed assets get a one year immutable cache and index.html gets no-cache, uploaded last, with an invalidation on just that path. 403 and 404 map to index.html for client side routes. When we moved a storefront to this before a Diwali sale, it handled 52,000 users in 15 minutes with a 97% cache hit rate.

---

## 11. Try This Today

This fits in the AWS Free Tier. CloudFront's always free allowance includes 1 TB of data transfer out and 10 million requests a month.

- **Make an app:** `npm create vite@latest my-shop -- --template react`, then `npm install` and `npm run build`.
- **Make a private bucket:** create an S3 bucket with Block Public Access left on.
- **Create a distribution:** in the CloudFront console choose the bucket as origin and let the console create an OAC and update the bucket policy for you. Set the default root object to index.html.
- **Deploy:** run the three upload commands from section 6, then open the `cloudfront.net` URL.
- **Break and fix:** add a second route with React Router, open it directly, see the 403, then add the two custom error responses and try again.

---

## 12. Key Takeaways

- A built React app is static files: S3 stores them, CloudFront serves them from edges near users.
- Keep the bucket private and let only the distribution in with Origin Access Control.
- CloudFront certificates come from ACM in us-east-1, and PriceClass_200 or higher includes India.
- Cache hashed assets for a year, send no-cache on index.html, upload it last and invalidate only it.
- Map 403 and 404 to index.html, or use a CloudFront Function, so deep links work.
- Next up is **Secure a REST API**, which protects the backend your React app calls with authentication, throttling and a web application firewall.
