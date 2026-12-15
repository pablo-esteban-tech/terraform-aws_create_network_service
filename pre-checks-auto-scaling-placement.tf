##################################################
# AUTO SCALING - PLACEMENT
##################################################

resource "null_resource" "pre_check_auto_scaling_placement_at_least_one_subnet" {
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config :
          false 
          if (
            length(keys(value.placement.subnets)) < 1
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en el map placement.subnets no se han declarado subredes. Debe indicarse al menos una subred."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_placement_subnets_id_unique" {
  depends_on = [
    null_resource.pre_check_auto_scaling_placement_at_least_one_subnet
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config :
          false 
          if (
            length([
              for key, value in value.placement.subnets :
              value.id
            ]) != length(toset([
              for key, value in value.placement.subnets :
              value.id
            ]))
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en el map placement.subnets , se han declarado varias subredes con el mismo ID. Dentro de un mismo map, todos los ID deben ser únicos."
    }
  }
}