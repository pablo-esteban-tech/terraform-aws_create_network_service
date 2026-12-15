##################################################
# VALIDATION - LOAD BALANCER - LISTENERS - RULES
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

run "pre_check_load_balancer_listener_rules_at_least_one_declared" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 80
            protocol = "HTTP"

            rules = {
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
    null_resource.pre_check_load_balancer_listener_rules_at_least_one_declared
  ]
}

run "pre_check_load_balancer_listener_rules_nlb_amount" {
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
                      target_groups = [
                        {
                          name = "tg-nlb1"
                        }
                      ]
                    }
                  }
                ]
              }
              rule2 = {
                actions = [
                  {
                    forward = {
                      target_groups = [
                        {
                          name = "tg-nlb2"
                        }
                      ]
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
      tg-nlb1 = {
        target_config = {
          protocol = "TCP"
          instance_port = 80
        }
      }
      tg-nlb2 = {
        target_config = {
          protocol = "TCP"
          instance_port = 80
        }
      }
    }  
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_nlb_amount
  ]
}

run "pre_check_load_balancer_listener_rules_actions_amount" {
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
                actions = []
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
    null_resource.pre_check_load_balancer_listener_rules_actions_amount
  ]
}

run "pre_check_load_balancer_listener_rules_blocks_mutually_exclusive_full" {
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

                    fixed_response = {
                      message_body = {
                        content = "mock-content"
                      }
                    }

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
    null_resource.pre_check_load_balancer_listener_rules_blocks_mutually_exclusive
  ]
}

run "pre_check_load_balancer_listener_rules_blocks_mutually_exclusive_empty" {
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
                actions = [{}]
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
    null_resource.pre_check_load_balancer_listener_rules_blocks_mutually_exclusive
  ]
}

run "pre_check_load_balancer_listener_rules_alb_required_actions" {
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
                actions = [{
                  authenticate_oidc = {
                    authorization_endpoint = "https://mock.com"
                    issuer = "https://mock.com"
                    token_endpoint = "https://mock.com"
                    user_info_endpoint = "https://mock.com"
                    client_id = "mock-client_id"
                    client_secret = "mock-client_secret"
                  }
                }]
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
    null_resource.pre_check_load_balancer_listener_rules_alb_required_actions
  ]
}

run "pre_check_load_balancer_listener_rules_nlb_allowed" {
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
                    fixed_response = {
                      message_body = {
                        content = "mock-content"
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
    null_resource.pre_check_load_balancer_listener_rules_nlb_allowed
  ]
}

run "pre_check_load_balancer_listener_rules_no_repeated_actions" {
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
                    redirect = {}
                  },
                  {
                    redirect = {}
                  },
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
    null_resource.pre_check_load_balancer_listener_rules_no_repeated_actions
  ]
}

run "pre_check_load_balancer_listener_rules_one_default_per_listener_none" {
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
                is_default = false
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
    null_resource.pre_check_load_balancer_listener_rules_one_default_per_listener
  ]
}

run "pre_check_load_balancer_listener_rules_one_default_per_listener_more_than_one" {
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
              rule2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_one_default_per_listener
  ]
}

run "pre_check_load_balancer_listener_rules_priority_conflicts_with_default_rule" {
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
                priority = 100
                is_default = true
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
    null_resource.pre_check_load_balancer_listener_rules_priority_conflicts_with_default_rule
  ]
}

run "pre_check_load_balancer_listener_rules_conditions_conflicts_with_default_rule" {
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
                conditions = {}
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
    null_resource.pre_check_load_balancer_listener_rules_conditions_conflicts_with_default_rule
  ]
}

run "pre_check_load_balancer_listener_rules_conditions_required_if_not_default_rule" {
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
              rule2 = {
                is_default = false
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
    null_resource.pre_check_load_balancer_listener_rules_conditions_required_if_not_default_rule
  ]
}

run "pre_check_load_balancer_listener_rules_transform_conflicts_with_default_rule" {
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
                transform = {}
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
    null_resource.pre_check_load_balancer_listener_rules_transform_conflicts_with_default_rule
  ]
}

run "pre_check_load_balancer_listener_rules_priority_value" {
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
              rule2 = {
                priority = 50001
                is_default = false 
                conditions = {
                  source_ip = ["10.10.10.0/24"]
                }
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
    null_resource.pre_check_load_balancer_listener_rules_priority_value
  ]
}

run "pre_check_load_balancer_listener_rules_priority_unique" {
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
              rule2 = {
                priority = 2
                is_default = false 
                conditions = {
                  source_ip = ["10.10.10.0/24"]
                }
                actions = [
                  {
                    redirect = {}
                  }
                ]
              }
              rule3 = {
                priority = 2
                is_default = false 
                conditions = {
                  source_ip = ["10.10.10.0/24"]
                }
                actions = [
                  {
                    fixed_response = {
                      message_body = {
                        content = "mock-content"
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
    }

    target_group_config = {
    tg-alb = {
      target_config = {
        protocol = "HTTP"
        instance_port = 80
      }
    }

    tg2-alb = {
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
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_priority_unique
  ]
}



