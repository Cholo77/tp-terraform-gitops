variable "server_data" {
  description = "Liste des serveurs pour generer ansible_inputs/inventory.yaml"
  type = list(object({
    name = string
    ip   = string
  }))
}
