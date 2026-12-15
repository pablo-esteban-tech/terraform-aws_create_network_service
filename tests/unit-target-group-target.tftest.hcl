##################################################
# VALIDATION - TARGET GROUP - TARGET CONFIG
##################################################

mock_provider "aws" {}
  
test { 
  parallel = true
} 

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
                      name = "tg1"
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

run "pre_check_target_group_target_config_protocol_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "invalid-protocol"
          instance_port = 80
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_protocol_value
  ]
}

run "pre_check_nlb_target_group_target_config_protocol_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-nlb = {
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
                        name = "tg1"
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
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_nlb_target_group_target_config_protocol_value
  ]
}

run "pre_check_alb_target_group_target_config_protocol_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "TCP"
          instance_port = 80
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_alb_target_group_target_config_protocol_value
  ]
}

run "pre_check_target_group_target_config_port_value_lower" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 0
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_port_value
  ]
}

run "pre_check_target_group_target_config_port_value_higher" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 65537
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_port_value
  ]
}

run "pre_check_target_group_target_config_control_port_value_only_if_linked_to_alb" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-nlb = {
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
                        name = "tg1"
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
    
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "TCP"
          instance_port = 80
          control_port = 80
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_control_port_value_only_if_linked_to_alb
  ]
}

run "pre_check_target_group_target_config_control_port_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
          control_port = 65537
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_control_port_value
  ]
}

##################################################
# VALIDATION - TARGET GROUP - TARGET CONFIG - HEALTH CHECK
##################################################

run "pre_check_target_group_target_config_health_check_protocol_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            protocol = "invalid-protocol"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_protocol_value
  ]
}

run "pre_check_target_group_linked_to_alb_target_config_health_check_protocol_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            protocol = "TCP"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_linked_to_alb_target_config_health_check_protocol_value
  ]
}

run "pre_check_target_group_target_config_health_check_port_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            port = "65537"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_port_value
  ]
}

run "pre_check_target_group_target_config_health_check_healthy_threshold_value_lower" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            healthy_threshold = 1
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_healthy_threshold_value
  ]
}

run "pre_check_target_group_target_config_health_check_healthy_threshold_value_higher" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            healthy_threshold = 11
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_healthy_threshold_value
  ]
}

run "pre_check_target_group_target_config_health_check_unhealthy_threshold_value_lower" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            unhealthy_threshold = 1
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_unhealthy_threshold_value
  ]
}

run "pre_check_target_group_target_config_health_check_unhealthy_threshold_value_higher" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            unhealthy_threshold = 11
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_unhealthy_threshold_value
  ]
}

run "pre_check_target_group_target_config_health_check_interval_value_lower" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            interval = 4
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_interval_value
  ]
}

run "pre_check_target_group_target_config_health_check_interval_value_higher" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            interval = 301
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_interval_value
  ]
}

run "pre_check_target_group_target_config_health_check_timeout_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            timeout = 121
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_timeout_value
  ]
}

run "pre_check_target_group_target_config_health_check_timeout_less_than_interval" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            interval = 30
            timeout = 31
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_timeout_less_than_interval
  ]
}

run "pre_check_target_group_target_config_health_check_matcher_only_on_required_protocol_values" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-nlb = {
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
                        name = "tg1"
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
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "QUIC"
          instance_port = 80

          health_check = {
            protocol = "TCP"

            matcher = "200"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_matcher_only_on_required_protocol_values
  ]
}

run "pre_check_target_group_target_config_health_check_path_only_on_required_protocol_values" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-nlb = {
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
                        name = "tg1"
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
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "QUIC"
          instance_port = 80

          health_check = {
            protocol = "TCP"

            path = "/"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_path_only_on_required_protocol_values
  ]
}


run "pre_check_target_group_target_config_health_check_target_health_state_only_whith_nlb" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          health_check = {
            target_health_state = {}
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_target_health_state_only_whith_nlb
  ]
}

run "pre_check_target_group_target_config_health_check_target_health_state_only_whith_certain_protocols" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-nlb = {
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
                        name = "tg1"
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
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "QUIC"
          instance_port = 80

          health_check = {
            target_health_state = {}
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_target_health_state_only_whith_certain_protocols
  ]
}

run "pre_check_target_group_target_config_health_check_unhealthy_draining_interval_only_when_unhealthy_connection_termination_disabled" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-nlb = {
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
                        name = "tg1"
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
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "TCP"
          instance_port = 80

          health_check = {
            target_health_state = {
              enable_unhealthy_connection_termination = true
              unhealthy_draining_interval = 1
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_unhealthy_draining_interval_only_when_unhealthy_connection_termination_disabled
  ]
}

run "pre_check_target_group_target_config_health_check_unhealthy_draining_interval_value" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-nlb = {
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
                        name = "tg1"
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
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "TCP"
          instance_port = 80

          health_check = {
            target_health_state = {
              enable_unhealthy_connection_termination = false
              unhealthy_draining_interval = 360001
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_health_check_unhealthy_draining_interval_value
  ]
}

##################################################
# VALIDATION - TARGET GROUP - TARGET CONFIG - ATTACHMENT - INSTANCES
##################################################

run "pre_check_target_group_target_config_attachment_instances_id_unique" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          attachment = {
            instances = {
              inst1 = {
                id = "id1"
              }
              inst2 = {
                id = "id1"
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_attachment_instances_id_unique
  ]
}

run "pre_check_target_group_target_config_attachment_instances_port_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          attachment = {
            instances = {
              inst1 = {
                id = "id1"
                port = "65537"
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_attachment_instances_port_value
  ]
}

##################################################
# VALIDATION - TARGET GROUP - TARGET CONFIG - ATTACHMENT - ASG
##################################################

run "pre_check_target_group_target_config_attachment_asg_names_valid" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80

          attachment = {
            autoscaling_groups = ["invalid-autoscaling_groups"]
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_target_config_attachment_asg_names_valid
  ]
}


run "target_group_target_assert" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-nlb = {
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
                        name = "tg1"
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
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "TCP"
          instance_port = 80

          health_check = {
            target_health_state = {
              enable_unhealthy_connection_termination = false
              unhealthy_draining_interval = 500
            }
          }

          attachment = {
            autoscaling_groups = ["asg1"]
          }
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_target_group_target_config_attachment_asg_names_valid != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades target_config de los Target Groups."
  }
}