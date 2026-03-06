output "gateway_public_ip" {
  value = azurerm_public_ip.gateway.ip_address
}

output "vmss_id" {
  value = azurerm_linux_virtual_machine_scale_set.app.id
}

output "backend_pool_id" {
  value = tolist(azurerm_application_gateway.main.backend_address_pool)[0].id
}
