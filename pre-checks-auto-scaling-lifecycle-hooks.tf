##################################################
# AUTO SCALING - LIFECYCLE HOOKS
##################################################
 
resource "null_resource" "pre_check_auto_scaling_lifecycle_hook_timeout_or_failure_result_value" {
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_hook, value_hook in value.lifecycle_hook_config : 
            false 
            if (
              ! contains(
                local.auto_scaling_lifecycle_hook_timeout_or_failure_result_allowed_values,
                value_hook.timeout_or_failure_result
              )
            )
          ] 
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad lifecycle_hook_config.timeout_or_failure_result no tiene un valor correcto. Los valores permitidos son: ${join(",",local.auto_scaling_lifecycle_hook_timeout_or_failure_result_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_lifecycle_hook_lifecycle_transition_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_lifecycle_hook_timeout_or_failure_result_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_hook, value_hook in value.lifecycle_hook_config : 
            false 
            if (
              ! contains(
                local.auto_scaling_lifecycle_hook_lifecycle_transition_allowed_values,
                value_hook.lifecycle_transition
              )
            )
          ] 
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad lifecycle_hook_config.lifecycle_transition no tiene un valor correcto. Los valores permitidos son: ${join(",",local.auto_scaling_lifecycle_hook_lifecycle_transition_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_lifecycle_hook_only_one_initial_hook" {
  depends_on = [
    null_resource.pre_check_auto_scaling_lifecycle_hook_lifecycle_transition_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config :
          false 
          if (
            length([
              for key_hook, value_hook in value.lifecycle_hook_config : 
              true 
              if (
                value_hook.initial_hook
              )
            ]) > 1
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, se ha declarado más de un Lifecycle Hook inicial, es decir, en el map lifecycle_hook_config , más de uno de los objetos indicados tiene su propiedad initial_hook valiendo true . Esta propiedad solo puede valer true 0 ó 1 veces en un mismo map."
    }
  }
}