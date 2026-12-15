##################################################
# VALIDATION - LOAD BALANCER - LISTENERS
##################################################
   
mock_provider "aws" {}

test { 
  parallel = true
} 

variables {
  target_group_config = {
    tg-alb = {
      target_config = {
        protocol = "HTTP"
        instance_port = 80
      }
    }
    tg-nlb = {
      target_config = {
        protocol = "TCP"
        instance_port = 80
      }
    }
  }  

  auto_scaling_config = {
    asg1 = {
      capacity = {
        max_size = 4
        min_size = 2
      }
      placement = {
        subnets = {
          subn1 = {
            id = "subn1"
          }
        }
      }
      instance_config = {
        launch_template = {
            name = "launch_template_1"
          }
      }
    }
  }

  launch_template_config = {
    launch_template_1 = {
      ami = "mock-ami"
      instance_type = "mock-instance_type"

      networking = {
        security_groups = {
          sg1 = {
            id = "mock-sg-id"
          }
        }
      }
    }
  }
}

run "pre_check_load_balancer_listener_port_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 65537
            protocol = "HTTP"

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_port_value
  ]
}

run "pre_check_load_balancer_listener_port_unique_per_lb" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "HTTP"

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 80
            protocol = "HTTP"

            rules = {
              rule1 = {
                actions = [
                  {
                    redirect = {}
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_port_unique_per_lb
  ]
}

run "pre_check_load_balancer_listener_protocol_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "invalid-protocol"

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_protocol_value
  ]
}

run "pre_check_load_balancer_listener_protocol_alb_required_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "TCP"

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_protocol_alb_required_value
  ]
}

run "pre_check_load_balancer_listener_protocol_nlb_required_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "HTTP"

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-nlb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id"
              availability_zone = "mock-availability_zone"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        network_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_protocol_nlb_required_value
  ]
}

run "pre_check_load_balancer_listener_tcp_idle_timeout_seconds_only_on_nlb" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "HTTP"
            tcp_idle_timeout_seconds = 600

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_tcp_idle_timeout_seconds_only_on_nlb
  ]
}

run "pre_check_load_balancer_listener_tcp_idle_timeout_seconds_only_if_protocol_is_tcp" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "QUIC"
            tcp_idle_timeout_seconds = 600

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-nlb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id"
              availability_zone = "mock-availability_zone"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        network_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_tcp_idle_timeout_seconds_only_if_protocol_is_tcp
  ]
}

run "pre_check_load_balancer_listener_tcp_idle_timeout_seconds_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "TCP"
            tcp_idle_timeout_seconds = 59

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-nlb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id"
              availability_zone = "mock-availability_zone"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        network_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_tcp_idle_timeout_seconds_value
  ]
}

##################################################
# VALIDATION - LOAD BALANCER - LISTENERS - TLS OPTIONS
##################################################

run "pre_check_load_balancer_listener_tls_options_only_if_secure_protocol" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "TCP"

            tls_options = {
              certificate = {
                existing = {
                  arn = "mock-arn"
                }
              }
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-nlb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id"
              availability_zone = "mock-availability_zone"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        network_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_tls_options_only_if_secure_protocol
  ]
}

run "pre_check_load_balancer_listener_tls_options_certificate_new_conflicts_with_existing" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "TLS"

            tls_options = {
              certificate = {
                new = {}

                existing = {
                  arn = "mock-arn"
                }
              }
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-nlb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id"
              availability_zone = "mock-availability_zone"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        network_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_tls_options_certificate_new_conflicts_with_existing
  ]
}

run "pre_check_load_balancer_listener_tls_options_alpn_policy_only_if_protocol_tls" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "HTTPS"

            tls_options = {
              certificate = {
                existing = {
                  arn = "mock-arn"
                }
              }
              alpn_policy = "HTTP2Preferred"
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_tls_options_alpn_policy_only_if_protocol_tls
  ]
}

run "pre_check_load_balancer_listener_tls_options_alpn_policy_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "TLS"

            tls_options = {
              certificate = {
                existing = {
                  arn = "mock-arn"
                }
              }
              alpn_policy = "invalid-alpn_policy"
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-nlb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id"
              availability_zone = "mock-availability_zone"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        network_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_tls_options_alpn_policy_value
  ]
}

##################################################
# VALIDATION - LOAD BALANCER - LISTENERS - HTTP RESPONSE
##################################################

run "pre_check_load_balancer_http_response_value_only_if_alb" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "QUIC"

            routing_http_response = {}

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-nlb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id"
              availability_zone = "mock-availability_zone"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        network_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_http_response_value_only_if_alb
  ]
}

run "pre_check_load_balancer_http_response_access_control_allow_origin_match_regex" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "HTTP"

            routing_http_response = {
              access_control = {
                allow_origin = "invalid-allow_origin"
              }
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_http_response_access_control_allow_origin_match_regex
  ]
}

run "pre_check_load_balancer_http_response_access_control_allow_method_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "HTTP"

            routing_http_response = {
              access_control = {
                allow_methods = "invalid-allow_method"
              }
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_http_response_access_control_allow_method_value
  ]
}

run "pre_check_load_balancer_http_response_access_control_allow_headers_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "HTTP"

            routing_http_response = {
              access_control = {
                allow_headers = "invalid-allow_headers"
              }
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_http_response_access_control_allow_headers_value
  ]
}

run "pre_check_load_balancer_http_response_access_control_expose_headers_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "HTTP"

            routing_http_response = {
              access_control = {
                expose_headers = "invalid-expose_headers"
              }
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_http_response_access_control_expose_headers_value
  ]
}

run "pre_check_load_balancer_http_response_access_control_max_age_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "HTTP"

            routing_http_response = {
              access_control = {
                max_age = 86401
              }
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_http_response_access_control_max_age_value
  ]
}

run "load_balancer_http_response_assert" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "HTTP"

            routing_http_response = {
              access_control = {
                allow_origin = "https://example.com"
                allow_methods = "GET, HEAD"
                allow_headers = "Content-Length, Content-Type"
                expose_headers = "Expires, Last-Modified"
                max_age = 300
              }
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id-1"
              availability_zone = "mock-availability_zone-1"
              vpc_id = "mock-vpc_id"
            }
            subn2 = {
              id = "mock-id-2"
              availability_zone = "mock-availability_zone-2"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        application_lb_config = {}
      }

      lb2-nlb = {
        listeners = {
          list1 = {
            port = 800
            protocol = "TCP"

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-nlb"
                      }]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id"
              availability_zone = "mock-availability_zone"
              vpc_id = "mock-vpc_id"
            }
          }
        }

        network_lb_config = {}
      }
    }
  }

  assert {
    condition = null_resource.pre_check_load_balancer_http_response_access_control_max_age_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades routing_http_response de los Load Balancers."
  }
}