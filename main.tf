terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_ec2_transit_gateway" "this" {
  description = "Central TGW for ArgoCD <-> tenant EKS connectivity"

  amazon_side_asn                 = var.tgw_amazon_side_asn
  auto_accept_shared_attachments  = var.tgw_auto_accept_shared_attachments
  default_route_table_association = var.tgw_default_route_table_association
  default_route_table_propagation = var.tgw_default_route_table_propagation
  dns_support                     = var.tgw_dns_support
  vpn_ecmp_support                = var.tgw_vpn_ecmp_support

  tags = merge(var.tags, {
    Name = var.tgw_name
  })
}

resource "aws_ec2_transit_gateway_route_table" "argocd" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id

  tags = merge(var.tags, {
    Name = "${var.tgw_name}-argocd-rt"
  })
}

resource "aws_ec2_transit_gateway_route_table" "tenants" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id

  tags = merge(var.tags, {
    Name = "${var.tgw_name}-tenants-rt"
  })
}

resource "aws_ram_resource_share" "tgw" {
  count = var.enable_tgw_ram_share ? 1 : 0

  name                      = var.tgw_ram_share_name
  allow_external_principals = false

  tags = var.tags
}

resource "aws_ram_resource_association" "tgw" {
  count = var.enable_tgw_ram_share ? 1 : 0

  resource_arn       = aws_ec2_transit_gateway.this.arn
  resource_share_arn = aws_ram_resource_share.tgw[0].arn
}

resource "aws_ram_principal_association" "tgw" {
  for_each = var.enable_tgw_ram_share ? toset(var.tgw_share_principals) : toset([])

  principal          = each.value
  resource_share_arn = aws_ram_resource_share.tgw[0].arn
}

