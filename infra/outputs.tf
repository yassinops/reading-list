output "public_ip" {
  description = "Put this value in the GitHub variable VM_HOST"
  value       = azurerm_public_ip.ip.ip_address
}

output "ssh_command" {
  description = "To connect as the admin user"
  value       = "ssh -i ~/.ssh/azure_vm azureuser@${azurerm_public_ip.ip.ip_address}"
}

output "fingerprint_command" {
  description = "Reads the VM host key fingerprint WITHOUT using SSH"
  value       = "az vm run-command invoke -g ${azurerm_resource_group.rg.name} -n ${azurerm_linux_virtual_machine.vm.name} --command-id RunShellScript --scripts \"ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub\" --query \"value[0].message\" -o tsv"
}