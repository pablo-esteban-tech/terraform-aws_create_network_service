locals {
  ##################################################
  # LOAD BALANCER - MAIN - ALB
  ##################################################

  # un map donde solamente aparecen los ALBs, y los objetos están pulidos para ser procesacor por el provider AWS
  __application_load_balancers_map = {
    for key, value in local.__load_balancers_map :
    key => merge(
      value,
      {
        ##################################################
        # GENERAL
        ##################################################

        load_balancer_type = "application"

        ##################################################
        # NETWORKING
        ##################################################

        network_config = merge(
          value.network_config,
          {
            subnets = {
              for key_subn, value_subn in value.network_config.subnets :
              key_subn => merge(
                value.network_config.subnets[key_subn],
                {
                  load_balancer_name = key

                  # AWS no permite especificar IPs publicas concretas ni crear recursos de tipo aws_eip para ALBs, por lo que en el caso de los ALBs esta propiedad siempre vale false
                  assign_public_ip_address = false
                }
              )
            }
          }
        )

        ##################################################
        # ALB CONFIG
        ##################################################

        application_lb_config = merge(
          value.application_lb_config,
          {
            enable_cross_zone_load_balancing = true
          }
        )

        ##################################################
        # MISC
        ##################################################

        tags = merge(
          value.tags,
          {
            load_balancer_type = "application"

            enable_cross_zone_load_balancing = true

            enable_http2 = value.application_lb_config.http_config.enable_http2

            preserve_host_header = value.application_lb_config.http_config.preserve_host_header

            drop_invalid_header_fields = value.application_lb_config.http_config.drop_invalid_header_fields            
          }
        )
      }
    ) 
    if (
      value.application_lb_config != null
    )
  }

  # un map identico al anterior, solo que en caso de usarse validate_only, no se crea ningun recurso, y se añade la etiqueta modified_on
  application_load_balancers_map = (
    var.validate_only ?
      {}
    :
      {
        for key, value in local.__application_load_balancers_map :
        key => merge(
          value,
          {
            tags = merge(
              value.tags,
              {
                modified_on = time_static.load_balancer_modification[key].rfc3339
              }
            )
          }
        )
      }
  )

  ##################################################
  # LOAD BALANCER - MAIN - NLB
  ##################################################

  # un map donde solamente aparecen los NLBs, y los objetos están pulidos para ser procesados por el provider AWS
  __network_load_balancers_map = {
    for key, value in local.__load_balancers_map :
    key => merge(
      value,
      {
        ##################################################
        # GENERAL
        ##################################################

        load_balancer_type = "network"

        ##################################################
        # NETWORKING
        ##################################################

        network_config = merge(
          value.network_config,
          {
            subnets = {
              for key_subn, value_subn in value.network_config.subnets :
              key_subn => merge(
                value.network_config.subnets[key_subn],
                {
                  load_balancer_name = key

                  # en el caso de los NLBs, si se les asignan IPs publicas, es porque el LB no es interno
                  assign_public_ip_address = ! value.internal

                  # este es el valor que, en caso de que se asigne una IP publica al LB en esta subred, identifica a la IP publica concreta creada
                  aws_eip_resource_associated_name = join(
                    "_",
                    [
                      key,
                      key_subn
                    ]
                  )
                }
              )
            }
          }
        )

        ##################################################
        # MISC
        ##################################################

        tags = merge(
          value.tags,
          {
            load_balancer_type = "network"

            enable_cross_zone_load_balancing = value.network_lb_config.enable_cross_zone_load_balancing

            dns_record_client_routing_policy = value.network_lb_config.dns_record_client_routing_policy
          }
        )
      }
    )
    if (
      value.network_lb_config != null
    )
  }

  # un map identico al anterior, solo que en caso de usarse validate_only, no se crea ningun recurso, y se añade la etiqueta modified_on
  network_load_balancers_map = (
    var.validate_only ?
      {}
    :
      {
        for key, value in local.__network_load_balancers_map :
        key => merge(
          value,
          {
            tags = merge(
              value.tags,
              {
                modified_on = time_static.load_balancer_modification[key].rfc3339
              }
            )
          }
        )
      }
  )

  ##################################################
  # LOAD BALANCER - MAIN - ALL
  ##################################################

  # un map donde aparecen todos los LBs declarados, y se les configura algunas de sus caracteristicas (las que son comunes a los ALBs y NLBs) para ser procesados por el recurso aws_lb  
  __load_balancers_map = {
    for key, value in var.load_balancing_config :
    key => merge(
      value,
      {
        ##################################################
        # SECURITY
        ##################################################

        security_group_ids = [
          for key_sg, value_sg in value.security_config.security_groups :
          value_sg.id
        ]

        ##################################################
        # LOGGING
        ##################################################

        logging_config = merge(
          value.logging_config,
          {
            # si se ha dado valor a los logs de un cierto tipo, en caso de haberlos habilitado, se obtiene la configuracion proporcionada directamente. Si no, se incluye un nombre de bucket placeholder, para permitir habilitar o deshabilitar el logging en caliente
            access_logs = (
              value.logging_config.access_logs.enabled ?
                value.logging_config.access_logs
              :
                merge(
                  value.logging_config.access_logs,
                  {
                    bucket = ""
                  }
                )
            )

            connection_logs = (
              value.logging_config.connection_logs.enabled ?
                value.logging_config.connection_logs
              :
                merge(
                  value.logging_config.connection_logs,
                  {
                    bucket = ""
                  }
                )
            )
            
            health_check_logs = (
              value.logging_config.health_check_logs.enabled ?
                value.logging_config.health_check_logs
              :
                merge(
                  value.logging_config.health_check_logs,
                  {
                    bucket = ""
                  }
                )
            )
          }
        )

        ##################################################
        # MISC
        ##################################################

        # como esta propiedad va a ser procesada por un bloque dinamico, si vale null, debemos pasar un array vacio
        minimum_capacity_units = (
          value.minimum_capacity_units != null ?
            [
              value.minimum_capacity_units
            ]
          :
            []
        )

        tags = merge(
          value.tags,
          {
            ##################################################
            # GENERAL
            ##################################################

            Name = key  
            internal = value.internal

            ##################################################
            # TIME
            ##################################################

            created_on = time_static.load_balancer_creation[key].rfc3339

            ##################################################
            # SECURITY
            ##################################################

            security_group_ids = join(
              " ",
              [
                for key_sg, value_sg in value.security_config.security_groups :
                value_sg.id
              ]
            )

            security_group_names = join(
              " ",
              keys(value.security_config.security_groups)
            )

            ##################################################
            # NETWORKING
            ##################################################

            subnet_ids = join(
              " ",
              [
                for key_subn, value_subn in value.network_config.subnets :
                value_subn.id
              ]
            )

            subnet_names = join(
              " ",
              keys(value.network_config.subnets)
            )

            availability_zones = join(
              " ",
              toset([
                for key_subn, value_subn in value.network_config.subnets :
                value_subn.availability_zone
              ])
            )

            ##################################################
            # LOGGING
            ##################################################

            access_logs_enabled = value.logging_config.access_logs.enabled

            access_logs_bucket_name = (
              value.logging_config.access_logs.enabled ?
                value.logging_config.access_logs.bucket
              :
                null
            ) 

            connection_logs_enabled = value.logging_config.connection_logs.enabled

            connection_logs_bucket_name = (
              value.logging_config.connection_logs.enabled ?
                value.logging_config.connection_logs.bucket
              :
                null
            )

            health_check_logs_enabled = value.logging_config.health_check_logs.enabled

            health_check_logs_bucket_name = (
              value.logging_config.health_check_logs.enabled ?
                value.logging_config.health_check_logs.bucket
              :
                null
            )

            ##################################################
            # DNS RECORD
            ##################################################

            dns_record_created = (
              value.dns_record_config != null ?
                true 
              : 
                false
            )

            dns_record_type = (
              value.dns_record_config != null ?
                value.dns_record_config.type 
              : 
                null
            )
          }
        )
      }
    )
  }

  ##################################################
  # LOAD BALANCER - NETWORK - PUBLIC IP 
  ##################################################

  # un map que será usado para la creación de IPs publicas a ser asignadas a los LBs. Se crea una por subred, y por tanto en el map se proporciona un objeto por cada una de las subredes de cada LB, donde las claves son la concatenacion del nombre del LB y la subred pertinente
  load_balancers_public_ip_addresses_map = merge([
    # en este bucle se obtienen todos los objetos de LBs tras haberles realizado el procesamiento de networking, aunque al menos en el estado actual de la API de AWS los ALBs no pueden ser asignados IPs publicas, y por tanto en este map siempre serán descartados
    for key, value in merge(
      local.network_load_balancers_map,
      local.application_load_balancers_map
    ) :
    {
      for key_subn, value_subn in value.network_config.subnets :
      "${join(
        "_",
        [
          key, 
          key_subn
        ]
      )}" => merge(
        value_subn,
        {
          domain = "vpc"

          tags = {
            load_balancer_name = key
            load_balancer_subnet_name = key_subn
            load_balancer_subnet_id = value_subn.id
            vpc_id = value_subn.vpc_id
          }
        }
      )
      if (
        value_subn.assign_public_ip_address 
      )
    }
  ]...)
}