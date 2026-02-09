terraform {
  required_version = ">= 1.5.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.2"
    }
  }
}

locals {
  static_inventory = {
    inventory = {
      vm1 = {
        name = "server_batman"
        ip   = "10.0.0.10"
      }
      vm2 = {
        name = "server_spiderman"
        ip   = "10.0.0.20"
      }
    }
  }

  dynamic_inventory = {
    inventory = {
      for idx, server in var.server_data :
      "vm${idx + 1}" => {
        name = server.name
        ip   = server.ip
      }
    }
  }
}

# Cas 1: fichier avec valeurs statiques
resource "local_file" "inventory_static" {
  filename = "${path.module}/ansible_inputs/inventory_static.yaml"
  content  = <<-EOT
    inventory:
      vm1:
        name: server_batman
        ip: 10.0.0.10
      vm2:
        name: server_spiderman
        ip: 10.0.0.20
  EOT
}

# Cas 2: fichier avec variables (server_data)
resource "local_file" "inventory_dynamic" {
  filename = "${path.module}/ansible_inputs/inventory.yaml"
  content = join("\n", concat(
    ["inventory:"],
    flatten([
      for idx, server in var.server_data : [
        "  vm${idx + 1}:",
        "    name: ${server.name}",
        "    ip: ${server.ip}"
      ]
    ])
  ))
}

# Etude null_resource: trace d'execution si le contenu change
resource "null_resource" "inventory_generated" {
  triggers = {
    static_hash  = sha256(local_file.inventory_static.content)
    dynamic_hash = sha256(local_file.inventory_dynamic.content)
  }

  provisioner "local-exec" {
    command = "echo '[null_resource] Inventories generated in ansible_inputs/'"
  }
}

output "dynamic_inventory_file" {
  value = local_file.inventory_dynamic.filename
}
