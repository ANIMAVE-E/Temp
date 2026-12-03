# Remote-Exec

*Terraform › Provisioners (Interview Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-remote-exec

Kartik was a DevOps engineer at a food delivery startup in Gurugram. The order API ran on three EC2 servers behind an Application Load Balancer, and Terraform built every one of them. A `remote-exec` provisioner inside each instance logged in over SSH, installed nginx, copied a config file and reloaded the service. It had worked for months, so nobody looked at it closely.

On a Friday evening, an hour before a big weekend sale, Kartik raised the server count from 3 to 7 and ran `terraform apply`. Four new instances came up, the console printed *Creation complete* for each one, and Kartik went back to the sale checklist. Forty minutes into the sale, p95 latency hit 9 seconds and about 2,100 orders timed out. The load balancer showed all four new servers as unhealthy. On every one of them, `apt-get install` had failed because the first boot was still holding the package lock, so nginx was never installed. Terraform had reported success anyway.

Kartik spent that night reading how `remote-exec` really runs commands. The answer was in the details: how the commands are turned into a script, which exit code Terraform looks at, and how the connection is made. This lesson walks through all of it.

![Map of this topic. At the top is Remote-Exec, shown in black. Below it are six parts in a dashed box: the core idea, commands on the server. inline, script and scripts, three input styles. The connection block, SSH and bastion. How it runs, the exit code trap. Kartik's fix, fail fast and verify. And interview questions, what they really ask.](../images/terraform-remote-exec/1796031244783-547918718.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What remote-exec Actually Is

> 💡 **In one line**
> 
> remote-exec is a Terraform provisioner that connects to a resource after it is created, usually over SSH or WinRM, uploads your commands as a temporary script, runs it on that machine, and fails the apply if the script returns a non zero exit code.

Terraform normally talks only to cloud APIs and records what they return in state. What happens inside the operating system is outside that model. `remote-exec` is the escape hatch that lets Terraform step inside the machine for a moment.

Three facts shape everything else in this lesson. It runs only when the resource is created (or before it is destroyed, with `when = destroy`). Terraform cannot show in the plan what your commands will do. And Terraform judges success only by the exit code of the script it uploaded.

> remote-exec does not know what your commands did. It only knows the exit code it got back.

---

## 2. Your First remote-exec Block

This is close to what Kartik had in production. A `file` provisioner copies the nginx config first, then `remote-exec` runs five commands.

```hcl
resource "aws_instance" "worker" {
  count                  = var.worker_count
  ami                    = var.ubuntu_ami_id
  instance_type          = "t3.large"
  key_name               = "orders-deploy"
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [aws_security_group.worker.id]

  connection {
    type        = "ssh"
    host        = self.public_ip
    user        = "ubuntu"
    private_key = file(pathexpand("~/.ssh/orders-deploy.pem"))
  }

  provisioner "file" {
    source      = "files/orders.conf"
    destination = "/tmp/orders.conf"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update",
      "sudo apt-get install -y nginx",
      "sudo cp /tmp/orders.conf /etc/nginx/conf.d/orders.conf",
      "sudo systemctl reload nginx",
      "echo worker ready",
    ]
  }
}
```

*Kartik's original worker. Note pathexpand: the file function does not expand ~ on its own.*

- **connection:** how Terraform reaches the machine. It sits in the resource, so every provisioner in that resource shares it.
- **self:** the resource the provisioner lives in. You cannot write `aws_instance.worker.public_ip` inside the same resource, so `self` is the way.
- **inline:** a list of command strings that run in order on the server.

Here is what the sale night apply printed for one of the new servers. It comes from the GitLab runner log, trimmed; IDs and IPs will differ.

```plaintext
aws_instance.worker[3]: Provisioning with 'remote-exec'...
aws_instance.worker[3] (remote-exec): Connecting to remote host via SSH...
aws_instance.worker[3] (remote-exec):   Host: 13.201.88.14
aws_instance.worker[3] (remote-exec):   User: ubuntu
aws_instance.worker[3] (remote-exec):   Password: false
aws_instance.worker[3] (remote-exec):   Private key: true
aws_instance.worker[3] (remote-exec):   Certificate: false
aws_instance.worker[3] (remote-exec):   SSH Agent: false
aws_instance.worker[3] (remote-exec):   Checking Host Key: false
aws_instance.worker[3] (remote-exec):   Target Platform: unix
aws_instance.worker[3] (remote-exec): Connected!
aws_instance.worker[3] (remote-exec): E: Could not get lock /var/lib/dpkg/lock-frontend. It is held by process 1873 (unattended-upgr)
aws_instance.worker[3] (remote-exec): cp: cannot create regular file '/etc/nginx/conf.d/orders.conf': No such file or directory
aws_instance.worker[3] (remote-exec): Failed to reload nginx.service: Unit nginx.service not found.
aws_instance.worker[3] (remote-exec): worker ready
aws_instance.worker[3]: Creation complete after 1m52s [id=i-0a7d3c91e54b2f806]
```

Three commands failed, and the last line still said *Creation complete*. Section 5 explains exactly why.

---

## 3. inline, script and scripts

You give `remote-exec` its commands in one of three ways. Exactly one of them must be set in each provisioner block.

| Argument | What you pass | What Terraform does | Best for |
|---|---|---|---|
| inline | A list of command strings | Joins them into one temporary script and runs it | Two to five short commands |
| script | Path to one local script file | Uploads that file and runs it | Real setup logic you can lint and test |
| scripts | A list of local script paths | Uploads and runs each one in order | Steps split into separate files |

```hcl
provisioner "remote-exec" {
  scripts = [
    "${path.module}/scripts/01-packages.sh",
    "${path.module}/scripts/02-nginx.sh",
  ]
}
```

*With scripts, each file runs in order and a failure in one stops the rest.*

The `script` form is usually the better choice. The file lives in Git, you can run `shellcheck` on it in CI, and you can test it on a VM by hand. A long `inline` list hides shell logic inside HCL strings, where nothing checks it.

---

## 4. The Connection Block in Detail

The connection block can sit at the resource level, shared by all provisioners, or inside one provisioner to override it. These are the arguments you will actually use.

| Argument | What it does | Default or common value |
|---|---|---|
| type | Protocol to use | ssh (default) or winrm for Windows |
| host | Address to connect to, required | self.private_ip or self.public_ip |
| user | Login user | root for ssh, Administrator for winrm |
| private_key | Key contents, not a path | file(pathexpand(...)) or a sensitive variable |
| port | Port to connect to | 22 for ssh, 5985 for winrm (5986 with https) |
| timeout | How long to keep retrying the connection | 5m |
| script_path | Where the temporary script is written on the server | /tmp/terraform_%RAND%.sh for ssh |
| bastion_host | Jump host for servers in private subnets | Plus bastion_user and bastion_private_key |
| host_key | Expected host key, so the server is verified | Unset means the key is not checked |

For a server in a private subnet, Terraform can hop through a bastion host on its own. No SSH config file is needed.

```hcl
connection {
  type                = "ssh"
  host                = aws_instance.worker.private_ip
  user                = "ubuntu"
  private_key         = var.deploy_ssh_key
  bastion_host        = var.bastion_public_ip
  bastion_user        = "ec2-user"
  bastion_private_key = var.bastion_ssh_key
}
```

*Keys come from sensitive variables set by the CI system, not from files on a laptop.*

> **Note**
> 
> private_key wants the key text itself. Writing private_key = "~/.ssh/id_ed25519" passes the path as if it were a key, and the connection fails with an authentication error.

---

## 5. How remote-exec Runs Your Commands

This is the part that caught Kartik. Once Terraform has a resource ID, the flow below starts. If the SSH port is not reachable yet, Terraform keeps retrying until `timeout` runs out.

![Flow of remote-exec from top to bottom. terraform apply, where the API creates the server. Connect over SSH, which retries until the timeout. Upload the script to script_path, highlighted in yellow. Run the script, with output streaming to you, highlighted in yellow. With exit code 0 the resource is saved as a normal entry in state, shown in black. With a non zero exit the apply fails and the resource is tainted.](../images/terraform-remote-exec/1796031245925-368330141.png)

*Terraform uploads a script, runs it and reads one exit code. Nothing more.*

For `inline`, Terraform writes all your lines into a single temporary file, uploads it to `script_path`, makes it executable and runs it. Without a shebang line of your own, it runs under `/bin/sh`. A plain shell script does not stop when a line fails. It carries on, and the exit code of the whole script is the exit code of the last command.

![How inline commands are judged, from top to bottom. An inline list of five command strings becomes one temporary script with the lines joined in order, highlighted in yellow. On the left path, with no set -e, errors are skipped and the last line decides the result, shown in grey, which leads to creation complete but the server is broken. On the right path, with set -e as the first line, the script stops at the first error and returns a non zero exit, highlighted in yellow, which leads to the apply failing loudly, the resource tainted and the error on screen, shown in black.](../images/terraform-remote-exec/1796031246872-618331110.png)

*Kartik's last line was echo worker ready, which always succeeds.*

That is the whole bug. `echo worker ready` returned 0, so the script returned 0, so Terraform recorded a healthy server. Adding `set -e` as the first line, or using a script file with `set -euo pipefail`, makes the first failure end the script with a non zero exit.

Two other details matter on real servers. On first boot, cloud-init and unattended upgrades often hold the apt lock for a minute or two, so wait for `cloud-init status --wait` before installing packages. And some hardened images mount `/tmp` with `noexec`, which makes every script fail with *Permission denied*; set `script_path` to a folder in the user's home instead.

---

## 6. Kartik's Fix, Done Properly

Kartik moved the setup out of HCL strings into a real script and gave the provisioner a few safety rails. The servers moved to a private subnet, and the self hosted GitLab runner in the same VPC now connects on the private IP.

```hcl
resource "aws_instance" "worker" {
  count                  = var.worker_count
  ami                    = var.ubuntu_ami_id
  instance_type          = "t3.large"
  key_name               = "orders-deploy"
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = [aws_security_group.worker.id]

  connection {
    type        = "ssh"
    host        = self.private_ip
    user        = "ubuntu"
    private_key = var.deploy_ssh_key
    timeout     = "4m"
    script_path = "/home/ubuntu/tf_remote_%RAND%.sh"
  }

  provisioner "remote-exec" {
    script = "${path.module}/scripts/bootstrap-worker.sh"
  }
}
```

*main.tf after the fix. The key comes from a masked CI variable, and the script lives in Git.*

```bash
#!/usr/bin/env bash
set -euo pipefail

cloud-init status --wait > /dev/null || true

sudo DEBIAN_FRONTEND=noninteractive apt-get update -q
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q nginx

sudo tee /etc/nginx/conf.d/orders.conf > /dev/null <<'CONF'
server {
    listen 80 default_server;
    location / {
        proxy_pass http://127.0.0.1:3000;
    }
}
CONF

sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl reload nginx

curl -fsS --retry 10 --retry-delay 3 --retry-connrefused http://127.0.0.1/healthz
echo "worker ready on $(hostname)"
```

*scripts/bootstrap-worker.sh, checked with shellcheck in the pipeline.*

- **set -euo pipefail:** stop on the first failed command, on unset variables and on failures inside pipes.
- **cloud-init status --wait:** blocks until first boot setup finishes, so apt is free. The `|| true` keeps a harmless warning status from stopping the script.
- **nginx -t:** tests the config before reload, so a typo fails the apply instead of breaking nginx.
- **curl -fsS with retries:** the last line proves the server really answers on /healthz through nginx. If it does not, the exit code is non zero and Terraform reports it.

When the lock problem happened again in a test run, the apply failed in red instead of lying. This output is from the runner; your IPs will differ.

```plaintext
aws_instance.worker[4] (remote-exec): Connected!
aws_instance.worker[4] (remote-exec): curl: (22) The requested URL returned error: 502

Error: remote-exec provisioner error

  with aws_instance.worker[4],
  on main.tf line 18, in resource "aws_instance" "worker":
  18:   provisioner "remote-exec" {

error executing "/home/ubuntu/tf_remote_1803394927.sh": Process exited with status 22
```

That 502 was the Node app on port 3000 starting slowly. The tainted instance was replaced on the next apply. A loud failure at apply time beats a silent one during a sale.

> 💡 **What changed for Kartik**
> 
> Same Terraform, same provisioner type. What changed was that the script now fails on the first error, waits for first boot to finish, and ends by proving the server works. At the next sale, four new workers came up in about 6 minutes and all four passed the load balancer health check before any traffic arrived.

---

## 7. Common Myths

**✅ Pros**

- Reality: inline lines become one script, and only its final exit code reaches Terraform unless you add set -e.
- Reality: remote-exec runs only at create time, or at destroy time with when = destroy.
- Reality: a failed creation provisioner leaves the server running and marks it tainted for replacement.
- Reality: the plan shows the resource, never what your commands will change inside it.

**❌ Cons**

- Myth: Terraform checks every inline command and stops at the first failure.
- Myth: editing the inline list updates servers that already exist.
- Myth: a failed remote-exec deletes the server straight away.
- Myth: terraform plan shows what remote-exec is going to install.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No set -e in inline commands | Failed steps are ignored and apply says success | Start with set -e or use a script with set -euo pipefail |
| Installing packages right after boot | apt lock errors from cloud-init or unattended upgrades | Run cloud-init status --wait first |
| Passing a key path to private_key | Authentication fails because the path is not a key | Use file(pathexpand(...)) or a sensitive variable |
| Opening port 22 to 0.0.0.0/0 for CI | SSH exposed to the whole internet | Private IP from a runner in the VPC, or a bastion |
| Ending with echo done | The script always returns 0 | End with a real health check like curl -f |
| Default script_path on a noexec /tmp | Every run fails with Permission denied | Point script_path at the user's home folder |

---

## 9. Interview Questions on This Topic

In the provisioners module, interviewers mostly test whether you understand the failure behaviour, not the syntax.

| Question | What a strong answer includes |
|---|---|
| What does remote-exec do? | Connects over SSH or WinRM after create, uploads a script, runs it, checks the exit code |
| inline vs script vs scripts? | List of strings joined into one script, one local file, or several files in order |
| Why did apply succeed when a command failed? | No set -e, so only the last command's exit code counted |
| How does it reach a private server? | Private IP from inside the VPC, or bastion_host settings in the connection block |
| What happens if remote-exec fails? | Apply errors, the resource stays but is tainted, next apply replaces it |
| How would you rerun it? | terraform apply -replace, or put it in terraform_data with triggers_replace |

#### A weak answer and a strong one

> remote-exec runs commands on the server after Terraform creates it. You put the commands in inline and give it SSH details.

> remote-exec runs after the resource is created. Terraform connects with the connection block, uploads the commands as one temporary script to script_path and runs it, and only the exit code matters. That is why I always start with set -e or use a script file with set -euo pipefail and end with a health check. A failure taints the resource. We once had four servers report success with nginx missing because the last line was an echo; after the fix, failures show up at apply time.

The strong answer explains the mechanism, names the exit code trap and backs it with a real incident. Expect a follow up on taint or on why provisioners are a last resort.

---

## 10. Try This Today

You can try remote-exec for free on your own laptop with a Multipass Ubuntu VM, no cloud account needed. Launch it with your public key in a cloud-init file, then run `multipass info tf-lab` to get its IP address.

```bash
multipass launch 24.04 --name tf-lab --cloud-init lab-init.yaml
multipass info tf-lab
```

*lab-init.yaml only needs an ssh_authorized_keys entry with your public key.*

```hcl
variable "lab_ip" {
  type = string
}

resource "terraform_data" "lab" {
  input = var.lab_ip

  connection {
    type        = "ssh"
    host        = self.input
    user        = "ubuntu"
    private_key = file(pathexpand("~/.ssh/id_ed25519"))
  }

  provisioner "remote-exec" {
    inline = [
      "set -e",
      "uname -r",
      "df -h /",
      "false",
      "echo you will not see this line",
    ]
  }
}
```

*main.tf in an empty folder. The false line fails on purpose.*

1. Run `terraform init`, then `terraform apply -var lab_ip=YOUR_VM_IP`, and read the connection lines and the error.
2. Run `terraform plan -var lab_ip=YOUR_VM_IP` and find the line saying the resource is tainted.
3. Delete the `set -e` line and apply again. Watch the replacement succeed even though `false` still fails.
4. Put `set -e` back, delete the `false` line, and run `terraform apply -replace=terraform_data.lab` to rerun it cleanly.
5. When you are done, run `multipass delete --purge tf-lab`.

---

## 11. Key Takeaways

- remote-exec connects after a resource is created, uploads your commands as a script and runs them on the machine.
- Use exactly one of inline, script or scripts; a script file you can lint is usually the better choice.
- Terraform reads only the final exit code, so start with set -e and end with a real health check.
- The connection block needs the key contents, a reachable host and, for private servers, a runner in the VPC or a bastion.
- A failed remote-exec taints the resource, and the next apply replaces it.
- Next up is **File Provisioner**, which shows how to copy files and folders onto a new server and the trailing slash rule that trips up almost everyone.
