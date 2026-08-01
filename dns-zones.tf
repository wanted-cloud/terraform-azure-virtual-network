# azurerm 5.0: the vnet link takes private_dns_zone_id (the name+rg args were removed).
# This module does not own the zones (they're passed in by name), so build the id as a
# string. The subscription is split out of the already-created VNet's id — a managed
# resource, so it's KNOWN AT PLAN. A data-source lookup here would instead be deferred
# by the caller's `depends_on = [module.private_dns_zone]`, and since private_dns_zone_id
# is ForceNew, an unknown value would force-replace every existing link.
locals {
  linked_vnet_id           = var.subnet_management_enabled == true ? azurerm_virtual_network.this[0].id : azurerm_virtual_network.ignored_subnet_management[0].id
  linked_vnet_subscription = split("/", local.linked_vnet_id)[2]
}

resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each = {
    for link in var.private_dns_zones : link.name => link
  }

  name                 = each.value.name
  private_dns_zone_id  = "/subscriptions/${local.linked_vnet_subscription}/resourceGroups/${each.value.resource_group_name != "" ? each.value.resource_group_name : var.resource_group_name}/providers/Microsoft.Network/privateDnsZones/${each.value.private_dns_zone_name}"
  virtual_network_id   = local.linked_vnet_id
  registration_enabled = each.value.registration_enabled

  tags = merge(local.metadata.tags, each.value.tags)

  timeouts {
    create = try(
      local.metadata.resource_timeouts["azurerm_private_dns_zone_virtual_network_link"]["create"],
      local.metadata.resource_timeouts["default"]["create"]
    )
    read = try(
      local.metadata.resource_timeouts["azurerm_private_dns_zone_virtual_network_link"]["read"],
      local.metadata.resource_timeouts["default"]["read"]
    )
    update = try(
      local.metadata.resource_timeouts["azurerm_private_dns_zone_virtual_network_link"]["update"],
      local.metadata.resource_timeouts["default"]["update"]
    )
    delete = try(
      local.metadata.resource_timeouts["azurerm_private_dns_zone_virtual_network_link"]["delete"],
      local.metadata.resource_timeouts["default"]["delete"]
    )
  }
}