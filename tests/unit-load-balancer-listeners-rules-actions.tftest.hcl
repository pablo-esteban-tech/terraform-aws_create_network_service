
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

##################################################
# VALIDATION - LOAD BALANCER - LISTENERS - RULES - FORWARD
##################################################

run "pre_check_load_balancer_listener_rules_forward_target_groups_length" {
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
                      target_groups = []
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
    null_resource.pre_check_load_balancer_listener_rules_forward_target_groups_length
  ]
}

run "pre_check_load_balancer_listener_rules_forward_target_groups_valid_names" {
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
                        name = "invalid-name"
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
    null_resource.pre_check_load_balancer_listener_rules_forward_target_groups_valid_names
  ]
}

run "pre_check_load_balancer_listener_rules_forward_target_groups_weight_value" {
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
                        weight = 1000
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_forward_target_groups_weight_value
  ]
}

run "pre_check_load_balancer_listener_rules_forward_stickiness_duration_value" {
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

                      stickiness = {
                        enabled = true 
                        duration = 604801
                      }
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_forward_stickiness_duration_value
  ]
}

run "load_balancer_listener_rules_forward_assert" {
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

                      stickiness = {
                        enabled = true
                        duration = 600
                      }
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
    condition = null_resource.pre_check_load_balancer_listener_rules_forward_stickiness_duration_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades para la creación de reglas tipo forward en los listeners de los Load Balancers."
  }
}

##################################################
# VALIDATION - LOAD BALANCER - LISTENERS - ACTIONS - FIXED RESPONSE
##################################################

run "pre_check_load_balancer_listener_rules_fixed_response_content_type_value" {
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
                    fixed_response = {
                      content_type = "invalid-content_type"

                      message_body = {
                        content = "mock-content"
                      }
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_content_type_value
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_message_body_methods_exclusive_full" {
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
                    fixed_response = {                  
                      message_body = {
                        content = "mock-content"

                        local_file = {
                          relative_path = "mock-relative_path"
                        }

                        web_content = {
                          url = "https://url.com"
                        }
                      }
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_methods_exclusive
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_message_body_methods_exclusive_empty" {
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
                    fixed_response = {
                      message_body = {}
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_methods_exclusive
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_methods_exclusive_full" {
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
                    fixed_response = {                  
                      message_body = {
                        local_file = {
                          relative_path = "mock-relative_path"
                          relative_module_path = "mock-relative_module_path"
                          absolute_path = "mock-absolute"
                        }
                      }
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_methods_exclusive
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_methods_exclusive_empty" {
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
                    fixed_response = {                  
                      message_body = {
                        local_file = {
                        }
                      }
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_methods_exclusive
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_relative_path_regex" {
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
                    fixed_response = {                  
                      message_body = {
                        local_file = {
                          relative_path = "/mock-relative_path"
                        }
                      }
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_relative_path_regex
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_relative_module_path_regex" {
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
                    fixed_response = {                  
                      message_body = {
                        local_file = {
                          relative_module_path = "/mock-relative_path"
                        }
                      }
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_relative_module_path_regex
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_absolute_path_regex" {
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
                    fixed_response = {                  
                      message_body = {
                        local_file = {
                          absolute_path = "mock-absolute_path"
                        }
                      }
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_absolute_path_regex
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_url_regex" {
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
                    fixed_response = {                  
                      message_body = {
                        web_content = {
                          url = "invalid-url"
                        }
                      }
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_url_regex
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_request_method_value" {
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
                    fixed_response = {                  
                      message_body = {
                        web_content = {
                          url = "https://url.com"
                          request_options = {
                            method = "invalid-method"
                          }
                        }
                      }
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_request_method_value
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_status_codes_accepted_value" {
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
                    fixed_response = {                  
                      message_body = {
                        web_content = {
                          url = "https://url.com"
                          status_codes_accepted = [21,321]
                        }
                      }
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_status_codes_accepted_value
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_https_options_only_when_secure_url" {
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
                    fixed_response = {                  
                      message_body = {
                        web_content = {
                          url = "http://url.com"
                          
                          https_options = {}
                        }
                      }
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_https_options_only_when_secure_url
  ]
}

run "pre_check_load_balancer_listener_rules_fixed_response_status_code_value" {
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
                    fixed_response = {                  
                      message_body = {
                        web_content = {
                          url = "https://url.com"
                        }
                      }
                      status_code = "123"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_status_code_value
  ]
}

run "load_balancer_listener_rules_fixed_response_assert" {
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
                    fixed_response = {                  
                      message_body = {
                        web_content = {
                          url = "https://url.com"
                        }
                      }
                      status_code = "200"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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
    condition = null_resource.pre_check_load_balancer_listener_rules_fixed_response_status_code_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades para la creación de reglas tipo fixed_response en los listeners de los Load Balancers."
  }
}

##################################################
# VALIDATION - LOAD BALANCER - LISTENERS - RULES - REDIRECT
##################################################

run "pre_check_load_balancer_listener_rules_redirect_status_code_value" {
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
                    redirect = {
                      status_code = "invalid-status_code"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_redirect_status_code_value
  ]
}

run "pre_check_load_balancer_listener_rules_redirect_path_regex" {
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
                    redirect = {
                      path = "invalid-path"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_redirect_path_regex
  ]
}

run "pre_check_load_balancer_listener_rules_redirect_port_value" {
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
                    redirect = {
                      port = "65537"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_redirect_port_value
  ]
}

run "pre_check_load_balancer_listener_rules_redirect_protocol_value" {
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
                    redirect = {
                      protocol = "invalid-protocol"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_redirect_protocol_value
  ]
}

run "load_balancer_listener_rules_redirect_assert" {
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
                    redirect = {
                      protocol = "#{protocol}"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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
    condition = null_resource.pre_check_load_balancer_listener_rules_redirect_protocol_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades para la creación de reglas tipo redirect en los listeners de los Load Balancers."
  }
}

##################################################
# VALIDATION - LOAD BALANCER - LISTENERS - RULES - AUTHENTICATE OIDC
##################################################

run "pre_check_load_balancer_listener_rules_authenticate_oidc_required_listener_protocol" {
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
                    authenticate_oidc = {
                      authorization_endpoint = "https://mock.com"
                      issuer = "https://mock.com"
                      token_endpoint = "https://mock.com"
                      user_info_endpoint = "https://mock.com"
                      client_id = "mock-client_id"
                      client_secret = "mock-client_secret"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_required_listener_protocol
  ]
}

run "pre_check_load_balancer_listener_rules_authenticate_oidc_authorization_endpoint_value" {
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
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    authenticate_oidc = {
                      authorization_endpoint = "invalid-authorization_endpoint"
                      issuer = "https://mock.com"
                      token_endpoint = "https://mock.com"
                      user_info_endpoint = "https://mock.com"
                      client_id = "mock-client_id"
                      client_secret = "mock-client_secret"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_authorization_endpoint_value
  ]
}

run "pre_check_load_balancer_listener_rules_authenticate_oidc_issuer_value" {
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
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    authenticate_oidc = {
                      authorization_endpoint = "https://mock.com"
                      issuer = "invalid-issuer"
                      token_endpoint = "https://mock.com"
                      user_info_endpoint = "https://mock.com"
                      client_id = "mock-client_id"
                      client_secret = "mock-client_secret"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_issuer_value
  ]
}

run "pre_check_load_balancer_listener_rules_authenticate_oidc_token_endpoint_value" {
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
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    authenticate_oidc = {
                      authorization_endpoint = "https://mock.com"
                      issuer = "https://mock.com"
                      token_endpoint = "invalid-token_endpoint"
                      user_info_endpoint = "https://mock.com"
                      client_id = "mock-client_id"
                      client_secret = "mock-client_secret"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_token_endpoint_value
  ]
}

run "pre_check_load_balancer_listener_rules_authenticate_oidc_user_info_endpoint_value" {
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
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    authenticate_oidc = {
                      authorization_endpoint = "https://mock.com"
                      issuer = "https://mock.com"
                      token_endpoint = "https://mock.com"
                      user_info_endpoint = "invalid-user_info_endpoint"
                      client_id = "mock-client_id"
                      client_secret = "mock-client_secret"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_user_info_endpoint_value
  ]
}

run "pre_check_load_balancer_listener_rules_authenticate_oidc_on_unauthenticated_request_value" {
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
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    authenticate_oidc = {
                      authorization_endpoint = "https://mock.com"
                      issuer = "https://mock.com"
                      token_endpoint = "https://mock.com"
                      user_info_endpoint = "https://mock.com"
                      client_id = "mock-client_id"
                      client_secret = "mock-client_secret"
                      on_unauthenticated_request = "invalid-on_unauthenticated_request"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_on_unauthenticated_request_value
  ]
}

##################################################
# VALIDATION - LOAD BALANCER - LISTENERS - RULES - JWT VALIDATION
##################################################

run "pre_check_load_balancer_listener_rules_jwt_validation_required_listener_protocol" {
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
                    jwt_validation = {
                      issuer = "https://mock.com"
                      jwks_endpoint = "https://mock.com"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_required_listener_protocol
  ]
}

run "pre_check_load_balancer_listener_rules_jwt_validation_issuer_value" {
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
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    jwt_validation = {
                      issuer = "invalid-issuer"
                      jwks_endpoint = "https://mock.com"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_issuer_value
  ]
}

run "pre_check_load_balancer_listener_rules_jwt_validation_jwks_endpoint_value" {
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
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    jwt_validation = {
                      issuer = "https://mock.com"
                      jwks_endpoint = "invalid-jwks_endpoint"
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_jwks_endpoint_value
  ]
}

run "pre_check_load_balancer_listener_rules_jwt_validation_claim_name_value" {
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
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    jwt_validation = {
                      issuer = "https://mock.com"
                      jwks_endpoint = "https://mock.com"

                      claims = [
                        {
                          name = "iss"
                          values = [
                            "mock-values"
                          ]
                        }
                      ]
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_claim_name_value
  ]
}

run "pre_check_load_balancer_listener_rules_jwt_validation_claim_values_length" {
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
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    jwt_validation = {
                      issuer = "https://mock.com"
                      jwks_endpoint = "https://mock.com"

                      claims = [
                        {
                          name = "aud"
                          values = []
                        }
                      ]
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_claim_values_length
  ]
}

run "pre_check_load_balancer_listener_rules_jwt_validation_claim_values_value" {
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
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    jwt_validation = {
                      issuer = "https://mock.com"
                      jwks_endpoint = "https://mock.com"

                      claims = [
                        {
                          name = "aud"
                          values = [
                            "value with spaces"
                          ]
                        }
                      ]
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_claim_values_value
  ]
}

run "pre_check_load_balancer_listener_rules_jwt_validation_assert" {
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
                  arn = "arn:aws:acm:us-west-2:123456789123:certificate/12345678-1234-1234-1234-123456789123"
                }
              }
            }

            rules = {
              rule1 = {
                actions = [
                  {
                    jwt_validation = {
                      issuer = "https://mock.com"
                      jwks_endpoint = "https://mock.com"

                      claims = [
                        {
                          name = "aud"
                          values = [
                            "mock-values"
                          ]
                        }
                      ]
                    }
                  }
                ]
              }
            }
          }
          list2 = {
            port = 800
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
    condition = null_resource.pre_check_load_balancer_listener_rules_jwt_validation_claim_values_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades para la creación de reglas tipo jwt_validation en los listeners de los Load Balancers."
  }
}
