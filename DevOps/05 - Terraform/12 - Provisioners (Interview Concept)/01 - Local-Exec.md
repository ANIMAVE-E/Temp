# Local-Exec

*Terraform › Provisioners (Interview Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-local-exec

Vanya was a DevOps engineer at an HR tech SaaS company in Noida. Terraform created the app servers for each customer environment: three EC2 instances behind a load balancer. Ansible then installed nginx, the Java agent and the log shipper. The gap between the two tools was a person. After every `terraform apply`, someone copied the private IPs from the output into an Ansible inventory file by hand and ran the playbook.

A new environment took about 25 minutes, and most of it was waiting and copying. In October the team built 14 environments for a large client. On the ninth, an IP was pasted with one digit wrong, and the playbook configured a staging server as production. It took Vanya most of an evening to find out why one customer saw test data on their login page. Vanya wanted Terraform to hand the IPs to Ansible directly, with no human in between. The tool for that is the `local-exec` provisioner.

![Map of this topic. A black header node reads Local-Exec and points to a dashed box with six parts. Runs on your machine, a laptop or CI runner. Real uses, inventory, kubeconfig and waits. The arguments, command, interpreter and environment. Why a last resort, state cannot track it. When it runs, on create, destroy and failure. Interview questions, what they really ask.](../images/terraform-local-exec/1796031576772-429813261.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What local-exec Is

> 💡 **In one line**
> 
> local-exec is a Terraform provisioner that runs a command on the machine where Terraform itself is running, usually right after a resource is created, so you can glue Terraform to other tools.

The word *local* is the whole point. The command does not run on the server you just created. It runs on your laptop, or on the GitHub Actions or GitLab runner that executed `terraform apply`. If the command calls `ansible-playbook`, then Ansible must be installed on that machine.

Provisioners sit inside a resource block, next to its arguments. This module is called an interview concept for a reason: HashiCorp's own documentation calls provisioners a last resort. You should know exactly how they behave, and also when not to use them.

---

## 2. Your First local-exec

The smallest useful example writes each new server's IP to a file on the runner.

```hcl
resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = "t3.small"
  subnet_id     = var.private_subnet_id

  provisioner "local-exec" {
    command = "echo ${self.private_ip} >> created_ips.txt"
  }
}
```

*self refers to the resource the provisioner belongs to, so you can use its attributes once it exists.*

This is what `terraform apply` prints on Terraform 1.17. The ID and IP are examples; yours will differ.

```plaintext
aws_instance.app: Creating...
aws_instance.app: Still creating... [10s elapsed]
aws_instance.app: Provisioning with 'local-exec'...
aws_instance.app (local-exec): Executing: ["/bin/sh" "-c" "echo 10.0.1.25 >> created_ips.txt"]
aws_instance.app: Creation complete after 14s [id=i-0a3f9c2d71be45e10]

Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

Notice the order. Terraform waits for the instance to exist, runs the command, and only then marks the resource as created. On Linux and macOS the default shell is `/bin/sh -c`. On Windows it is `cmd /C`. If your team runs Terraform on Windows runners and wants PowerShell, set `interpreter = ["PowerShell", "-Command"]`.

---

## 3. Every Argument You Will Use

| Argument | What it does | Example |
|---|---|---|
| `command` | The command to run. Required. | `"ansible-playbook site.yml"` |
| `working_dir` | Folder to run it in | `"${path.module}/ansible"` |
| `interpreter` | Program and flags that receive the command | `["/bin/bash", "-c"]` or `["python3", "-c"]` |
| `environment` | Extra environment variables for the command | `{ HOSTS = "10.0.1.25" }` |
| `when` | Set to `destroy` to run before deletion | `when = destroy` |
| `on_failure` | `fail` (default) or `continue` | `on_failure = continue` |
| `quiet` | Hide the command line in the log; output still prints | `quiet = true` |

Passing values through `environment` is safer than building a long string inside `command`, because you avoid quoting problems with spaces and special characters.

---

## 4. Where It Runs and What Failure Does

![Flow from top to bottom. terraform apply runs on a laptop or CI runner. The provider calls AWS and the EC2 instance is created. Then, in yellow, local-exec runs on the same runner, not on EC2. A yellow decision checks the exit code. If 0, a black box says apply continues and the resource is saved as created. If not 0, a grey box says the resource is tainted and replaced on the next apply.](../images/terraform-local-exec/1796031577452-890197048.png)

*The command runs where Terraform runs. A non zero exit code taints the resource.*

With the default `on_failure = fail`, a failing command stops the apply with an error, and Terraform marks the resource as **tainted**. The server exists in AWS, but Terraform no longer trusts it, so the next plan replaces it.

```plaintext
Error: local-exec provisioner error

  with aws_instance.app,
  on main.tf line 6, in resource "aws_instance" "app":
   6:   provisioner "local-exec" {

Error running command 'ansible-playbook site.yml': exit status 127. Output:
/bin/sh: ansible-playbook: command not found
```

```plaintext
  # aws_instance.app is tainted, so must be replaced
-/+ resource "aws_instance" "app" {
      ~ id         = "i-0a3f9c2d71be45e10" -> (known after apply)
      ~ private_ip = "10.0.1.25" -> (known after apply)
        # (5 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

Exit status 127 means the shell could not find the program. That exact error hit Vanya's first pipeline run, because the CI runner image did not have Ansible. With `on_failure = continue` Terraform only logs the error and keeps the resource. Use that only for commands that truly do not matter, like a chat notification.

---

## 5. When It Runs

![A black box at the top reads Resource lifecycle, when does local-exec fire? It points to three boxes. On create, the default, runs once, in yellow. On later updates, does not run again, in white. On destroy, only with when = destroy, in white.](../images/terraform-local-exec/1796031578128-467306611.png)

*A creation provisioner runs once. Changing its command later does nothing to existing resources.*

- **Create:** runs once, after the resource is created. It runs again only if the resource is replaced.
- **Updates:** editing the command or changing a tag does not rerun it. This surprises almost everyone.
- **Destroy:** a provisioner with `when = destroy` runs just before the resource is deleted. If it fails, Terraform stops, keeps the resource and tries again on the next apply.

Destroy time provisioners may only reference `self`, `count.index` or `each.key`. Anything else fails validation.

```hcl
provisioner "local-exec" {
  when    = destroy
  command = "ssh-keygen -R ${self.private_ip}"
}
```

*Before the server is deleted, remove its old host key from the runner's known_hosts so a future server with the same IP does not trigger a warning.*

```plaintext
Error: Invalid reference from destroy provisioner

Destroy-time provisioners and their connection configurations may only
reference attributes of the related resource, via 'self', 'count.index', or
'each.key'.
```

---

## 6. Vanya's Pipeline, Built Properly

Vanya did not put the provisioner on each instance. A provisioner on the instance runs per server and cannot see the other two IPs. Instead, the playbook runs from a `terraform_data` resource, which is built into Terraform 1.4 and later and replaces the old `null_resource`.

```hcl
resource "aws_instance" "app" {
  count         = 3
  ami           = var.ami_id
  instance_type = "t3.small"
  subnet_id     = var.private_subnet_id
  key_name      = "deploy"
}

resource "terraform_data" "configure" {
  triggers_replace = aws_instance.app[*].id

  provisioner "local-exec" {
    working_dir = "${path.module}/ansible"
    interpreter = ["/bin/bash", "-c"]
    command     = "./wait-for-ssh.sh $HOSTS && ansible-playbook -i \"$HOSTS,\" -u ubuntu site.yml"
    environment = {
      HOSTS = join(",", aws_instance.app[*].private_ip)
    }
  }
}
```

*triggers_replace reruns the playbook whenever any instance ID changes. The trailing comma tells Ansible the value is a host list, not a file.*

- **triggers_replace:** when the list of instance IDs changes, Terraform replaces `terraform_data.configure`, so the provisioner runs again.
- **Implicit dependency:** because the resource references `aws_instance.app`, it waits until all three servers exist.
- **environment:** the IP list travels as `$HOSTS`, so no quoting tricks are needed.

New servers take a few seconds before SSH accepts connections, so the helper script waits for port 22 first.

```bash
#!/usr/bin/env bash
set -euo pipefail

IFS=',' read -r -a hosts <<< "$1"

for host in "${hosts[@]}"; do
  for attempt in $(seq 1 30); do
    if nc -z -w 2 "$host" 22; then
      echo "$host: ssh is up"
      break
    fi
    if [ "$attempt" -eq 30 ]; then
      echo "$host: ssh not reachable after 30 tries" >&2
      exit 1
    fi
    sleep 5
  done
done
```

*wait-for-ssh.sh tries each host every 5 seconds for up to about two and a half minutes.*

```yaml
- name: Configure app servers
  hosts: all
  become: true
  tasks:
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: true

    - name: Make sure nginx is running
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true
```

*site.yml, a small playbook. The real one also installs the Java agent and log shipper.*

On the next client environment, Vanya ran a single `terraform apply` from the pipeline. Terraform created the three servers in parallel, then `terraform_data.configure` waited for all of them, the helper script confirmed SSH on each host, and Ansible configured them in one run. Nobody copied an IP. When one server was later replaced after an AMI change, its instance ID changed, `triggers_replace` noticed, and the playbook ran again on all three hosts without anyone remembering to do it.

Two small habits made this reliable. The runner image pins the Ansible version, so the provisioner behaves the same on every run. And the playbook is idempotent, so running it again on a server that is already configured changes nothing and is safe.

---

## 7. Better Options to Consider First

Before reaching for local-exec, check whether something cleaner already fits.

| Need | Cleaner option | When local-exec is still fine |
|---|---|---|
| Install packages on boot | `user_data` with cloud-init | Never needed for this |
| Same software on every server | Bake an image with Packer | Small teams before an image pipeline exists |
| Pass IPs to another tool | Terraform outputs read by the next CI step | Quick glue in one pipeline |
| Update kubeconfig after EKS | A separate CI step running `aws eks update-kubeconfig` | Local labs and demos |
| Something a provider already supports | Use the provider resource | Never; prefer the resource |

> 💡 **Why a last resort**
> 
> Terraform cannot plan, diff or undo what a command does. The state records that the resource exists, not that nginx was installed. If the command half succeeds, Terraform has no idea, and the next apply will not fix it.

---

## 8. Common Myths and Mistakes

**✅ Pros**

- Reality: it runs on the machine running Terraform, not on the new server.
- Reality: it runs on create only, unless the resource is replaced.
- Reality: a failure taints the resource, which leads to a replacement.
- Reality: terraform_data is the built in way to run commands without another resource.

**❌ Cons**

- Myth: local-exec runs commands inside the EC2 instance.
- Myth: it reruns on every terraform apply.
- Myth: a failed command just shows a warning.
- Myth: you still need null_resource from the null provider.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Calling tools the CI image lacks | Exit status 127 and a tainted server | Install tools in the runner image and pin versions |
| Expecting edits to rerun the command | Nothing happens on later applies | Use terraform_data with triggers_replace |
| Building commands with many quotes | Spaces and special characters break the shell | Pass values through environment |
| Putting secrets in command | They appear in logs | Use environment and quiet = true, and keep secrets out of logs |
| Using it for what a provider can do | Changes are invisible to plan and state | Use the proper resource |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where does local-exec run? | On the machine running Terraform, such as a laptop or CI runner |
| local-exec vs remote-exec? | local runs on the runner; remote connects to the resource over SSH or WinRM |
| What happens if it fails? | Default fail stops the apply and taints the resource; continue only logs |
| How do you rerun it? | Replace the resource, or use terraform_data with triggers_replace |
| Why are provisioners a last resort? | Terraform cannot plan or track their effects; prefer user_data, images or providers |

#### A weak answer and a strong one

> local-exec runs a script after Terraform creates something.

> local-exec runs a command on the machine running Terraform, after the resource is created, or before it is deleted with when = destroy. A failure taints the resource by default. I used it once to run an Ansible playbook from terraform_data with triggers_replace on the instance IDs, passing IPs through environment. I still treat it as a last resort, because plan cannot see what the command changed, so cloud-init or a Packer image is usually the better design.

The strong answer covers where it runs, timing, failure behaviour, a real example and the trade off. That last part is what makes this an interview favourite.

---

## 10. Try This Today

You can practise every behaviour on your laptop for free with `terraform_data`, no cloud account needed.

1. Create a `terraform_data` resource with `input = "10.0.1.25"` and a local-exec that runs `echo $IP >> inventory.ini` with `IP = self.output` in `environment`.
2. Run `terraform init` and `terraform apply`, then `cat inventory.ini`.
3. Add a second resource whose command is `exit 3`, apply, and read the error. Run `terraform plan` and find the word tainted.
4. Add a `when = destroy` provisioner that echoes `self.output`, then run `terraform destroy` and watch it fire.
5. Change the command on the first resource and apply again. Notice that it does not rerun.

---

## 11. Key Takeaways

- local-exec runs a command on the machine running Terraform, never on the new server.
- It runs once on create, or before deletion with when = destroy, and not on later updates.
- A failure taints the resource by default; on_failure = continue only logs it.
- terraform_data with triggers_replace is the clean way to rerun a command when inputs change.
- Vanya's new environments now take about 4 minutes with no copied IPs, and the team plans to move the setup into a Packer image next quarter.
- Next up is **Remote-Exec**, which connects to the new server over SSH or WinRM and runs commands on it.
