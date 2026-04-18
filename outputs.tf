output "transit_gateway_id" {
  description = "ID of the created Transit Gateway."
  value       = aws_ec2_transit_gateway.this.id
}

output "transit_gateway_arn" {
  description = "ARN of the created Transit Gateway."
  value       = aws_ec2_transit_gateway.this.arn
}

output "tgw_route_table_ids" {
  description = "Transit Gateway route table IDs created by this stack."
  value = {
    argocd  = aws_ec2_transit_gateway_route_table.argocd.id
    tenants = aws_ec2_transit_gateway_route_table.tenants.id
  }
}

output "tgw_ram_share_arn" {
  description = "ARN of the RAM share, if enabled."
  value       = var.enable_tgw_ram_share ? aws_ram_resource_share.tgw[0].arn : null
}

output "secretsmanager_networking_outputs_version_id" {
  description = "Version ID of the networking hub payload written to Secrets Manager, if networking_outputs_secret_key is set."
  value       = length(aws_secretsmanager_secret_version.networking_outputs) > 0 ? aws_secretsmanager_secret_version.networking_outputs[0].version_id : null
}

output "networking_outputs_secret_name" {
  description = "Resolved Secrets Manager secret name `/tgw/<key>` when networking_outputs_secret_key is non-empty."
  value       = local.networking_outputs_secret_name != "" ? local.networking_outputs_secret_name : null
}

output "secretsmanager_networking_outputs_secret_arn" {
  description = "ARN of the Secrets Manager secret used for networking hub outputs, if configured."
  value       = length(data.aws_secretsmanager_secret.networking_outputs) > 0 ? data.aws_secretsmanager_secret.networking_outputs[0].arn : null
}

