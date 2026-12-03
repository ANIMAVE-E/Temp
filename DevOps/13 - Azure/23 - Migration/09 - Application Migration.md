# Application Migration

*Azure › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-application-migration

Yuvan was a DevOps engineer at a logistics company in Chennai. Its shipment tracking app, a Java Spring Boot service, ran on four VMs in a colocation rack in Ambattur. About 1,200 delivery agents used it all day to mark parcels delivered and upload proof of delivery photos, and customers made around 40,000 tracking lookups an hour. The database had already moved to Azure Database for PostgreSQL in an earlier phase. The app was next.

A teammate tried first. The jar was copied to Azure App Service on a Friday evening and DNS was switched. For twenty minutes everything looked fine. Then photos uploaded by agents started vanishing after an instance restart, agents were logged out every few minutes once App Service scaled to three instances, and every call to the company's ERP in the Ambattur rack timed out. By the time the team rolled back, three hours later, 2,100 deliveries could not be marked. Next morning someone noticed the nightly invoice job had not run either, because it lived in the crontab of a VM nobody had looked at.

Yuvan was asked to lead the second attempt. The lesson from Friday was clear: the code was the easy part. Everything around the code had to move too.

![Map of this topic. A black header node reads Application Migration and points to six parts in a dashed box. Find dependencies, calls, files and jobs, in yellow. Build and deploy, slots and a pipeline, in yellow. Pick the target, PaaS or containers, in white. Shift traffic, weighted DNS and rollback, in white. Cloud ready app, config, sessions and uploads, in white. Interview questions, what they really ask, in grey.](../images/azure-application-migration/1796034553445-726248126.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Application Migration Means

> 💡 **In one line**
> 
> Application migration is moving a running application, together with its configuration, secrets, state, scheduled jobs and network dependencies, from its current servers to a new platform in Azure, and shifting users across without losing data or uptime.

Lift and shift, replatform and refactor are the strategies. Application migration is the hands on work of doing one of them for a specific app. Most failures come from the things the app quietly depends on:

| Hidden dependency | What breaks if you miss it |
|---|---|
| Config files with passwords | App starts with wrong settings or none at all |
| Files written to local disk | Uploads vanish on restart or are missing on other instances |
| In memory sessions | Users are logged out when traffic moves between instances |
| Cron jobs on the VM | Nightly work silently stops |
| Calls to on premises systems | Timeouts, because the new platform cannot reach them |
| Hard coded IPs and hostnames | Calls go to old servers or nowhere |

---

## 2. Find Every Dependency First

Azure Migrate can discover web apps on IIS and Tomcat and run agentless dependency analysis on VMs, showing which servers talk to which. On top of that, Yuvan checked each VM by hand. Live outbound connections show what the app really calls:

```bash
sudo ss -tnp state established | grep java
```

*Run on one of the app VMs. With a state filter, `ss` drops the State column.*

```plaintext
0      0      10.40.2.11:41822   10.20.3.4:5432     users:(("java",pid=1187,fd=112))
0      0      10.40.2.11:52210   10.40.5.31:8443    users:(("java",pid=1187,fd=131))
0      0      10.40.2.11:38904   10.40.5.40:25      users:(("java",pid=1187,fd=140))
0      0      10.40.2.11:60118   203.0.113.45:443   users:(("java",pid=1187,fd=152))
```

Four dependencies: PostgreSQL in Azure over the VPN, the ERP SOAP service on port 8443, an SMTP relay and an SMS provider on the internet. Then the parts that never show up as connections:

```bash
sudo crontab -l -u tracking
sudo du -sh /opt/tracking/pod
grep -E 'password|url' /opt/tracking/config/application.properties
```

```plaintext
30 1 * * * /opt/tracking/bin/generate-invoices.sh >> /var/log/tracking/invoices.log 2>&1
86G	/opt/tracking/pod
spring.datasource.url=jdbc:postgresql://10.20.3.4:5432/tracking
spring.datasource.password=Tr4ck!ng2023
erp.soap.url=https://10.40.5.31:8443/erp/ws
```

One cron job, 86 GB of photos on local disk, a plain text password and an ERP address typed as an IP. Every one of those had broken the Friday attempt.

---

## 3. Picking the Target

| Target | Good for | You still manage |
|---|---|---|
| Azure App Service | Web apps and APIs in Java, .NET, Node.js, Python, PHP | App code, settings, scaling rules |
| Azure Container Apps | Containers, background jobs, scale to zero | Container images and app config |
| Azure Kubernetes Service | Many services, teams already on Kubernetes | Cluster upgrades, node pools, manifests |
| Azure Virtual Machines | Apps that cannot change at all | Operating system, patching, everything above it |

A single Spring Boot service with a jar file is a natural fit for App Service on Linux with the Java SE stack. No Kubernetes to run, built in deployment slots, and autoscale. The nightly invoice job fitted better as a Container Apps job.

---

## 4. Making the App Cloud Ready

Before deploying anything, Yuvan made four small changes so the app stopped depending on one particular VM.

![Four rows mapping old VM habits to Azure services. Row one: application.properties with passwords in a file moves to App settings plus Key Vault references, in yellow. Row two: local disk uploads under /opt/tracking/pod move to Blob Storage shared by all instances, in yellow. Row three: in memory sessions behind a sticky load balancer move to Azure Managed Redis as the Spring Session store, in yellow. Row four: the crontab on the VM for nightly invoices moves to a scheduled Container Apps job with logs, in black.](../images/azure-application-migration/1796034554194-806541510.png)

*Each habit tied to one VM gets a shared Azure service instead.*

- **Config:** every setting becomes an environment variable. Spring Boot maps `SPRING_DATASOURCE_URL` to `spring.datasource.url` on its own.
- **Secrets:** passwords live in Key Vault, and App Service reads them through Key Vault references using the app's managed identity.
- **Uploads:** photos go to Blob Storage through the Azure SDK, so every instance sees every file. The 86 GB were copied across with AzCopy.
- **Sessions:** Spring Session stores sessions in Azure Managed Redis, so any instance can serve any user.

The ERP address became a hostname, `erp.corp.local`, resolved through the company's hybrid DNS, and the app reaches it over the existing VPN through VNet integration.

---

## 5. Building the Target and the Pipeline

```bash
az appservice plan create -g rg-tracking -n asp-tracking --is-linux \
  --sku P1v3 --location centralindia

az webapp create -g rg-tracking -p asp-tracking -n trackship-api \
  --runtime "JAVA:21-java21" --assign-identity

az webapp vnet-integration add -g rg-tracking -n trackship-api \
  --vnet vnet-spoke --subnet snet-appsvc

az webapp config set -g rg-tracking -n trackship-api --always-on true \
  --generic-configurations '{"healthCheckPath": "/actuator/health"}'
```

*A Linux plan, a Java 21 web app with a managed identity, VNet integration for private traffic, and a health check path so bad instances are taken out of rotation.*

Settings and the secret reference go in next. The identity needs the **Key Vault Secrets User** role on the vault:

```bash
az webapp config appsettings set -g rg-tracking -n trackship-api --settings \
  SPRING_PROFILES_ACTIVE=azure \
  SPRING_DATASOURCE_URL="jdbc:postgresql://psql-tracking.postgres.database.azure.com:5432/tracking?sslmode=require" \
  SPRING_DATASOURCE_PASSWORD="@Microsoft.KeyVault(SecretUri=https://kv-tracking.vault.azure.net/secrets/db-password/)" \
  ERP_SOAP_URL="https://erp.corp.local:8443/erp/ws"

az webapp deployment slot create -g rg-tracking -n trackship-api --slot staging
```

Every deploy goes to the `staging` slot, gets a smoke test, then swaps into production. A swap warms up the new version first, and swapping again is the rollback.

```yaml
name: deploy-tracking
on:
  push:
    branches: [main]
permissions:
  id-token: write
  contents: read
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"
          cache: maven
      - run: mvn -B verify
      - uses: azure/login@v2
        with:
          client-id: ${{ secrets.AZURE_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}
      - uses: azure/webapps-deploy@v3
        with:
          app-name: trackship-api
          slot-name: staging
          package: target/tracking.jar
      - name: Smoke test staging
        run: |
          host=$(az webapp show -g rg-tracking -n trackship-api --slot staging --query defaultHostName -o tsv)
          curl --fail --retry 10 --retry-delay 15 --retry-all-errors "https://${host}/actuator/health"
      - name: Swap into production
        run: az webapp deployment slot swap -g rg-tracking -n trackship-api --slot staging --target-slot production
```

*.github/workflows/deploy.yml: build, deploy to staging with OpenID Connect login (no stored passwords), smoke test, then swap.*

A healthy smoke test returns this from Spring Boot Actuator:

```plaintext
{"status":"UP"}
```

---

## 6. Shifting Traffic Safely

Friday's attempt flipped DNS for everyone at once. This time Yuvan used **Azure Traffic Manager** with weighted routing, so the old rack and App Service ran side by side and only a slice of users moved at a time. Both copies wrote to the same PostgreSQL database, which made running them together safe.

```bash
az network traffic-manager profile create -g rg-tracking -n tm-trackship \
  --routing-method Weighted --unique-dns-name trackship-tm --ttl 60 \
  --protocol HTTPS --port 443 --path /actuator/health

az network traffic-manager endpoint create -g rg-tracking --profile-name tm-trackship \
  -n ambattur --type externalEndpoints --target tracking-dc.trackship.in --weight 90

az network traffic-manager endpoint create -g rg-tracking --profile-name tm-trackship \
  -n appservice --type azureEndpoints --weight 10 \
  --target-resource-id "$(az webapp show -g rg-tracking -n trackship-api --query id -o tsv)"
```

*Traffic Manager works at the DNS level. The public hostname is a CNAME to `trackship-tm.trafficmanager.net`, and the custom domain is also bound on the web app.*

![Weighted traffic shift in stages. Top row from left to right: weights 90 and 10, Azure gets a small share; watch for 2 hours, errors, latency and logs, in yellow; weights 50 and 50, half the users. Second row: weights 0 and 100, all traffic on Azure, in black; and rollback ready, flip weights back in a minute, in grey.](../images/azure-application-migration/1796034554890-844729982.png)

*Move users in steps, watch each step, and keep the way back open.*

Moving to the next stage is one command, and so is going back:

```bash
az network traffic-manager endpoint update -g rg-tracking --profile-name tm-trackship \
  -n appservice --type azureEndpoints --weight 50
```

> **Note**
> 
> A user who moves from one side to the other in the middle of a session may need to log in again, because the old VMs keep sessions in memory. Yuvan made each shift at 11 PM, when few agents were working.

> 💡 **What made the difference**
> 
> Nothing on Friday was a bug in the code. Every failure came from something the app assumed about its old server: a disk, a crontab, a session in memory, a private IP. Listing those assumptions and replacing each one is most of the job.

---

## 7. Yuvan's Migration, Step by Step

1. **Inventory:** outbound connections, crontabs, local disk use and config files on all four VMs.
2. **Fix the app:** environment variables, Key Vault references, Blob uploads, Redis sessions.
3. **Move the job:** invoices run as a Container Apps job at 01:30 IST with logs in Log Analytics.
4. **Build the target:** App Service plan, web app, VNet integration, staging slot and health check.
5. **Automate deploys:** GitHub Actions to staging, smoke test, swap.
6. **Shift traffic:** 10 percent, then 50, then 100 over four nights with Traffic Manager.
7. **Retire:** the old VMs stayed at weight 0 for two weeks, then were shut down.

This time nobody was logged out, no photo went missing, and the invoice job ran every night of the migration. Error rates on Azure stayed below the old rack's at every stage, and the ERP calls averaged 38 ms over the VPN.

---

## 8. Common Myths

**✅ Pros**

- Reality: the code usually runs fine; the config, state and jobs around it are what break.
- Reality: a gradual, weighted shift with a rollback beats a big bang DNS flip.
- Reality: App Service runs many plain Spring Boot jars with few or no code changes.
- Reality: secrets belong in Key Vault, read through a managed identity.

**❌ Cons**

- Myth: if the jar starts, the migration is done.
- Myth: switching DNS for everyone at once is the fastest safe cutover.
- Myth: moving to a PaaS always means rewriting the application.
- Myth: app settings are a fine place for plain text database passwords.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing uploads to local disk | Files vanish or exist on one instance only | Write to Blob Storage |
| Keeping sessions in memory | Users logged out as instances scale | Use a shared session store like Redis |
| Forgetting the crontab | Nightly jobs silently stop | Check crontab and move jobs to a scheduler |
| Hard coded private IPs | Calls fail on the new network | Use hostnames and hybrid DNS |
| Deploying straight to production | Every bad build hits users | Deploy to a staging slot and swap |
| No rollback plan | Hours of downtime while you fix forward | Keep the old side running at weight 0 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you find an app's dependencies? | Azure Migrate dependency analysis, ss or netstat, crontab, disk use, config files |
| What changes before moving to App Service? | Config to settings, secrets to Key Vault, files to Blob, sessions to Redis |
| How do deployment slots help? | Deploy to staging, warm up, smoke test, swap, swap back to roll back |
| How do you cut over with low risk? | Weighted Traffic Manager or Front Door, small steps, monitoring, rollback |
| How does App Service reach on premises systems? | VNet integration plus VPN or ExpressRoute, or Hybrid Connections |

#### A weak answer and a strong one

> I would deploy the jar to App Service, test it and then change DNS to point to Azure.

> I first list what the app assumes about its server: outbound calls with ss, crontabs, local files and config. Then I move settings to app settings with Key Vault references, uploads to Blob and sessions to Redis. I deploy to a staging slot through a pipeline, and shift traffic with weighted Traffic Manager, 10 then 50 then 100 percent, keeping the old servers as a rollback.

The strong answer shows the candidate knows where migrations actually fail and has a safe way back.

---

## 11. Try This Today

Use a free Azure account and a sample Spring Boot or Node.js app.

- **Deploy:** run `az webapp up --sku F1` from the app folder to create a Linux web app on the Free plan.
- **Externalise config:** move one setting into an app setting and read it from an environment variable.
- **Prove the disk problem:** write one file to `/tmp` and one to `/home`, restart with `az webapp restart`, and see that only the one in `/home`, which App Service keeps on shared storage, survives.
- **Read slots:** slots need a Standard plan or higher, so read the slot swap docs and sketch your staging flow.
- **Clean up:** delete the resource group when you finish.

---

## 12. Key Takeaways

- Application migration moves the app plus its config, secrets, state, jobs and network dependencies.
- Find dependencies with Azure Migrate and on the VM itself: connections, crontabs, disks and config files.
- Before moving to App Service, replace local disk, in memory sessions and plain text secrets with shared services.
- Deploy to a staging slot, smoke test, swap, and shift users gradually with weighted routing.
- Keep the old environment as a rollback until the new one has proven itself.
- Next up is **Storage Migration**, which shows how to move terabytes of files into Azure with AzCopy, Storage Mover or Data Box and prove nothing is missing.
