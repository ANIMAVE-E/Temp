# Replatform

*Azure › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-replatform

Kartik was the platform engineer at a freight booking company in Ahmedabad. Six months earlier the team had rehosted everything to Azure in one hurried weekend: four Ubuntu VMs running Tomcat for the booking app and one big VM running MySQL 8. Nothing in the app changed, and the data centre contract ended on time. Everyone celebrated.

Then the real bill arrived, in money and in hours. The VMs cost about ₹2.6 lakh a month. Kartik spent one Saturday night every month patching operating systems and restarting Tomcat in the right order, usually three hours of work. In September a cron job that backed up MySQL to a storage account failed silently for 11 days because a SAS token expired. Nobody noticed until a developer asked for a restore. Kartik realised the company had moved its data centre problems into Azure without removing a single one.

![Map of this topic. A black header node reads Replatform and points to six parts. Lift, tinker and shift, same code on a managed platform, in yellow. Hands on build with the az CLI and Terraform, in yellow. Where it fits among the migration Rs. Data and cutover, Kartik's second weekend. Common moves from VMs to PaaS on Azure. And interview questions, what they really ask, in grey.](../images/azure-replatform/1796034393830-572037936.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Replatforming Actually Means

> 💡 **In one line**
> 
> Replatforming is moving an application to a managed cloud platform, such as App Service or Azure SQL instead of self managed VMs, while changing only configuration and packaging and keeping the application code essentially the same.

People often call it **lift, tinker and shift**. You lift the app, you tinker with how it is hosted, and you shift it to a service where Azure runs the operating system, the web server runtime, patching, backups and high availability for you.

The key word is *tinker*, not rewrite. You might change a connection string, move a setting from a file into app settings, swap a JDBC driver version or repackage the app as a WAR or a container image. You do not redesign the app, split it into microservices or rewrite its storage layer. If you find yourself changing business code in many places, you have crossed into refactoring, which is the next topic.

---

## 2. Where Replatform Fits Among the Migration Rs

The Microsoft Cloud Adoption Framework lists several ways to move a workload. Most teams pick one per application, not one for the whole company.

| Strategy | What changes | Typical Azure example | Effort |
|---|---|---|---|
| Retire | The app is switched off | An old report nobody opens | Very low |
| Rehost | Nothing, the VM moves as it is | On premises VM to Azure Virtual Machines | Low |
| Replatform | Hosting and config, not code | Tomcat VM to App Service, MySQL VM to flexible server | Medium |
| Refactor | Code changes to use cloud services well | Local file writes moved to Blob Storage | Medium to high |
| Rearchitect | The design itself | Monolith split into services on AKS | High |
| Rebuild or Replace | New code or a SaaS product | Custom HR app replaced by a SaaS tool | High |
| Retain | Stays where it is for now | A mainframe with a 2028 exit plan | None today |

Replatform is the sweet spot for many business apps. It removes most of the operations work that rehosting keeps, without the months of developer time that refactoring needs. It also works well as a second step: rehost quickly to meet a deadline, then replatform app by app, which is exactly where Kartik stood.

---

## 3. Common Replatform Moves on Azure

Most replatform projects are one of a handful of well known moves. Each one swaps a server you manage for a service Azure manages.

| You run today | Replatform target | What you usually tinker with |
|---|---|---|
| ASP.NET app on IIS VMs | Azure App Service (Windows) | Connection strings into app settings, remove machine specific paths |
| Java app on Tomcat VMs | Azure App Service (Linux, Tomcat runtime) | Build a WAR, move env specific values to app settings |
| Node or Python app on VMs | App Service or Azure Container Apps | Read config from environment variables, add a Dockerfile if needed |
| SQL Server on a VM | Azure SQL Managed Instance or Azure SQL Database | Logins, SQL Agent jobs, cross database queries |
| MySQL or PostgreSQL on a VM | Azure Database for MySQL or PostgreSQL flexible server | Version, extensions, TLS settings in the driver |
| Docker Compose on a VM | Azure Container Apps | Split the compose file into container apps with ingress rules |

![Before and after view of Kartik's app. Top row, before: Tomcat running on four VMs where you patch the OS, connected to MySQL on a VM with your own backup scripts. In the middle a black node reads Replatform, same code, new platform. Bottom row, after, in yellow: App Service with a managed Tomcat runtime, connected to Azure Database for MySQL flexible server with backups and high availability built in.](../images/azure-replatform/1796034394480-888085739.png)

*The app code is the same at the top and the bottom. Only the platform underneath has changed.*

Look at what disappears in the bottom row: OS patching, Tomcat installs, backup cron jobs and expired SAS tokens. App Service patches the OS and runtime. Flexible server takes automatic backups and offers zone redundant high availability as a setting.

---

## 4. Assess Before You Move

A managed platform gives you less control than a VM. Before moving, check whether the app quietly depends on that control. Kartik spent two days on this list and found three problems, which is a normal result.

- **Local disk writes:** App Service storage is shared and limited, and container platforms lose local files on restart. Kartik found invoice PDFs being written to `/opt/tomcat/invoices`.
- **In memory sessions:** with two or more instances, a user can hit a different instance on the next request. Use ARR affinity for a while, or move sessions out later.
- **OS level dependencies:** fonts, native libraries, a Windows registry key or a COM component that the platform does not have.
- **Scheduled jobs:** cron entries and Windows Task Scheduler jobs do not move with the app. Plan WebJobs, Azure Functions or Logic Apps for them.
- **Hard coded addresses:** IP addresses of the database or another server inside config files.
- **Database features:** SQL Agent jobs, linked servers, MySQL plugins or PostgreSQL extensions the target may not support.

Azure Migrate can discover ASP.NET and Java web apps on your servers and assess whether they are ready for App Service, and it runs assessments for Azure SQL targets too. You will use it in detail two topics from now. For one or two apps, this manual checklist plus a test deployment is often faster.

> **Note**
> 
> For the invoice PDFs, Kartik mounted an Azure Files share into the web app as a path mapping, so the code kept writing to a folder and nothing else changed. That is a classic replatform tinker: config, not code.

---

## 5. Hands On: Build the Target With the Azure CLI

These commands create the App Service plan, the web app with a managed Tomcat runtime and the MySQL flexible server. Run them in Azure Cloud Shell or any shell with the Azure CLI logged in.

```bash
RG=rg-freightline-prod
LOC=centralindia
PLAN=asp-freightline-prod
APP=freightline-booking-prod
DB=mysql-freightline-prod

az appservice plan create \
  --resource-group "$RG" \
  --name "$PLAN" \
  --location "$LOC" \
  --is-linux \
  --sku P1V3 \
  --number-of-workers 2

az webapp create \
  --resource-group "$RG" \
  --plan "$PLAN" \
  --name "$APP" \
  --runtime "TOMCAT:10.1-java17"

az webapp config set \
  --resource-group "$RG" \
  --name "$APP" \
  --always-on true \
  --generic-configurations '{"healthCheckPath": "/actuator/health"}'
```

*A Linux P1v3 plan with two instances, a web app on the built in Tomcat 10.1 and Java 17 runtime, Always On, and a health check path so bad instances are taken out of rotation.*

Run `az webapp list-runtimes --os linux` to see the runtime names your CLI version accepts. Next comes the database.

```bash
az mysql flexible-server create \
  --resource-group "$RG" \
  --name "$DB" \
  --location "$LOC" \
  --tier GeneralPurpose \
  --sku-name Standard_D2ds_v4 \
  --version 8.0.21 \
  --storage-size 128 \
  --high-availability ZoneRedundant \
  --backup-retention 14 \
  --public-access None \
  --admin-user fladmin \
  --admin-password "$DB_PASSWORD"

az mysql flexible-server db create \
  --resource-group "$RG" \
  --server-name "$DB" \
  --database-name freight
```

*Zone redundant HA keeps a standby in another availability zone, and backups are kept for 14 days without a single cron job. In production you would also connect it to a VNet or a private endpoint.*

Check the result. The output below is what a fresh deployment like this returns; names will match yours.

```bash
az webapp show --resource-group "$RG" --name "$APP" \
  --query "{state:state, runtime:siteConfig.linuxFxVersion, alwaysOn:siteConfig.alwaysOn}" -o json
```

```plaintext
{
  "alwaysOn": true,
  "runtime": "TOMCAT|10.1-java17",
  "state": "Running"
}
```

---

## 6. The Same Target as Terraform

Clicking or scripting once is fine for a trial. For production, keep the platform in code so staging and production stay identical. Here is the web app part in Terraform with the azurerm 4.x provider.

```hcl
resource "azurerm_service_plan" "booking" {
  name                = "asp-freightline-prod"
  resource_group_name = "rg-freightline-prod"
  location            = "centralindia"
  os_type             = "Linux"
  sku_name            = "P1v3"
  worker_count        = 2
}

resource "azurerm_linux_web_app" "booking" {
  name                = "freightline-booking-prod"
  resource_group_name = "rg-freightline-prod"
  location            = "centralindia"
  service_plan_id     = azurerm_service_plan.booking.id
  https_only          = true

  site_config {
    always_on                         = true
    health_check_path                 = "/actuator/health"
    health_check_eviction_time_in_min = 5

    application_stack {
      java_server         = "TOMCAT"
      java_server_version = "10.1"
      java_version        = "17"
    }
  }

  app_settings = {
    SPRING_PROFILES_ACTIVE = "prod"
    DB_HOST                = "mysql-freightline-prod.mysql.database.azure.com"
  }
}
```

*The application_stack block is the replatform in one place: Azure supplies Tomcat and Java, you supply only the WAR.*

- **app_settings:** become environment variables inside the app. This is where values from `application.properties` on the old VM move to.
- **health_check_eviction_time_in_min:** how long an instance can fail the health check before App Service replaces it.
- **https_only:** redirects plain HTTP to HTTPS, something Kartik used to configure by hand in nginx.

---

## 7. Moving the Data and Cutting Over

The platform is ready. Now the app and data move, with a rollback path at every step.

![Cutover flow in two rows. Top row: build target, the plan, app and DB. Deploy to slot, the same WAR. Copy data with dump and restore, in yellow. Bottom row: test with row counts and smoke tests, in yellow. Swap slot and switch DNS. Finally, in black, retire VMs after a quiet week.](../images/azure-replatform/1796034395169-624897710.png)

*The old VMs stay untouched until the new platform has run quietly for a week.*

```bash
az webapp deployment slot create \
  --resource-group "$RG" --name "$APP" --slot staging

az webapp deploy \
  --resource-group "$RG" --name "$APP" --slot staging \
  --src-path target/booking.war --type war
```

*Deployment slots need the Standard tier or higher. The same WAR that ran on the VMs goes into a staging slot first.*

For a 40 GB database with a two hour window, a logical dump is enough. Larger or always on databases need an online method, covered in the Database Migration topic.

```bash
mysqldump --host=10.20.1.15 --user=backup --password \
  --single-transaction --routines --triggers --set-gtid-purged=OFF \
  freight > freight.sql

mysql --host=mysql-freightline-prod.mysql.database.azure.com \
  --user=fladmin --password --ssl-mode=REQUIRED \
  freight < freight.sql
```

*`--single-transaction` gives a consistent copy without locking InnoDB tables, and `--set-gtid-purged=OFF` avoids GTID errors on the managed server.*

Then compare counts on both sides. On Kartik's run the numbers matched exactly:

```plaintext
+----------+
| bookings |
+----------+
|  1843207 |
+----------+
```

```bash
az webapp deployment slot swap \
  --resource-group "$RG" --name "$APP" \
  --slot staging --target-slot production
```

*The swap warms up the staging instances before routing traffic, so users do not see cold starts.*

> 💡 **What changed for Kartik**
> 
> The second weekend took 2 hours 20 minutes instead of a whole night, and the WAR file was byte for byte the same one the VMs had run. The monthly bill dropped from about ₹2.6 lakh to about ₹1.7 lakh, the Saturday patching night disappeared from the calendar, and backups now came from the platform, not from a cron job with a token that could expire.

---

## 8. Common Myths

**✅ Pros**

- Reality: replatform keeps the code almost unchanged; the work is in config, packaging and testing.
- Reality: PaaS often costs less in total because patching, backups and HA are included.
- Reality: you still own app settings, scaling rules, alerts and the database schema.
- Reality: rehost first and replatform later is a common and sensible path.

**❌ Cons**

- Myth: moving to App Service means rewriting the application.
- Myth: managed services are always more expensive than VMs.
- Myth: once on PaaS, operations work drops to zero.
- Myth: you must pick one strategy for every app in the company.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping the dependency check | The app writes files or needs a native library the platform lacks | Run the assessment checklist and a test deploy first |
| Scaling out with in memory sessions | Users get logged out between requests | Keep ARR affinity on until sessions move out of memory |
| Forgetting cron jobs on the old VM | Nightly reports silently stop | List every scheduled task and give each a new home |
| Deleting the VMs on cutover night | No quick way back if something breaks | Keep them stopped for a week, then delete |
| Leaving the database on a public endpoint | Exposed to the internet with only a password | Use private access or a private endpoint from day one |
| Rewriting code during the move | The project turns into a refactor with no deadline | Change config only; log code ideas for the refactor phase |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is replatforming? | Managed platform, config and packaging changes, code mostly unchanged |
| Rehost vs replatform vs refactor? | What changes in each, effort, when each one fits |
| Give an Azure replatform example | Tomcat or IIS VMs to App Service, SQL Server VM to SQL Managed Instance |
| What blocks a replatform? | Local file writes, OS dependencies, unsupported DB features, scheduled jobs |
| How do you cut over safely? | Staging slot, data validation, DNS switch, old VMs kept for rollback |

#### A weak answer and a strong one

> Replatforming means moving the app to the cloud and making some changes so it works better there.

> Replatforming moves an app onto a managed platform while keeping the code essentially the same. I moved a Spring Boot WAR from four Tomcat VMs to App Service on the Tomcat 10.1 runtime and MySQL from a VM to flexible server with zone redundant HA. The only changes were app settings and an Azure Files mount for generated PDFs. Cutover used a staging slot swap, and the old VMs stayed stopped for a week as our rollback.

The strong answer names the services, shows what changed and what did not, and proves the candidate thought about rollback.

---

## 11. Try This Today

Replatform a tiny app on the App Service Free tier in about 30 minutes.

1. Create a free Azure account and open Cloud Shell from the portal.
2. Clone any small sample Java, Node or Python web app that you could normally run on a VM.
3. Create a plan with `az appservice plan create --sku F1 --is-linux` and a web app with a matching `--runtime`.
4. Move one value from a config file into `az webapp config appsettings set` and read it from an environment variable.
5. Deploy with `az webapp deploy` or `az webapp up`, open the URL, then delete the resource group with `az group delete`.

---

## 12. Key Takeaways

- Replatform means a managed platform underneath and the same code on top: lift, tinker and shift.
- Typical Azure moves are VMs to App Service or Container Apps, and self managed databases to Azure SQL or flexible server.
- Assess first for local files, sessions, OS dependencies, scheduled jobs and database features.
- Use staging slots, data validation and a kept VM rollback for a calm cutover.
- Keep the target in Terraform or Bicep so every environment is built the same way.
- Next up is **Refactor**, which covers changing the code itself so the app can really use what Azure offers.
