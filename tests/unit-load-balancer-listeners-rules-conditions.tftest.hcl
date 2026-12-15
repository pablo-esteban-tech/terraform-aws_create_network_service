##################################################
# VALIDATION - LOAD BALANCER - LISTENERS - RULES - CONDITION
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

run "pre_check_load_balancer_listener_rules_condition_type_not_null_on_non_default_rules_alb" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 800
            protocol = "HTTP"

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [
                        {
                          name = "tg-alb"
                        }
                      ]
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
                is_default = false
                conditions = {}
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
                actions = [{
                  forward = {
                    target_groups = [{
                      name = "tg-nlb"
                    }]
                  }}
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
    null_resource.pre_check_load_balancer_listener_rules_condition_type_not_null_on_non_default_rules_alb
  ]
}

run "pre_check_load_balancer_listener_rules_condition_source_ip_min_length" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
            port = 800
            protocol = "HTTP"

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [
                        {
                          name = "tg-alb"
                        }
                      ]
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
                is_default = false
                conditions = {
                  source_ip = []
                }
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
                actions = [{
                  forward = {
                    target_groups = [{
                      name = "tg-nlb"
                    }]
                  }}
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
    null_resource.pre_check_load_balancer_listener_rules_condition_source_ip_min_length
  ]
}

run "pre_check_load_balancer_listener_rules_condition_host_header_regex_conflicts_with_values" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  host_header = {
                    regex = ["mock-regex"]
                    values = ["mock-values"]
                  }
                }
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_host_header_regex_conflicts_with_values
  ]
}

run "pre_check_load_balancer_listener_rules_condition_host_header_regex_min_length" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  host_header = {
                    regex = []
                  }
                }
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_host_header_regex_min_length
  ]
}

run "pre_check_load_balancer_listener_rules_condition_host_header_regex_not_duplicates" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  host_header = {
                    regex = ["mock-regex", "mock-regex"]
                  }
                }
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_host_header_regex_not_duplicates
  ]
}

run "pre_check_load_balancer_listener_rules_condition_host_header_values_min_length" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  host_header = {
                    values = []
                  }
                } 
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_host_header_values_min_length
  ]
}

run "pre_check_load_balancer_listener_rules_condition_host_header_values_not_duplicates" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  host_header = {
                    values = ["mock-values","mock-values"]
                  }
                } 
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_host_header_values_not_duplicates
  ]
}

run "pre_check_load_balancer_listener_rules_condition_http_header_min_length" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  http_header = []
                } 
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_min_length
  ]
}

run "pre_check_load_balancer_listener_rules_condition_http_header_regex_conflicts_with_values" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  http_header = [{
                    name = "mock-name"
                    regex = ["mock-regex"]
                    values = ["mock-values"]
                  }]
                } 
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_regex_conflicts_with_values
  ]
}

run "pre_check_load_balancer_listener_rules_condition_http_header_regex_min_length" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  http_header = [
                    {
                      name = "mock-name"
                      regex = []
                    }
                  ]
                }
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_regex_min_length
  ]
}

run "pre_check_load_balancer_listener_rules_condition_http_header_regex_not_duplicates" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  http_header = [
                    {
                      name = "mock-name"
                      regex = ["mock-regex", "mock-regex"]
                    }
                  ]
                }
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_regex_not_duplicates
  ]
}

run "pre_check_load_balancer_listener_rules_condition_http_header_values_min_length" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  http_header = [
                    {
                      name = "mock-name"
                      values = []
                    }
                  ]
                } 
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_values_min_length
  ]
}

run "pre_check_load_balancer_listener_rules_condition_http_header_values_not_duplicates" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  http_header = [{
                    name = "mock-name"
                    values = ["mock-values","mock-values"]
                  }]
                } 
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_values_not_duplicates
  ]
}

run "pre_check_load_balancer_listener_rules_condition_path_pattern_regex_conflicts_with_values" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  path_pattern = {
                    regex = ["mock-regex"]
                    values = ["mock-values"]
                  }
                } 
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_path_pattern_regex_conflicts_with_values
  ]
}

run "pre_check_load_balancer_listener_rules_condition_path_pattern_regex_min_length" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  path_pattern = {
                    regex = []
                  }
                }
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_path_pattern_regex_min_length
  ]
}

run "pre_check_load_balancer_listener_rules_condition_path_pattern_regex_not_duplicates" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  path_pattern = {
                    regex = ["mock-regex", "mock-regex"]
                  }
                }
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_path_pattern_regex_not_duplicates
  ]
}

run "pre_check_load_balancer_listener_rules_condition_path_pattern_values_min_length" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  path_pattern = {
                    values = []
                  }
                } 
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_path_pattern_values_min_length
  ]
}

run "pre_check_load_balancer_listener_rules_condition_path_pattern_values_not_duplicates" {
  command = plan

  variables {
    
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  path_pattern = {
                    values = ["mock-values","mock-values"]
                  }
                } 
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

    target_group_config = {
      tg-alb = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
      tg-alb2 = {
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
    null_resource.pre_check_load_balancer_listener_rules_condition_path_pattern_values_not_duplicates
  ]
}

run "load_balancer_listener_rules_condition_assert" {
  command = plan

  variables {
    
    load_balancing_config = {
      lb1-alb = {
        listeners = {
          list1 = {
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
              rule2 = {
                is_default = false
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg-alb2"
                      }]
                    }
                  }
                ]
                conditions = {
                  host_header = {
                    regex = ["mock-regex"]
                  }
                  http_header = [{
                    name = "mock-name"
                    regex = ["mock-regex"]
                  }]
                  path_pattern = {
                    values = ["mock-value","mock-value2"]
                  }
                } 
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
      tg-alb2 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_load_balancer_listener_rules_redirect_protocol_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades para la creación de condiciones en los listeners de los Load Balancers."
  }
}