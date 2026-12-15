##################################################
# LAUNCH TEMPLATE - MISC - CPU OPTIONS
##################################################

resource "null_resource" "pre_check_launch_template_cpu_options_threads_per_core_value" {
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            (
              value.cpu_options.threads_per_core != null
            ) && (
              (
                value.cpu_options.threads_per_core < 1
              ) || (
                value.cpu_options.threads_per_core > 2
              )
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de las cpu_options para alguna de las Launch Templates, se ha indicado un valor incorrecto para la propiedad threads_per_core. Debe ser o bien 1 o bien 2."
    }
  }
}

##################################################
# LAUNCH TEMPLATE - MISC - STATE OPTIONS
##################################################

resource "null_resource" "pre_check_launch_template_shutdown_behavior_value" {
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            (
              value.state_options.shutdown_behavior != null
            ) && (
              ! contains(
                local.launch_template_shutdown_behavior_allowed_values,
                value.state_options.shutdown_behavior
              )
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de alguna de las Launch Templates, la propiedad state_options.shutdown_behavior debe tener uno de los valores permitidos: ${join(",",local.launch_template_shutdown_behavior_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_launch_template_automatic_recovery_value" {
  depends_on = [ 
    null_resource.pre_check_launch_template_shutdown_behavior_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            (
              value.state_options.automatic_recovery != null
            ) && (
              ! contains(
                local.launch_template_automatic_recovery_allowed_values,
                value.state_options.automatic_recovery
              )
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de alguna de las Launch Templates, la propiedad state_options.automatic_recovery debe tener uno de los valores permitidos: ${join(",",local.launch_template_automatic_recovery_allowed_values)}"
    }
  }
}

##################################################
# LAUNCH TEMPLATE - MISC - MARKET OPTIONS
##################################################

resource "null_resource" "pre_check_launch_template_market_options_market_type_value" {
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            (
              value.market_options.market_type != null
            ) && (
              ! contains(
                local.launch_template_market_type_allowed_values,
                value.market_options.market_type
              )
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de alguna Launch Template, si se da valor a la propiedad market_options.market_type, debe tener uno de los valores permitidos: ${join(",",local.launch_template_market_type_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_launch_template_market_options_spot_opts_market_type_value" {
  depends_on = [ 
    null_resource.pre_check_launch_template_market_options_market_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            (
              value.market_options.spot_options != null
            ) && (
              value.market_options.market_type != "spot"
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de alguna Launch Template, si se da valor a las propiedades de market_options.spot_options, la propiedad market_options.market_type debe valer 'spot'."
    }
  }
}

resource "null_resource" "pre_check_launch_template_market_options_spot_opts_instance_interruption_behavior_value" {
  depends_on = [ 
    null_resource.pre_check_launch_template_market_options_spot_opts_market_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            (
              value.market_options.spot_options != null
            ) && (
              value.market_options.spot_options.instance_interruption_behavior != null
            ) && (
              ! contains(
                local.launch_template_market_options_instance_interruption_behavior_allowed_values,
                value.market_options.spot_options.instance_interruption_behavior
              )
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de alguna Launch Template, se ha dado un valor incorrecto a la propiedad market_options.spot_options.instance_interruption_behavior . Los valores permitidos son: ${join(",", local.launch_template_market_options_instance_interruption_behavior_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_launch_template_market_options_spot_opts_request_type_value" {
  depends_on = [ 
    null_resource.pre_check_launch_template_market_options_spot_opts_instance_interruption_behavior_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            (
              value.market_options.spot_options != null
            ) && (
              value.market_options.spot_options.request_type != null
            ) && (
              ! contains(
                local.launch_template_market_options_request_type_allowed_values,
                value.market_options.spot_options.request_type
              )
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de alguna Launch Template, se ha dado un valor incorrecto a la propiedad market_options.spot_options.request_type . Los valores permitidos son: ${join(",", local.launch_template_market_options_request_type_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_launch_template_market_options_spot_opts_request_type_one_time_shutdown_behavior_value" {
  depends_on = [ 
    null_resource.pre_check_launch_template_market_options_spot_opts_request_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            (
              value.market_options.spot_options != null
            ) && (
              value.market_options.spot_options.request_type == "one-time"
            ) && (
              value.state_options.shutdown_behavior != "terminate"
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de alguna Launch Template, si la opción market_options.spot_options.request_type vale 'one-time' , el valor de la propiedad state_options.shutdown_behavior debe ser 'terminate' ."
    }
  }
}

resource "null_resource" "pre_check_launch_template_market_options_spot_opts_request_type_persistent_shutdown_behavior_value" {
  depends_on = [ 
    null_resource.pre_check_launch_template_market_options_spot_opts_request_type_one_time_shutdown_behavior_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            (
              value.market_options.spot_options != null
            ) && (
              value.market_options.spot_options.request_type == "persistent"
            ) && (
              value.state_options.shutdown_behavior == "terminate"
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de alguna Launch Template, si la opción market_options.spot_options.request_type vale 'persistent' , el valor de la propiedad state_options.shutdown_behavior NO debe valer 'terminate' ."
    }
  }
}