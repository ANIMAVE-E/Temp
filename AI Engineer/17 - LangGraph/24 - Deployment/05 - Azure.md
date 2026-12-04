# Azure

*AI Engineer › LangGraph › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/azure

AWS the previous topic mapped Amazon's managed services onto this course's existing concepts. Azure covers the same mapping for Microsoft's cloud platform. It is a common choice for enterprises that already run on Microsoft 365 and Microsoft Entra ID which is the identity service that used to be called Azure Active Directory.

The underlying concepts stay exactly the same. The Docker image from four topics ago and the Kubernetes Deployments from two topics ago still apply and so do Module 22's persistence choices. Only the names of the managed services change.

![Azure runs the containerized graph on managed infrastructure AKS or Container Apps plus supporting services](../images/azure/1786092728778-304573887.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An enterprise team already running their business on Microsoft 365 and Microsoft Entra ID needed to deploy a new LangGraph based internal tool. Rather than adding AWS from the previous topic as a second cloud provider just for this one service they deployed to Azure Container Apps. That let them reuse the Azure networking identity and billing already in place across the company.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A team already standardized on Azure for other infrastructure should not need to introduce a second cloud provider just to deploy one new LangGraph service.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Azure provides the same managed infrastructure categories as AWS. AKS or Container Apps run the containers. Azure Database for PostgreSQL and Azure Managed Redis hold the data. Azure standardized teams can deploy without adopting a second cloud.

---

## 2. Core Concepts

### 2.1 AKS or Container Apps for the containerized service

AKS (Azure Kubernetes Service) is Azure's managed Kubernetes. It runs the Deployment and Service objects from two topics ago without changes. Container Apps is the simpler option. It runs on Kubernetes under the hood but hides the cluster completely. You deploy an image into a Container Apps environment and Azure handles ingress HTTPS revisions and autoscaling. A Container App can also scale down to zero replicas when no requests arrive which makes it a good fit for an internal agent that is idle most of the day.

### 2.2 Azure Database for PostgreSQL

Azure's managed PostgreSQL service plays exactly the same role as AWS's RDS from the previous topic hosting Module 22's business data without manual database administration.

### 2.3 Azure Managed Redis

Azure Managed Redis mirrors AWS ElastiCache from the previous topic and hosts Module 22's caching and rate limiting needs. Microsoft has announced the retirement of the older Azure Cache for Redis tiers and points new projects to Azure Managed Redis. Many older tutorials still create an Azure Cache for Redis instance so read them with that in mind.

### 2.4 Azure Container Registry for the Docker image

ACR stores the Docker image built four topics ago and plays the same role as AWS ECR from the previous topic. Container Apps and AKS can pull from ACR using a managed identity so no registry password has to be stored anywhere.

| Azure Service | AWS Equivalent from the previous topic |
|---|---|
| AKS or Container Apps | EKS or ECS |
| Azure Container Registry | ECR |
| Azure Database for PostgreSQL | RDS for PostgreSQL |
| Azure Managed Redis | ElastiCache |
| Managed Identity | IAM role |
| Azure Key Vault | Secrets Manager |
| Azure Monitor | CloudWatch |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deploying a graph to Azure**
> 
> - Push the Docker image from four topics ago to Azure Container Registry.
> - Provision Azure Database for PostgreSQL and Azure Managed Redis for Module 22's storage needs.
> - Create a Container Apps environment which is the shared boundary for networking and logs.
> - Deploy the container into that environment and pass database details as secrets.
> - Azure runs and scales the containers exactly as AWS did in the previous topic.

![A Docker image running on AKS or Container Apps connected to Azure Database for PostgreSQL and Azure Cache for Redis](../images/azure/1786092730944-852962663.png)

---

## 4. Architecture & System Design

### 4.1 The same layered architecture as AWS

Every layer maps directly onto the previous topic's AWS architecture. Container orchestration sits at the front. A managed database and a managed cache sit behind it. Only the service names change.

---

## 5. Examples

### 5.1 A simple example

Deploying the graph's Docker image to a single Azure Container Apps instance. The az containerapp up command creates the environment and the app in one step which is handy for a first try.

```bash
az containerapp up \
  --name langgraph-api \
  --resource-group my-resource-group \
  --location centralindia \
  --environment langgraph-env \
  --image mylanggraphregistry.azurecr.io/langgraph-api:latest \
  --target-port 8000 \
  --ingress external
```

### 5.2 A slightly bigger example

Connecting that Container Apps service to Azure Database for PostgreSQL for Module 22's business data. The connection string goes in as a Container Apps secret and the environment variable points to it with secretref so the password never shows up in plain text in the app's configuration.

```bash
az containerapp secret set \
  --name langgraph-api \
  --resource-group my-resource-group \
  --secrets db-url="$DATABASE_URL"

az containerapp update \
  --name langgraph-api \
  --resource-group my-resource-group \
  --set-env-vars DATABASE_URL=secretref:db-url
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A typical enterprise setup looks like this. A LangGraph support tool runs on Azure Container Apps. It is connected to Azure Database for PostgreSQL and Azure Managed Redis. Users sign in through the company's existing Microsoft Entra ID tenant which covers Module 23's authentication. The team reuses identity infrastructure that already exists across the organisation instead of building a new login system.

---

## 6. Code Implementation

An Azure CLI command deploying the graph's Docker image to Container Apps. It pulls the image from ACR with a managed identity and keeps the connection strings as secrets.

```bash
az containerapp create \
  --name langgraph-api \
  --resource-group my-resource-group \
  --environment langgraph-env \
  --image mylanggraphregistry.azurecr.io/langgraph-api:latest \
  --registry-server mylanggraphregistry.azurecr.io \
  --registry-identity system \
  --target-port 8000 \
  --ingress external \
  --min-replicas 0 \
  --max-replicas 5 \
  --secrets db-url="$DATABASE_URL" redis-url="$REDIS_URL" \
  --env-vars DATABASE_URL=secretref:db-url REDIS_URL=secretref:redis-url
```

---

## 7. Libraries & Ecosystem

- The Azure CLI for provisioning and managing Azure resources. It plays the AWS CLI's role from the previous topic. Container Apps commands live in the containerapp extension.
- AKS or Container Apps running the same Docker image built four topics ago.
- Azure Database for PostgreSQL and Azure Managed Redis hosting Module 22's storage technologies.
- The azure-identity Python package whose DefaultAzureCredential lets code use a managed identity in Azure and your az login on a laptop with the same code.
- Bicep or Terraform for writing the same resources as code once the CLI commands are stable.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Fits naturally into an existing Azure standardized enterprise and avoids a second cloud provider which is exactly this topic's real-life example.
- Container Apps offers a much simpler path than running a full AKS cluster for smaller services and can scale to zero when idle.
- Deep integration with Microsoft Entra ID which helps with enterprise authentication needs from Module 23.

### 8.2 Limitations

- Some AI and container tooling appears on AWS first and community examples for Azure can be fewer in specific areas.
- Terminology and CLI conventions differ enough from AWS that switching between the two clouds has a real learning cost.
- Container Apps hides Kubernetes so features like custom operators or fine control over nodes need AKS instead.

### 8.3 Alternatives to consider

For teams without an existing cloud commitment or preferring Google's specific AI tooling GCP the next topic is worth comparing directly against Azure and AWS.

---

## 9. Best Practices

- Use managed identities rather than hardcoded credentials. They are Azure's equivalent of the IAM roles from the previous topic.
- Choose Container Apps over full AKS for simpler services that do not need Kubernetes' full feature set.
- Keep connection strings in Container Apps secrets or Azure Key Vault and reference them with secretref instead of plain environment variables.
- Integrate with Microsoft Entra ID for authentication where the team already relies on it.

---

## 10. Real Company Usage

Enterprises already standardized on Microsoft's ecosystem often deploy LangGraph services to Azure to avoid introducing a second cloud provider. Teams that call OpenAI models through Azure OpenAI also like keeping the agent and the model endpoint inside the same Azure tenant and network.

Teams choose between AKS and Container Apps based on how much control and Kubernetes specific tooling from two topics ago they actually need.

Reusing the existing Microsoft Entra ID tenant for a new service's authentication from Module 23 is standard enterprise practice.

---

## 11. Hands-on Project

Here is a working Azure CLI script that provisions the core pieces needed to run the graph's service. It creates a resource group in the Central India region and an Azure Container Registry. It pushes the image and then creates an Azure Database for PostgreSQL flexible server for Module 22's business data.

```bash
#!/bin/bash
set -e

az group create --name my-resource-group --location centralindia

az acr create --resource-group my-resource-group --name mylanggraphregistry --sku Basic

az acr login --name mylanggraphregistry
docker tag langgraph-service:latest mylanggraphregistry.azurecr.io/langgraph-api:latest
docker push mylanggraphregistry.azurecr.io/langgraph-api:latest

az postgres flexible-server create \
  --resource-group my-resource-group \
  --name agent-data-db \
  --location centralindia \
  --admin-user agentadmin \
  --admin-password "$PG_ADMIN_PASSWORD" \
  --tier Burstable \
  --sku-name Standard_B1ms \
  --database-name agent_data

az extension add --name containerapp --upgrade
az containerapp env create \
  --name langgraph-env \
  --resource-group my-resource-group \
  --location centralindia

echo "Registry database and Container Apps environment are ready" 
```

Running this script pushes the Docker image built four topics ago to ACR. It provisions a managed PostgreSQL server and creates the Container Apps environment the deploy command in Section 6 expects. A few details matter here. The admin user cannot be a reserved name such as admin or root. The password must mix upper case lower case digits and symbols so it is read from the PG_ADMIN_PASSWORD environment variable instead of being typed into the script. The B1ms size belongs to the Burstable tier so the tier flag must be set. Run the Section 6 command next to start the service.

---

## 12. Production Tips & Debugging

- Use Azure Monitor and az containerapp logs show --follow to watch the running service. This applies Module 21's observability principles to Azure.
- Build the image for linux/amd64 when you work on an Apple Silicon Mac. An arm64 only image fails to start on Container Apps with an exec format error.
- Enable automated backups on Azure Database for PostgreSQL in line with the previous topic's RDS guidance.
- Keep every resource for one service in its own resource group and tag it. Cost tracking and cleanup become much easier as infrastructure grows.

> **Common mistake**
> 
> Mixing Azure resource naming and region conventions across a team. It becomes hard to tell which resources belong to which service. A related mistake is placing the database in a different region from the Container App which adds latency to every query.

---

## 13. Summary

Azure provides the same managed infrastructure categories as AWS. AKS or Container Apps run the containers. Azure Database for PostgreSQL and Azure Managed Redis hold the data. Azure standardized teams can deploy without adopting a second cloud.

- AKS or Container Apps run the Docker image built four topics ago and mirror the previous topic's ECS or EKS role.
- Azure Database for PostgreSQL and Azure Managed Redis host Module 22's storage technologies as managed services.
- The next topic GCP covers Google's equivalent managed services and completes the comparison across all three major clouds.

