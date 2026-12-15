##################################################
# TARGET GROUP - TIME
##################################################

# al usar for_each, este recurso actualiza la fecha de creación por cada target group al ser definido o destruido en los valores de entrada
resource "time_static" "target_group_creation" {
  for_each = var.target_group_config
}

# al usar for_each, este recurso actualiza la fecha de modificacion por cada target group al cambiar alguno de sus atributos definidos en triggers
resource "time_static" "target_group_modification" {
  for_each = var.target_group_config

  triggers = local.target_group_for_time_trigger_map[each.key]
}