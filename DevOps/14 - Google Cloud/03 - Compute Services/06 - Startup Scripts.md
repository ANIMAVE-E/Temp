# Startup Scripts

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-startup-scripts

Ved worked on the platform team of a logistics startup in Hyderabad that tracked about 40,000 parcels a day. The tracking API ran on Compute Engine VMs in the Delhi region. Every new VM meant the same routine: SSH in, install Java and nginx, copy the release jar from a Cloud Storage bucket, set up the systemd unit and restart. About 25 minutes per VM, and the steps lived only in Ved's head and an old chat message.

So Ved wrote a startup script and put it in the instance template. During a festive sale evening, four new VMs booted and none of them served traffic. The script tried to download the jar, the VM's service account had no read access to the bucket, and because the script had no error handling it carried on and started a service with no jar. For about 70 minutes customers saw "tracking unavailable", while Ved SSHed from VM to VM guessing. The answer was sitting in a log the whole time. Ved just did not know where to look.

![Map of this topic. At the top is Startup Scripts in a black box. Below it are six parts: what a startup script is, code that runs at boot. How it runs, through the metadata server and guest agent. Where scripts live, inline, as a file or at a bucket URL. Reading the logs, with journalctl and the serial port. Safe to rerun, idempotent scripts. And interview questions, what they really ask.](../images/gcp-startup-scripts/1796026655187-685148050.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Startup Script Is

> 💡 **In one line**
> 
> A startup script is a script stored in a Compute Engine VM's metadata that the Google guest agent runs as root every time the VM boots, used to install software, pull configuration and start services without anyone logging in.

You attach it through metadata, either on one VM or in an instance template, so every VM created from that template configures itself. No extra tools are needed: a bash script on Linux or a PowerShell script on Windows.

The most important fact for beginners: a startup script runs on **every boot**, not only the first one. Stop and start a VM, or let a managed instance group recreate it, and the script runs again. That single detail shapes how you should write it, as you will see in section 6.

---

## 2. How a Startup Script Runs

No magic is involved. Google's public Linux images ship with the guest environment, which includes a small program that reads metadata and runs your script.

![Top row from left to right: VM boots, on every start. Guest agent, its startup unit runs. Metadata server, sends the script, in yellow. Second row: script runs as root after the network is up, in yellow, then output logged to the journal and serial port, in black.](../images/gcp-startup-scripts/1796026656262-52248588.png)

*Every boot, the guest agent fetches the script from the metadata server and runs it as root.*

- **Metadata server:** a special endpoint at `metadata.google.internal` that each VM can query for its own details, including custom keys you set.
- **Guest agent:** on Debian, Ubuntu, RHEL and other Google images, a systemd unit named `google-startup-scripts.service` runs `google_metadata_script_runner`, which fetches and executes the script.
- **Runs as root:** so it can install packages and write to `/etc`. It also means a careless line can damage the system.
- **Logs:** everything the script prints goes to the systemd journal and the serial console, which you can read without SSH.

You can see exactly what the agent sees by asking the metadata server yourself from inside a VM. The `Metadata-Flavor: Google` header is required; without it the server refuses the request.

```bash
curl -s -H "Metadata-Flavor: Google" \
  "http://metadata.google.internal/computeMetadata/v1/instance/attributes/startup-script"
```

---

## 3. Your First Startup Script

Save this as `startup.sh` on your laptop or in Cloud Shell. It installs nginx and writes a page that shows which VM answered.

```bash
#!/bin/bash
set -euo pipefail
apt-get update
apt-get install -y nginx
HOST=$(hostname)
echo "<h1>Served by ${HOST}</h1>" > /var/www/html/index.html
systemctl enable --now nginx
```

*Passes shellcheck. set -euo pipefail stops the script at the first failure.*

Now create a VM that carries the script in its metadata. `--metadata-from-file` reads the local file and stores its text under the `startup-script` key.

```bash
gcloud compute instances create web-1 \
  --zone=asia-south2-a \
  --machine-type=e2-small \
  --image-family=debian-12 \
  --image-project=debian-cloud \
  --tags=http-server \
  --metadata-from-file=startup-script=startup.sh
```

About a minute after the VM shows RUNNING, the page answers. From Cloud Shell, with the VM's external IP, the output looks like this; your IP will differ.

```bash
curl -s http://34.131.88.20
```

```plaintext
<h1>Served by web-1</h1>
```

To add or change the script on a VM that already exists, update its metadata. The new script runs on the next boot, or straight away if you rerun it by hand as shown in section 5.

```bash
gcloud compute instances add-metadata web-1 \
  --zone=asia-south2-a \
  --metadata-from-file=startup-script=startup.sh
```

---

## 4. Where Scripts Can Live, and Shutdown Scripts

A metadata value can be at most 256 KB, which is plenty for a bootstrap script but not for a big installer. For longer scripts, or one script shared by many templates, store it in Cloud Storage and point to it with a URL key. The VM's service account then needs read access to that object.

| Metadata key | OS | When it runs |
|---|---|---|
| startup-script | Linux | Every boot, script text stored in metadata |
| startup-script-url | Linux | Every boot, script fetched from gs:// or https |
| shutdown-script | Linux | On stop, restart or Spot preemption, best effort |
| windows-startup-script-ps1 | Windows | Every boot, PowerShell |
| sysprep-specialize-script-ps1 | Windows | Once, during first boot setup |
| windows-shutdown-script-ps1 | Windows | On shutdown, PowerShell |

```bash
gcloud compute instances create web-2 \
  --zone=asia-south2-a \
  --image-family=debian-12 \
  --image-project=debian-cloud \
  --metadata=startup-script-url=gs://ved-tracking-releases/bootstrap.sh
```

*The script lives in the bucket, so updating the file updates every VM on its next boot.*

#### Shutdown scripts

A shutdown script runs when the VM is stopped or restarted, and when a Spot VM is preempted. It is best effort: Compute Engine gives it a limited window, roughly 90 seconds for a normal stop and about 30 seconds on preemption, and a hard reset skips it. Use it for quick work like draining connections or uploading the last logs, never for anything that must happen.

```bash
#!/bin/bash
curl -sf -X POST "http://localhost:8080/admin/drain" || true
sleep 20
journalctl -u tracker --since "-10min" | gzip > "/tmp/tracker-$(hostname).log.gz"
gcloud storage cp "/tmp/tracker-$(hostname).log.gz" gs://ved-tracking-logs/shutdown/
```

*A short shutdown script: drain, wait, ship the last ten minutes of logs.*

---

## 5. Reading the Logs When a Script Fails

This is the section Ved needed on sale night. When a VM boots but the app is missing, follow the same path every time.

![A black box at the top: app missing on new VM, port 8080 not answering. It leads to read the script log with journalctl or the serial port. Then a yellow decision: exit status? If non zero, read the first error, such as permission, typo or network, then fix and rerun with google_metadata_script_runner, in yellow. If zero, the script was fine and you check the app service.](../images/gcp-startup-scripts/1796026657125-525895493.png)

*The exit status in the log tells you whether to blame the script or the app.*

If you can SSH in, read the journal for the startup unit. On a Debian 12 VM the output looks like this; your timestamps, PIDs and agent version will differ.

```bash
sudo journalctl -u google-startup-scripts.service --no-pager
```

```plaintext
Nov 30 21:04:11 tracker-5 google_metadata_script_runner[702]: Starting startup scripts (version 20251024.00).
Nov 30 21:04:11 tracker-5 google_metadata_script_runner[702]: Found startup-script in metadata.
Nov 30 21:04:13 tracker-5 google_metadata_script_runner[702]: startup-script: ERROR: (gcloud.storage.cp) HTTPError 403: tracker-sa@logi-prod.iam.gserviceaccount.com does not have storage.objects.get access to the Google Cloud Storage object.
Nov 30 21:04:13 tracker-5 google_metadata_script_runner[702]: startup-script exit status 1
Nov 30 21:04:13 tracker-5 google_metadata_script_runner[702]: Finished running startup scripts.
```

If SSH itself is broken, read the serial console from outside the VM. The same script lines appear there.

```bash
gcloud compute instances get-serial-port-output tracker-5 \
  --zone=asia-south2-a | grep startup-script
```

After fixing the cause, in Ved's case granting `roles/storage.objectViewer` on the bucket to the service account, rerun the script without rebooting:

```bash
sudo google_metadata_script_runner startup
```

> **Note**
> 
> A script that exits 0 but leaves the app broken usually has no error handling. Without set -e, bash keeps going after a failed command and reports success at the end. That is exactly how Ved's first script hid a 403 behind a clean looking boot.

---

## 6. Writing Scripts That Are Safe to Rerun

Because the script runs on every boot, it must be **idempotent**: running it twice should leave the VM in the same state as running it once. Here is Ved's final script. The VM's app version comes from a custom metadata key, so a release is a metadata change, not a script change.

```bash
#!/bin/bash
set -euo pipefail

MD="http://metadata.google.internal/computeMetadata/v1/instance/attributes"
VERSION=$(curl -sf -H "Metadata-Flavor: Google" "$MD/app-version")
MARKER=/var/lib/tracker/base-packages.done

if [[ ! -f "$MARKER" ]]; then
  apt-get -o DPkg::Lock::Timeout=120 update
  apt-get -o DPkg::Lock::Timeout=120 install -y nginx openjdk-17-jre-headless
  gcloud storage cp gs://ved-tracking-releases/tracker.service /etc/systemd/system/tracker.service
  systemctl daemon-reload
  systemctl enable tracker
  mkdir -p /var/lib/tracker
  touch "$MARKER"
fi

mkdir -p /opt/tracker
for attempt in 1 2 3 4 5; do
  if gcloud storage cp "gs://ved-tracking-releases/tracker-${VERSION}.jar" /opt/tracker/tracker.jar; then
    break
  fi
  sleep $((attempt * 5))
done
[[ -s /opt/tracker/tracker.jar ]]

systemctl restart tracker
echo "tracker ${VERSION} started"
```

*Passes shellcheck. One time setup sits behind a marker file; the release download and restart happen on every boot.*

- **set -euo pipefail:** stop on any failed command, unset variable or failed pipe, so the log shows the real error.
- **Marker file:** slow one time work such as package installs is skipped on later boots.
- **DPkg::Lock::Timeout:** waits for the apt lock instead of failing when an automatic update is running at boot.
- **Retry loop:** network and IAM changes can take a few seconds to settle, so downloads get five tries with a growing pause.
- **Custom metadata:** values like `app-version` are set with `--metadata=app-version=2.4.1` and read from the metadata server.

---

## 7. Startup Scripts Compared with Other Options

Startup scripts are not the only way to configure a VM. Picking the right one depends on how fast VMs must be ready and how often things change.

|  | Startup script | Custom image | Config tool like Ansible |
|---|---|---|---|
| Where setup happens | At every boot | Once, when the image is built | When you run the playbook |
| Time to ready | Minutes if it installs packages | Fastest, software is already there | Depends on run, often minutes |
| Best for | Small setup, pulling config and releases | Heavy installs, autoscaling groups | Large fleets, ongoing changes |
| Drift control | Reapplied on each boot | Fixed until a new image | Reapplied on each run |
| Extra tooling | None | Packer or image pipeline | Control node, inventory |

Many teams combine them: bake heavy packages into a custom image, then keep a short startup script that only pulls the release and starts it. Ubuntu and Container-Optimized OS images also read cloud-init configuration from a `user-data` metadata key, which some teams prefer for its declarative format.

---

## 8. Ved's Sale Night, Replayed Properly

Two weeks later the next sale arrived. This time Ved had done the boring work first.

1. **Fixed the identity:** a dedicated service account with `roles/storage.objectViewer` on the releases bucket only.
2. **Rewrote the script:** `set -euo pipefail`, a marker file, a retry loop and the app version read from metadata.
3. **Moved it to a bucket:** templates point at it with `startup-script-url`, so one file serves every environment.
4. **Tested one VM:** created a single VM, read `journalctl -u google-startup-scripts.service` and saw exit status 0.
5. **Scaled for the sale:** six new VMs from the template were answering on port 8080 about three minutes after creation.
6. **Wrote the runbook:** first step for any boot problem is the script log, then the serial port if SSH fails.

> 💡 **What changed**
> 
> The script got shorter, not longer, and it learned to fail loudly. A startup script that stops at the first error and prints why is worth more than a clever one that hides problems. Ved went from 70 minutes of guessing to a two minute log read.

The 25 minute manual setup per VM became zero minutes of human work, and no customer saw the tracking error that sale.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: startup scripts run on every boot, so they must be safe to rerun.
- Reality: output goes to the journal and serial console, readable without guessing.
- Reality: shutdown scripts are best effort and can be cut off or skipped.
- Reality: a script can read any custom metadata key, so one script serves many versions.

**❌ Cons**

- Myth: a startup script runs only once, on the very first boot.
- Myth: if a startup script fails, there is no way to see why.
- Myth: a shutdown script is a guaranteed place for important cleanup.
- Myth: you need a new script for every app version.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No set -e in the script | Errors are ignored and the boot looks clean | Start with set -euo pipefail |
| Installing packages on every boot | Slow boots and surprise upgrades | Use a marker file or bake a custom image |
| Forgetting bucket permissions | startup-script-url or downloads fail with 403 | Grant objectViewer to the VM's service account |
| Secrets inside the script | Anyone who can read metadata sees them | Fetch secrets from Secret Manager at boot |
| Debugging by rebooting again and again | Each test costs minutes | Rerun with google_metadata_script_runner startup |

---

## 10. Interview Questions on This Topic

Startup scripts often come up as a debugging question: a VM boots but the app is not there, what do you do?

| Question | What a strong answer includes |
|---|---|
| How does a startup script run? | Stored in metadata, guest agent fetches it, runs as root on every boot |
| Where do you see its output? | journalctl for google-startup-scripts.service, or the serial port output |
| Script is too long for metadata? | 256 KB limit, use startup-script-url with a Cloud Storage object |
| Startup script or custom image? | Script for light setup, image for heavy installs and fast scaling |
| How do you pass settings to a script? | Custom metadata keys read from the metadata server |

#### A weak answer and a strong one

> A startup script is a script that runs when the VM starts. I would SSH in and check if it worked.

> A startup script lives in the VM's metadata and the guest agent runs it as root on every boot, so I write it to be idempotent with set -euo pipefail and a marker file. If a VM comes up without the app, I read journalctl for google-startup-scripts.service or the serial port output, look at the exit status and the first error, fix it, then rerun it with google_metadata_script_runner. For heavy installs I bake a custom image and keep the script short.

The strong answer shows the mechanism, a debugging path that works even without SSH, and a design opinion.

---

## 11. Try This Today

About 20 minutes, free tier friendly if you use one e2-micro VM in us-central1 with a standard disk and delete it after.

- **Create:** an e2-micro Debian 12 VM in us-central1-a with `--boot-disk-type=pd-standard`, the `http-server` tag and the nginx script from section 3.
- **Verify:** open the external IP, then SSH in and read `sudo journalctl -u google-startup-scripts.service`.
- **Break it:** add a line that downloads a file from a bucket you do not have access to, rerun with `sudo google_metadata_script_runner startup` and find the 403 in the log.
- **Clean up:** delete the VM with `gcloud compute instances delete`.

---

## 12. Key Takeaways

- A startup script is stored in metadata and run as root by the guest agent on every boot.
- Use startup-script for short scripts and startup-script-url for longer or shared ones in Cloud Storage.
- Read failures with journalctl for google-startup-scripts.service or the serial port output.
- Write idempotent scripts with set -euo pipefail, marker files and retries.
- Shutdown scripts are best effort; never rely on them for critical work.
- Next up is **Managed Instance Groups**, which use a template and its startup script to create, heal and update whole fleets of identical VMs.
