# User Data

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-user-data

Kartik ran infrastructure for a logistics startup in Ahmedabad whose tracking API followed about 3,000 trucks across Gujarat and Rajasthan. Every new EC2 instance for that API needed the same routine after launch: SSH in, install Java, copy the latest jar from S3, write a config file with the database details, create a systemd service and start it. Done carefully, it took 25 minutes per server.

In the week before Diwali, truck pings tripled and the team needed six more servers within the hour. Kartik pasted a quick bash script into the *User data* box while launching them. The instances came up green in the console, but none of them served a single request. After 90 minutes of confusion the cause turned out to be one wrong package name, `java-17`, which does not exist on Amazon Linux 2023. The script printed an error, carried on, and never started the app. Worse, the database password was sitting in the script in plain text. Kartik had never heard of `/var/log/cloud-init-output.log`, which had the answer in its first few lines.

![Map of this topic. At the top is a black header node, User Data, pointing to six parts. What user data is, a first boot script. What happens at boot, cloud-init runs it. Scripts and cloud-config, bash or YAML. Debugging boot with the cloud-init logs. Bake or bootstrap, AMI versus user data. And interview questions, what they really ask.](../images/aws-user-data/1796032874599-30145668.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What User Data Actually Is

> 💡 **In one line**
> 
> User data is a script or a cloud-config file that you attach to an EC2 instance at launch, and that the instance runs automatically as root the first time it boots, so it can install software and configure itself without anyone logging in.

The AMI decides what is already on the disk. The launch template decides the size, network and permissions. User data is the last mile: the few commands that turn a generic machine into *this* server for *this* environment, such as pulling version 2.14.0 of the app and pointing it at the production database.

| Fact | Detail |
|---|---|
| Size limit | 16 KB of raw data, before base64 encoding |
| Who runs it | cloud-init on Linux AMIs, EC2Launch v2 on Windows AMIs |
| Runs as | root, so no sudo is needed inside the script |
| When | Once, on the first boot of each instance, by default |
| Formats | A shell script starting with #! or a YAML file starting with #cloud-config |
| Where it is stored | In the instance metadata, readable from inside the instance |
| Encrypted? | No, treat it as visible to anyone with access to the instance |

---

## 2. What Happens at Boot

User data is not magic. It is just data that the instance fetches from the **instance metadata service** at `169.254.169.254`, and a boot time tool called **cloud-init** decides what to do with it.

![Boot flow in two rows. Top row from left to right: launch with user data attached. Boot, where cloud-init starts. Fetch user data from the metadata service, highlighted in yellow. Bottom row: check the type, a script or cloud-config. Run as root, once per instance, highlighted in yellow. Instance ready, app running and log written, shown as the black final node.](../images/aws-user-data/1796032875327-225369358.png)

*cloud-init fetches the user data, works out its format and runs it near the end of boot.*

- **Fetch:** cloud-init reads the user data from the metadata service and saves a copy under `/var/lib/cloud/instance/`.
- **Detect the format:** a file starting with `#!` is run as a script; a file starting with `#cloud-config` is parsed as YAML directives.
- **Run once:** cloud-init remembers the instance ID. On a reboot of the same instance the script does not run again.
- **Log:** everything the script prints lands in `/var/log/cloud-init-output.log`.

If you need something on every boot, put an executable script in `/var/lib/cloud/scripts/per-boot/`, or better, make it a systemd service. Keep user data for first boot setup.

---

## 3. Writing a User Data Script That Fails Loudly

This is the script Kartik should have written. It runs on Amazon Linux 2023 with an instance profile that can read the jar from S3 and two parameters from Systems Manager Parameter Store.

```bash
#!/bin/bash
set -euo pipefail
exec > >(tee -a /var/log/user-data.log) 2>&1

APP_DIR=/opt/tracker
REGION=ap-south-1

dnf install -y java-17-amazon-corretto-headless

useradd --system --home-dir "$APP_DIR" --shell /sbin/nologin tracker
mkdir -p "$APP_DIR"
aws s3 cp s3://tracker-artifacts-prod/tracker/tracker-2.14.0.jar "$APP_DIR/tracker.jar"

DB_URL=$(aws ssm get-parameter --region "$REGION" --name /prod/tracker/db-url \
  --query Parameter.Value --output text)
DB_PASSWORD=$(aws ssm get-parameter --region "$REGION" --name /prod/tracker/db-password \
  --with-decryption --query Parameter.Value --output text)

cat > "$APP_DIR/app.env" <<EOF
DB_URL=$DB_URL
DB_PASSWORD=$DB_PASSWORD
EOF
chmod 600 "$APP_DIR/app.env"
chown -R tracker:tracker "$APP_DIR"

cat > /etc/systemd/system/tracker.service <<'EOF'
[Unit]
Description=Truck tracking API
After=network-online.target
Wants=network-online.target

[Service]
User=tracker
EnvironmentFile=/opt/tracker/app.env
ExecStart=/usr/bin/java -Xmx2g -jar /opt/tracker/tracker.jar
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now tracker
```

*Installs Java, downloads the jar, reads config from Parameter Store, and runs the app as a systemd service under its own user.*

- **set -euo pipefail:** stop at the first failed command, unset variable or failed pipe. Without it, Kartik's script ignored the bad package and kept going.
- **exec > >(tee ...):** copies all output into `/var/log/user-data.log` as well as the cloud-init log.
- **No set -x here:** tracing would print the database password into the logs. Use it only in scripts without secrets.
- **Secrets from Parameter Store:** the password is fetched at boot through the IAM role, so it never appears in the user data itself.

#### Attaching it

With `run-instances`, the AWS CLI base64 encodes the file for you:

```bash
aws ec2 run-instances \
  --image-id ami-0c7d9a1b2e3f45678 \
  --instance-type t3.small \
  --iam-instance-profile Name=tracker-profile \
  --subnet-id subnet-0d4e5f6a7b8c9d0e1 \
  --user-data file://user-data.sh \
  --query 'Instances[0].InstanceId' \
  --output text
```

```plaintext
i-0c41d7e9a2b3f5867
```

Inside a launch template the `UserData` field must already be base64 encoded. On a Linux shell:

```bash
aws ec2 create-launch-template-version \
  --launch-template-name tracker-api \
  --source-version 2 \
  --version-description "bootstrap with user data" \
  --launch-template-data "{\"UserData\":\"$(base64 -w0 user-data.sh)\"}"
```

*`base64 -w0` prints the encoded file on one line. In Terraform, use `user_data = base64encode(file("user-data.sh"))`.*

---

## 4. Cloud-config: The YAML Way

For simple setups, cloud-config is often cleaner than bash. You declare what you want and cloud-init does it.

```yaml
#cloud-config
package_update: true
packages:
  - nginx
write_files:
  - path: /usr/share/nginx/html/health
    content: |
      ok
    permissions: "0644"
runcmd:
  - systemctl enable --now nginx
```

*The first line must be exactly `#cloud-config`. Without it, cloud-init does not treat the file as cloud-config.*

- **package_update and packages:** refresh the package index and install packages using the distribution's package manager.
- **write_files:** create files with exact content and permissions.
- **runcmd:** commands run near the end of boot, in order, as root.

Rule of thumb: cloud-config for packages, files and a couple of commands; a bash script when you need logic, loops or error handling.

---

## 5. Debugging Boot: Where the Answers Are

When an instance is running but the app is not, check cloud-init before anything else. On the instance:

```bash
cloud-init status --wait
```

*Waits until cloud-init finishes, then prints the result.*

On Kartik's broken instance the output looked like this:

```plaintext
status: error
```

```bash
sudo grep -n -i -E -m 5 'error|not found' /var/log/cloud-init-output.log
```

*The first errors in the script output usually point straight at the cause.*

```plaintext
14:Error: Unable to find a match: java-17
38:/var/lib/cloud/instance/scripts/part-001: line 12: java: command not found
```

You can also see exactly what user data the instance received. From inside, using IMDSv2:

```bash
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/user-data | head -3
```

*Gets a session token, then reads the first three lines of the user data.*

```plaintext
#!/bin/bash
set -euo pipefail
exec > >(tee -a /var/log/user-data.log) 2>&1
```

From your laptop, without logging in, `aws ec2 describe-instance-attribute --instance-id i-0c41d7e9a2b3f5867 --attribute userData` returns it base64 encoded, and `aws ec2 get-console-output --instance-id i-0c41d7e9a2b3f5867 --latest --output text` shows the boot console, which helps when SSH itself is broken.

> **Note**
> 
> Changing user data on an existing instance needs a stop, a `modify-instance-attribute` call and a start. Even then a normal first boot script will not run again, because cloud-init already finished for that instance ID. In practice you launch a fresh instance instead.

---

## 6. Bake or Bootstrap: AMI vs User Data

Every team ends up asking how much goes into the AMI and how much into user data. Too much in user data means slow, fragile boots. Too much in the AMI means rebuilding an image for every config change.

![Decision diagram. A black header node, a new setting or package, asks where should it live. It splits into three columns. Heavy and stable things such as Java, agents and OS patches lead to bake into the AMI, for fast tested boots. Small per environment things such as app version and config lead to user data, which runs at first boot. Secret values such as passwords and API keys lead to Parameter Store, read at boot by the IAM role. The three outcomes are yellow.](../images/aws-user-data/1796032876190-976120803.png)

*Heavy things in the image, light things in user data, secrets in a secret store.*

|  | Bake into AMI | User data at boot |
|---|---|---|
| Boot time | Fast, software is already there | Slower, installs happen on every launch |
| Changing it | Build and test a new AMI | Edit the script and create a new template version |
| Depends on outside services at boot | Little | Package repos, S3, Parameter Store must be reachable |
| Best for | Runtimes, agents, OS hardening | App version, environment settings, registration |
| Risk | Stale AMIs if nobody rebuilds | A repo outage can break scale out |

---

## 7. Kartik's Festive Week, Done Properly

After Diwali, Kartik reworked the setup so that the next spike would be boring.

1. **Bake the heavy parts:** Java 17 and the CloudWatch agent went into the golden AMI, so boot no longer depends on the package repo for them.
2. **Keep user data small:** the script only downloads the jar, reads two parameters and starts the service.
3. **Move the secret:** the database password moved to a SecureString in Parameter Store, readable only by the instance role.
4. **Fail loudly:** `set -euo pipefail` and a log file, so a bad line stops the script with a clear error.
5. **Version it:** the script lives in Git and goes into the launch template through Terraform with `base64encode()`.
6. **Check health:** the load balancer checks `/health` on the app, not just whether the instance is running.

> 💡 **What changed**
> 
> A new tracking server now goes from launch to serving traffic in about 3 minutes with nobody logged in. During the next sale season Kartik added eight servers from a phone, and when one version of the jar had a bug, the cloud-init log showed the failing line within a minute.

---

## 8. Common Myths

**✅ Pros**

- Reality: by default user data runs once per instance, not on every reboot.
- Reality: user data is not encrypted; secrets belong in Parameter Store or Secrets Manager.
- Reality: a running instance can still be broken; cloud-init status tells you if setup worked.
- Reality: user data and AMIs work together; most teams use both.

**❌ Cons**

- Myth: user data runs every time the server starts.
- Myth: user data is a safe place for passwords because only AWS can see it.
- Myth: if the console shows 2/2 checks passed, the setup script worked.
- Myth: once you use user data you never need custom AMIs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No set -e in the script | Errors are ignored and the app silently never starts | Start with set -euo pipefail |
| Passwords in user data | Anyone with instance access can read them | Fetch secrets from Parameter Store at boot |
| Adding sudo everywhere | Harmless but shows the script was never understood | Remember user data already runs as root |
| Plain text UserData in a launch template | The API rejects it or nothing runs | Base64 encode it first |
| Huge install scripts | Slow boots that break when a repo is down | Bake heavy software into the AMI |
| Debugging by guessing | Hours lost on an instance that looks healthy | Read cloud-init status and cloud-init-output.log first |

---

## 10. Interview Questions on This Topic

User data questions often come up as a debugging scenario rather than a definition.

| Question | What a strong answer includes |
|---|---|
| What is EC2 user data? | A script or cloud-config run by cloud-init as root on first boot |
| Does it run on every reboot? | No, once per instance by default; per-boot scripts or systemd for every boot |
| Instance is up but the app is not. How do you debug? | cloud-init status, cloud-init-output.log, metadata user-data, console output |
| How do you pass secrets? | Not in user data; IAM role plus Parameter Store or Secrets Manager at boot |
| User data vs custom AMI? | Bake heavy stable software, bootstrap light per environment config |

#### A weak answer and a strong one

> User data is a script that runs when the instance starts. We use it to install software.

> User data is a script or cloud-config that cloud-init fetches from the metadata service and runs as root on the first boot of each instance, with a 16 KB limit. I keep it small: the AMI already has Java and agents, and user data pulls the app version and reads secrets from Parameter Store through the instance role. Scripts use set -euo pipefail, and when a boot fails I check cloud-init status and /var/log/cloud-init-output.log before anything else.

The strong answer covers how it runs, its limits, where secrets go, and a real debugging habit.

---

## 11. Try This Today

This works on the AWS free tier with a `t3.micro` or other free tier eligible instance and an Amazon Linux 2023 AMI.

- **Write:** the cloud-config from section 4 into a file called `web.yaml`.
- **Launch:** an instance with `--user-data file://web.yaml` and a security group that allows port 80 from your IP.
- **Verify:** open `http://PUBLIC_IP/health` in a browser and expect *ok*.
- **Break it:** launch another instance with a misspelt package name, then run `cloud-init status` and find the error in `/var/log/cloud-init-output.log`.
- **Clean up:** terminate both instances.

---

## 12. Key Takeaways

- User data is a script or cloud-config that cloud-init runs as root on an instance's first boot.
- It is limited to 16 KB, is not encrypted, and should never hold secrets.
- Use set -euo pipefail so a broken line stops the script instead of hiding.
- cloud-init status and /var/log/cloud-init-output.log answer most boot problems in minutes.
- Bake heavy stable software into the AMI and keep user data small and environment specific.
- Next up is **Auto Scaling Groups**, which uses a launch template and its user data to keep the right number of healthy instances running on its own.
