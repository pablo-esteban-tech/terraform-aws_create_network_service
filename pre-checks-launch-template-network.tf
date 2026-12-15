##################################################
# LAUNCH TEMPLATE - NETWORK
##################################################

resource "null_resource" "pre_check_launch_template_hostname_type_value" {
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            (
              value.hostname_type != null
            ) && (
              ! contains(
                local.launch_template_hostname_type_allowed_values,
                value.hostname_type
              )
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de alguna de las Launch Templates, la propiedad hostname_type debe tener uno de los valores permitidos: ${join(",",local.launch_template_hostname_type_allowed_values)}"
    }
  }
}
