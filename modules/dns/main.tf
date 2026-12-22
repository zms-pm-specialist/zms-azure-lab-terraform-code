# Private DNS zone for one estate.
#
# The VNet link auto-registers every VM under its computer name, so no
# per-host A records are needed. a_records adds optional aliases
# on top (the estate module uses host keys, e.g. "web" next to the
# auto-registered "zms-webapp-web").
#
# Do not use this in the adds deployment: the domain controllers are
# authoritative for alcor.co.in there, and an Azure private zone of the same
# name linked to that VNet would shadow them for any VM using Azure DNS.

resource "azurerm_private_dns_zone" "this" {
  name                = var.zone_name
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  name                 = var.link_name
  private_dns_zone_id  = azurerm_private_dns_zone.this.id
  virtual_network_id   = var.vnet_id
  registration_enabled = var.registration_enabled
  tags                 = var.tags
}

resource "azurerm_private_dns_a_record" "this" {
  for_each = var.a_records

  name                = each.key
  private_dns_zone_id = azurerm_private_dns_zone.this.id
  ttl                 = var.ttl
  records             = [each.value]
  tags                = var.tags
}
