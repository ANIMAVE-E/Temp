# Deploy to VPS

*AI Engineer › FastAPI › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/deploy-to-vps

Every piece from this module comes together in this topic. Uvicorn runs the app and Docker packages it. Docker Compose runs it next to its database and Nginx terminates HTTPS in front. Here you deploy all of it to a bare virtual private server (VPS) that you control completely.

This is the most hands on deployment path. Once you have done it yourself the managed platforms in the remaining topics stop feeling like magic because you know exactly which jobs they are doing for you.

![A bare VPS with Docker and Nginx and systemd with every earlier topic assembled together](../images/deploy-to-vps/1786061830453-395342631.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A two person startup in Bengaluru needed a FastAPI API and PostgreSQL and Redis for their first few thousand users on a small budget. They rented one VPS in an Indian region and ran the whole stack with Docker Compose. Nginx and Certbot handled HTTPS and a nightly pg_dump went to object storage. For their size it cost a fraction of the equivalent managed services. The price was that security patches and backups and uptime were now their own job.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some teams need full control over their infrastructure or a lower monthly bill than managed platforms offer at small scale. On a VPS nobody assembles or secures or restarts anything for you. You have to put every piece in place yourself.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A VPS deployment combines a hardened Linux server with Docker for packaging and Nginx for HTTPS and a supervisor that brings everything back after a crash or reboot. It is the complete foundational deployment stack.

---

## 2. Core Concepts

### 2.1 Provisioning and hardening the server

Providers such as DigitalOcean and Linode and AWS Lightsail and Hetzner rent small Linux machines by the month. DigitalOcean and Linode and Lightsail all have regions in India such as Mumbai or Bangalore for lower latency to Indian users. Start from a current Ubuntu LTS image. Before deploying anything log in with an SSH key and create a normal sudo user. Then turn off password and root login over SSH. Enable the ufw firewall for SSH and HTTP and HTTPS only and turn on unattended security upgrades.

### 2.2 Installing Docker on the server

Install Docker Engine and the Compose plugin from Docker's official repository. Copy your project with its Dockerfile and compose.yaml to a folder such as /opt/myapp or let a CI pipeline build the image and push it to a registry that the server pulls from. Either way the server runs the same image you tested locally.

### 2.3 Nginx as the reverse proxy

Nginx runs on the host as covered in the previous topic and proxies to the app container. Publish the app port as 127.0.0.1:8000:8000 so that only Nginx on the same machine can reach it. Docker writes its own iptables rules for published ports. A plain 8000:8000 mapping is reachable from the internet even when ufw blocks port 8000.

### 2.4 Keeping everything running

Something must restart the app after a crash and after a reboot. The simplest option is a Docker restart policy: restart: unless-stopped in compose.yaml plus systemctl enable docker so the Docker daemon starts at boot and brings the containers back. The alternative is a systemd unit that runs docker compose for the whole stack. You then manage the app with systemctl like any other service and its logs appear in journalctl.

| Layer | Handled by |
|---|---|
| Server access and firewall | SSH keys and ufw |
| Security patches | unattended-upgrades |
| Consistent packaging | Docker and Docker Compose |
| HTTPS and reverse proxy | Nginx with Certbot |
| Restart after crash or reboot | Docker restart policy or systemd |
| Backups | Your own scheduled pg_dump to off server storage |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deploying to a VPS**
> 
> - Create a VPS from an Ubuntu LTS image and log in with an SSH key.
> - Create a sudo user and disable password and root login and enable ufw for ports 22 and 80 and 443.
> - Install Docker Engine and the Compose plugin and copy or pull your project into /opt/myapp.
> - Start the stack with docker compose up -d and publish the app only on 127.0.0.1.
> - Install Nginx and point it at 127.0.0.1:8000 and then run certbot --nginx for HTTPS.
> - Add a restart policy or a systemd unit and reboot once to prove everything comes back.

![Nginx as the reverse proxy with Gunicorn or Uvicorn workers and the FastAPI application layered together](../images/deploy-to-vps/1786061832504-549841720.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Requests arrive at Nginx on ports 80 and 443. Nginx forwards them to the app container on 127.0.0.1:8000 and the app talks to the database container over the private Compose network. Underneath it all systemd starts Docker at boot and Docker or systemd restarts the containers if they crash.

![systemd keeping the app running after a reboot and restarting it if it crashes](../images/deploy-to-vps/1786061834105-600573354.png)

---

## 5. Examples

### 5.1 A simple example

The lightest way to survive crashes and reboots. Docker restarts the containers itself and Nginx reaches the app only on the loopback address.

```yaml
services:
  app:
    build: .
    ports:
      - "127.0.0.1:8000:8000"
    env_file: .env
    restart: unless-stopped
```

```bash
sudo systemctl enable docker
docker compose up -d
```

The 127.0.0.1 prefix keeps port 8000 off the public internet. unless-stopped restarts the container after a crash and after a reboot once the Docker daemon starts. It does not restart a container you stopped yourself.

### 5.2 A slightly bigger example

First time server setup as a list of shell commands. Run them as your sudo user on a fresh Ubuntu server.

```bash
sudo adduser deploy
sudo usermod -aG sudo deploy
sudo ufw allow OpenSSH
sudo ufw allow "Nginx Full"
sudo ufw enable
sudo apt update && sudo apt install -y nginx certbot python3-certbot-nginx unattended-upgrades
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker deploy
sudo certbot --nginx -d api.example.com
```

The Nginx Full ufw profile is added when the nginx package is installed and opens ports 80 and 443. Disable password login by setting PasswordAuthentication no in /etc/ssh/sshd_config and then restart SSH. Keep your current session open until a new key based login works.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A bootstrapped startup ran their entire stack (FastAPI and PostgreSQL and Redis) on a single VPS with Docker Compose. Nginx handled HTTPS and a GitHub Actions workflow deployed on every push to main. It connected over SSH and ran docker compose pull followed by docker compose up -d. They chose this over managed platforms while they were early. They wrote down in advance which signals would make them move: needing zero downtime deploys or more than one server.

---

## 6. Code Implementation

A systemd unit that runs the whole Compose stack as one service. systemd starts it at boot and restarts it if docker compose exits.

```bash
# /etc/systemd/system/myapp.service
[Unit]
Description=FastAPI application stack
Requires=docker.service
After=docker.service network-online.target
Wants=network-online.target

[Service]
WorkingDirectory=/opt/myapp
ExecStart=/usr/bin/docker compose up --remove-orphans
ExecStop=/usr/bin/docker compose down
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target

# Enable at boot and start now:
# sudo systemctl daemon-reload
# sudo systemctl enable --now myapp
```

---

## 7. Libraries & Ecosystem

- Docker Engine and the Docker Compose plugin from the earlier topics for packaging and running the stack.
- Nginx from the previous topic with Certbot for free Let's Encrypt certificates.
- systemd which is the standard Linux service manager for starting services at boot and restarting them.
- ufw and unattended-upgrades and fail2ban for basic server security.
- GitHub Actions or another CI tool to deploy over SSH instead of by hand.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Full control over every piece of the infrastructure.
- Usually much cheaper than equivalent managed services at small scale.
- Combines every concept from this module into one deployment you fully understand.
- No platform limits on background workers or WebSockets or long running requests.

### 8.2 Limitations

- Security patching and backups and monitoring and uptime are all your own responsibility.
- One server is a single point of failure. If it goes down the whole app goes down.
- docker compose up -d recreates changed containers so a simple deploy has a few seconds of downtime.
- Scaling beyond one machine needs new tools and a different setup.

### 8.3 Alternatives to consider

Teams that want less operational work can use the managed platforms in the remaining topics of this module. AWS comes next and then Render and Railway. They handle HTTPS and restarts and scaling and patching for you at a higher price per unit of compute.

---

## 9. Best Practices

- Allow SSH key login only and keep the firewall closed except for ports 22 and 80 and 443.
- Publish app ports on 127.0.0.1 only and let Nginx be the single public entry point.
- Use a restart policy or systemd and reboot once after setup to prove the stack comes back.
- Back up the database every day to storage outside the server and test a restore.
- Deploy through a CI pipeline instead of editing files on the server by hand.

---

## 10. Real Company Usage

The official Docker and Nginx and Certbot documentation each describe their part of this exact setup and many hosting providers publish step by step guides for it.

Small teams and side projects often start on a single VPS because the monthly cost stays low and predictable while traffic is small.

Teams usually move to a managed platform or an orchestrator when they need several servers or zero downtime deploys or less time spent on maintenance.

---

## 11. Hands-on Project

Deploy the Docker Compose stack from the Docker Compose topic to a real VPS or a local Ubuntu virtual machine and prove it survives a reboot.

```bash
# /etc/systemd/system/myapp.service
[Unit]
Description=FastAPI application
Requires=docker.service
After=docker.service network-online.target
Wants=network-online.target

[Service]
WorkingDirectory=/opt/myapp
ExecStart=/usr/bin/docker compose up --remove-orphans
ExecStop=/usr/bin/docker compose down
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
```

Copy the project to /opt/myapp and save this unit file. Run sudo systemctl daemon-reload and then sudo systemctl enable --now myapp. Check it with systemctl status myapp and journalctl -u myapp -f. Reboot the machine with sudo reboot and confirm the app answers again without any manual step. Finally kill the app container with docker kill and watch it come back.

---

## 12. Production Tips & Debugging

- If the app does not come back after a reboot check that the unit is enabled with systemctl is-enabled myapp and not just started.
- If the app port is reachable from the internet even with ufw on change the mapping to 127.0.0.1:8000:8000.
- Use journalctl -u myapp for systemd logs and docker compose logs -f for container logs.
- Watch disk space with df -h. Old images and logs fill small VPS disks so run docker image prune now and then.
- Keep security patches flowing with unattended-upgrades and check it after major Ubuntu releases.

> **Common mistake**
> 
> Starting the app by hand inside an SSH session with no restart policy and no systemd unit. It keeps running until the next crash or reboot and then stays down with no automatic recovery.

---

## 13. Summary

Deploying to a VPS combines a hardened server with Docker and Nginx and a supervisor. Together they form the complete foundational deployment stack.

- Harden SSH and the firewall first and publish the app only on 127.0.0.1.
- A restart policy or systemd brings the stack back after a crash or reboot.
- The next topic covers deploying to AWS where managed services take over much of this work.

