##################################################
# VALIDATION - LOAD BALANCER - LISTENERS - RULES - TRANSFORM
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
      tg-alb2 = {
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

run "pre_check_load_balancer_listener_rules_transform_host_header_rewrite_regex_value" {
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
                  source_ip = ["10.10.10.0/24"]
                }
                transform = {
                  host_header_rewrite = {
                    regex = ""
                    replace = ""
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
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_transform_host_header_rewrite_regex_value
  ]
}

run "pre_check_load_balancer_listener_rules_transform_url_rewrite_regex_value" {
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
                  source_ip = ["10.10.10.0/24"]
                }
                transform = {
                  url_rewrite = {
                    regex = ""
                    replace = ""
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
  }

  expect_failures = [ 
    null_resource.pre_check_load_balancer_listener_rules_transform_url_rewrite_regex_value
  ]
}

run "load_balancer_listener_rules_transform_assert" {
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
                  source_ip = ["10.10.10.0/24"]
                }
                transform = {
                  url_rewrite = {
                    regex = "mock-regex"
                    replace = "mock-replace"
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
  }

  assert {
    condition = null_resource.pre_check_load_balancer_listener_rules_transform_url_rewrite_regex_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades para la creación de reglas de Load Balancers, por la configuración de Transforms."
  }
}