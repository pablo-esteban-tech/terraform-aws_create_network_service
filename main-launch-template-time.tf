##################################################
# LAUNCH TEMPLATE - TIME
##################################################

# al usar for_each, este recurso actualiza la fecha de creación por cada launch template al ser definido o destruido en los valores de entrada
resource "time_static" "launch_template_creation" {
  for_each = var.launch_template_config
}

# al usar for_each, este recurso actualiza la fecha de modificacion por cada launch template al cambiar alguno de sus atributos definidos en triggers
resource "time_static" "launch_template_modification" {
  for_each = var.launch_template_config

  triggers = local.launch_template_for_time_trigger_map[each.key]
}