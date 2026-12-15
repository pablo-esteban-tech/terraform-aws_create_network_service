##################################################
# LOAD BALANCER - NETWORK
##################################################

resource "null_resource" "pre_check_load_balancer_network_at_least_one_subnet" {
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
              value.network_config.subnets == null
            ) || (
              (
                value.network_config.subnets != null
              ) && (
                length(keys(value.network_config.subnets)) == 0
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta en el bloque network_config.subnets . Es necesario indicar al menos una subred."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_network_one_subnet_per_az" {
  depends_on = [
    null_resource.pre_check_load_balancer_network_at_least_one_subnet
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.network_config.subnets != null
            ) && (
              length([
                for key_subn, value_subn in value.network_config.subnets :
                value_subn.availability_zone
              ]) != length(toset([
                for key_subn, value_subn in value.network_config.subnets :
                value_subn.availability_zone
              ]))
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta en el bloque network_config.subnets . No debe haber más de una subred en la misma AZ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_network_subnets_id_unique" {
  depends_on = [
    null_resource.pre_check_load_balancer_network_one_subnet_per_az
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.network_config.subnets != null
            ) && (
              length([
                for key_subn, value_subn in value.network_config.subnets :
                value_subn.id
              ]) != length(toset([
                for key_subn, value_subn in value.network_config.subnets :
                value_subn.id
              ]))
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta en el bloque network_config.subnets . No debe haber más de una subred con el mismo ID."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_network_subnets_only_one_vpc_id" {
  depends_on = [
    null_resource.pre_check_load_balancer_network_subnets_id_unique
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.network_config.subnets != null
            ) && (
              length(toset([
                for key_subn, value_subn in value.network_config.subnets :
                value_subn.vpc_id
              ])) > 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta en el bloque network_config.subnets . Todas las subredes deben pertenecer a la misma VPC."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_network_alb_at_least_2_subnets" {
  depends_on = [
    null_resource.pre_check_load_balancer_network_subnets_only_one_vpc_id
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.application_lb_config != null
            ) && (
              length(keys(value.network_config.subnets)) < 2
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, se ha proporcionado una configuración incorrecta en el bloque network_config.subnets . Si el LB es de tipo ALB, debe tener al menos 2 subredes declaradas en network_config.subnets ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_network_private_ipv4_address_only_on_nlb" {
  depends_on = [
    null_resource.pre_check_load_balancer_network_alb_at_least_2_subnets
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_subn, value_subn in value.network_config.subnets :
            false
            if (
              value_subn.private_ipv4_address != null
            )
          ] 
          if (
            value.application_lb_config != null
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta en el bloque network_config.subnets . Si el LB es de tipo ALB, la propiedad network_config.subnets[*].private_ipv4_address no debe tener valor, ya que éstos no soportan la asignación de direcciones IP estáticas."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_network_client_keep_alive_value" {
  depends_on = [
    null_resource.pre_check_load_balancer_network_private_ipv4_address_only_on_nlb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.network_config.client_keep_alive != null
            ) && (
              (
                value.network_config.client_keep_alive < 60
              ) || (
                value.network_config.client_keep_alive > 604800
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado un valor incorrecto en la propiedad network_config.client_keep_alive . Debe ser un número entre 60 y 604800."
    }
  }
}