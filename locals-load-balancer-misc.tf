locals {
  ##################################################
  # LOAD BALANCER - GENERAL
  ##################################################

  load_balancer_naming_regex = "^[0-9a-z][0-9a-z-]*[0-9a-z]$"

  ##################################################
  # LOAD BALANCER - LISTENERS
  ##################################################

  load_balancer_listener_protocol_allowed_values = [
    "HTTP", 
    "HTTPS", 
    "TCP", 
    "TLS", 
    "UDP", 
    "TCP_UDP", 
    "QUIC", 
    "TCP_QUIC"
  ]

  load_balancer_listener_protocol_alb_required_values = [
    "HTTP", 
    "HTTPS"
  ]

  load_balancer_listener_protocol_nlb_required_values = [
    "TCP", 
    "TLS", 
    "UDP", 
    "TCP_UDP", 
    "QUIC", 
    "TCP_QUIC"
  ]

  load_balancer_listener_tls_options_protocol_required_values = [
    "HTTPS", 
    "TLS"
  ]

  load_balancer_listener_alpn_policy_protocol_required_values = [
    "TLS"
  ]

  load_balancer_listener_alpn_policy_allowed_values = [
    "HTTP1Only", 
    "HTTP2Only", 
    "HTTP2Optional", 
    "HTTP2Preferred", 
    "None"
  ]

  load_balancer_http_response_access_control_allow_origin_match_regex = "^[a-z]+://[a-z\\.-]+$"

  load_balancer_http_response_access_control_allow_methods_allowed_values = [
    "GET", 
    "HEAD", 
    "POST", 
    "DELETE", 
    "CONNECT", 
    "OPTIONS", 
    "TRACE", 
    "PATCH"
  ]

  load_balancer_http_response_access_control_allow_headers_allowed_values = [
    "*", 
    "Accept", 
    "Accept-Language", 
    "Cache-Control", 
    "Content-Language", 
    "Content-Length", 
    "Content-Type", 
    "Expires", 
    "Last-Modified", 
    "Pragma"
  ]

  load_balancer_http_response_access_control_expose_headers_allowed_values = [
    "*", 
    "Cache-Control", 
    "Content-Language", 
    "Content-Length", 
    "Content-Type", 
    "Expires", 
    "Last-Modified", 
    "Pragma"
  ]

  load_balancer_listener_tcp_idle_timeout_seconds_required_protocols = [
    "TCP"
  ]

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - ACTIONS
  ##################################################

  load_balancer_listener_rules_allowed_actions = [
    "forward", 
    "redirect", 
    "fixed-response",
    "authenticate-oidc",
    "jwt-validation"
  ]

  load_balancer_listener_rules_alb_allowed_actions = [
    "forward", 
    "redirect", 
    "fixed-response",
    "authenticate-oidc",
    "jwt-validation"
  ]

  load_balancer_listener_rules_alb_required_actions = [
    "forward", 
    "redirect", 
    "fixed-response"
  ]

  # este array contiene las acciones del array local.load_balancer_listener_rules_allowed_actions que no estén presentes en local.load_balancer_listener_rules_alb_allowed_actions , es decir, las acciones no permitidas para ALBs
  load_balancer_listener_rules_alb_unallowed_actions = [
    for i in local.load_balancer_listener_rules_allowed_actions :
    i 
    if (
      ! contains(
        local.load_balancer_listener_rules_alb_allowed_actions,
        i
      )
    )
  ]

  load_balancer_listener_rules_nlb_allowed_actions = [
    "forward"
  ]

  # este array contiene las acciones del array local.load_balancer_listener_allowed_rules que no estén presentes en local.load_balancer_listener_nlb_allowed_rules , es decir, las acciones no permitidas para NLBs
  load_balancer_listener_rules_nlb_unallowed_actions = [
    for i in local.load_balancer_listener_rules_allowed_actions :
    i 
    if (
      ! contains(
        local.load_balancer_listener_rules_nlb_allowed_actions,
        i
      )
    )
  ]

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - ACTIONS - FIXED RESPONSE
  ##################################################

  load_balancer_listener_rule_fixed_response_content_type_allowed_values = [
    "text/plain", 
    "text/css", 
    "text/html", 
    "application/javascript", 
    "application/json"
  ]

  load_balancer_listener_rule_fixed_response_message_body_methods = [
    "content",
    "local_file",
    "web_content"
  ]

  load_balancer_listener_rule_fixed_response_message_body_local_file_methods = [
    "relative_path",
    "relative_module_path",
    "absolute_path"
  ]

  load_balancer_listener_rule_fixed_response_message_body_local_file_relative_path_regex = "^[^/]"

  load_balancer_listener_rule_fixed_response_message_body_local_file_relative_module_path_regex = "^[^/\\.]"

  load_balancer_listener_rule_fixed_response_message_body_local_file_absolute_path_regex = "^[/]"

  load_balancer_listener_rule_fixed_response_message_body_web_content_url_regex = "^(https|http)://"

  load_balancer_listener_rule_fixed_response_message_body_web_content_secure_url_regex = "^https://"

  load_balancer_listener_rule_fixed_response_message_body_web_content_request_method_allowed_values = [
    "GET",
    "HEAD",
    "POST"
  ]

  load_balancer_listener_rule_fixed_response_status_code_allowed_http_groups = [
    "2",
    "4",
    "5"
  ]

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - ACTIONS - REDIRECT
  ##################################################

  load_balancer_listener_rule_redirect_status_code_allowed_values = [
    "HTTP_301", 
    "HTTP_302"
  ]

  load_balancer_listener_rule_redirect_path_regex = "^[/]"

  load_balancer_listener_rule_redirect_protocol_allowed_values = [
    "HTTP", 
    "HTTPS", 
    "#{protocol}"
  ]

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - ACTIONS - AUTHENTICATE OIDC
  ##################################################

  load_balancer_listener_rule_authenticate_oidc_protocol_required_values = [
    "HTTPS"
  ]

  load_balancer_listener_rule_authenticate_oidc_secure_url_regex = "^https://"

  load_balancer_listener_rule_authenticate_oidc_on_unauthenticated_request_allowed_values = [
    "deny", 
    "allow", 
    "authenticate"
  ]

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - ACTIONS - JWT VALIDATION
  ##################################################

  load_balancer_listener_rule_jwt_validation_protocol_required_values = [
    "HTTPS"
  ]

  load_balancer_listener_rule_jwt_validation_secure_url_regex = "^https://"

  load_balancer_listener_rule_jwt_validation_claim_name_unallowed_values = [
    "exp", 
    "iss", 
    "nbf", 
    "iat"
  ]

  load_balancer_listener_rule_jwt_validation_claim_values_regex = " "

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - CONDITION
  ##################################################

  load_balancer_listener_rule_condition_types = [
    "host_header",
    "http_header",
    "path_pattern",
    "query_string",
    "source_ip"
  ]

  load_balancer_listener_rule_condition_alb_allowed_types = [
    "host_header",
    "http_header",
    "path_pattern",
    "query_string",
    "source_ip"
  ]

  load_balancer_listener_rule_condition_alb_array_types = [
    "http_header",
    "query_string"
  ]

  load_balancer_listener_rule_condition_alb_unallowed_types = [
    for i in local.load_balancer_listener_rule_condition_types :
    i
    if (
      ! contains(
        local.load_balancer_listener_rule_condition_alb_allowed_types,
        i
      )
    )
  ]

  load_balancer_listener_rule_condition_nlb_allowed_types = [
    "source_ip"
  ]

  load_balancer_listener_rule_condition_nlb_unallowed_types = [
    for i in local.load_balancer_listener_rule_condition_types :
    i
    if (
      ! contains(
        local.load_balancer_listener_rule_condition_nlb_allowed_types,
        i
      )
    )
  ]

  load_balancer_listener_rule_condition_host_header_conflict_values = [
    "regex",
    "values"
  ] 

  load_balancer_listener_rule_condition_http_header_conflict_values = [
    "regex",
    "values"
  ]

  load_balancer_listener_rule_condition_path_pattern_conflict_values = [
    "regex",
    "values"
  ]

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - TRANSFORM
  ##################################################

  load_balancer_listener_rule_transform_types = [
    "host-header-rewrite",
    "url-rewrite"
  ]

  ##################################################
  # LOAD BALANCER - SECURITY
  ##################################################

  load_balancer_security_desync_mitigation_mode_allowed_values = [
    "monitor", 
    "defensive", 
    "strictest"
  ]

  ##################################################
  # LOAD BALANCER - LOGGING
  ##################################################

  load_balancer_logging_prefix_regex = "(^/)|(/$)"

  ##################################################
  # LOAD BALANCER - ALB CONFIG
  ##################################################

  load_balancer_alb_config_xff_header_processing_mode_allowed_values = [
    "append", 
    "preserve", 
    "remove"
  ]

  ##################################################
  # LOAD BALANCER - ALB CONFIG
  ##################################################

  load_balancer_nlb_config_dns_record_client_routing_policy_allowed_values = [
    "any_availability_zone", 
    "availability_zone_affinity", 
    "partial_availability_zone_affinity"
  ]

  load_balancer_nlb_config_enforce_security_group_inbound_rules_on_private_link_traffic_allowed_values = [
    "on",
    "off"
  ]

  ##################################################
  # LOAD BALANCER - DNS RECORD
  ##################################################

  load_balancer_dns_record_type_allowed_values = [
    "CNAME",
    "alias"
  ]

  load_balancer_dns_record_name_regex_alias_type = "(^#{lb_name}$)|(^#{domain_name}$)|(${local.load_balancer_naming_regex})"

  load_balancer_dns_record_name_regex_cname_type = "(^#{lb_name}$)|(${local.load_balancer_naming_regex})"

  load_balancer_dns_record_hosted_zone_identification_methods = [
    "name",
    "id"
  ]
}
