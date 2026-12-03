# Data Sources

*Terraform › Terraform Core Concepts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-data-sources

Charvi was the only platform engineer at an edtech startup in Pune with about 2 lakh students. The Terraform code had grown over two years, and almost every file had IDs pasted straight in: an Ubuntu AMI ID copied from the AWS console, a VPC ID, three subnet IDs and the AWS account number. It worked, so nobody touched it.

Then the company signed a university in Singapore and needed the same stack in `ap-southeast-1`. Charvi copied the folder, changed the region and ran `terraform plan`. It failed with `InvalidAMIID.NotFound`, because AMI IDs are different in every region. After fixing that, the VPC and subnet IDs failed too. Charvi spent most of a Saturday, about 6 hours, hunting IDs in the console and pasting them into 14 files. The next month Canonical published a patched image and everything was out of date again. That was the week Charvi learned about data sources.

![Map of this topic. At the top is a black header node, Data Sources, pointing to six parts. The core idea, read and never create. Real lookups, aws_ami, aws_vpc and aws_subnets. Resource vs data, who owns the object. Sharing across teams, remote state and SSM. When they are read, during plan or apply. And interview questions, what they really ask.](../images/terraform-data-sources/1796029811858-56391422.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Data Source Is

> 💡 **In one line**
> 
> A data source is a `data` block that asks a provider to look up information that already exists, such as the latest Ubuntu AMI or an existing VPC, so your configuration can use it without creating, changing or owning that object.

A **resource** block says "make this exist". A **data** block says "tell me about this". Terraform reads the answer through the provider's API and gives you attributes you can reference anywhere, exactly like resource attributes.

The address has an extra prefix. A resource is `aws_instance.api`, while a data source is `data.aws_ami.ubuntu`. Whenever you see `data.` at the start of a reference, you know the value was looked up, not built.

> Hard coded IDs describe the world as it was on the day you copied them. Data sources describe the world as it is when you run plan.

---

## 2. Resource vs Data Source

The difference is ownership. Terraform manages the full life of a resource. A data source is read only, and Terraform never deletes what it only reads.

|  | resource block | data block |
|---|---|---|
| Purpose | Create, update and delete an object | Read an object that already exists |
| Address | aws_vpc.main | data.aws_vpc.main |
| API calls | Create, Modify, Delete | Describe, Get, List |
| On terraform destroy | The object is deleted | Nothing happens to the object |
| If nothing matches | Terraform creates it | Plan fails with an error |
| Typical examples | aws_instance, aws_s3_bucket | aws_ami, aws_vpc, aws_caller_identity |

This makes data sources the natural bridge between teams. The network team owns the VPC in its own Terraform project. The application team reads it with a data block and cannot break it by accident.

---

## 3. Anatomy of a Data Block

This is the block that replaced Charvi's pasted AMI IDs. It finds the newest official Ubuntu 24.04 image in whatever region the provider points at.

```hcl
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "api" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.small"
}
```

*The data source finds the image, and the resource uses its ID.*

- **data "aws_ami" "ubuntu":** the type comes from the provider, and the local name is yours, just like a resource.
- **owners:** 099720109477 is Canonical's AWS account. Without an owner filter, anyone could publish an image with a matching name.
- **filter:** these map directly to the filters of the EC2 DescribeImages API. The `*` matches the build date in the image name.
- **most_recent:** if several images match, pick the newest. Without it, more than one match is an error.

![How a data source is read, from top to bottom. A data block in main.tf, data aws_ami ubuntu. Terraform Core, highlighted in yellow, runs the read during plan. The AWS provider calls DescribeImages, which is read only. The result is kept in the state file under data.aws_ami. Finally, in black, the resource uses it with ami equals data.aws_ami.ubuntu.id.](../images/terraform-data-sources/1796029812793-968835945.png)

*A data source is a read through the provider. The answer is stored in state so resources can reference it.*

When you run a plan, Terraform prints each read before it shows any changes. The output below is from a plan in `ap-south-1`; your IDs will differ.

```plaintext
data.aws_ami.ubuntu: Reading...
data.aws_ami.ubuntu: Read complete after 1s [id=ami-0e35ddab05955cf57]

Terraform used the selected providers to generate the following execution plan.
Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # aws_instance.api will be created
  + resource "aws_instance" "api" {
      + ami           = "ami-0e35ddab05955cf57"
      + instance_type = "t3.small"
      ...
    }

Plan: 1 to add, 0 to change, 0 to destroy.
```

---

## 4. Looking Up an Existing Network

Charvi's VPC and subnets were created by a separate network project. Instead of copying IDs, the app code now finds them by tags.

```hcl
data "aws_vpc" "main" {
  tags = {
    Name = "prod-vpc"
  }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }

  tags = {
    Tier = "private"
  }
}

resource "aws_instance" "worker" {
  count         = 2
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.small"
  subnet_id     = data.aws_subnets.private.ids[count.index]
}
```

*aws_vpc must match exactly one VPC. aws_subnets, with an s, returns a list of IDs.*

Notice that one data source feeds another: `aws_subnets` uses the VPC ID found by `aws_vpc`. Terraform sees that reference and reads them in the right order. You can inspect the values in `terraform console` after a plan or apply has stored them in state:

```bash
terraform console
```

```plaintext
> data.aws_vpc.main.cidr_block
"10.20.0.0/16"
> data.aws_subnets.private.ids
tolist([
  "subnet-0a1b2c3d4e5f60718",
  "subnet-0b2c3d4e5f6071829",
  "subnet-0c3d4e5f607182930",
])
```

> **Note**
> 
> A singular data source such as aws_vpc or aws_subnet must match exactly one object. If your tags match two VPCs or none, the plan stops with an error like `no matching EC2 VPC found`. Plural data sources such as aws_subnets return a list and accept zero or many matches.

---

## 5. Account, Region and Zone Facts

Some data sources need no arguments at all. They describe where Terraform is currently running, which keeps names unique and code portable across accounts and regions.

```hcl
data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_s3_bucket" "logs" {
  bucket = "edu-logs-${data.aws_caller_identity.current.account_id}-${data.aws_region.current.region}"
}
```

*In AWS provider v6 the region attribute is called region. Older code uses name, which is now deprecated.*

| Data source | Useful attributes | Typical use |
|---|---|---|
| aws_caller_identity | account_id, arn, user_id | Unique bucket names, IAM ARNs, checking you are in the right account |
| aws_region | region, description | Region aware names and endpoints |
| aws_availability_zones | names, zone_ids | Spreading subnets or instances across zones |
| aws_partition | partition, dns_suffix | ARNs that also work in China or GovCloud |

---

## 6. Data Sources That Never Call an API

`aws_iam_policy_document` is a data source too, but it does not look anything up. It builds IAM policy JSON from HCL locally, so you get syntax checking, references and clean diffs instead of a giant JSON string.

```hcl
data "aws_iam_policy_document" "read_logs" {
  statement {
    sid     = "ReadLogs"
    actions = ["s3:GetObject", "s3:ListBucket"]
    resources = [
      aws_s3_bucket.logs.arn,
      "${aws_s3_bucket.logs.arn}/*",
    ]
  }
}

resource "aws_iam_policy" "read_logs" {
  name   = "read-logs"
  policy = data.aws_iam_policy_document.read_logs.json
}
```

*The policy document refers to a bucket created in the same run.*

Other providers have similar helpers, for example `archive_file` from the hashicorp/archive provider, which zips a folder for a Lambda function.

---

## 7. When Terraform Reads Data

Normally a data source is read during `terraform plan`, so the plan shows real values. But in the policy example above, the bucket ARN does not exist yet on a first run. Terraform cannot read something whose inputs are unknown, so it defers that read to apply.

![Decision flow for reading a data source. terraform plan starts and reaches a data block. A yellow decision asks: are all arguments known? If yes, the data is read during plan and the real value appears in the plan. If no, the read is deferred to apply, shown in grey as known after apply. Both paths lead to the black outcome node: resources get the value and the apply continues.](../images/terraform-data-sources/1796029813878-933386098.png)

*Known inputs are read at plan time. Unknown inputs push the read to apply.*

On the first plan of the policy example, the output looks like this:

```plaintext
  # data.aws_iam_policy_document.read_logs will be read during apply
  # (config refers to values not yet known)
 <= data "aws_iam_policy_document" "read_logs" {
      + id            = (known after apply)
      + json          = (known after apply)
      + minified_json = (known after apply)

      + statement {
          + actions   = [
              + "s3:GetObject",
              + "s3:ListBucket",
            ]
          + resources = [
              + (known after apply),
              + (known after apply),
            ]
          + sid       = "ReadLogs"
        }
    }
```

The `<=` symbol means read. Deferred reads are fine, but they hide real values from the reviewer. Avoid adding `depends_on` to data blocks unless you truly need it, because it can force reads into apply on every run and fill your plans with values that are known after apply.

---

## 8. Sharing Values Between Terraform Projects

Charvi's network team kept its state in S3. There are two common ways for the app project to read their values.

```hcl
data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "edu-tf-state"
    key    = "network/terraform.tfstate"
    region = "ap-south-1"
  }
}

data "aws_ssm_parameter" "vpc_id" {
  name = "/platform/prod/vpc_id"
}

locals {
  private_subnet_ids = data.terraform_remote_state.network.outputs.private_subnet_ids
  vpc_id             = data.aws_ssm_parameter.vpc_id.value
}
```

*Option one reads the other project's outputs. Option two reads a value the network project published to SSM Parameter Store.*

| Approach | Good at | Watch out for |
|---|---|---|
| terraform_remote_state | Quick, reads any output the other project exposes | Readers need access to the whole state file, which can contain secrets |
| SSM parameter or tag lookups | Narrow access, works for non Terraform consumers too | The producer must publish the values |
| Provider lookups like aws_vpc | No coupling to anyone's state | Tags must be consistent and unique |

> 💡 **Choose the narrowest door**
> 
> terraform_remote_state is convenient, but granting it means granting read access to the entire state file of another team. Many platform teams prefer publishing a few values to SSM Parameter Store, or relying on clear tags, so each consumer only sees what it needs.

---

## 9. Common Myths

**✅ Pros**

- Reality: data sources only read. terraform destroy never deletes what a data block looked up.
- Reality: reads usually happen during plan, so you see the real values before approving.
- Reality: a missing match is a loud plan error, which is safer than a silently wrong ID.
- Reality: some data sources, like aws_iam_policy_document, compute values locally with no API call.

**❌ Cons**

- Myth: a data source can create the object if it does not exist yet.
- Myth: data is always read at apply time, so the plan never shows real values.
- Myth: if a lookup finds nothing, Terraform just uses an empty value.
- Myth: every data source makes a call to the cloud provider.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out owners on aws_ami | A public image with a similar name could be picked | Always set owners to the official publisher account |
| most_recent on long lived servers | A new AMI release makes plan want to replace the instance | Use lifecycle ignore_changes on ami, or pin the ID for production |
| Using aws_vpc with loose tags | Two matches or none, and the plan fails | Use unique tags or filter by a known attribute |
| depends_on on every data block | Reads move to apply and plans fill with unknowns | Rely on normal references for ordering |
| Reading another team's whole state | Access to secrets stored in that state | Publish only needed values to SSM Parameter Store |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Resource vs data source? | Ownership and lifecycle, read only API calls, destroy leaves data untouched |
| How do you get the latest AMI? | aws_ami with owners, name filter and most_recent, and its replacement risk |
| When is a data source read? | During plan, deferred to apply when inputs are unknown |
| How do two Terraform projects share values? | terraform_remote_state vs SSM parameters vs tag lookups, with the access tradeoff |
| What happens if a lookup finds nothing? | Plan fails with an error, which protects you from wrong IDs |

#### A weak answer and a strong one

> A data source is used to get data in Terraform, like getting an AMI ID.

> A data block reads existing infrastructure through the provider without owning it, so destroy never touches it. I use aws_ami with Canonical's owner ID and a name filter instead of pasted IDs, aws_vpc and aws_subnets to find a shared network by tags, and aws_caller_identity for unique names. Reads happen during plan unless inputs are unknown. For values from another team, I prefer SSM parameters over terraform_remote_state, because remote state exposes the whole state file.

The strong answer covers ownership, real data sources, read timing and a design choice with a reason. Each point opens a follow up the candidate can handle.

#### How Charvi fixed it for good

1. **Replace the AMI IDs:** one `data "aws_ami"` block with Canonical's owner ID and the Ubuntu 24.04 name filter.
2. **Replace network IDs:** `aws_vpc` and `aws_subnets` lookups using the Name and Tier tags the network team already applied.
3. **Replace the account number:** `aws_caller_identity` builds bucket names and ARNs.
4. **Protect running servers:** `ignore_changes = [ami]` on long lived instances, with new AMIs rolled out on purpose.
5. **Prove it:** run `terraform plan` with the region set to `ap-southeast-1` and confirm every read completes.

The Singapore stack went from a lost Saturday to a 20 minute plan and apply, and when Canonical published the next image, nothing had to be edited by hand.

---

## 12. Try This Today and Key Takeaways

This exercise only reads data, so it creates nothing and costs nothing on an AWS free tier account.

- **Set up:** create a folder with a `main.tf` containing the AWS provider for `ap-south-1`, the `aws_ami` block from section 3, and `aws_caller_identity` and `aws_availability_zones`.
- **Expose:** add outputs for `data.aws_ami.ubuntu.id`, the account ID and `data.aws_availability_zones.available.names`.
- **Run:** `terraform init` then `terraform apply`. With only data sources and outputs, apply creates no resources and just stores the values.
- **Compare:** change the region to `us-east-1`, apply again and watch the AMI ID and zone names change while your code stays the same.

- A data block reads existing objects through the provider; it never creates or deletes them.
- Data source addresses start with `data.`, such as `data.aws_ami.ubuntu.id`.
- Always set owners on aws_ami, and plan for most_recent changing your servers.
- Reads happen during plan, and move to apply only when their inputs are unknown.
- Share values between projects with SSM parameters or tags when you can, and with terraform_remote_state when you must.
- Next up is **Variables**, which shows how to pass region, instance size and environment names into your code instead of hard coding them.
