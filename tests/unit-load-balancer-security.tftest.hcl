##################################################
# VALIDATION - LOAD BALANCER - SECURITY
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

run "pre_check_load_balancer_security_desync_mitigation_mode_value" {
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
          desync_mitigation_mode = "invalid-desync_mitigation_mode"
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
    null_resource.pre_check_load_balancer_security_desync_mitigation_mode_value
  ]
}

run "pre_check_load_balancer_security_at_least_one_sg" {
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
          security_groups = {}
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
    null_resource.pre_check_load_balancer_security_at_least_one_sg
  ]
}
