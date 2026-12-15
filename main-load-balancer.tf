##################################################
# LOAD BALANCER - MAIN - ALB
##################################################

resource "aws_lb" "application_load_balancers" {
  depends_on = [ 
    null_resource.pre_check_main_load_balancer
  ]

  for_each = local.application_load_balancers_map

  ##################################################
  # GENERAL
  ##################################################

  name = each.key

  internal = each.value.internal

  load_balancer_type = each.value.load_balancer_type

  ##################################################
  # SECURITY
  ##################################################

  security_groups = each.value.security_group_ids

  ##################################################
  # NETWORKING
  ##################################################

  # en el caso de los ALBs solo se incluye el ID de cada subred, el resto de propiedades no están soportadas por la API de AWS de momento
  dynamic "subnet_mapping" {
    for_each = each.value.network_config.subnets 

    content {
      subnet_id = subnet_mapping.value.id 
    }
  }

  client_keep_alive = each.value.network_config.client_keep_alive

  ##################################################
  # ALB CONFIG
  ##################################################

  idle_timeout = each.value.application_lb_config.idle_timeout

  enable_cross_zone_load_balancing = each.value.application_lb_config.enable_cross_zone_load_balancing

  enable_http2 = each.value.application_lb_config.http_config.enable_http2

  preserve_host_header = each.value.application_lb_config.http_config.preserve_host_header

  drop_invalid_header_fields = each.value.application_lb_config.http_config.drop_invalid_header_fields
  
  enable_tls_version_and_cipher_suite_headers = each.value.application_lb_config.http_config.enable_tls_version_and_cipher_suite_headers

  enable_xff_client_port = each.value.application_lb_config.http_config.enable_xff_client_port
  
  xff_header_processing_mode = each.value.application_lb_config.http_config.xff_header_processing_mode

  ##################################################
  # LOGGING
  ##################################################

  access_logs {
    enabled = each.value.logging_config.access_logs.enabled
    bucket = each.value.logging_config.access_logs.bucket
    prefix = each.value.logging_config.access_logs.prefix
  }

  connection_logs {
    enabled = each.value.logging_config.connection_logs.enabled
    bucket = each.value.logging_config.connection_logs.bucket
    prefix = each.value.logging_config.connection_logs.prefix
  }

  health_check_logs {
    enabled = each.value.logging_config.health_check_logs.enabled
    bucket = each.value.logging_config.health_check_logs.bucket
    prefix = each.value.logging_config.health_check_logs.prefix
  }

  ##################################################
  # MISC
  ##################################################

  dynamic "minimum_load_balancer_capacity" {
    for_each = each.value.minimum_capacity_units

    content {
      capacity_units = minimum_load_balancer_capacity.value
    }    
  }

  enable_deletion_protection = each.value.enable_deletion_protection

  tags = each.value.tags
}

##################################################
# LOAD BALANCER - MAIN - NLB
##################################################

resource "aws_lb" "network_load_balancers" {
  depends_on = [ 
    null_resource.pre_check_main_load_balancer
  ]

  for_each = local.network_load_balancers_map

  ##################################################
  # GENERAL
  ##################################################

  name = each.key

  internal = each.value.internal

  load_balancer_type = each.value.load_balancer_type

  ##################################################
  # SECURITY
  ##################################################

  security_groups = each.value.security_group_ids

  ##################################################
  # NETWORKING
  ##################################################

  # en el caso de los NLBs  se incluyen todas las caracteristicas posibles en el bloque subnet_mapping, incluyendo IPs privadas de cada subred e IPs publicas reservadas por este modulo
  dynamic "subnet_mapping" {
    for_each = each.value.network_config.subnets 

    content {
      subnet_id = subnet_mapping.value.id 

      private_ipv4_address = subnet_mapping.value.private_ipv4_address
       
      # si se ha querido asignar una IP publica en este caso, se obtiene el ID del recurso aws_eip cprrespondiente, si no se retorna null simplemente
      allocation_id = (
        (
          subnet_mapping.value.assign_public_ip_address
        ) ?
          aws_eip.load_balancer_public_ip_addresses[
            subnet_mapping.value.aws_eip_resource_associated_name
          ].id
        :
          null
      )
    }
  }

  client_keep_alive = each.value.network_config.client_keep_alive

  ##################################################
  # NLB CONFIG
  ##################################################

  enable_cross_zone_load_balancing = each.value.network_lb_config.enable_cross_zone_load_balancing

  dns_record_client_routing_policy = each.value.network_lb_config.dns_record_client_routing_policy

  enforce_security_group_inbound_rules_on_private_link_traffic = each.value.network_lb_config.enforce_security_group_inbound_rules_on_private_link_traffic

  secondary_ips_auto_assigned_per_subnet = each.value.network_lb_config.secondary_ips_auto_assigned_per_subnet

  ##################################################
  # LOGGING
  ##################################################

  access_logs {
    enabled = each.value.logging_config.access_logs.enabled
    bucket = each.value.logging_config.access_logs.bucket
    prefix = each.value.logging_config.access_logs.prefix
  }

  connection_logs {
    enabled = each.value.logging_config.connection_logs.enabled
    bucket = each.value.logging_config.connection_logs.bucket
    prefix = each.value.logging_config.connection_logs.prefix
  }

  ##################################################
  # MISC
  ##################################################

  dynamic "minimum_load_balancer_capacity" {
    for_each = each.value.minimum_capacity_units

    content {
      capacity_units = minimum_load_balancer_capacity.value
    }    
  }

  enable_deletion_protection = each.value.enable_deletion_protection

  tags = each.value.tags
}

##################################################
# LOAD BALANCER - NETWORK - PUBLIC IP 
##################################################

resource "aws_eip" "load_balancer_public_ip_addresses" {
  depends_on = [
    null_resource.pre_check_main_load_balancer
  ]

  for_each = local.load_balancers_public_ip_addresses_map

  ##################################################
  # GENERAL
  ##################################################

  domain = each.value.domain

  tags = each.value.tags
}
