##################################################
# LOAD BALANCER - GENERAL
##################################################

resource "null_resource" "pre_check_load_balancer_map_names_characters" {
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            ! can(regex(
              local.load_balancer_naming_regex,
              key
            ))
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se han facilitado nombres incorrectos. Los nombres de Load Balancers deben contener únicamente caracteres alfanuméricos y guiones, y no deben comenzar o terminar por guiones."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_alb_config_conflicts_with_nlb_config" {
  depends_on = [
    null_resource.pre_check_load_balancer_map_names_characters
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              (
                value.application_lb_config != null
              ) && (
                value.network_lb_config != null
              )
            ) || (
              (
                value.application_lb_config == null
              ) && (
                value.network_lb_config == null
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta. O bien no se ha dado valor ni al objeto application_lb_config ni a network_lb_config , o bien se ha dado valor a ambos. Es necesario que uno de ellos tenga valor en lada LB declarado, pero no ambos simultáneamente."
    }
  }
}