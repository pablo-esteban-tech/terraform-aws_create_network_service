##################################################
# LOAD BALANCER - SECURITY
##################################################

resource "null_resource" "pre_check_load_balancer_security_desync_mitigation_mode_value" {
  depends_on = [
    null_resource.pre_check_load_balancer_alb_config_conflicts_with_nlb_config
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.security_config.desync_mitigation_mode != null
            ) && (
              ! contains(
                local.load_balancer_security_desync_mitigation_mode_allowed_values,
                value.security_config.desync_mitigation_mode 
              )              
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha dado un valor incorrecto a la propiedad security_config.desync_mitigation_mode . Debe ser uno de los valores permitidos: ${join(",",local.load_balancer_security_desync_mitigation_mode_allowed_values)} ."
    }
  }
} 

resource "null_resource" "pre_check_load_balancer_security_at_least_one_sg" {
  depends_on = [
    null_resource.pre_check_load_balancer_security_desync_mitigation_mode_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            length(keys(value.security_config.security_groups)) < 1
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, no se han indicado grupos de seguridad a asociar. Esto no está  permitido, los LBs deben estar enlazados a al menos un grupo de seguridad."
    }
  }
} 