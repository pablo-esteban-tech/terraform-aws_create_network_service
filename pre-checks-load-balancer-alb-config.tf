##################################################
# LOAD BALANCER - ALB CONFIG
##################################################

resource "null_resource" "pre_check_load_balancer_alb_config_idle_timeout_value" {
  depends_on = [
    null_resource.pre_check_load_balancer_alb_config_conflicts_with_nlb_config
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__application_load_balancers_map : 
          false 
          if (
            (
              value.application_lb_config.idle_timeout != null
            ) && (
              (
                value.application_lb_config.idle_timeout < 1
              ) || (
                value.application_lb_config.idle_timeout > 3600
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, se ha proporcionado un valor incorrecto en la propiedad application_lb_config.idle_timeout . Debe ser un número entre 1 y 3600."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_alb_config_xff_header_processing_mode_value" {
  depends_on = [
    null_resource.pre_check_load_balancer_alb_config_idle_timeout_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__application_load_balancers_map : 
          false 
          if (
            (
              value.application_lb_config.http_config.xff_header_processing_mode != null
            ) && (
              ! contains(
                local.load_balancer_alb_config_xff_header_processing_mode_allowed_values,
                value.application_lb_config.http_config.xff_header_processing_mode
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, se ha proporcionado un valor incorrecto en la propiedad application_lb_config.http_config.xff_header_processing_mode . Debe tener uno de los siguientes valores: ${join(",", local.load_balancer_alb_config_xff_header_processing_mode_allowed_values)} ."
    }
  }
}