# Publish central TGW outputs to `/tgw/<key>` (same two-segment pattern as tf-s3-setup `/s3/<bucket-name>`).

data "aws_caller_identity" "current" {}

locals {
  networking_outputs_secret_name = var.networking_outputs_secret_key != "" ? "/tgw/${var.networking_outputs_secret_key}" : ""
}

data "aws_secretsmanager_secret" "networking_outputs" {
  count = local.networking_outputs_secret_name != "" ? 1 : 0
  name  = local.networking_outputs_secret_name
}

resource "aws_secretsmanager_secret_version" "networking_outputs" {
  count = local.networking_outputs_secret_name != "" ? 1 : 0

  secret_id = data.aws_secretsmanager_secret.networking_outputs[0].id
  secret_string = jsonencode({
    aws_region          = var.aws_region
    account_id          = data.aws_caller_identity.current.account_id
    transit_gateway_id  = aws_ec2_transit_gateway.this.id
    transit_gateway_arn = aws_ec2_transit_gateway.this.arn
    tgw_route_table_ids = {
      argocd  = aws_ec2_transit_gateway_route_table.argocd.id
      tenants = aws_ec2_transit_gateway_route_table.tenants.id
    }
    tgw_ram_share_arn = var.enable_tgw_ram_share ? aws_ram_resource_share.tgw[0].arn : null
  })
}
