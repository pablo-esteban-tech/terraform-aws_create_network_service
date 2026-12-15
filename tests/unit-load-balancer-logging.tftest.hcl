##################################################
# VALIDATION - LOAD BALANCER - LOGGING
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

run "pre_check_load_balancer_logging_access_logs_bucket_with_value_if_enabled" {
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
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        logging_config = {
          access_logs = {
            enabled = true 
            bucket = null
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
    null_resource.pre_check_load_balancer_logging_access_logs_bucket_with_value_if_enabled
  ]
}

run "pre_check_load_balancer_logging_access_logs_prefix_regex" {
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
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        logging_config = {
          access_logs = {
            enabled = true 
            bucket = "mock-bucket"
            prefix = "/"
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
    null_resource.pre_check_load_balancer_logging_access_logs_prefix_regex
  ]
}

run "pre_check_load_balancer_logging_connection_logs_bucket_with_value_if_enabled" {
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
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        logging_config = {
          connection_logs = {
            enabled = true 
            bucket = null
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
    null_resource.pre_check_load_balancer_logging_connection_logs_bucket_with_value_if_enabled
  ]
}

run "pre_check_load_balancer_logging_connection_logs_prefix_regex" {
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
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        logging_config = {
          connection_logs = {
            enabled = true 
            bucket = "mock-bucket"
            prefix = "/"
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
    null_resource.pre_check_load_balancer_logging_connection_logs_prefix_regex
  ]
}

run "pre_check_load_balancer_logging_health_check_logs_only_on_alb" {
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

        logging_config = {
          health_check_logs = {
            enabled = true 
            bucket = "mock-bucket"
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

        network_lb_config = {}
      }
    }

    target_group_config = {
      tg-nlb = {
        target_config = {
          protocol = "TCP"
          instance_port = 80
        }
      }
    }  
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_logging_health_check_logs_only_on_alb
  ]
}

run "pre_check_load_balancer_logging_health_check_logs_bucket_with_value_if_enabled" {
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
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        logging_config = {
          health_check_logs = {
            enabled = true 
            bucket = null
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
    null_resource.pre_check_load_balancer_logging_health_check_logs_bucket_with_value_if_enabled
  ]
}

run "pre_check_load_balancer_logging_health_check_logs_prefix_regex" {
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
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        logging_config = {
          health_check_logs = {
            enabled = true 
            bucket = "mock-bucket"
            prefix = "/"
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
    null_resource.pre_check_load_balancer_logging_health_check_logs_prefix_regex
  ]
}

run "load_balancer_logging_assert" {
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
        }

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        logging_config = {
          access_logs = {
            enabled = true 
            bucket = "mock-bucket"
          }
          connection_logs = {
            enabled = true 
            bucket = "mock-bucket"
          }
          health_check_logs = {
            enabled = true 
            bucket = "mock-bucket"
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

  assert {
    condition = null_resource.pre_check_load_balancer_logging_health_check_logs_bucket_with_value_if_enabled != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades logging_config de los Load Balancers."
  }
}
