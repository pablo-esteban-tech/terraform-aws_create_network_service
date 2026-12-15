locals {
  ##################################################
  # LOAD BALANCER - DNS RECORD - MAIN
  ##################################################

  # un map donde las claves son los nombres de aquellos LBs para los que se vaya a crear un record DNS, y apuntan a un objeto con las propiedades a incluir en el objeto aws_route53_record
  load_balancer_dns_record_map = (
    var.validate_only ?
      {}
    :
      {
        for key, value in var.load_balancing_config :
        key => merge(
          value.dns_record_config,
          {
            # el tipo de record. Si es alias en los valores de entrada, indica que se quiere crear un recod tipo A
            type = (
              value.dns_record_config.type == "alias" ?
                "A"
              :
                value.dns_record_config.type
            )

            # el nombre a indicar en el record DNS, que depende del valor de entrada proporcionado por el usuario
            name = (
              value.dns_record_config.name == "#{lb_name}" ?
                key 
              :
                value.dns_record_config.name
            )

            # si el tipo de record es alias, TTL no debe tener valor, en el resto de casos el valor por defecto es 600
            ttl = (
              value.dns_record_config.type != "alias" ?
                coalesce(
                  value.dns_record_config.ttl,
                  600
                )
              :
                null
            )

            # si el tipo de record es alias, este array tiene una posicion y configuracion para dicho tipo de record, si el record es de otro tipo esta propiedad es n array vacio, que no activará el bloque dinamico en el recurso
            alias_config = (
              value.dns_record_config.type == "alias" ?
                [
                  {
                    evaluate_target_health = true
                  }
                ]
              :
                []
            )

            load_balancer_name = key
            input_type = value.dns_record_config.type
          }
        )
        if (
          value.dns_record_config != null
        )
      }
  ) 

  ##################################################
  # LOAD BALANCER - DNS RECORD - HOSTED ZONE
  ##################################################

  # un array con los nombres de las hosted zones facilitados de los LBs. si en un LB se ha indicado en ID en vez del nombre de la zona, este array no incluye dicha posicion
  # esta estructura de datos se usa para la creacion de un data source que consulte la existencia y el ID de una hosted zone con el nombre indicado, y todos los recursos de tipo aws_route53_record donde se haya utilizado el mismo nombre de zona, utilizarán el mismo data source
  load_balancer_dns_record_hosted_zones_names = toset([
    for key, value in local.load_balancer_dns_record_map :
    value.hosted_zone.name
    if (
      value.hosted_zone.name != null
    )
  ])

  ##################################################
  # LOAD BALANCER - DNS RECORD - OUTPUT
  ##################################################

  # map donde los nombres son las claves de aquellos LBs que tengan un record DNS creado, y el valor es el objeto devuelto por el recurso AWS
  output_load_balancer_dns_record_map = aws_route53_record.load_balancer_dns_records
}