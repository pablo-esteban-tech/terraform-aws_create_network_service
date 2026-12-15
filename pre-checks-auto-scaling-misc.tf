##################################################
# AUTO SCALING - MISC
##################################################

resource "null_resource" "pre_check_auto_scaling_misc_suspended_processes_value" {

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config : 
          [
            for i in value.suspended_processes :
            false 
            if (
              ! contains(
                local.auto_scaling_suspended_processes_allowed_values,
                i
              )
            )
          ]
          if (
            value.suspended_processes != null
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad suspended_processes , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.auto_scaling_suspended_processes_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_misc_max_50_tags" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_misc_suspended_processes_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_groups_map : 
          false
          if (
            length([
              for key_tag, value_tag in value.tags :
              key_tag 
              if (
                value_tag != null
              )
            ]) > 50
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, se le han proporcionado más de 50 etiquetas, sumando las proporcionadas por el usuario y las que este módulo añade. Será necesario reducir la cantidad de etiquetas añadidas en los valores de entrada."
    }
  }
}