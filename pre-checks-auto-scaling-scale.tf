##################################################
# AUTO SCALING - SCALING - GENERAL
##################################################
 
resource "null_resource" "pre_check_auto_scaling_termination_policies_value" {  
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for i in value.scaling.termination_policies :
            false 
            if (
              ! contains(
                local.auto_scaling_termination_policies_allowed_values,
                i
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad scaling.termination_policies incluye un valor incorrecto. Los valores permitidos son: ${join(",",local.auto_scaling_termination_policies_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_termination_policies_default_last_value" { 
  depends_on = [  
    null_resource.pre_check_auto_scaling_termination_policies_value
  ] 
  
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          false
          if (
            (
              contains(
                value.scaling.termination_policies,
                "Default"
              )
            ) && (
              value.scaling.termination_policies[length(value.scaling.termination_policies) - 1] != "Default"
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad scaling.termination_policies incluye el valor Default en una posición que no es la última de la lista. El valor Deffault, en caso de incluirlo, debe ser el último."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_maintenance_policy_min_healthy_percentage_value" { 
  depends_on = [  
    null_resource.pre_check_auto_scaling_termination_policies_default_last_value
  ] 
  
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          false
          if (
            (
              value.scaling.instance_maintenance_policy != null
            ) && (
              value.scaling.instance_maintenance_policy.min_healthy_percentage != null
            ) && (
              (
                value.scaling.instance_maintenance_policy.min_healthy_percentage < 0
              ) || (
                value.scaling.instance_maintenance_policy.min_healthy_percentage > 100
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad scaling.instance_maintenance_policy.min_healthy_percentage no tiene un valor adecuado. Debe ser un número entre 0 y 100."
    }
  }
}
 
resource "null_resource" "pre_check_auto_scaling_instance_maintenance_policy_max_healthy_percentage_value" { 
  depends_on = [  
    null_resource.pre_check_auto_scaling_instance_maintenance_policy_min_healthy_percentage_value
  ] 
  
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          false
          if (
            (
              value.scaling.instance_maintenance_policy != null
            ) && (
              value.scaling.instance_maintenance_policy.max_healthy_percentage != null
            ) && (
              (
                value.scaling.instance_maintenance_policy.max_healthy_percentage < 100
              ) || (
                value.scaling.instance_maintenance_policy.min_healthy_percentage > 200
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad scaling.instance_maintenance_policy.max_healthy_percentage no tiene un valor adecuado. Debe ser un número entre 100 y 200."
    }
  }
}