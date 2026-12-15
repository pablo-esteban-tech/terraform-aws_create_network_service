locals {
  ##################################################
  # LOAD BALANCER - OUTPUT
  ##################################################

  # un map donde aparecen todos los objetos devueltos por los recursos  aws_lb
  __output_load_balancers_map = merge(
    aws_lb.application_load_balancers,
    aws_lb.network_load_balancers
  )

  # un map donde aparecen todos los LBs, y los objetos devueltos por los recursos  aws_lb, junto con propiedades añadidas como los listeners
  output_load_balancers_map = merge(
    local.output_application_load_balancers_map,
    local.output_network_load_balancers_map
  )

  ##################################################
  # LOAD BALANCER - ALB - OUTPUT
  ##################################################

  # un map donde solamente aparecen los ALBs, y los objetos devueltos por los recursos  aws_lb, junto con propiedades añadidas como los listeners
  output_application_load_balancers_map = {
    for key, value in aws_lb.application_load_balancers :
    key => merge(
      value,
      {
        # añadimos los listeners asociados al LB
        listeners = local.output_load_balancer_listeners_per_lb_map[key]

        # obtener la info del record DNS, en caso de que exista
        dns_record = (
          contains(
            keys(local.output_load_balancer_dns_record_map),
            key
          ) ?
            local.output_load_balancer_dns_record_map[key]
          :
            null
        )
      }
    )
  }

  ##################################################
  # LOAD BALANCER - NLB - OUTPUT
  ##################################################

  # un map donde solamente aparecen los ALBs, y los objetos devueltos por los recursos  aws_lb, junto con propiedades añadidas como los listeners y las IPs publicas enlazadas 
  output_network_load_balancers_map = {
    for key, value in aws_lb.network_load_balancers :
    key => merge(
      value,
      {
        # añadimos los listeners asociados al LB
        listeners = local.output_load_balancer_listeners_per_lb_map[key]

        # obtener las direcciones IP publicas creadas para este NLB
        public_ip_addresses = (
          contains(
            keys(local.output_load_balancer_public_ip_addresses_per_lb),
            key
          ) ?
            local.output_load_balancer_public_ip_addresses_per_lb[key]
          :
            {}
        )

        # obtener la info del record DNS, en caso de que exista
        dns_record = (
          contains(
            keys(local.output_load_balancer_dns_record_map),
            key
          ) ?
            local.output_load_balancer_dns_record_map[key]
          :
            null
        )
      }
    )
  }

  ##################################################
  # LOAD BALANCER - NETWORK - PUBLIC IP 
  ##################################################

  # map con las IPs publicas asignadas a LBs, donde las claves son la concatenacion del nombre del LB y el de cada subred concreta 
  output_load_balancer_public_ip_addresses_map = aws_eip.load_balancer_public_ip_addresses

  # map de preparacion para output_load_balancer_public_ip_addresses_per_lb
  __output_load_balancer_public_ip_addresses_per_lb = {
    for key, value in local.load_balancers_public_ip_addresses_map :
    value.load_balancer_name => {
      "${value.tags.load_balancer_subnet_name}" = merge(
        aws_eip.load_balancer_public_ip_addresses[key],
        {
          load_balancer_subnet_name = value.tags.load_balancer_subnet_name
          load_balancer_subnet_id = value.tags.load_balancer_subnet_id
          vpc_id = value.tags.vpc_id
          load_balancer_name = value.load_balancer_name
        }
      )
    }...
  }

  # map donde se organizan las IP publicas asignadas a LBs, donde las claves son lso nombres de los LBs (solo aparecen aquellos que tengan al menos una IP publica asignada), y su valor es un map con los nombres de las subredes, que aountan al objeto de IP publica asignado a dicha subred
  output_load_balancer_public_ip_addresses_per_lb = {
    for key, value in local.__output_load_balancer_public_ip_addresses_per_lb :
    key => merge(value...)
  }
}