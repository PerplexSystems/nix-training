# Deploying NixOS with Terraform

> Terraform provisions cloud resources. Use the [flake deployment workflow](remote-deployment.md) for NixOS configuration updates. The older Terraform module walkthrough below is historical reference: its pinned provider/module versions and non-flake deployment entry point need adaptation before reuse.

## 1. Boot a NixOS instance
```sh
# From the repository root, reuse the course's locked package collection.
NIXPKGS_ALLOW_UNFREE=1 nix shell --impure --inputs-from ./00-getting-started nixpkgs#terraform
terraform login        # Terraform Cloud as the state/lock backend (workspace execution mode: Local)
```
```hcl
terraform {
  backend "remote" {
    organization = "myorganization"
    workspaces { name = "myapp" }
  }
}
provider "aws" { region = "eu-central-1" }

module "nixos_image" {                           # ← the NixOS-specific part
  source  = "git::https://github.com/tweag/terraform-nixos.git//aws_image_nixos?ref=5f5a0408b299874d6a29d1271e9bffeee4c9ca71"
  release = "20.09"                              # returns the matching NixOS AMI
}

resource "aws_security_group" "ssh_and_egress" { … port 22 in, all out … }
resource "tls_private_key"   "state_ssh_key"   { algorithm = "RSA" }
resource "local_file"        "machine_ssh_key" { sensitive_content = tls_private_key.state_ssh_key.private_key_pem
                                                 filename = "${path.module}/id_rsa.pem"  file_permission = "0600" }
resource "aws_key_pair"      "generated_key"   { … public_key = tls_private_key.state_ssh_key.public_key_openssh }

resource "aws_instance" "machine" {
  ami             = module.nixos_image.ami
  instance_type   = "t3.micro"
  security_groups = [ aws_security_group.ssh_and_egress.name ]
  key_name        = aws_key_pair.generated_key.key_name
  root_block_device { volume_size = 50 }
}
output "public_dns" { value = aws_instance.machine.public_dns }
```
```sh
terraform init && terraform apply
```

## 2. Deploy configuration changes
```nix
# configuration.nix
{ modulesPath, ... }: {
  imports = [ (modulesPath + "/virtualisation/amazon-image.nix") ];
  # add options here: https://search.nixos.org/options
}
```
```hcl
module "deploy_nixos" {
  source               = "git::https://github.com/tweag/terraform-nixos.git//deploy_nixos?ref=5f5a0408b299874d6a29d1271e9bffeee4c9ca71"
  nixos_config         = "${path.module}/configuration.nix"
  target_host          = aws_instance.machine.public_ip
  ssh_private_key_file = local_file.machine_ssh_key.filename
  ssh_agent            = false
}
```
Each `terraform apply` now rebuilds and switches the instance.

## Caveats
- The target must already run NixOS, and the deploying host needs Nix.
- Local and target architectures must match, unless you set up [distributed builds](../03-derivations/distributed-builds.md).
- There's no elegant way to inject Terraform values into Nix.
- Each machine is evaluated separately, so memory use grows linearly with the fleet.
- The example pins old releases (20.09). Bump `release` and `ref` for real use. GCE is also supported.

## See also
- [remote-deployment.md](remote-deployment.md): the Terraform-free route with nixos-anywhere

---
Source: <https://nix.dev/tutorials/nixos/deploying-nixos-using-terraform.html>
