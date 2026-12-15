##################################################
# LOAD BALANCER - DNS RECORD
##################################################

resource "null_resource" "pre_check_load_balancer_dns_record_type_value" {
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
              value.dns_record_config != null
            ) && (
              ! contains(
                local.load_balancer_dns_record_type_allowed_values,
                value.dns_record_config.type
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración del record DNS de alguno de los Load Balancers, se ha facilitado una configuración incorrecta en la propiedad dns_record_config.type . Los valores permitidos son los siguientes: ${join(",", local.load_balancer_dns_record_type_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_load_balancer_dns_record_name_not_empty" {
  depends_on = [
    null_resource.pre_check_load_balancer_dns_record_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.dns_record_config != null
            ) && (
              length(value.dns_record_config.name) < 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración del record DNS de alguno de los Load Balancers, se ha facilitado una configuración incorrecta en la propiedad dns_record_config.name . No debe ser una string vacia."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_dns_record_name_regex_alias_type" {
  depends_on = [
    null_resource.pre_check_load_balancer_dns_record_name_not_empty
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.dns_record_config != null
            ) && (
              value.dns_record_config.type == "alias"
            ) && (
              ! can(regex(
                local.load_balancer_dns_record_name_regex_alias_type,
                value.dns_record_config.name
              ))
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración del record DNS de alguno de los Load Balancers, se ha facilitado una configuración incorrecta en la propiedad dns_record_config.name . Debe cumplir con la expresion regular cuando el tipo de record es alias: ${local.load_balancer_dns_record_name_regex_alias_type}"
    }
  }
}

resource "null_resource" "pre_check_load_balancer_dns_record_name_regex_cname_type" {
  depends_on = [
    null_resource.pre_check_load_balancer_dns_record_name_regex_alias_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.dns_record_config != null
            ) && (
              value.dns_record_config.type == "CNAME"
            ) && (
              ! can(regex(
                local.load_balancer_dns_record_name_regex_cname_type,
                value.dns_record_config.name
              ))
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración del record DNS de alguno de los Load Balancers, se ha facilitado una configuración incorrecta en la propiedad dns_record_config.name . Debe cumplir con la expresion regular cuando el tipo de record es CNAME: ${local.load_balancer_dns_record_name_regex_cname_type}"
    }
  }
}

resource "null_resource" "pre_check_load_balancer_dns_record_hosted_zone_properties_conflict" {
  depends_on = [
    null_resource.pre_check_load_balancer_dns_record_name_regex_cname_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.dns_record_config != null
            ) && (
              length(
                [
                  for i in local.load_balancer_dns_record_hosted_zone_identification_methods :
                  i 
                  if (
                    value.dns_record_config.hosted_zone[i] != null
                  )
                ]
              ) != 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración del record DNS de alguno de los Load Balancers, se ha facilitado una configuración incorrecta en la propiedad dns_record_config.hosted_zone . Debe indicarse una de las siguientes propiedades, no ambas a la vez, o ninguna: ${join(",", local.load_balancer_dns_record_hosted_zone_identification_methods)}"
    }
  }
}

resource "null_resource" "pre_check_load_balancer_dns_record_hosted_zone_named_when_record_name_is_domain_name" {
  depends_on = [
    null_resource.pre_check_load_balancer_dns_record_hosted_zone_properties_conflict
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.dns_record_config != null
            ) && (
              value.dns_record_config.name == "#{domain_name}"
            ) && (
              value.dns_record_config.hosted_zone.name == null
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración del record DNS de alguno de los Load Balancers, se ha facilitado una configuración incorrecta en la propiedad dns_record_config.name . Cuando el nombre del record es #{domain_name} , indicando que se quiere utilizar el nombre de la propia zona para identificar en DNS al LB, es necesario identificar a la Hosted Zone con su nombre, a través de dns_record_config.hosted_zone.name ."
    }
  }
}

# TODO test
resource "null_resource" "pre_check_load_balancer_dns_record_only_one_uses_domain_name_per_hosted_zone" {
  depends_on = [
    null_resource.pre_check_load_balancer_dns_record_hosted_zone_named_when_record_name_is_domain_name
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.load_balancer_dns_record_map :
          false
          if (
            (
              value.name == "#{domain_name}"
            ) && (
              length(
                [
                  for key_rec, value_rec in local.load_balancer_dns_record_map :
                  value_rec 
                  if (
                    (
                      (
                        value.hosted_zone.id != null
                      ) && (
                        value_rec.hosted_zone.id != null
                      ) && (
                        value.hosted_zone.id == value_rec.hosted_zone.id
                      ) && (
                        value_rec.name == "#{domain_name}"
                      )
                    ) || (
                      (
                        value.hosted_zone.name != null
                      ) && (
                        value_rec.hosted_zone.name != null
                      ) && (
                        value.hosted_zone.name == value_rec.hosted_zone.name
                      ) && (
                        value_rec.name == "#{domain_name}"
                      )
                    )
                  )
                ]
              ) > 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración del record DNS de alguno de los Load Balancers, se ha facilitado una configuración incorrecta en la propiedad dns_record_config . Solamente un LB por cada zona declarada, tanto por nombre como por ID, puede tener la propiedad dns_record_config.name con el valor #{domain_name} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_dns_record_ttl_only_if_cname_type" {
  depends_on = [
    null_resource.pre_check_load_balancer_dns_record_only_one_uses_domain_name_per_hosted_zone
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.dns_record_config != null
            ) && (
              value.dns_record_config.type != "CNAME"
            ) && (
              value.dns_record_config.ttl != null
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración del record DNS de alguno de los Load Balancers, se ha facilitado una configuración incorrecta en la propiedad dns_record_config.ttl . Solo debe tener valor para records de tipo CNAME."
    }
  }
}