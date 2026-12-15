##################################################
# LOAD BALANCER - DNS RECORD
##################################################

resource "aws_route53_record" "load_balancer_dns_records" {
  depends_on = [
    null_resource.pre_check_main_load_balancer_complement
  ]

  for_each = local.load_balancer_dns_record_map

  ##################################################
  # GENERAL
  ##################################################

  type = each.value.type

  # si la propiedad name vale "#{domain_name}", se utiliza el nombre de la hosted zone indicada en el data source correspondiente, en el resto de casos se usa el nombre que proviene de los valores locales
  name = (
    each.value.name == "#{domain_name}" ?
      data.aws_route53_zone.load_balancer_dns_record_hosted_zone[
        each.value.hosted_zone.name
      ].name
    :
      each.value.name
  )

  # si se ha indicado la hosted zone por id, se introduce el id directamente, si se ha indicado por nombre, se obtiene el ID del data source correspondiente
  zone_id = (
    each.value.hosted_zone.name != null ?
      data.aws_route53_zone.load_balancer_dns_record_hosted_zone[
        each.value.hosted_zone.name
      ].id
    :
      each.value.hosted_zone.id
  )

  ##################################################
  # CNAME CONFIG
  ##################################################

  ttl = each.value.ttl

  # esta propiedad, que solo puede tener valor en caso de records que no sean de tipo alias, es un array con el nombre DNS del LB, y al ser un valor que se obtiene tras el apply, lo calculamos en el propio recurso, y no en los valores locales
  records = (
    each.value.input_type != "alias" ?
      [
        local.__output_load_balancers_map[each.value.load_balancer_name].dns_name
      ]
    :
      null
  )

  ##################################################
  # ALIAS CONFIG
  ##################################################

  dynamic "alias" {
    for_each = each.value.alias_config

    content {
      name = local.__output_load_balancers_map[each.value.load_balancer_name].dns_name
      zone_id = local.__output_load_balancers_map[each.value.load_balancer_name].zone_id
      evaluate_target_health = alias.value.evaluate_target_health
    }
  }
}

##################################################
# LOAD BALANCER - DNS RECORD - HOSTED ZONE
##################################################

# se obtiene el ID de las hosted zones que se hayan indicado por nombre en la configuracion de records DNS para LBs
data "aws_route53_zone" "load_balancer_dns_record_hosted_zone" {
  depends_on = [
    null_resource.pre_check_main_load_balancer_pre_checks
  ]

  for_each = local.load_balancer_dns_record_hosted_zones_names

  name = each.value
}