##################################################
# VALIDATION - LOAD BALANCER - NLB CONFIG
##################################################
   
mock_provider "aws" {}

test { 
  parallel = true
} 

variables {
  target_group_config = {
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

run "pre_check_load_balancer_nlb_config_dns_record_client_routing_policy_value" {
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

        network_lb_config = {
          dns_record_client_routing_policy = "invalid-dns_record_client_routing_policy"
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_nlb_config_dns_record_client_routing_policy_value
  ]
}

run "pre_check_load_balancer_nlb_config_enforce_sg_in_rules_on_private_link_value" {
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

        network_lb_config = {
          enforce_security_group_inbound_rules_on_private_link_traffic = "invalid-enforce_security_group_inbound_rules_on_private_link_traffic"
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_nlb_config_enforce_sg_in_rules_on_private_link_value
  ]
}

run "pre_check_load_balancer_nlb_config_secondary_ips_auto_assigned_per_subnet_value" {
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

        network_lb_config = {
          secondary_ips_auto_assigned_per_subnet = 8
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_nlb_config_secondary_ips_auto_assigned_per_subnet_value
  ]
}

run "load_balancer_nlb_config_assert" {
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

        network_lb_config = {
          dns_record_client_routing_policy = "availability_zone_affinity"
          enforce_security_group_inbound_rules_on_private_link_traffic = "on"
          secondary_ips_auto_assigned_per_subnet = 4
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_load_balancer_nlb_config_secondary_ips_auto_assigned_per_subnet_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades network_lb_config de los Load Balancers."
  }
}
