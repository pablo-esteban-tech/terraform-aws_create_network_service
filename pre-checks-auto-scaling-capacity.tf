##################################################
# AUTO SCALING - CAPACITY
##################################################

resource "null_resource" "pre_check_auto_scaling_capacity_max_greater_than_min_size" {
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config :
          false 
          if (
            value.capacity.min_size > value.capacity.max_size
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad capacity.max_size es menor que capacity.min_size . Esto no está permitido."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_capacity_desired_units_between_min_and_max_size" {
  depends_on = [
    null_resource.pre_check_auto_scaling_capacity_max_greater_than_min_size
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config :
          false 
          if (
            (
              value.capacity.desired_units != null
            ) && (
              (
                value.capacity.min_size > value.capacity.desired_units
              ) || (
                value.capacity.max_size < value.capacity.desired_units
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad capacity.desired_units, en caso de darle valor, debe estar entre capacity.min_size y capacity.max_size ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_capacity_distribution_strategy_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_capacity_desired_units_between_min_and_max_size
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config :
          false 
          if (
            (
              value.capacity.capacity_distribution_strategy != null 
            ) && (
              ! contains(
                local.auto_scaling_capacity_distribution_strategy_allowed_values,
                value.capacity.capacity_distribution_strategy 
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad capacity.capacity_distribution_strategy no tiene un valor correcto. Los valores permitidos son: ${join(",",local.auto_scaling_capacity_distribution_strategy_allowed_values)}"
    }
  }
}