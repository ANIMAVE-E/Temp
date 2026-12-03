# Provisioners (Concept)

*Terraform › Terraform Core Concepts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-provisioners-concept

Harsh worked as a DevOps engineer at a payroll software company in Hyderabad. The product ran on six EC2 instances behind a load balancer, and every one of them was built by Terraform with a `remote-exec` provisioner. After each server came up, Terraform would SSH in, install Java 21, copy the application jar and start a systemd service. A full `terraform apply` from the GitLab runner took about 18 minutes, and everyone accepted that as normal.

Then, one Friday in the last week of the month, the security team limited port 22 to the office VPN. The runner was not on the VPN. Harsh pushed a small tag change that replaced one server, and the provisioner sat waiting for SSH for the full five minute timeout before failing. Terraform marked the new server as *tainted*. Worse, a change Harsh had made to the install script two weeks earlier had never reached the five older servers at all, because provisioners only run when a resource is created. With payroll for about 40,000 employees due on Monday, Harsh spent the weekend fixing servers by hand.

That weekend taught Harsh what the Terraform documentation itself says: provisioners exist, they work, and they should be your last resort. This lesson explains both halves of that sentence.

![Map of this topic. At the top is Provisioners (Concept). Below it are six parts: the core idea, scripts after create. Three types, file, local-exec and remote-exec. Connection blocks, SSH and WinRM details. Failure and taint, why replacements happen. Better options, Packer, cloud-init and Ansible. And interview questions, what they really ask.](../images/terraform-provisioners-concept/1796029892951-393516474.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Provisioner Actually Is

> 💡 **In one line**
> 
> A provisioner is a block inside a Terraform resource that runs a command or copies a file, either on your own machine or on the new server, right after Terraform creates that resource (or just before it destroys it).

Terraform is built to talk to APIs. It asks AWS for an instance and AWS returns an ID. What happens inside that instance, packages, files, services, is not something an API call describes. Provisioners were added as an escape hatch to fill that gap.

The catch is that Terraform cannot plan what a script will do. The plan shows the instance, but it shows nothing about the 40 lines of shell that will run inside it. If the script half works, Terraform has no way to know what state the server is really in. That is why HashiCorp's own documentation lists provisioners under the heading *Provisioners are a Last Resort*.

> Terraform knows exactly what your API calls did. It has no idea what your shell script did.

---

## 2. The Three Built in Provisioners

Older Terraform versions also shipped Chef, Puppet, Salt and Habitat provisioners. Those were removed in Terraform 0.15. Today there are three.

| Provisioner | Where it runs | Needs a connection block | Typical use |
|---|---|---|---|
| local-exec | On the machine running Terraform | No | Call a CLI, start Ansible, write an inventory file |
| remote-exec | On the new server over SSH or WinRM | Yes | Run a few setup commands on the server |
| file | Copies from your machine to the server | Yes | Push a config file or script before remote-exec |

Each provisioner block goes inside a resource. If a resource has several, they run in the order you wrote them, one after another.

---

## 3. remote-exec and the Connection Block

This is close to what Harsh had in production. The `connection` block tells the provisioner how to reach the server, and `self` refers to the resource the provisioner lives in.

```hcl
resource "aws_instance" "app" {
  ami                    = var.ubuntu_ami_id
  instance_type          = "t3.medium"
  key_name               = "payroll-deploy"
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [aws_security_group.app.id]

  connection {
    type        = "ssh"
    host        = self.public_ip
    user        = "ubuntu"
    private_key = file("~/.ssh/payroll-deploy.pem")
    timeout     = "5m"
  }

  provisioner "file" {
    source      = "build/payroll.jar"
    destination = "/tmp/payroll.jar"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y openjdk-21-jre-headless",
      "sudo mv /tmp/payroll.jar /opt/payroll.jar",
      "sudo systemctl enable --now payroll",
    ]
  }
}
```

*One instance with a file provisioner and a remote-exec provisioner sharing one connection block.*

- **type:** `ssh` for Linux, `winrm` for Windows.
- **host:** usually `self.public_ip` or `self.private_ip`. You cannot refer to the resource by its full name from inside itself, so `self` is the way.
- **timeout:** how long to keep trying to connect. The default is 5 minutes.
- **inline:** a list of commands. You can use `script` or `scripts` instead to upload and run local script files.

When it works, apply prints every provisioner step. This output is from an apply on a Linux runner; IDs and IPs will differ.

```plaintext
aws_instance.app: Creating...
aws_instance.app: Still creating... [00m10s elapsed]
aws_instance.app: Provisioning with 'file'...
aws_instance.app: Provisioning with 'remote-exec'...
aws_instance.app (remote-exec): Connecting to remote host via SSH...
aws_instance.app (remote-exec):   Host: 13.233.45.120
aws_instance.app (remote-exec):   User: ubuntu
aws_instance.app (remote-exec):   Private key: true
aws_instance.app (remote-exec): Connected!
aws_instance.app (remote-exec): Setting up openjdk-21-jre-headless:amd64 ...
aws_instance.app: Creation complete after 2m48s [id=i-0c41d7e9a2f3b6158]
```

---

## 4. local-exec and terraform_data

`local-exec` runs on whatever machine is running Terraform, your laptop or the CI runner. It needs no SSH. A common pattern pairs it with `terraform_data`, the built in resource that replaced `null_resource` in Terraform 1.4, so the command reruns only when something specific changes.

```hcl
resource "terraform_data" "configure_app" {
  triggers_replace = [aws_instance.app.id]

  provisioner "local-exec" {
    command     = "ansible-playbook -i '${aws_instance.app.private_ip},' site.yml"
    working_dir = "${path.module}/ansible"
    environment = {
      ANSIBLE_HOST_KEY_CHECKING = "False"
    }
  }
}
```

*Hand the new server to Ansible once it exists. A new instance ID replaces this resource and reruns the playbook.*

- **command:** the shell command to run. It runs with `/bin/sh -c` on Linux and macOS unless you set `interpreter`.
- **working_dir:** where the command runs.
- **environment:** extra environment variables for the command only.
- **triggers_replace:** when any value in it changes, the `terraform_data` resource is replaced, so its provisioners run again.

---

## 5. What Happens When a Provisioner Fails

This is the part that bit Harsh. By default a provisioner runs only at creation time, and if it fails, the resource still exists in the cloud but Terraform marks it as tainted.

![Flow of a creation time provisioner. terraform apply creates the resource, then the provisioners run in the order written, highlighted in yellow. If all succeed, the resource is saved as a normal entry in state, shown in black. If one fails, the resource is marked as tainted in state, and the next plan, highlighted in yellow, will destroy it and create a replacement.](../images/terraform-provisioners-concept/1796029894319-584560425.png)

*A failed provisioner does not delete the server. It schedules the server for replacement on the next apply.*

```plaintext
aws_instance.app: Still creating... [05m10s elapsed]

Error: remote-exec provisioner error

  with aws_instance.app,
  on main.tf line 21, in resource "aws_instance" "app":
  21:   provisioner "remote-exec" {

timeout - last error: dial tcp 13.233.45.120:22: i/o timeout
```

*What Harsh saw after port 22 was closed to the runner.*

```bash
terraform plan
```

*The very next plan on the same stack.*

```plaintext
  # aws_instance.app is tainted, so must be replaced
-/+ resource "aws_instance" "app" {
      ~ id         = "i-0c41d7e9a2f3b6158" -> (known after apply)
      ~ public_ip  = "13.233.45.120" -> (known after apply)
        # (24 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

You can change this with `on_failure = continue`, which ignores the error and keeps the resource. That hides problems, so use it only for steps that truly do not matter, like a notification.

> **Note**
> 
> Provisioners do not rerun when you change the script. They run when the resource is created, and destroy time ones run when it is destroyed. Editing a remote-exec block on an existing server changes nothing until that server is replaced.

---

## 6. Destroy Time Provisioners

Adding `when = destroy` runs the provisioner just before Terraform destroys the resource. Teams use it to drain a node or deregister it from an external system.

```hcl
resource "terraform_data" "drain_node" {
  input = aws_instance.app.private_ip

  provisioner "local-exec" {
    when       = destroy
    command    = "./scripts/deregister.sh ${self.output}"
    on_failure = continue
  }
}
```

*A destroy time provisioner may only refer to self, count.index and each.key, so the IP is passed in through input and read back as self.output.*

- Destroy time provisioners run only if the block is still in the configuration when the destroy happens. Deleting the whole resource block skips them.
- If one fails without `on_failure = continue`, Terraform stops and the resource is not destroyed, so the next apply tries again.

---

## 7. Better Options Than Provisioners

Most server setup has a cleaner home. Work down this list and stop at the first option that fits.

![Decision chain for configuring a server, from top to bottom. A server needs setup, shown in black. First choice, highlighted in yellow: bake an image, Packer builds the AMI. If values differ per server, use boot time config, user_data with cloud-init, highlighted in yellow. If it needs ongoing changes, use config management, Ansible or SSM after apply. Only if nothing else fits, use a provisioner, the last resort, shown in grey.](../images/terraform-provisioners-concept/1796029895432-187314137.png)

*Images first, boot config second, config management third, provisioners last.*

| Approach | When it runs | Visible in plan | Good for |
|---|---|---|---|
| Packer image | Before Terraform, at build time | Only the AMI ID | Packages and agents that are the same everywhere |
| user_data with cloud-init | On the first boot, inside the server | Yes, as an attribute | Per server values, small setup steps |
| Ansible or AWS SSM | After apply, any time again | No, separate tool | Ongoing configuration and drift fixes |
| Provisioner | Once, at create or destroy | No | Gaps that nothing above can cover |

Here is the user_data version of Harsh's server. No SSH, no open port 22, and the instance configures itself on boot.

```hcl
resource "aws_instance" "app" {
  ami                    = var.payroll_ami_id
  instance_type          = "t3.medium"
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = [aws_security_group.app.id]

  user_data = templatefile("${path.module}/cloud-init.yaml", {
    app_version = var.app_version
  })
  user_data_replace_on_change = true
}
```

*The AMI already has Java and the app installed by Packer. user_data only sets per environment values.*

```yaml
#cloud-config
write_files:
  - path: /etc/payroll/app.env
    content: |
      APP_VERSION=${app_version}
      SPRING_PROFILES_ACTIVE=prod
runcmd:
  - systemctl enable --now payroll
```

*cloud-init.yaml, rendered by templatefile before it reaches the instance.*

> 💡 **What changed for Harsh**
> 
> The same six servers, the same app. But Java and the jar now come baked into a Packer AMI, user_data sets the environment, and port 22 is closed to everyone. Apply dropped from 18 minutes to about 3, and a changed setting now shows up in the plan as a planned replacement instead of silently never running.

---

## 8. Common Myths

**✅ Pros**

- Reality: provisioners run once at create time, or at destroy time, and never on later applies.
- Reality: Terraform cannot show what a script will do, so plan stays silent about it.
- Reality: a failed creation provisioner taints the resource and the next apply replaces it.
- Reality: HashiCorp itself recommends images, cloud-init or config tools before provisioners.

**❌ Cons**

- Myth: editing a remote-exec block updates the existing servers on the next apply.
- Myth: terraform plan shows what a provisioner is about to change.
- Myth: if a provisioner fails, Terraform deletes the half built server right away.
- Myth: provisioners are the standard way to configure servers with Terraform.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing everything with remote-exec | Slow applies and fragile servers | Bake software into an image with Packer |
| Opening port 22 to 0.0.0.0/0 for the runner | SSH exposed to the internet | Use user_data or SSM, keep 22 closed |
| Expecting script edits to reach old servers | Old servers never get the change | Use config management or replace servers deliberately |
| Using on_failure = continue everywhere | Broken servers look healthy in state | Let real failures fail and fix the cause |
| Still writing null_resource for triggers | Extra provider to install and update | Use built in terraform_data with triggers_replace |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are Terraform provisioners? | Blocks that run commands or copy files at create or destroy time; local-exec, remote-exec, file |
| Why are they a last resort? | Not shown in plan, not tracked in state, need network access, run only once |
| What happens if one fails? | The resource is tainted and replaced on the next apply, unless on_failure = continue |
| local-exec vs remote-exec? | Runs on the Terraform machine vs on the target over SSH or WinRM |
| What would you use instead? | Packer images, user_data with cloud-init, Ansible or SSM |
| How do you rerun a provisioner? | Replace the resource, or use terraform_data with triggers_replace |

#### A weak answer and a strong one

> Provisioners let you run scripts on servers. We used remote-exec to install software after creating the instance.

> Provisioners run local or remote commands when a resource is created or destroyed. Terraform cannot plan them or track their results, a failure taints the resource, and they never rerun on updates, so HashiCorp calls them a last resort. In my last team we moved setup from remote-exec into a Packer AMI plus cloud-init user_data, closed port 22, and cut apply time from 18 minutes to about 3. We kept one local-exec in a terraform_data resource to hand new servers to Ansible.

The strong answer explains the mechanism, names the risks, gives real alternatives and shows a result. An interviewer will often follow up with taint, so be ready to explain it.

---

## 11. Try This Today

You can see taint happen in five minutes, with no cloud account, using the built in `terraform_data` resource.

```hcl
resource "terraform_data" "demo" {
  input = "v1"

  provisioner "local-exec" {
    command = "echo configuring ${self.input}; exit 1"
  }
}
```

*main.tf in an empty folder. The exit 1 makes the provisioner fail on purpose.*

1. Run `terraform init` and `terraform apply -auto-approve`. Read the provisioner error.
2. Run `terraform plan` and find the line that says the resource is tainted, so must be replaced.
3. Remove `exit 1`, apply again, and watch Terraform replace the resource and run the command.
4. Change only the command text and apply again. Notice nothing runs, because the resource was not recreated.
5. Add `triggers_replace = ["v2"]` and apply to force a rerun the proper way.

---

## 12. Key Takeaways

- Provisioners run commands or copy files when a resource is created, or just before it is destroyed with when = destroy.
- There are three: local-exec on your machine, remote-exec and file on the server through a connection block.
- A failed creation provisioner taints the resource and the next apply replaces it.
- Provisioners never rerun on later applies and never show up in plan.
- Prefer Packer images, user_data with cloud-init, and Ansible or SSM; use terraform_data when you truly need a provisioner.
- Next up is **terraform init**, which explains what really happens when you prepare a working folder: backends, providers, modules and the lock file.
