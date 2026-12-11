# SOG Enterprise Platform - Shared Services

## Overview

The shared services Terraform root module manages centralized
infrastructure capabilities consumed by multiple applications
and environments across the SOG Enterprise Azure Platform.

Shared services are designed to provide reusable enterprise
capabilities while maintaining centralized governance, security,
cost management, and operational consistency.

The initial implementation focuses on enterprise AI inference
infrastructure.

## Objectives

- Provide centralized AI inference capabilities.
- Reduce duplicated infrastructure across application teams.
- Establish standardized security and identity controls.
- Maintain independent infrastructure deployment lifecycles.
- Enable centralized AI governance and cost management.
- Support future enterprise AI applications and agents.

## Platform Architecture

```text
SOG Enterprise Azure Landing Zone
|
+-- Connectivity Subscription
|
+-- Observability Subscription
|
+-- Shared Services Subscription
|   |
|   +-- AI Inference Infrastructure
|   |   |
|   |   +-- Azure OpenAI Account
|   |   +-- Model Deployments
|   |   +-- Entra ID Authorization
|   |
|   +-- AI Gateway (Planned)
|
+-- Nonproduction Subscription
|
+-- Production Subscription
```

## Terraform Structure

```text
terraform/shared/
|
+-- backend.tf
+-- versions.tf
+-- providers.tf
+-- variables.tf
+-- locals.tf
+-- data.tf
+-- ai.tf
+-- outputs.tf
+-- terraform.tfvars.example
+-- README.md
```

| File | Responsibility |
|------|----------------|
| backend.tf | Remote Terraform state configuration |
| versions.tf | Terraform and provider requirements |
| providers.tf | Azure provider configuration |
| variables.tf | Root module input configuration |
| locals.tf | Naming and tagging conventions |
| data.tf | Existing infrastructure discovery |
| ai.tf | AI inference module consumption |
| outputs.tf | Shared infrastructure integration contracts |
| terraform.tfvars.example | Example environment configuration |

## State Management

The proposed shared services state configuration is:

| Property | Value |
|----------|-------|
| Backend | AzureRM |
| Resource Group | sog-platform-bootstrap-rg |
| Storage Account | sogtfstate001 |
| Container | tfstate |
| State Key | shared.tfstate |
| Authentication | Microsoft Entra ID |

Shared services maintain an independent Terraform state from
platform, networking, and workload infrastructure.

### State Isolation Rationale

- Reduce infrastructure deployment blast radius.
- Support independent infrastructure changes.
- Maintain independent state locking.
- Enable separate CI/CD workflows.
- Avoid coupling AI infrastructure changes to AKS deployments.

State isolation does not automatically provide authorization
isolation. Backend access permissions must also be configured
appropriately.

## AI Inference Infrastructure

The shared services root module consumes the reusable module at:

```text
terraform/modules/ai-inference/
```

### Initial Proposed Configuration

| Property | Value |
|----------|-------|
| Subscription | platform-shared-services |
| Resource Group | sog-platform-shared-services-rg |
| Region | eastus |
| AI Account | sog-platform-ai |
| Deployment | onboarding-model |
| Model | gpt-4o-mini |
| Model Version | 2024-07-18 |
| Deployment SKU | Standard |
| Initial Capacity | 10 |
| Authentication | Microsoft Entra ID |

The model configuration remains provisional until regional
availability, lifecycle status, quota, and supported deployment
capacity have been verified.

## Development Architecture

```text
Local Python AI Client
        |
        | Microsoft Entra ID
        |
        v
Azure OpenAI Endpoint
        |
        v
Onboarding Model
```

Initial development will use authenticated inference from a local
development workstation.

This approach avoids requiring an active AKS cluster during
early AI application development.

Public endpoint access is a temporary development exception.
API key authentication remains disabled.

Only synthetic or approved non-sensitive data should be used
during initial inference testing.

## Target Production Architecture

```text
Enterprise AI Applications
            |
            v
        AI Gateway
            |
            +-- Application Authentication
            +-- Model Authorization
            +-- Policy-Aware Routing
            +-- Rate Limiting
            +-- Token Quotas
            +-- Cost Governance
            +-- Audit Logging
            |
            v
      Private Connectivity
            |
            v
       Azure OpenAI
            |
            +-- Onboarding Model
            +-- Security Model
            +-- Incident Model
```

The AI gateway will become the mandatory inference access point
for gateway-managed applications.

Production applications should not retain direct model inference
permissions that allow them to bypass gateway authorization.

## Security Principles

- Microsoft Entra ID authentication.
- Least-privilege Azure RBAC.
- No hardcoded credentials.
- No API key distribution.
- Secure-by-default reusable modules.
- Explicit development network exceptions.
- Private connectivity for production workloads.
- Mandatory gateway enforcement where applicable.
- Centralized auditability.
- Policy-aware model routing.

## Cost Governance

The initial AI implementation will prioritize consumption-based
model deployments.

The platform will avoid:

- Dedicated GPU infrastructure during initial development.
- Provisioned throughput without approved capacity requirements.
- Unnecessary AKS dependencies.
- Uncontrolled model consumption.

Future cost governance capabilities will include token accounting,
application-level budgets, usage monitoring, and cost-aware routing.

## Deployment Workflow

Shared services infrastructure is deployed exclusively through
GitHub Actions during normal operations.

### Pull Request Validation

The shared-plan.yml workflow performs:

- Terraform formatting checks.
- Provider initialization without backend access.
- Terraform configuration validation.

Pull request validation does not require Azure credentials.

### Infrastructure Deployment

The shared-apply.yml workflow is manually triggered from main.

The deployment process includes:

1. Authenticate using the dedicated OIDC plan identity.
2. Initialize the remote Terraform backend.
3. Generate a saved Terraform execution plan.
4. Publish a sanitized resource change summary.
5. Reject plans containing destructive changes.
6. Encrypt the saved plan using AES-256-GCM.
7. Upload the encrypted execution plan.
8. Require approval through the shared-services environment.
9. Authenticate using the dedicated OIDC deployment identity.
10. Decrypt and apply the saved execution plan.
11. Verify Azure OpenAI account and model deployment status.

Local Terraform apply operations are prohibited during normal
platform operations.

Full execution plans and sensitive Terraform logs must not be
published to the public repository.

The sanitized plan summary provides limited review visibility.
A restricted full-plan review mechanism remains a production
hardening requirement.

## POC Security Exceptions

The following exceptions are limited to the initial AI
proof-of-concept environment.

| ID | Checkov Control | Exception | Compensating Controls | Remediation |
|----|-----------------|-----------|-----------------------|-------------|
| SEC-001 | CKV_AZURE_134 | Restricted public endpoint | IP allowlist, default-deny ACLs, Entra ID and RBAC | Private connectivity |
| SEC-002 | CKV_AZURE_247 | No outbound FQDN allowlist | Outbound restrictions enabled; synthetic data only | Verify runtime enforcement and required destinations |
| SEC-003 | CKV2_AZURE_22 | Microsoft-managed encryption keys | Default service encryption at rest; synthetic data only | Customer-managed key assessment |

These exceptions require explicit acceptance by the platform owner
before deployment.

Owner: Platform Engineering.

Review deadline: Before production onboarding or processing
confidential information, whichever occurs first.

These findings must not be silently suppressed or treated as
permanent production security standards.

Automated security scanning in CI/CD remains outstanding.