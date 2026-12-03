# Declarative vs Imperative

*Terraform › Terraform Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-declarative-vs-imperative

Advik was a cloud engineer at an online kitchenware store in Chennai. Ten days before the Diwali sale, the checkout team asked for six extra web servers. Advik wrote a neat bash script with the AWS CLI, tested the flags on one server, and ran it from a laptop over a shaky office VPN.

The terminal froze for two minutes and then printed a timeout. Assuming nothing had happened, Advik ran the script again. It worked, and six instance IDs appeared. What Advik did not know was that the first run had also worked. The store now had 12 `c6i.xlarge` servers instead of 6, and nobody noticed for nine days. Six idle servers at about ₹14.5 an hour each came to roughly ₹19,000 of pure waste. Scaling back after the sale was worse: someone had to copy instance IDs from the console into a terminate command, one by one, and hope none of them belonged to the payment workers.

![Map of this topic. A black header node reads Declarative vs Imperative and points to six parts in a dashed box. Two styles, steps or end result. Idempotency, safe to run twice. A bash script using aws ec2 run-instances. Choosing a tool, which style fits. The same in HCL, count equals 6. And interview questions, what they really ask.](../images/terraform-declarative-vs-imperative/1796030784697-897511198.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Ways to Ask for Infrastructure

> 💡 **In one line**
> 
> Imperative code lists the steps to run in order, while declarative code describes the end result you want and lets the tool work out which steps are needed to get there from wherever things are now.

Think about getting to the railway station. The imperative way is giving an auto driver turn by turn directions: straight for 2 km, left at the signal, right after the temple. If you start from a different place, those directions are wrong. The declarative way is dropping a pin in a cab app. You say where you want to end up, and the app works out the route from wherever the car is.

- **Imperative:** "Create six servers." Each run does the steps again, whatever already exists.
- **Declarative:** "Six servers should exist." Each run checks what exists and only fixes the gap.

Terraform is declarative. You write HCL that describes resources, and Terraform decides whether to create, update, replace or delete anything.

---

## 2. The Imperative Script, Line by Line

This is close to what Advik ran. Every flag is real and correct, which is exactly why the problem is easy to miss.

```bash
#!/usr/bin/env bash
set -euo pipefail

AMI_ID="ami-0f58b397bc5c1f2e8"
SUBNET_ID="subnet-0c1d2e3f4a5b6c7d8"
SG_ID="sg-0a1b2c3d4e5f60718"

aws ec2 run-instances \
  --image-id "$AMI_ID" \
  --instance-type c6i.xlarge \
  --count 6 \
  --subnet-id "$SUBNET_ID" \
  --security-group-ids "$SG_ID" \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=sale-web},{Key=Team,Value=checkout}]' \
  --query 'Instances[].InstanceId' \
  --output text
```

*`--count 6` means launch six more, not make sure six exist. `--query` uses JMESPath to print only the instance IDs.*

Each run prints six new IDs. On Advik's account the second run looked like this; your IDs will differ.

```plaintext
i-0a1f4c7e2b9d35861	i-0c8e2d5a7f1b43902	i-03b7e9f1c4a2d6058	i-0e5d1a8c3f7b92640	i-09f2c6b4e8a1d7353	i-0d4a8e2f6c1b59717
```

Counting the running sale servers afterwards tells the real story.

```bash
aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=sale-web" "Name=instance-state-name,Values=pending,running" \
  --query 'length(Reservations[].Instances[])' \
  --output text
```

```plaintext
12
```

The script has no memory. It does not know that a previous run happened, so running it twice gives twice the servers. The AWS CLI does offer one guard for this exact case: `--client-token`. If you send the same token on a retry, EC2 treats it as the same request instead of launching a new batch. Most hand written scripts never use it.

---

## 3. The Same Infrastructure, Declared

Here is the Terraform version. It does not say "launch". It says these six servers should exist with these settings.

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

resource "aws_instance" "sale_web" {
  count                  = 6
  ami                    = "ami-0f58b397bc5c1f2e8"
  instance_type          = "c6i.xlarge"
  subnet_id              = "subnet-0c1d2e3f4a5b6c7d8"
  vpc_security_group_ids = ["sg-0a1b2c3d4e5f60718"]

  tags = {
    Name = "sale-web-${count.index + 1}"
    Team = "checkout"
  }
}
```

*`count = 6` is a fact about the end state. Terraform tracks each server as `aws_instance.sale_web[0]` to `[5]` in its state file.*

```bash
terraform init
terraform apply
```

The first apply creates six servers. Now run `terraform apply` again, by accident or on purpose. A real run against six existing servers ends like this.

```plaintext
aws_instance.sale_web[0]: Refreshing state... [id=i-0a1f4c7e2b9d35861]
aws_instance.sale_web[1]: Refreshing state... [id=i-0c8e2d5a7f1b43902]
...

No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against your configuration
and found no differences, so no changes are needed.

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.
```

This property is called **idempotency**: running the same thing many times gives the same result as running it once. A frozen VPN and a second run would have cost Advik nothing.

---

## 4. How Terraform Turns a Declaration Into Steps

Declarative does not mean magic. Terraform still makes ordinary API calls. The difference is that it works out those calls itself, every time, from three inputs.

![Terraform's planning flow in two rows. The top row has three inputs: your .tf files, the desired state; the state file, what Terraform made earlier; and the real cloud, read through the provider API. All three feed into a yellow Compare node, want versus have. Compare leads to Plan, which lists create, update and destroy actions, and then to a black Apply node that makes API calls in dependency order.](../images/terraform-declarative-vs-imperative/1796030785961-709506970.png)

*Terraform compares what you want with what exists and only acts on the difference.*

1. **Read the config:** what you want, such as six `c6i.xlarge` servers.
2. **Read the state:** which real objects Terraform created earlier and their IDs.
3. **Refresh:** ask AWS for the current settings of those objects.
4. **Compare and plan:** work out the smallest set of creates, updates and destroys.
5. **Apply in order:** build a dependency graph so a security group exists before the server that uses it, and run independent actions in parallel.

> **Note**
> 
> Terraform only manages what is in its state. If someone launched servers by hand, Terraform does not know about them and will not delete them. That is why mixing hand made and Terraform made resources gets messy.

---

## 5. Changing Things: Where the Difference Really Shows

#### Scaling down

After the sale, Advik wants four servers instead of six. In Terraform that is one edit: `count = 4`. The plan, shortened here because Terraform prints every attribute of a server it will remove, looks like this.

```plaintext
  # aws_instance.sale_web[4] will be destroyed
  # (because index [4] is out of range for count)
  - resource "aws_instance" "sale_web" {

  # aws_instance.sale_web[5] will be destroyed
  # (because index [5] is out of range for count)
  - resource "aws_instance" "sale_web" {

Plan: 0 to add, 0 to change, 2 to destroy.
```

Terraform picks exactly the two servers it owns at indexes 4 and 5. No copying instance IDs, no risk of touching the payment workers.

#### The imperative version of the same idea

To make a script behave like this, you must teach it to look before it acts. Here is a safer script that counts first.

```bash
#!/usr/bin/env bash
set -euo pipefail

WANT=6
HAVE=$(aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=sale-web" "Name=instance-state-name,Values=pending,running" \
  --query 'length(Reservations[].Instances[])' \
  --output text)

if [ "$HAVE" -lt "$WANT" ]; then
  aws ec2 run-instances \
    --image-id ami-0f58b397bc5c1f2e8 \
    --instance-type c6i.xlarge \
    --count "$((WANT - HAVE))" \
    --subnet-id subnet-0c1d2e3f4a5b6c7d8 \
    --security-group-ids sg-0a1b2c3d4e5f60718 \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=sale-web}]'
elif [ "$HAVE" -gt "$WANT" ]; then
  echo "Found $HAVE servers but want $WANT. Remove the extras by hand."
else
  echo "Already have $WANT servers. Nothing to do."
fi
```

*Even this only handles the count. It ignores instance type changes, tag changes and servers in the wrong subnet.*

Notice what happened. To make the script safe to rerun, Advik had to rebuild a small, weaker piece of Terraform: read current state, compare with desired state, act on the difference. Declarative tools do this for every attribute of every resource.

---

## 6. Declarative and Imperative Tools Side by Side

Most real tools sit somewhere on this line, and many offer both styles.

| Tool or command | Style | What that means in practice |
|---|---|---|
| Terraform and OpenTofu | Declarative | Describe resources in HCL; plan shows the diff |
| AWS CloudFormation | Declarative | Describe a stack in YAML or JSON; change sets show the diff |
| kubectl apply -f deploy.yaml | Declarative | Kubernetes keeps reconciling towards the manifest |
| kubectl scale, kubectl create deployment | Imperative | A one off command; the next apply of a manifest may undo it |
| Ansible playbooks | Both | Tasks run in order, but most modules declare a state such as state: present |
| Pulumi | Declarative engine | You write TypeScript, Python, Go or C#, and the engine diffs the result |
| bash with the AWS CLI | Imperative | Each command does its action every time it runs |

Neither style is wrong. They suit different jobs.

![A decision diagram. A black question node asks what are you doing. One branch is something that should exist, such as servers, networks, IAM and DNS, which leads to a yellow node: declare it with Terraform or Kubernetes YAML. The other branch is a one time action, such as a migration, a restart or a data fix, which leads to a yellow node: script it with bash, a runbook or kubectl exec.](../images/terraform-declarative-vs-imperative/1796030786900-285874140.png)

*Lasting things get declared. One time actions get scripted.*

---

## 7. Advik's Next Sale, Replayed

For the Republic Day sale a few months later, the extra servers lived in Terraform from day one.

1. **Declare:** `count = 6` for `sale_web`, merged after review.
2. **Plan:** CI showed *Plan: 6 to add, 0 to change, 0 to destroy.*
3. **Apply:** the pipeline applied it. Advik's laptop VPN dropped again that day, but out of habit Advik ran `terraform apply` once more anyway. It reported no changes.
4. **Confirm:** the count query returned 6, not 12.
5. **Scale down after the sale:** changed `count` to 0 and read the plan, which said *6 to destroy* and nothing else.

Total extra spend on idle servers: zero. Time spent on cleanup: one pull request.

> 💡 **Why the rerun was safe**
> 
> Terraform does not remember commands. It remembers results, in the state file, and compares them with what the code asks for. Running it again only closes whatever gap is left, so a dropped connection is an inconvenience instead of an incident.

---

## 8. Common Myths

**✅ Pros**

- Reality: declarative tools still run steps; they just work out the steps for you.
- Reality: imperative scripts are the right tool for one time jobs like a data migration.
- Reality: Terraform only manages what is in its state, so hand made resources stay invisible to it.
- Reality: declarative configs still have an order, worked out from the dependencies between resources.

**❌ Cons**

- Myth: declarative means nothing happens step by step under the hood.
- Myth: imperative scripts are always bad practice.
- Myth: Terraform will clean up anything in the account that is not in the code.
- Myth: in declarative code the order of resources never matters at all.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rerunning a create script after a timeout | Duplicate resources and a surprise bill | Check what exists first, or use a declarative tool |
| Using kubectl scale on something managed by YAML in Git | The next apply silently undoes the change | Change the manifest and apply it |
| Wrapping aws CLI calls in Terraform local-exec for normal resources | Terraform cannot track or update them | Use the provider's real resource type |
| Fixing a Terraform resource by hand in the console | Drift, and the next apply reverts the fix | Change the code and apply |
| Forcing a one time migration into Terraform | It reruns or blocks later applies | Run it as a script or pipeline job |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Declarative vs imperative? | End state versus steps; Terraform compares desired and current state |
| What is idempotency? | Running many times gives the same result as once; example of apply with no changes |
| Is Terraform fully declarative? | Config is declarative; it builds a dependency graph and runs steps itself |
| Is Ansible declarative? | Ordered tasks, but modules declare state, so it mixes both |
| When would you choose a script? | One time actions like migrations, restarts and data fixes |

#### A weak answer and a strong one

> Declarative is better than imperative because it is more modern and Terraform uses it.

> Imperative code lists steps, so running it twice can do the work twice. Declarative code like Terraform describes the end state, and Terraform compares the config, the state file and the real cloud to plan only the difference. That is why rerunning apply after a timeout is safe. I still use scripts for one time jobs like a database migration, because there is no lasting state to declare.

The strong answer explains the mechanism, gives a concrete benefit and shows judgement about when each style fits.

---

## 11. Try This Today

See both styles in 10 minutes on your own laptop, with no cloud account. First, an imperative script that adds three files each time it runs. Save it as `add.sh` in an empty folder.

```bash
#!/usr/bin/env bash
set -euo pipefail

mkdir -p servers
have=$(find servers -name 'web-*.txt' | wc -l)
for i in 1 2 3; do
  n=$((have + i))
  echo "web server $n" > "servers/web-$n.txt"
done
ls servers
```

Run `bash add.sh` twice and you will see six files, just like Advik's twelve servers.

```plaintext
web-1.txt
web-2.txt
web-3.txt
web-4.txt
web-5.txt
web-6.txt
```

Now the declarative version. In a second empty folder, save this as `main.tf`.

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "local_file" "server" {
  count    = 3
  filename = "${path.module}/servers/web-${count.index + 1}.txt"
  content  = "web server ${count.index + 1}\n"
}
```

- **Create:** run `terraform init` and `terraform apply`. Three files appear.
- **Rerun:** run `terraform apply` again. It reports no changes, still three files.
- **Scale down:** change `count` to 2 and run `terraform plan`. It plans to destroy only `local_file.server[2]`.
- **Clean up:** run `terraform destroy`.

---

## 12. Key Takeaways

- Imperative code lists steps; declarative code describes the end state you want.
- Terraform is declarative: it compares the config, the state file and the real cloud, then plans only the difference.
- Idempotency means a rerun is safe; terraform apply with nothing to do reports no changes.
- Changing count or a setting in code is cleaner than writing scripts that hunt for instance IDs.
- Scripts still fit one time actions like migrations, restarts and data fixes.
- Next up is **Terraform Use Cases**, which shows where teams actually use Terraform, from cloud networks and Kubernetes clusters to DNS, GitHub and short lived test environments.
