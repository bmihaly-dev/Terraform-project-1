
output "ssh_command_bastion" {
  value       = "ssh -i ~/.ssh/misi.pem ubuntu@${module.bastion[0].public_ip}"
  description = "SSH parancs a bastion hosthoz"
}