# Azure AI Inference Module

## Overview

This Terraform module provisions reusable Azure OpenAI inference
infrastructure with configurable model deployments, Microsoft Entra ID
authentication, and role-based access control.

The module provides a standardized foundation for enterprise AI
applications, including internal developer assistants, security
investigation agents, incident management assistants, and AI gateways.

The module is intentionally independent of environment-specific
configuration, subscription identifiers, and application business logic.

## Architecture

```text
Module Consumer
       |
       v
AI Inference Module
       |
       +-- Azure OpenAI Account
       |
       +-- Model Deployments
       |
       +-- Azure RBAC Assignments
       |
       +-- Integration Outputs
```

## Features

- Azure OpenAI account provisioning.
- Multiple configurable model deployments.
- Stable resource addressing using Terraform for_each.
- Explicit model version configuration.
- Configurable inference capacity.
- Microsoft Entra ID authentication.
- API key authentication disabled.
- Public network access disabled by default.
- Account-scoped inference authorization through Azure RBAC.
- Standardized resource tagging.
- Structured deployment metadata for downstream consumers.

## Requirements

| Component | Version |
|-----------|---------|
| Terraform | >= 1.8.0 |
| AzureRM Provider | >= 4.0, < 5.0 |

The consuming root module is responsible for configuring the Azure
provider, authentication, and Terraform state backend.

## Usage

```hcl
module "ai_inference" {
  source = "../modules/ai-inference"

  name                = "example-platform-ai"
  resource_group_name = "example-shared-services-rg"
  location            = "eastus"

  public_network_access_enabled = false

  model_deployments = {
    onboarding-model = {
      model_name    = "gpt-4o-mini"
      model_version = "2024-07-18"
      sku_name      = "Standard"
      capacity      = 10
    }
  }

  inference_principals = {
    developer-group = var.developer_group_object_id
  }

  tags = {
    environment = "shared"
    managed_by  = "terraform"
    service     = "ai-inference"
  }
}
```

The model configuration above is illustrative. Model availability,
version lifecycle, deployment SKU, and capacity must be verified
against the target Azure subscription and region.

With public network access disabled, consumers must establish
approved private connectivity before invoking the inference endpoint.

## Inputs

| Name | Type | Required | Default | Description |
|------|------|----------|---------|-------------|
| name | string | Yes | - | Azure OpenAI account name |
| resource_group_name | string | Yes | - | Existing resource group |
| location | string | Yes | - | Azure deployment region |
| public_network_access_enabled | bool | No | false | Enable public network access |
| model_deployments | map(object) | Yes | - | Model deployment configurations |
| inference_principals | map(string) | No | {} | Named Entra principal object IDs |
| tags | map(string) | No | {} | Resource governance tags |

### Model Deployment Configuration

Each model deployment requires:

| Attribute | Type | Description |
|-----------|------|-------------|
| model_name | string | Underlying AI model |
| model_version | string | Requested model version |
| sku_name | string | Model deployment SKU |
| capacity | number | Allocated deployment capacity |

Deployment capacity must be a positive integer.

Deployment map keys are used as stable Terraform resource identifiers.

## Outputs

| Name | Description |
|------|-------------|
| account_id | Azure resource ID of the OpenAI account |
| account_name | Azure OpenAI account name |
| endpoint | Model inference endpoint |
| location | Azure deployment region |
| resource_group_name | Resource group containing the account |
| model_deployments | Structured model deployment metadata |

Outputs are treated as infrastructure integration contracts.

Credentials, API keys, and access tokens are intentionally excluded
from the module output interface.

Deployment metadata describes the requested infrastructure
configuration and does not represent real-time model availability
or necessarily the currently served model version.

## Security

### Authentication

Local API key authentication is disabled.

Consumers authenticate using Microsoft Entra ID through approved
identities, including:

- Developer identities.
- Entra security groups.
- Managed identities.
- Federated workload identities.

### Authorization

Inference principals are assigned the Cognitive Services OpenAI User
role at the Azure OpenAI account scope.

This provides inference access without granting unnecessary
infrastructure management permissions.

### Network Security

Public network access is disabled by default.

Private connectivity must be established separately when public
network access is disabled.

### Security Boundary

Account-scoped RBAC does not provide application-specific isolation
between individual model deployments.

Applications with direct account-level inference permissions may
be able to invoke multiple deployments within the account.

Production environments requiring model-specific authorization
should introduce additional enforcement mechanisms, such as:

- Mandatory AI gateway authorization.
- Restricted direct inference permissions.
- Network segmentation.
- Separate AI accounts where stronger isolation is required.

## Design Decisions

| Decision | Rationale |
|----------|-----------|
| for_each instead of count | Stable resource identity and reduced unintended replacement |
| Entra ID authentication | Avoid distributing static API keys |
| Public access disabled by default | Secure-by-default network configuration |
| Map-based model configuration | Support multiple independent deployments |
| Explicit model versions | Improve model lifecycle management |
| Structured outputs | Reduce coupling between infrastructure consumers |

## Cost Considerations

Model deployment capacity controls allocated inference throughput.

Actual billing depends on the selected deployment SKU and model
consumption.

Consumption-based deployments are recommended for initial
development and proof-of-concept environments.

Provisioned throughput should require explicit capacity planning
and cost approval.

## Validation

```bash
terraform fmt -recursive

terraform init -backend=false

terraform validate
```

Standalone module validation does not verify Azure quotas,
regional availability, organizational policies, or deployment
permissions.

## Current Limitations

The initial module does not provision:

- Private endpoints.
- Private DNS integration.
- Centralized diagnostic settings.
- AI gateways.
- Model-specific authorization.
- Multi-region inference.
- Automated model failover.
- Runtime model health monitoring.

These capabilities will be introduced incrementally as enterprise
platform requirements evolve.

## Status

Initial implementation.

Terraform configuration validation has succeeded. Azure resource
provisioning and runtime inference testing remain pending.