# File Provisioner

*Terraform › Provisioners (Interview Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-file-provisioner

Charvi was a cloud engineer at a diagnostics lab chain in Chennai with about 40 collection centres. Every morning at 6 AM, five report servers on AWS generated PDF test reports for patients and doctors. The servers were built by Terraform, and a `file` provisioner copied a folder of YAML config onto each one. Charvi had added a new timezone setting to that folder and rebuilt all five servers on a Sunday night.

By 9 AM on Monday the helpdesk had 60 angry calls. About 1,200 reports showed sample collection times five and a half hours early, so a sample taken at 8:15 AM looked like it had been taken at 2:45 AM. Doctors started asking whether samples had been mislabelled. Charvi logged in and found the reason in under a minute: the config had landed at `/opt/reports/config/config/app.yaml`, one folder deeper than the app looked. The app found nothing, fell back to its defaults and printed every time in UTC.

One missing slash had caused all of it. This lesson explains how the `file` provisioner decides where things land, why uploads to system folders fail, and how Charvi rebuilt it so the same mistake could not happen again.

![Map of this topic. At the top is File Provisioner, shown in black. Below it are six parts in a dashed box: the core idea, copy files to the server. Three arguments, source, content and destination. The trailing slash rule, folder or its contents. Permissions, stage then sudo install. Charvi's fix, right paths and right owner. And interview questions, what they really ask.](../images/terraform-file-provisioner/1796031424258-505574623.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the File Provisioner Is

> 💡 **In one line**
> 
> The file provisioner copies a file, a folder or a generated string from the machine running Terraform onto a newly created resource, using the resource's connection block, and it never runs or unpacks anything it copies.

It is one of the three built in provisioners, next to `local-exec` and `remote-exec`. Like `remote-exec`, it needs a `connection` block, because Terraform has to reach inside the server. Over SSH it uses `scp` on the server side, and over WinRM it uses PowerShell to write the file.

It runs once, when the resource is created, in the order it appears among the other provisioners. Change a file in your repo later and nothing happens to servers that already exist. That rule is the same for every provisioner, and it matters a lot for config files.

> The file provisioner moves bytes. It does not check them, run them or fix their permissions.

---

## 2. The Three Arguments

| Argument | What it takes | Notes |
|---|---|---|
| source | A local file or folder path | Relative paths are from where Terraform runs, so prefer ${path.module} |
| content | A string, often from templatefile() | Written as one file at destination. Cannot be used with source |
| destination | A path on the remote machine, required | Passed as is to the remote side, so it follows the server's rules |

You set either `source` or `content`, never both. The destination is not checked by Terraform at all. Over SSH it is handed to `scp` on the server, which starts in the login user's home folder, so a relative destination like `app.env` lands in `/home/ubuntu/app.env`. Over WinRM, always use absolute Windows paths.

---

## 3. Copying a Single File

Here is the simplest useful case: one logrotate rule for the report logs, copied to the home folder of the login user.

```hcl
resource "aws_instance" "reports" {
  count                  = 5
  ami                    = var.reports_ami_id
  instance_type          = "t3.medium"
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = [aws_security_group.reports.id]

  connection {
    type        = "ssh"
    host        = self.private_ip
    user        = "ubuntu"
    private_key = var.deploy_ssh_key
  }

  provisioner "file" {
    source      = "${path.module}/files/logrotate-reports"
    destination = "/home/ubuntu/logrotate-reports"
  }
}
```

*The key comes from a sensitive variable set in CI, and the server is reached on its private IP.*

The apply output is short, because the file provisioner prints only its start line. This is from a GitLab runner in the same VPC; IDs will differ.

```plaintext
aws_instance.reports[0]: Creating...
aws_instance.reports[0]: Still creating... [00m20s elapsed]
aws_instance.reports[0]: Provisioning with 'file'...
aws_instance.reports[0]: Creation complete after 41s [id=i-04c8be21d97a3f5e0]
```

If the target folder does not exist, or the login user cannot write there, the upload fails and the resource is tainted, just like a failed `remote-exec`. The error comes from `scp` on the server.

```plaintext
Error: file provisioner error

  with aws_instance.reports[0],
  on main.tf line 15, in resource "aws_instance" "reports":
  15:   provisioner "file" {

Upload failed: scp: /etc/logrotate.d/reports: Permission denied
```

*What you see when the destination is /etc/logrotate.d/reports and the user is ubuntu. Trimmed.*

---

## 4. Copying Folders: The Trailing Slash Rule

When `source` is a folder, one character decides what lands on the server. This is the rule that caught Charvi.

![Two cases for copying a folder, both with the destination /home/ubuntu/stage, shown in black at the top. On the left, source equals config with no trailing slash, which copies the folder itself, so the file ends up at stage/config/app.yaml. On the right, highlighted in yellow, source equals config/ with a trailing slash, which copies only the contents, so the file ends up at stage/app.yaml.](../images/terraform-file-provisioner/1796031426515-446444179.png)

*No slash copies the folder. A trailing slash copies what is inside it.*

| source | destination | Where app.yaml ends up |
|---|---|---|
| config | /home/ubuntu/stage | /home/ubuntu/stage/config/app.yaml |
| config/ | /home/ubuntu/stage | /home/ubuntu/stage/app.yaml |
| config | /opt/reports/config | /opt/reports/config/config/app.yaml (Charvi's bug) |
| config/ | /opt/reports/config | /opt/reports/config/app.yaml |

There is one more catch. Over SSH, the destination folder must already exist when you upload a folder. Create it first with a small `remote-exec` step such as `mkdir -p /home/ubuntu/stage`. WinRM creates it for you, which is why a config that works on Windows can fail on Linux.

> **Note**
> 
> Charvi's image had made /opt/reports/config exist and writable by the ubuntu user. So the upload succeeded, the apply was green, and the folder quietly landed one level too deep. A failure would have been kinder.

---

## 5. Permissions: Why Uploads to /etc Fail

The `scp` process on the server runs as the user in the connection block. There is no `sudo` option on the file provisioner. So you cannot write straight into `/etc`, `/opt` or any folder owned by root, and you cannot set the owner or mode of the file.

The standard pattern is two steps: upload to a staging folder the login user owns, then let `remote-exec` move the files into place with `sudo install`, which copies and sets owner, group and mode in one command.

![Flow from top to bottom. Local files on a laptop or CI runner go to the file provisioner, which copies them with scp as the ubuntu user. They land in a staging folder, /home/ubuntu/stage, highlighted in yellow. Then remote-exec runs sudo install, which sets the owner, highlighted in yellow. The files reach their final location under /opt/reports, owned by the reports user, shown in black.](../images/terraform-file-provisioner/1796031427365-241755104.png)

*Upload where you are allowed, then install where the app needs it.*

- **install -d -o reports -g reports -m 0750:** creates a folder with that owner, group and mode.
- **install -o reports -g reports -m 0640 FILES DIR:** copies files into the folder and sets ownership and mode at the same time.
- **Why not cp:** `cp` under sudo leaves the files owned by root with whatever mode they had, so the app user may not be able to read them.

---

## 6. content and templatefile

Some files differ per server or per environment: an env file, a region name, an endpoint. Instead of keeping five copies in Git, generate the file with `content` and `templatefile()`.

```plaintext
TZ=${tz}
CLINIC_REGION=${clinic_region}
REPORTS_CONFIG_DIR=/opt/reports/config
```

*templates/reports.env.tftpl. Terraform fills in the ${...} values.*

```hcl
provisioner "file" {
  content = templatefile("${path.module}/templates/reports.env.tftpl", {
    clinic_region = var.clinic_region
    tz            = "Asia/Kolkata"
  })
  destination = "/home/ubuntu/stage/reports.env"
}
```

*content always writes a single file at destination, so give a full file path, not a folder.*

Keep real secrets out of these files where you can. A password written by the file provisioner sits in plain text on the server disk. Let the app read it at start up from AWS Secrets Manager or SSM Parameter Store instead.

---

## 7. Charvi's Fix, Done Properly

Charvi rewrote the provisioners in four clear steps: make the staging folder, upload the folder contents with a trailing slash, generate the env file, then install everything with the right owner and check the service.

```hcl
resource "aws_instance" "reports" {
  count                  = 5
  ami                    = var.reports_ami_id
  instance_type          = "t3.medium"
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = [aws_security_group.reports.id]

  connection {
    type        = "ssh"
    host        = self.private_ip
    user        = "ubuntu"
    private_key = var.deploy_ssh_key
  }

  provisioner "remote-exec" {
    inline = ["mkdir -p /home/ubuntu/stage/config"]
  }

  provisioner "file" {
    source      = "${path.module}/config/"
    destination = "/home/ubuntu/stage/config"
  }

  provisioner "file" {
    content = templatefile("${path.module}/templates/reports.env.tftpl", {
      clinic_region = var.clinic_region
      tz            = "Asia/Kolkata"
    })
    destination = "/home/ubuntu/stage/reports.env"
  }

  provisioner "remote-exec" {
    inline = [
      "set -e",
      "sudo install -d -o reports -g reports -m 0750 /opt/reports/config",
      "sudo install -o reports -g reports -m 0640 /home/ubuntu/stage/config/* /opt/reports/config/",
      "sudo install -o root -g reports -m 0640 /home/ubuntu/stage/reports.env /etc/reports.env",
      "rm -rf /home/ubuntu/stage",
      "sudo systemctl restart reports",
      "sudo systemctl is-active reports",
    ]
  }
}
```

*Provisioners run top to bottom, so the folder exists before the upload and the files exist before the install.*

Charvi also went back to the image itself and removed the write access the ubuntu user had on `/opt/reports`. Now a wrong path fails loudly instead of landing somewhere unexpected. A test apply in staging printed this; IDs will differ.

```plaintext
aws_instance.reports[2]: Provisioning with 'remote-exec'...
aws_instance.reports[2] (remote-exec): Connected!
aws_instance.reports[2]: Provisioning with 'file'...
aws_instance.reports[2]: Provisioning with 'file'...
aws_instance.reports[2]: Provisioning with 'remote-exec'...
aws_instance.reports[2] (remote-exec): Connected!
aws_instance.reports[2] (remote-exec): active
aws_instance.reports[2]: Creation complete after 1m07s [id=i-0e3f71a5c28d9b604]
```

```bash
sudo ls -l /opt/reports/config
grep TZ /etc/reports.env
```

*Run on one server after the apply to confirm the layout, owner and timezone.*

```plaintext
total 8
-rw-r----- 1 reports reports 912 Nov 24 22:41 app.yaml
-rw-r----- 1 reports reports 344 Nov 24 22:41 printers.yaml
TZ=Asia/Kolkata
```

> 💡 **What changed for Charvi**
> 
> The same five servers and the same YAML files. What changed was a trailing slash, a staging folder the login user owns, and sudo install setting the real owner. The next Monday, 1,300 reports went out with correct IST times, and nobody at the helpdesk had to explain timezones to a doctor.

---

## 8. Common Myths

**✅ Pros**

- Reality: it only copies. Anything that needs running, unpacking or a chmod needs remote-exec after it.
- Reality: it runs as the connection user, so root owned folders need a staging step and sudo install.
- Reality: it runs only at create time, so later edits never reach existing servers.
- Reality: a trailing slash on source changes whether the folder or only its contents is copied.

**❌ Cons**

- Myth: the file provisioner can run the script it copies.
- Myth: it can write anywhere because Terraform has admin rights.
- Myth: editing a config file in Git updates every server on the next apply.
- Myth: config and config/ mean the same thing as a source.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Missing trailing slash on a folder source | Files land one folder too deep | Use config/ when you want only the contents |
| Uploading straight to /etc or /opt | scp fails with Permission denied | Stage in the home folder, then sudo install |
| Uploading a folder to a path that does not exist | The upload fails over SSH | mkdir -p in a remote-exec step first |
| Using a bare relative source path | Breaks when run from another folder or a module | Build paths with ${path.module} |
| Copying passwords in env files | Secrets sit in plain text on disk | Fetch them at start up from Secrets Manager or SSM |
| Setting both source and content | Terraform rejects the configuration | Pick one: a real file, or a generated string |

---

## 10. Interview Questions on This Topic

Interviewers like the trailing slash and permissions questions because they show whether someone has actually used it.

| Question | What a strong answer includes |
|---|---|
| What does the file provisioner do? | Copies a file, folder or string to the resource over the connection block, at create time |
| source vs content? | A local path versus a string written as one file; you cannot set both |
| What does a trailing slash change? | config copies the folder itself, config/ copies only its contents |
| Why does uploading to /etc fail? | scp runs as the connection user, so stage in home and sudo install |
| Does it rerun when the file changes? | No, only when the resource is created or replaced |
| Is it safe for secrets? | They end up in plain text on disk; prefer a secrets manager read at runtime |

#### A weak answer and a strong one

> The file provisioner copies files from local to the remote server. You give it source and destination.

> It copies a file, a folder or a generated string onto the resource when it is created, over the same SSH or WinRM connection that remote-exec uses. It runs as the connection user, so I stage files in the home folder and use remote-exec with sudo install to set owner and mode. For folders the trailing slash matters: config copies the folder, config/ copies its contents. We once shipped config one level too deep because of that, and 1,200 reports printed UTC times.

The strong answer covers mechanism, permissions and the slash rule, and ends with a real incident. A likely follow up is why you might avoid provisioners entirely, which is two lessons ahead.

---

## 11. Try This Today

Try the trailing slash rule for free on a local Multipass Ubuntu VM, using the same setup as the remote-exec lesson. Make a folder named `site` next to `main.tf` with one file, `index.html`, inside it.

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
    inline = ["mkdir -p /home/ubuntu/a /home/ubuntu/b"]
  }

  provisioner "file" {
    source      = "${path.module}/site"
    destination = "/home/ubuntu/a"
  }

  provisioner "file" {
    source      = "${path.module}/site/"
    destination = "/home/ubuntu/b"
  }

  provisioner "file" {
    content     = "uploaded by terraform\n"
    destination = "/home/ubuntu/stamp.txt"
  }
}
```

*main.tf. The same folder is uploaded twice, once without and once with a trailing slash.*

1. Run `terraform init`, then `terraform apply -var lab_ip=YOUR_VM_IP`.
2. Run `multipass exec tf-lab -- find /home/ubuntu/a /home/ubuntu/b -type f` and compare the two paths.
3. Change the destination of the content block to `/etc/stamp.txt` and run `terraform apply -replace=terraform_data.lab -var lab_ip=YOUR_VM_IP`. Read the Permission denied error.
4. Fix it with a staging path and a `sudo install` line in a final remote-exec step.
5. Clean up with `multipass delete --purge tf-lab`.

```plaintext
/home/ubuntu/a/site/index.html
/home/ubuntu/b/index.html
```

*What step 2 prints on the VM.*

---

## 12. Key Takeaways

- The file provisioner copies a file, folder or generated string onto a new resource over its connection block.
- Set source or content, never both, and always set destination.
- config copies the folder, config/ copies its contents, and over SSH the target folder must already exist.
- Uploads run as the connection user, so stage in the home folder and finish with sudo install.
- It runs only at create time and never fixes ownership, so pair it with a checked remote-exec step.
- Next up is **When to Use**, which sorts the few cases where a provisioner is the right tool from the many where it is not.
