# tf-networking-acc-setup

Terraform stack for the **Networking account** only.

## What this creates

- A **Transit Gateway (TGW)** to act as the central hub
- Two **TGW route tables** (`argocd` and `tenants`) for segmentation
- Optional **AWS RAM share** of the TGW to other accounts (ArgoCD + tenants)
- Optional **Secrets Manager** new version on an **existing** secret **`/tgw/<key>`** (e.g. **`/tgw/hub`**), same two-segment style as **`/s3/<bucket-name>`**, controlled by `networking_outputs_secret_key`. **Jenkins** (`trivelta-ci-cd/networking-acc/networking-acc-tf-deploy.Jenkinsfile`) always passes **`hub`** → secret name **`/tgw/hub`** (not a job parameter).

## What this does NOT create

- No `aws_ec2_transit_gateway_vpc_attachment` resources (those go in `tf-tgw-attachment-setup`)

## Example usage

Create a `terraform.tfvars` (or pass via your pipeline):

```hcl
aws_region = "us-east-2"

tgw_name = "rebet-central-tgw"

enable_tgw_ram_share = true
tgw_share_principals = [
  "111122223333", # ArgoCD account
  "444455556666", # Tenant 1
  "777788889999", # Tenant 2
  "000011112222", # Tenant 3
]

# Optional: create secret /tgw/hub in AWS first; set the second path segment only.
networking_outputs_secret_key = "hub"

tags = {
  Project = "rebet"
  Owner   = "platform"
}
```

## Notes

- This stack sets TGW defaults (`default_route_table_association` and `default_route_table_propagation`) to **disable** so attachments can be explicitly associated/propagated in the attachment stack.

