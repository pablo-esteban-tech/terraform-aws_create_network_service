##################################################
# LOAD BALANCER - TIME
##################################################

# al usar for_each, este recurso actualiza la fecha de creación por cada load balancer al ser definido o destruido en los valores de entrada
resource "time_static" "load_balancer_creation" {
  for_each = var.load_balancing_config
}

# al usar for_each, este recurso actualiza la fecha de modificacion por cada load balancer al cambiar alguno de sus atributos definidos en triggers
resource "time_static" "load_balancer_modification" {
  for_each = var.load_balancing_config

  triggers = local.load_balancer_for_time_trigger_map[each.key]
}