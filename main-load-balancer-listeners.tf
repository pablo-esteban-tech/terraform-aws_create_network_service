##################################################
# LOAD BALANCER - LISTENERS - ALB
##################################################

resource "aws_lb_listener" "application_load_balancer_listeners" {
  depends_on = [ 
    null_resource.pre_check_main_load_balancer_complement
  ]

  for_each = local.application_load_balancer_listeners_map

  ##################################################
  # GENERAL
  ##################################################

  load_balancer_arn = aws_lb.application_load_balancers[each.value.lb_name].arn

  port = each.value.port

  protocol = each.value.protocol

  ##################################################
  # TLS OPTIONS
  ##################################################

  certificate_arn = each.value.tls_options.certificate

  ssl_policy = each.value.tls_options.ssl_policy

  ##################################################
  # ROUTING HTTP RESPONSE
  ##################################################

  routing_http_response_server_enabled = each.value.routing_http_response.server_enabled

  routing_http_response_strict_transport_security_header_value = each.value.routing_http_response.strict_transport_security_header_value

  routing_http_response_content_security_policy_header_value = each.value.routing_http_response.content_security_policy_header_value

  routing_http_response_access_control_allow_origin_header_value = each.value.routing_http_response.access_control.allow_origin

  routing_http_response_access_control_allow_methods_header_value = each.value.routing_http_response.access_control.allow_methods

  routing_http_response_access_control_allow_headers_header_value = each.value.routing_http_response.access_control.allow_headers

  routing_http_response_access_control_allow_credentials_header_value = each.value.routing_http_response.access_control.allow_credentials

  routing_http_response_access_control_expose_headers_header_value = each.value.routing_http_response.access_control.expose_headers

  routing_http_response_access_control_max_age_header_value = each.value.routing_http_response.access_control.max_age

  ##################################################
  # DEFAULT RULE
  ##################################################

  dynamic "default_action" {
    for_each = each.value.default_rule.actions

    content {
      type = default_action.value.type

      order = default_action.value.order

      ##################################################
      # DEFAULT RULE - ACTION - FORWARD
      ##################################################

      dynamic "forward" {
        for_each = default_action.value.forward

        content {
          dynamic "target_group" {
            for_each = forward.value.target_groups

            content {
              # obtenemos el ARN del Target Group que se haya mencionado
              arn = aws_lb_target_group.target_groups[target_group.value.name].id
              weight = target_group.value.weight
            }
          }

          stickiness {
            enabled = forward.value.stickiness.enabled
            duration = forward.value.stickiness.duration
          }
        }
      }

      ##################################################
      # DEFAULT RULE - REDIRECT
      ##################################################

      dynamic "redirect" {
        for_each = default_action.value.redirect

        content {
          status_code = redirect.value.status_code
          host = redirect.value.host
          path = redirect.value.path
          port = redirect.value.port
          protocol = redirect.value.protocol
          query = redirect.value.query
        }
      }

      ##################################################
      # DEFAULT RULE - FIXED RESPONSE
      ##################################################

      dynamic "fixed_response" {
        for_each = default_action.value.fixed_response

        content {
          content_type = fixed_response.value.content_type
          status_code = fixed_response.value.status_code
          message_body = fixed_response.value.message_body
        }
      }

      ##################################################
      # ACTION - AUTHENTICATE OIDC
      ##################################################

      dynamic "authenticate_oidc" {
        for_each = default_action.value.authenticate_oidc

        content {
          authorization_endpoint = authenticate_oidc.value.authorization_endpoint
          issuer = authenticate_oidc.value.issuer

          client_id = authenticate_oidc.value.client_id
          client_secret = authenticate_oidc.value.client_secret

          token_endpoint = authenticate_oidc.value.token_endpoint
          user_info_endpoint = authenticate_oidc.value.user_info_endpoint

          on_unauthenticated_request = authenticate_oidc.value.on_unauthenticated_request

          scope = authenticate_oidc.value.scope
          session_cookie_name = authenticate_oidc.value.session_cookie_name
          session_timeout = authenticate_oidc.value.session_timeout

          authentication_request_extra_params = authenticate_oidc.value.extra_params
        }
      }

      ##################################################
      # ACTION - JWT VALIDATION
      ##################################################

      dynamic "jwt_validation" {
        for_each = default_action.value.jwt_validation

        content {
          issuer = jwt_validation.value.issuer
          jwks_endpoint = jwt_validation.value.jwks_endpoint

          dynamic "additional_claim" {
            for_each = jwt_validation.value.claims

            content {
              name = additional_claim.value.name
              format = additional_claim.value.format
              values = additional_claim.value.values
            }
          }
        }
      }
    }
  }

  ##################################################
  # MISC
  ##################################################

  tags = each.value.tags
}

##################################################
# LOAD BALANCER - LISTENERS - RULES - ALB
##################################################

resource "aws_lb_listener_rule" "application_load_balancer_listener_additional_rules" {
  depends_on = [ 
    null_resource.pre_check_main_load_balancer_complement
  ]

  for_each = local.application_load_balancer_listener_additional_rules

  ##################################################
  # GENERAL
  ##################################################

  listener_arn = aws_lb_listener.application_load_balancer_listeners[each.value.listener_complete_name].arn

  priority = each.value.priority

  ##################################################
  # CONDITION
  ##################################################

  dynamic "condition" {
    for_each = each.value.conditions

    content {
      ##################################################
      # CONDITION - HOST HEADER
      ##################################################

      dynamic "host_header" {
        for_each = condition.value.host_header

        content {
          regex_values = host_header.value.regex
          values = host_header.value.values
        }
      }

      ##################################################
      # CONDITION - HTTP HEADER
      ##################################################

      dynamic "http_header" {
        for_each = condition.value.http_header

        content {
          http_header_name = http_header.value.name
          regex_values = http_header.value.regex
          values = http_header.value.values
        }
      }

      ##################################################
      # CONDITION - PATH PATTERN
      ##################################################

      dynamic "path_pattern" {
        for_each = condition.value.path_pattern

        content {
          regex_values = path_pattern.value.regex
          values = path_pattern.value.values
        }
      }

      ##################################################
      # CONDITION - QUERY STRING
      ##################################################

      dynamic "query_string" {
        for_each = condition.value.query_string

        content {
          key = query_string.value.key
          value = query_string.value.value
        }
      }

      ##################################################
      # CONDITION - SOURCE IP
      ##################################################

      dynamic "source_ip" {
        for_each = condition.value.source_ip

        content {
          values = source_ip.value
        }
      }
    }
  }

  ##################################################
  # TRANSFORM
  ##################################################

  dynamic "transform" {
    for_each = each.value.transform

    content {
      type = transform.value.type
      
      dynamic "url_rewrite_config" {
        for_each = transform.value.url_rewrite

        content {
          rewrite {
            regex = url_rewrite_config.value.regex
            replace = url_rewrite_config.value.replace
          }
        }
      }

      dynamic "host_header_rewrite_config" {
        for_each = transform.value.host_header_rewrite

        content {
          rewrite {
            regex = host_header_rewrite_config.value.regex
            replace = host_header_rewrite_config.value.replace
          }
        }
      }
    }
  }

  ##################################################
  # ACTION
  ##################################################

  dynamic "action" {
    for_each = each.value.actions

    content {
      type = action.value.type

      order = action.value.order

      ##################################################
      # ACTION - FORWARD
      ##################################################

      dynamic "forward" {
        for_each = action.value.forward

        content {
          dynamic "target_group" {
            for_each = forward.value.target_groups

            content {
              # obtenemos el ARN del Target Group que se haya mencionado
              arn = aws_lb_target_group.target_groups[target_group.value.name].id
              weight = target_group.value.weight
            }
          }

          stickiness {
            enabled = forward.value.stickiness.enabled
            duration = forward.value.stickiness.duration
          }
        }
      }

      ##################################################
      # ACTION - REDIRECT
      ##################################################

      dynamic "redirect" {
        for_each = action.value.redirect

        content {
          status_code = redirect.value.status_code
          host = redirect.value.host
          path = redirect.value.path
          port = redirect.value.port
          protocol = redirect.value.protocol
          query = redirect.value.query
        }
      }

      ##################################################
      # ACTION - FIXED RESPONSE
      ##################################################

      dynamic "fixed_response" {
        for_each = action.value.fixed_response

        content {
          content_type = fixed_response.value.content_type
          status_code = fixed_response.value.status_code
          message_body = fixed_response.value.message_body
        }
      }

      ##################################################
      # ACTION - AUTHENTICATE OIDC
      ##################################################

      dynamic "authenticate_oidc" {
        for_each = action.value.authenticate_oidc

        content {
          authorization_endpoint = authenticate_oidc.value.authorization_endpoint
          issuer = authenticate_oidc.value.issuer

          client_id = authenticate_oidc.value.client_id
          client_secret = authenticate_oidc.value.client_secret

          token_endpoint = authenticate_oidc.value.token_endpoint
          user_info_endpoint = authenticate_oidc.value.user_info_endpoint

          on_unauthenticated_request = authenticate_oidc.value.on_unauthenticated_request

          scope = authenticate_oidc.value.scope
          session_cookie_name = authenticate_oidc.value.session_cookie_name
          session_timeout = authenticate_oidc.value.session_timeout

          authentication_request_extra_params = authenticate_oidc.value.extra_params
        }
      }

      ##################################################
      # ACTION - JWT VALIDATION
      ##################################################

      dynamic "jwt_validation" {
        for_each = action.value.jwt_validation

        content {
          issuer = jwt_validation.value.issuer
          jwks_endpoint = jwt_validation.value.jwks_endpoint

          dynamic "additional_claim" {
            for_each = jwt_validation.value.claims

            content {
              name = additional_claim.value.name
              format = additional_claim.value.format
              values = additional_claim.value.values
            }
          }
        }
      }
    }
  }

  ##################################################
  # MISC
  ##################################################

  tags = each.value.tags
}

##################################################
# LOAD BALANCER - LISTENERS - NLB
##################################################

resource "aws_lb_listener" "network_load_balancer_listeners" {
  depends_on = [ 
    null_resource.pre_check_main_load_balancer_complement
  ]

  for_each = local.network_load_balancer_listeners_map

  ##################################################
  # GENERAL
  ##################################################

  load_balancer_arn = aws_lb.network_load_balancers[each.value.lb_name].arn

  port = each.value.port

  protocol = each.value.protocol

  tcp_idle_timeout_seconds = each.value.tcp_idle_timeout_seconds

  ##################################################
  # TLS OPTIONS
  ##################################################

  certificate_arn = each.value.tls_options.certificate

  ssl_policy = each.value.tls_options.ssl_policy

  alpn_policy = each.value.tls_options.alpn_policy

  ##################################################
  # DEFAULT RULE
  ##################################################
  
  dynamic "default_action" {
    for_each = each.value.default_rule.actions

    content {
      type = default_action.value.type

      order = default_action.value.order

      ##################################################
      # DEFAULT RULE - ACTION - FORWARD
      ##################################################

      dynamic "forward" {
        for_each = default_action.value.forward

        content {
          dynamic "target_group" {
            for_each = forward.value.target_groups

            content {
              # obtenemos el ARN del Target Group que se haya mencionado
              arn = aws_lb_target_group.target_groups[target_group.value.name].id
              weight = target_group.value.weight
            }
          }

          stickiness {
            enabled = forward.value.stickiness.enabled
            duration = forward.value.stickiness.duration
          }
        }
      }
    }
  }

  ##################################################
  # MISC
  ##################################################

  tags = each.value.tags
}

##################################################
# LOAD BALANCER - LISTENERS - RULES - FIXED RESPONSE - WEB CONTENT
##################################################

data "http" "load_balancer_listener_fixed_response_rules_message_body_web_content" {
  depends_on = [
    null_resource.pre_check_main_load_balancer_pre_checks
  ]

  # es una manera de realizar un pre check, comprobamos si hemos recibido una respuesta HTTP correcta, y si no, no se continñua ejecutando el modulo
  lifecycle {
    postcondition {
      condition = contains(
        each.value.web_content.status_codes_accepted, 
        self.status_code
      )

      error_message = "ERROR: en la configuración de alguno de los Listeners de Application Load Balancers con reglas de tipo fixed_response , donde se ha indicado que el contenido web a ser entragado debe ser obtenido de la web, a través de fixed_response.message_body.web_content , ha habido algún problema al obtener dicho contenido. Puede que la URL indicada no sea correcta, o que el servicio web indicado no esté disponible actualmente."
    }
  }

  for_each = local.load_balancer_listener_fixed_response_rules_message_body_web_content_map

  url = each.value.web_content.url

  ##################################################
  # REQUEST OPTIONS
  ##################################################

  method = each.value.web_content.request_options.method
  request_timeout_ms = each.value.web_content.request_options.timeout_ms
  request_body = each.value.web_content.request_options.body

  ##################################################
  # HTTPS OPTIONS
  ##################################################

  insecure = each.value.web_content.https_options.insecure
  ca_cert_pem = each.value.web_content.https_options.ca_cert_pem
  client_cert_pem = each.value.web_content.https_options.client_cert_pem
  client_key_pem = each.value.web_content.https_options.client_key_pem
}
