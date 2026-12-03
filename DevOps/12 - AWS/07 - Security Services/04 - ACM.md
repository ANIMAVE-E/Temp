# ACM

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-acm

Riya managed infrastructure for a direct to consumer ethnic wear brand in Chennai. The shop ran on four EC2 servers, each with nginx and a TLS certificate bought from a reseller for about ₹6,500 a year. Once a year someone generated a CSR, paid the invoice, downloaded a zip and copied the files to all four servers. That someone had left the company in March.

On the first evening of the Diwali sale, at 9:04 PM, the certificate expired. The reminder emails had gone to the old employee's mailbox. Chrome and Safari showed a full page warning, traffic dropped by about 70%, and the team spent two hours buying a new certificate, waiting for validation and copying it to four servers. The founder estimated ₹11 lakh in lost orders for one evening.

The next week Riya moved TLS off the servers and onto AWS Certificate Manager. The certificates now cost nothing, renew themselves and live in one place. This lesson walks through that move.

![Map of this topic. A black header node named ACM points to six parts. What ACM does: free certificates and auto renewal. Where certificates attach: ALB, CloudFront and API Gateway. DNS validation: one CNAME and it renews itself. Riya's sale saved: no more expiry nights. CLI and Terraform: request, validate and attach. Interview questions: what they really ask.](../images/aws-acm/1796023421407-666325856.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ACM Actually Is

> 💡 **In one line**
> 
> AWS Certificate Manager (ACM) is a regional service that issues, stores and automatically renews TLS certificates, and attaches them to AWS services such as load balancers and CloudFront so HTTPS works without you handling private keys.

A **TLS certificate** proves to a browser that it is talking to the real `shop.example.in` and carries the public key used to set up an encrypted connection. A certificate authority (CA) signs it. ACM is backed by Amazon's own public CA, so its certificates are trusted by every mainstream browser and phone.

Three facts make ACM different from buying a certificate elsewhere:

- **Free public certificates:** for use with integrated services like Elastic Load Balancing, CloudFront, API Gateway and App Runner. You pay for the resources that use them, not the certificate.
- **You never see the private key:** it stays inside AWS. That is safer, but it also means a free ACM certificate cannot be copied to nginx on an EC2 server.
- **Managed renewal:** ACM renews eligible certificates well before they expire and swaps them in place on every resource that uses them.

> **Note**
> 
> Since 2025 ACM can also issue **exportable** public certificates for a fee, which you can install on EC2 or on premises servers. The free certificates in this lesson stay inside AWS.

---

## 2. Where ACM Certificates Can Be Used

| Service | Region of the certificate | Notes |
|---|---|---|
| Application or Network Load Balancer | Same region as the load balancer | Add more certificates to one listener with SNI |
| CloudFront | Must be us-east-1 (N. Virginia) | True even if every other resource is in Mumbai |
| API Gateway edge optimized | us-east-1 | Uses CloudFront underneath |
| API Gateway regional | Same region as the API | Common choice for APIs in ap-south-1 |
| Elastic Beanstalk, App Runner, Amplify | Through their load balancer or managed setup | Mostly configured from those services |
| Nginx or Apache on EC2 | Not with free certificates | Use an exportable certificate, Let's Encrypt, or put an ALB in front |

The us-east-1 rule for CloudFront is the single most common ACM surprise. A certificate requested in Mumbai simply does not appear in the CloudFront certificate list.

---

## 3. Validation: Proving You Own the Domain

Before ACM issues a public certificate, you must prove control of every name on it. There are two methods.

|  | DNS validation | Email validation |
|---|---|---|
| How | Add one CNAME record per domain name | Click a link sent to admin, webmaster and similar addresses |
| Renewal | Automatic while the CNAME stays and the certificate is in use | Needs someone to click again |
| Works with Terraform | Yes, fully automated | No, a human must act |
| Best for | Almost everything | Only when you cannot touch DNS |

![Certificate issue flow in two rows. Top row from left to right: request-certificate with DNS validation, then ACM gives a CNAME name and value, then you add the CNAME in Route 53 or any DNS provider, highlighted yellow. Bottom row: ACM checks DNS and the status moves from PENDING to ISSUED, also yellow, then the certificate is attached to an ALB with HTTPS on 443, then auto renewal, shown black, continues while the CNAME stays.](../images/aws-acm/1796023422164-829918910.png)

*Add the CNAME once and leave it there forever. Renewals reuse the same record.*

---

## 4. Requesting a Certificate with the CLI

These commands use the AWS CLI v2. The certificate is for the ALB, so it is requested in `ap-south-1`.

```bash
aws acm request-certificate \
  --domain-name shop.example.in \
  --subject-alternative-names www.shop.example.in \
  --validation-method DNS \
  --key-algorithm RSA_2048 \
  --region ap-south-1
```

*RSA_2048 is the default. EC_prime256v1 gives smaller, faster ECDSA certificates if all your clients support them.*

```plaintext
{
    "CertificateArn": "arn:aws:acm:ap-south-1:123456789012:certificate/2b7e4c1a-6d3f-4b8e-9a52-0c1d7e3f9a84"
}
```

#### Get the CNAME records to add

```bash
CERT_ARN=arn:aws:acm:ap-south-1:123456789012:certificate/2b7e4c1a-6d3f-4b8e-9a52-0c1d7e3f9a84
aws acm describe-certificate --certificate-arn "$CERT_ARN" \
  --query 'Certificate.DomainValidationOptions[].ResourceRecord'
```

ACM returns one record per name; the random parts will differ for you:

```plaintext
[
    {
        "Name": "_4f9c1e7a2b3d5e6f7a8b9c0d1e2f3a4b.shop.example.in.",
        "Type": "CNAME",
        "Value": "_8d2e6f1a3b4c5d7e9f0a1b2c3d4e5f6a.xlfgrmvvlj.acm-validations.aws."
    },
    {
        "Name": "_a1b2c3d4e5f60718293a4b5c6d7e8f90.www.shop.example.in.",
        "Type": "CNAME",
        "Value": "_0f9e8d7c6b5a49382716f5e4d3c2b1a0.xlfgrmvvlj.acm-validations.aws."
    }
]
```

Add both CNAMEs in your DNS provider. If the zone is in Route 53, the console has a *Create records in Route 53* button that does it in one click. Then wait:

```bash
aws acm wait certificate-validated --certificate-arn "$CERT_ARN"
aws acm describe-certificate --certificate-arn "$CERT_ARN" --query Certificate.Status --output text
```

*The wait command polls until the status is ISSUED, usually within a few minutes once DNS has propagated.*

```plaintext
ISSUED
```

---

## 5. Attaching the Certificate and Terminating TLS at the Load Balancer

Riya's new design ends TLS at the load balancer and CloudFront. The app servers no longer hold any certificate.

![Architecture from top to bottom. The customer browser, a black node, connects over HTTPS on port 443 to two entry points, both yellow. CloudFront serves static.shop with a certificate in us-east-1, and its origin is an S3 bucket with images, CSS and JS. The Application Load Balancer serves shop with a certificate in ap-south-1, and forwards to EC2 app servers over HTTP 8080 in private subnets.](../images/aws-acm/1796023422822-981813612.png)

*One certificate per entry point, each in the region that service needs.*

```bash
aws elbv2 create-listener \
  --load-balancer-arn "$ALB_ARN" \
  --protocol HTTPS --port 443 \
  --certificates CertificateArn="$CERT_ARN" \
  --ssl-policy ELBSecurityPolicy-TLS13-1-2-2021-06 \
  --default-actions Type=forward,TargetGroupArn="$TG_ARN"

aws elbv2 create-listener \
  --load-balancer-arn "$ALB_ARN" \
  --protocol HTTP --port 80 \
  --default-actions 'Type=redirect,RedirectConfig={Protocol=HTTPS,Port=443,StatusCode=HTTP_301}'
```

*The first listener serves HTTPS with a TLS 1.3 and 1.2 policy. The second redirects every plain HTTP request to HTTPS.*

To check what the world now sees, use `openssl` from any Linux or Mac terminal:

```bash
echo | openssl s_client -connect shop.example.in:443 -servername shop.example.in 2>/dev/null \
  | openssl x509 -noout -subject -issuer
```

```plaintext
subject=CN=shop.example.in
issuer=C=US, O=Amazon, CN=Amazon RSA 2048 M03
```

The issuer line confirms the certificate is from Amazon. The exact intermediate name, M01 to M04, can vary between certificates.

---

## 6. The Same Setup in Terraform

Riya's team keeps everything in Terraform, so the certificate, the validation records and the wait are all code. This is the standard pattern:

```hcl
data "aws_route53_zone" "main" {
  name = "example.in"
}

resource "aws_acm_certificate" "shop" {
  domain_name               = "shop.example.in"
  subject_alternative_names = ["www.shop.example.in"]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "shop_validation" {
  for_each = {
    for dvo in aws_acm_certificate.shop.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  zone_id         = data.aws_route53_zone.main.zone_id
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = 300
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "shop" {
  certificate_arn         = aws_acm_certificate.shop.arn
  validation_record_fqdns = [for r in aws_route53_record.shop_validation : r.fqdn]
}
```

*create_before_destroy lets Terraform replace a certificate without first removing the one the listener is using.*

The listener then references `aws_acm_certificate_validation.shop.certificate_arn`, so Terraform waits for ISSUED before attaching. For the CloudFront certificate, the same resources use a second provider block with `region = "us-east-1"`.

---

## 7. Riya's Move, Step by Step

1. **Request** a certificate for `shop.example.in` and `www.shop.example.in` in ap-south-1 with DNS validation.
2. **Request** a second one for `static.shop.example.in` in us-east-1 for CloudFront.
3. **Add the CNAMEs** in Route 53 and wait for both to show ISSUED.
4. **Put an ALB in front** of the four servers with HTTPS on 443 and an HTTP to HTTPS redirect.
5. **Remove certificates and port 443** from nginx; the servers now listen on 8080 only from the ALB security group.
6. **Alert anyway:** an EventBridge rule on *ACM Certificate Approaching Expiration* posts to Slack, so a broken renewal is caught weeks early.

```json
{
  "source": ["aws.acm"],
  "detail-type": ["ACM Certificate Approaching Expiration"]
}
```

*EventBridge pattern for the expiry warning ACM sends every day from 45 days before expiry by default.*

> 💡 **What changed**
> 
> Before, renewal depended on one person remembering a date once a year. Now it depends on a CNAME record that never changes. The alert is a safety net for the rare case where renewal fails, for example if someone deletes the CNAME during a DNS clean up.

The next Diwali sale ran on the same certificate ACM had quietly renewed. Riya saved the ₹6,500 yearly fee too, though nobody in the post mortem cared about that number.

---

## 8. Common Myths

**✅ Pros**

- Reality: ACM public certificates for integrated services cost nothing extra.
- Reality: renewal is automatic only with DNS validation, an intact CNAME and the certificate in use.
- Reality: CloudFront needs its certificate in us-east-1, whatever your main region is.
- Reality: a wildcard covers one level only and not the bare domain itself.

**❌ Cons**

- Myth: trusted HTTPS on AWS means buying a certificate every year.
- Myth: every ACM certificate renews itself no matter what.
- Myth: a certificate in ap-south-1 works for any AWS service.
- Myth: *.example.in covers example.in and a.b.example.in.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Requesting the CloudFront certificate in Mumbai | It never appears in the CloudFront dropdown | Request it in us-east-1 |
| Choosing email validation | Renewal waits for someone to click a link | Use DNS validation |
| Deleting the validation CNAME after issue | Next renewal fails silently until the expiry alert | Keep the CNAME forever |
| Expecting to install a free ACM cert on nginx | There is no way to export its private key | Terminate TLS on an ALB or CloudFront |
| Importing a certificate and forgetting it | Imported certificates never renew by themselves | Track DaysToExpiry and replace before expiry |
| Wildcard only, no apex name | example.in shows a name mismatch warning | Add the apex as a subject alternative name |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does ACM renewal work? | Managed renewal for DNS validated certificates that are in use; email needs action; imported never renews |
| Why is my ACM cert not showing in CloudFront? | CloudFront only reads certificates from us-east-1 |
| Can you use an ACM certificate on EC2? | Not the free ones; use an ALB in front, an exportable certificate, or another CA |
| Where should TLS terminate? | At the ALB or CloudFront, with HTTPS to targets only if compliance needs end to end encryption |
| How would you catch an expiring certificate? | EventBridge expiry events, DaysToExpiry metric, AWS Config managed rule |

#### A weak answer and a strong one

> ACM gives free SSL certificates and renews them automatically.

> ACM issues public TLS certificates at no extra cost for integrated services like ALB, CloudFront and API Gateway, and keeps the private key inside AWS. With DNS validation and the CNAME left in place, it renews certificates that are in use and swaps them in on every listener. CloudFront needs the certificate in us-east-1. After a certificate expired during a sale at my last company, we moved TLS to an ALB with ACM and added an EventBridge rule on the expiry event as a backup.

The strong answer names the conditions for renewal, the us-east-1 rule and a real incident, which is exactly what interviewers probe for.

---

## 11. Try This Today

Requesting a public certificate is free. You only need a domain you control; a cheap one from any registrar works.

- **Request:** a certificate for `test.yourdomain.in` with DNS validation in ap-south-1.
- **Validate:** by adding the CNAME at your DNS provider, then run `aws acm wait certificate-validated`.
- **Inspect:** it with `describe-certificate` and note RenewalEligibility before and after you attach it.
- **Attach:** it to a free tier eligible setup if you have one, or simply look at it in the console.
- **Clean up:** with `aws acm delete-certificate` once it is no longer attached to anything.

---

## 12. Key Takeaways

- ACM issues and renews public TLS certificates for AWS services at no extra cost and keeps the private key inside AWS.
- Use DNS validation and never delete the CNAME, so renewal stays automatic.
- CloudFront and edge optimized API Gateway need certificates in us-east-1; ALBs need them in their own region.
- Terminate TLS on the ALB or CloudFront instead of copying certificates to servers.
- Keep an EventBridge expiry alert as a safety net, especially for imported certificates.
- Next up is **WAF**, which shows how AWS WAF sits in front of CloudFront and load balancers to block bad traffic such as SQL injection and bots before it reaches your app.
