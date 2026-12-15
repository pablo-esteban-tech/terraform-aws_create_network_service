##################################################
# VALIDATION - TARGET GROUP - LOAD BALANCER CONFIG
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

run "pre_check_target_group_lb_config_load_balancing_algorithm_type_only_with_alb" {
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
        }

        load_balancing_config = {
          load_balancing_algorithm_type = "weighted_random"
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_load_balancing_algorithm_type_only_with_alb
  ]
}

run "pre_check_target_group_lb_config_load_balancing_algorithm_type_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          load_balancing_algorithm_type = "invalid-load_balancing_algorithm_type"
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_load_balancing_algorithm_type_value
  ]
}

run "pre_check_target_group_lb_config_load_balancing_anomaly_mitigation_only_when_lb_algorithm_is_weighted_random" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          load_balancing_algorithm_type = "least_outstanding_requests"
          load_balancing_anomaly_mitigation = "on"
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_load_balancing_anomaly_mitigation_only_when_lb_algorithm_is_weighted_random
  ]
}

run "pre_check_target_group_lb_config_load_balancing_anomaly_mitigation_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          load_balancing_algorithm_type = "weighted_random"
          load_balancing_anomaly_mitigation = "invalid-load_balancing_anomaly_mitigation"
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_load_balancing_anomaly_mitigation_value
  ]
}

run "pre_check_target_group_load_balancing_config_slow_start_only_on_alb_attached" {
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
        }

        load_balancing_config = {
          slow_start = 30
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_load_balancing_config_slow_start_only_on_alb_attached
  ]
}

run "pre_check_target_group_load_balancing_config_slow_start_only_on_algorithm_round_robin" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          load_balancing_algorithm_type = "least_outstanding_requests"
          slow_start = 30
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_load_balancing_config_slow_start_only_on_algorithm_round_robin
  ]
}

run "pre_check_target_group_lb_config_slow_start_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          load_balancing_algorithm_type = "round_robin"
          slow_start = 15
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_slow_start_value
  ]
}

##################################################
# VALIDATION - TARGET GROUP - LOAD BALANCER CONFIG - DNS FAILOVER
##################################################

run "pre_check_target_group_lb_config_dns_failover_healthy_targets_count_exclusive_with_percentage" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          dns_failover = {
            minimum_healthy_targets_count = "2"
            minimum_healthy_targets_percentage = "50"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_dns_failover_healthy_targets_count_exclusive_with_percentage
  ]
}

run "pre_check_target_group_lb_config_dns_failover_healthy_targets_count_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          dns_failover = {
            minimum_healthy_targets_count = "invalid-minimum_healthy_targets_count"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_dns_failover_healthy_targets_count_value
  ]
}

run "pre_check_target_group_lb_config_dns_failover_healthy_targets_percentage_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          dns_failover = {
            minimum_healthy_targets_percentage = "invalid-minimum_healthy_targets_percentage"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_dns_failover_healthy_targets_percentage_value
  ]
}

##################################################
# VALIDATION - TARGET GROUP - LOAD BALANCER CONFIG - STICKINESS
##################################################

run "pre_check_target_group_lb_config_stickiness_type_has_value_when_enabled" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          stickiness = {
            enabled = true 
            type = null
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_type_has_value_when_enabled
  ]
}

run "pre_check_target_group_lb_config_stickiness_type_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          stickiness = {
            enabled = true 
            type = "invalid-type"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_type_value
  ]
}

run "pre_check_target_group_linked_to_nlb_lb_config_stickiness_type_value" {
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
        }

        load_balancing_config = {
          stickiness = {
            enabled = true 
            type = "lb_cookie"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_linked_to_nlb_lb_config_stickiness_type_value
  ]
}

run "pre_check_target_group_linked_to_alb_lb_config_stickiness_type_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          stickiness = {
            enabled = true 
            type = "source_ip"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_linked_to_alb_lb_config_stickiness_type_value
  ]
}

run "pre_check_target_group_lb_config_stickiness_cookie_name_has_value_only_when_type_app_cookie" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          stickiness = {
            enabled = true 
            type = "lb_cookie"
            cookie_name = "mock-cookie_name"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_cookie_name_has_value_only_when_type_app_cookie
  ]
}

run "pre_check_target_group_lb_config_stickiness_cookie_name_required_when_type_app_cookie" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          stickiness = {
            enabled = true 
            type = "app_cookie"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_cookie_name_required_when_type_app_cookie
  ]
}

run "pre_check_target_group_lb_config_stickiness_cookie_name_regex" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          stickiness = {
            enabled = true 
            type = "app_cookie"
            cookie_name = "AWSALB-cookie"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_cookie_name_regex
  ]
}

run "pre_check_target_group_lb_config_stickiness_cookie_duration_has_value_only_when_type_lb_cookie" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          stickiness = {
            enabled = true 
            type = "app_cookie"
            cookie_name = "mock-cookie_name"
            cookie_duration = 86400
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_cookie_duration_has_value_only_when_type_lb_cookie
  ]
}

run "pre_check_target_group_lb_config_stickiness_cookie_duration_value" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          stickiness = {
            enabled = true 
            type = "lb_cookie"
            cookie_duration = 604801
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_cookie_duration_value
  ]
}

run "target_group_load_balancing_assert" {
  command = plan

  variables {
    target_group_config = {
      tg1 = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80
        }

        load_balancing_config = {
          dns_failover = {
            minimum_healthy_targets_percentage = "off"
          }

          stickiness = {
            enabled = true 
            type = "lb_cookie"
            cookie_duration = 60480
          }
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_target_group_lb_config_stickiness_cookie_duration_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades load_balancing_config de los Target Groups."
  }
}