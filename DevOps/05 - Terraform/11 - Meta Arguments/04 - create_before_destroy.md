# create_before_destroy

*Terraform › Meta Arguments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-create-before-destroy

Esha was a DevOps engineer at an insurance tech company in Gurugram. Its policy portal sat behind an Application Load Balancer in Mumbai, with an HTTPS listener using an ACM certificate for `policy.example.in`. About 30,000 customers logged in every day to download policies and file claims. One Tuesday the product team asked for a new domain, `claims.example.in`, on the same load balancer.

Esha added the name to `subject_alternative_names` and ran `terraform apply`. The plan said the certificate *must be replaced*, which looked harmless. Then the apply sat on `Still destroying...` for several minutes and failed with `ResourceInUseException`: AWS would not delete a certificate the listener was still using. Under pressure, a teammate removed the HTTPS listener from the console so the delete could go through. The portal was unreachable over HTTPS for 14 minutes, and the support team took 260 calls before lunch.

Nothing was wrong with the certificate or with AWS. Terraform was replacing the resource in its default order, destroy first, and that order cannot work for something in use. One lifecycle setting flips it.

![Map of this topic. At the top is create_before_destroy. Below it are six parts: what it changes, the replacement order. The unique name trap, use name_prefix. Default order, destroy then create. Dependencies, propagation and deposed objects. Turning it on, plan and apply output. And interview questions, what they really ask.](../images/terraform-create-before-destroy/1796032080174-269474522.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What create_before_destroy Actually Is

> 💡 **In one line**
> 
> `create_before_destroy` is a lifecycle setting that tells Terraform, when a resource must be replaced, to create the new object first, switch everything that depends on it, and only then destroy the old object.

It only matters for **replacement**. Some attribute changes cannot be made in place, like a certificate's domain names, an EC2 instance's AMI or a security group's name. The provider marks these as *forces replacement*, and Terraform then has to delete one object and create another. The question is which happens first.

- **Default:** destroy the old object, then create the new one. Safe when names must be unique, painful when something is using the old object.
- **With create_before_destroy:** create the new object, update dependents, then destroy the old one. No gap, but two objects exist for a short time.
- **Scope:** set per resource in its `lifecycle` block. It has no effect on in place updates.

---

## 2. The Default Order and Why It Hurts

Terraform destroys first by default because it is the safest general choice. Many cloud objects need unique names, and two objects with the same name cannot exist at once. But for anything that other resources are actively using, destroy first means either an error or an outage.

![The default replacement order, from top to bottom. In black, a change forces replacement, such as a new SAN on the certificate. Destroy the old object first, and the plan shows -/+. In yellow, AWS refuses or a gap opens, because the certificate is still in use by the listener. Create the new object, only after the delete. Dependents are updated last, so the listener gets the new ARN.](../images/terraform-create-before-destroy/1796032081371-767566881.png)

*Destroy first is fine for objects nobody uses. For live objects it either fails or opens a gap.*

In Esha's case AWS refused the delete, which was actually the lucky outcome. With other resources, like an EC2 instance behind a load balancer, AWS happily deletes the old object and users see errors until the new one is ready.

Here is the error Esha saw, trimmed. The ARNs are illustrative:

```plaintext
aws_acm_certificate.portal: Still destroying... [id=arn:aws:acm:ap-south-1:111122223333:certificate/5c1f0e2a-...], 4m50s elapsed

Error: deleting ACM Certificate (arn:aws:acm:ap-south-1:111122223333:certificate/5c1f0e2a-...): operation error ACM: DeleteCertificate, https response error StatusCode: 400, ResourceInUseException: Certificate arn:aws:acm:ap-south-1:111122223333:certificate/5c1f0e2a-... in use by arn:aws:elasticloadbalancing:ap-south-1:111122223333:loadbalancer/app/policy-portal/8e4b2c1d9f0a7b36
```

---

## 3. Turning It On

This is the certificate setup Esha uses now. The listener reads the ARN from the validation resource, so it only switches once the new certificate is validated.

```hcl
resource "aws_acm_certificate" "portal" {
  domain_name               = "policy.example.in"
  subject_alternative_names = ["claims.example.in"]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "portal_validation" {
  for_each = {
    for o in aws_acm_certificate.portal.domain_validation_options : o.domain_name => o
  }

  zone_id         = var.zone_id
  name            = each.value.resource_record_name
  type            = each.value.resource_record_type
  records         = [each.value.resource_record_value]
  ttl             = 300
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "portal" {
  certificate_arn         = aws_acm_certificate.portal.arn
  validation_record_fqdns = [for r in aws_route53_record.portal_validation : r.fqdn]
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.portal.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = aws_acm_certificate_validation.portal.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.portal.arn
  }
}
```

*The AWS provider documentation itself recommends create_before_destroy for certificates attached to listeners.*

`allow_overwrite` matters here. The new certificate's validation records can share names with the old ones, and this lets Terraform take them over instead of failing. Now the plan uses a different symbol. Trimmed plan output on Terraform 1.x with AWS provider 6.x:

```plaintext
Resource actions are indicated with the following symbols:
  ~ update in-place
+/- create replacement and then destroy

  # aws_acm_certificate.portal must be replaced
+/- resource "aws_acm_certificate" "portal" {
      ~ arn                       = "arn:aws:acm:ap-south-1:111122223333:certificate/5c1f0e2a-..." -> (known after apply)
      ~ subject_alternative_names = [ # forces replacement
          + "claims.example.in",
            # (1 unchanged element hidden)
        ]
        # (8 unchanged attributes hidden)
    }

  # aws_lb_listener.https will be updated in-place
  ~ resource "aws_lb_listener" "https" {
      ~ certificate_arn = "arn:aws:acm:ap-south-1:111122223333:certificate/5c1f0e2a-..." -> (known after apply)
        # (6 unchanged attributes hidden)
    }
```

`+/-` means create first; `-/+` means destroy first. Reading that one symbol tells you the order before anything happens. The apply log then shows the old certificate leaving last, as a *deposed object*. The validation resource is replaced too, because its `certificate_arn` changed, and only the new domain needs a new DNS record:

```plaintext
aws_acm_certificate.portal: Creating...
aws_acm_certificate.portal: Creation complete after 3s [id=arn:aws:acm:ap-south-1:111122223333:certificate/9d7a41c6-...]
aws_route53_record.portal_validation["claims.example.in"]: Creating...
aws_route53_record.portal_validation["claims.example.in"]: Creation complete after 31s [id=Z0812345ABCDEFGHIJ_ _9f3c1a7e2b.claims.example.in._CNAME]
aws_acm_certificate_validation.portal: Creating...
aws_acm_certificate_validation.portal: Creation complete after 38s [id=2026-11-24 06:41:12.53 +0000 UTC]
aws_lb_listener.https: Modifying... [id=arn:aws:elasticloadbalancing:ap-south-1:111122223333:listener/app/policy-portal/8e4b2c1d9f0a7b36/3a6f0c9e2d1b5a47]
aws_lb_listener.https: Modifications complete after 1s
aws_acm_certificate.portal (deposed object 6b0e93d4): Destroying... [id=arn:aws:acm:ap-south-1:111122223333:certificate/5c1f0e2a-...]
aws_acm_certificate.portal: Destruction complete after 2s
aws_acm_certificate_validation.portal (deposed object 2c8f5e17): Destroying... [id=2025-03-11 09:12:40.18 +0000 UTC]
aws_acm_certificate_validation.portal: Destruction complete after 0s

Apply complete! Resources: 3 added, 1 changed, 2 destroyed.
```

![The create_before_destroy order in two rows. First row, left to right: create the new certificate while the old one is still serving, shown in yellow. Validate it with Route 53 DNS records. Update the listener to the new ARN. Second row: the old certificate is deposed and kept in state. Destroy the old certificate, since nothing uses it. The result, shown in black: no gap, HTTPS kept going.](../images/terraform-create-before-destroy/1796032082199-759199888.png)

*Create, switch, then destroy. The old object waits as a deposed object until nothing needs it.*

---

## 4. The Unique Name Trap

Create first means two objects exist at the same moment. If the name is fixed and must be unique, the create fails because the old object still holds that name. Security groups are the classic case:

```plaintext
Error: creating Security Group (portal-web): operation error EC2: CreateSecurityGroup, https response error StatusCode: 400, api error InvalidGroup.Duplicate: The security group 'portal-web' already exists for VPC 'vpc-0a1b2c3d4e5f67890'
```

The fix is to let AWS generate unique names from a prefix:

```hcl
resource "aws_security_group" "web" {
  name_prefix = "portal-web-"
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_launch_template" "web" {
  name_prefix   = "portal-web-"
  image_id      = var.ami_id
  instance_type = "t3.small"

  vpc_security_group_ids = [aws_security_group.web.id]

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_lb_target_group" "portal" {
  name_prefix = "portl-"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }
}
```

*name_prefix on all three. Target group prefixes may be at most 6 characters, hence portl-.*

| Resource | Unique name field | Use with create_before_destroy |
|---|---|---|
| aws_security_group | name | name_prefix |
| aws_launch_template | name | name_prefix |
| aws_lb_target_group | name (32 chars) | name_prefix (up to 6 chars) |
| aws_s3_bucket | bucket, globally unique | bucket_prefix, or avoid replacing buckets |
| aws_db_instance | identifier | identifier_prefix, though databases need a real migration plan |
| aws_acm_certificate | No name field | Works as is |

---

## 5. Dependencies and Deposed Objects

create_before_destroy spreads. If resource A has it and A depends on resource B, Terraform also treats B as create_before_destroy and stores that in state. Otherwise the graph would need B destroyed before A's new copy exists, which is a cycle. Setting `create_before_destroy = false` on B does not undo this; the plan still shows `+/-` for B.

Esha met this when the launch template had the setting and the security group did not. Replacing the group showed `+/-`, which is exactly what you want: the new group exists before the template switches to it, and the old group is deleted only once nothing references it.

A **deposed object** is the old copy after its replacement exists. If its destroy fails, perhaps because something outside Terraform still uses it, the apply reports an error and the deposed object stays in state. The next plan picks it up on its own:

```plaintext
  # aws_acm_certificate.portal (deposed object 6b0e93d4) will be destroyed
  # (left over from a partially-failed replacement of this instance)
  - resource "aws_acm_certificate" "portal" {
      - arn         = "arn:aws:acm:ap-south-1:111122223333:certificate/5c1f0e2a-..." -> null
        # (9 unchanged attributes hidden)
    }
```

> **Note**
> 
> Destroy time provisioners do not run for the old object when create_before_destroy is set. If your cleanup depends on one, move that cleanup somewhere else.

---

## 6. When to Use It and When Not To

| Situation | create_before_destroy? | Why |
|---|---|---|
| Certificate attached to a listener or CloudFront | Yes | AWS will not delete a certificate in use |
| Launch template or security group used by live instances | Yes, with name_prefix | Dependents switch before the old one goes |
| Instance behind a load balancer | Yes, plus health checks | New instance can join before the old one leaves |
| Resource with a fixed unique name you cannot change | No | The create fails with a duplicate name |
| Stateful data like a database or bucket | Not as a migration tool | A new empty copy does not move your data |
| Account wide limits close to the max | Check first | Two copies briefly count against the quota |

> 💡 **The question to ask**
> 
> Before adding the setting, ask: can two of these exist at the same time, and can dependents switch from one to the other? If both answers are yes, create first. If the name must stay fixed, or the object holds data, you need a different plan, not a lifecycle flag.

---

## 7. Esha's Change, Done Properly

A week later, the team needed a third domain, `renewals.example.in`. This time Esha prepared it like a release.

1. **Add the setting** to the certificate in a separate pull request with no other change.
2. **Add the new SAN** and run a plan. Check for `+/-` on the certificate and an in place update on the listener.
3. **Make sure the listener reads the validated ARN** from `aws_acm_certificate_validation`, not the raw certificate.
4. **Apply in a quiet window** and watch the log: create, validate, modify listener, destroy deposed object.
5. **Verify from outside** with `curl -vI https://renewals.example.in` and check the certificate's subject alternative names.
6. **Keep the setting** in the module so every future certificate change follows the same order.

The apply took under two minutes. Not one HTTPS request failed, and the support team never heard about it.

---

## 8. Common Myths

**✅ Pros**

- Reality: it only changes the order of replacement, not whether replacement happens.
- Reality: it spreads to resources it depends on, and you cannot turn that off.
- Reality: fixed unique names make the create fail, so use name prefixes.
- Reality: for databases it creates an empty copy; data does not move.

**❌ Cons**

- Myth: create_before_destroy turns replacements into in place updates.
- Myth: it only ever affects the one resource where you set it.
- Myth: it works for every resource exactly as written.
- Myth: it gives you a zero downtime database migration.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving certificates on the default order | ResourceInUseException or an outage | Set create_before_destroy on certificates in use |
| Fixed name with create_before_destroy | InvalidGroup.Duplicate and similar errors | Use name_prefix or bucket_prefix |
| Listener reading aws_acm_certificate.arn directly | Listener switches before validation finishes | Read the ARN from aws_acm_certificate_validation |
| Ignoring -/+ versus +/- in the plan | Surprise downtime | Check the symbol on every replacement |
| Panic deleting things in the console | Turns an error into an outage | Fix the order in code and reapply |

---

## 10. Interview Questions on This Topic

This setting comes up whenever an interviewer asks about zero downtime changes with Terraform.

| Question | What a strong answer includes |
|---|---|
| What is Terraform's default replacement order? | Destroy first, then create, shown as -/+ |
| When do you use create_before_destroy? | Objects in use, like certificates, launch templates and security groups |
| What breaks with it? | Fixed unique names; fix with name_prefix |
| What is a deposed object? | The old copy after its replacement exists, destroyed last or on the next apply |
| Does it affect other resources? | It propagates to dependencies to avoid a cycle |

#### A weak answer and a strong one

> create_before_destroy creates the new resource before destroying the old one, so there is no downtime.

> By default Terraform replaces with destroy then create, shown as -/+. create_before_destroy flips it to +/-, so dependents like a listener switch to the new object before the old one becomes deposed and is destroyed. I use it on certificates, launch templates and security groups, always with name_prefix where names must be unique. It propagates to dependencies, and it does not migrate data, so databases need a different plan.

The strong answer explains the symbols, the deposed object, the name trap and the limits, not just the happy path.

---

## 11. Try This Today

See both orders side by side with only the built in `terraform_data` resource. No cloud account, no cost.

```hcl
variable "release" {
  type    = string
  default = "v1"
}

resource "terraform_data" "default_order" {
  triggers_replace = var.release
}

resource "terraform_data" "create_first" {
  triggers_replace = var.release

  lifecycle {
    create_before_destroy = true
  }
}
```

*Save as main.tf in an empty folder.*

- **Step 1:** run `terraform init` and `terraform apply -auto-approve`.
- **Step 2:** run `terraform plan -var release=v2` and find `-/+` on one resource and `+/-` on the other.
- **Step 3:** run `terraform apply -auto-approve -var release=v2 -parallelism=1` and spot the *deposed object* line in the log.
- **Step 4:** clean up with `terraform destroy -auto-approve -var release=v2`.

---

## 12. Key Takeaways

- Terraform replaces resources by destroying first unless told otherwise; the plan shows -/+.
- create_before_destroy creates the new object, switches dependents and then destroys the old one; the plan shows +/-.
- Fixed unique names break it, so use name_prefix, bucket_prefix or identifier_prefix.
- The setting propagates to dependencies, and the old copy waits as a deposed object until it is destroyed.
- It changes order, not data, so stateful resources still need a real migration plan.
- Next up is **prevent_destroy**, which makes Terraform refuse any plan that would delete a resource you cannot afford to lose.
