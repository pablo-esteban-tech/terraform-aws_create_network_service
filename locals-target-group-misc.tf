locals {

  ##################################################
  # TARGET GROUP - MAIN
  ##################################################

  target_group_naming_regex = "^[0-9a-z][0-9a-z-]*[0-9a-z]$"

  ##################################################
  # TARGET GROUP - TARGET CONFIG
  ##################################################

  target_group_target_config_protocol_allowed_values = [
    "HTTP", 
    "HTTPS", 
    "TCP", 
    "TLS", 
    "UDP", 
    "TCP_UDP", 
    "QUIC", 
    "TCP_QUIC"
  ]

  nlb_target_group_target_config_protocol_allowed_values = [
    "TCP", 
    "TLS", 
    "UDP", 
    "TCP_UDP", 
    "QUIC", 
    "TCP_QUIC"
  ]

  alb_target_group_target_config_protocol_allowed_values = [
    "HTTP", 
    "HTTPS"
  ]

  target_group_application_lb_allowed_protocols = [
    "HTTP", 
    "HTTPS"
  ]

  target_group_network_lb_allowed_protocols = [
    "TCP", 
    "TLS", 
    "UDP", 
    "TCP_UDP", 
    "QUIC", 
    "TCP_QUIC"
  ]

  ##################################################
  # TARGET GROUP - TARGET CONFIG - HEALTH CHECK
  ##################################################

  target_group_target_config_health_check_protocol_allowed_values = [
    "HTTP", 
    "HTTPS", 
    "TCP"
  ]

  nlb_target_group_target_config_health_check_protocol_allowed_values = [
    "HTTP", 
    "HTTPS", 
    "TCP"
  ]

  alb_target_group_target_config_health_check_protocol_allowed_values = [
    "HTTP", 
    "HTTPS"
  ]

  target_group_target_config_health_check_health_state_protocol_required_values = [
    "TCP",
    "TLS"
  ]

  target_group_target_config_health_check_matcher_path_protocol_required_values = [
    "HTTP",
    "HTTPS"
  ]

  ##################################################
  # TARGET GROUP - LOAD BALANCER CONFIG
  ##################################################

  target_group_lb_config_load_balancing_algorithm_type_allowed_values = [
    "round_robin", 
    "least_outstanding_requests", 
    "weighted_random"
  ]

  target_group_lb_config_load_balancing_anomaly_mitigation_allowed_values = [
    "on", 
    "off"
  ]

  ##################################################
  # TARGET GROUP - LOAD BALANCER CONFIG - STICKINESS
  ##################################################

  target_group_lb_config_stickiness_type_allowed_values = [
    "lb_cookie", 
    "app_cookie", 
    "source_ip"
  ]

  nlb_target_group_lb_config_stickiness_type_allowed_values = [
    "source_ip"
  ]

  alb_target_group_lb_config_stickiness_type_allowed_values = [
    "lb_cookie", 
    "app_cookie"
  ]

  alb_target_group_lb_config_stickiness_cookie_name_regex = "(^AWSALB)|(^AWSALBAPP)|(^AWSALBTG)"
}