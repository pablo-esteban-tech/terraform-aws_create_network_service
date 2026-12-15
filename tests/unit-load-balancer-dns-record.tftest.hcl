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

run "pre_check_load_balancer_dns_record_type_value" {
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

        dns_record_config = {
          type = "invalid-type"
          hosted_zone = {
            id = "mock-id"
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
    null_resource.pre_check_load_balancer_dns_record_type_value
  ]
}

run "pre_check_load_balancer_dns_record_name_not_empty" {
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

        dns_record_config = {
          name = ""
          type = "alias"
          hosted_zone = {
            id = "mock-id"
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
    null_resource.pre_check_load_balancer_dns_record_name_not_empty
  ]
}

run "pre_check_load_balancer_dns_record_name_regex_alias_type" {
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

        dns_record_config = {
          name = "-invalid_name-"
          type = "alias"
          hosted_zone = {
            id = "mock-id"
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
    null_resource.pre_check_load_balancer_dns_record_name_regex_alias_type
  ]
}

run "pre_check_load_balancer_dns_record_name_regex_cname_type" {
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

        dns_record_config = {
          name = "#{domain_name}"
          type = "CNAME"
          hosted_zone = {
            id = "mock-id"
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
    null_resource.pre_check_load_balancer_dns_record_name_regex_cname_type
  ]
}

run "pre_check_load_balancer_dns_record_hosted_zone_properties_conflict" {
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

        dns_record_config = {
          type = "alias"
          hosted_zone = {
            id = "mock-id"
            name = "mock-name"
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
    null_resource.pre_check_load_balancer_dns_record_hosted_zone_properties_conflict
  ]
}

run "pre_check_load_balancer_dns_record_hosted_zone_named_when_record_name_is_domain_name" {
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

        dns_record_config = {
          name = "#{domain_name}"
          type = "alias"
          hosted_zone = {
            id = "mock-id"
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
    null_resource.pre_check_load_balancer_dns_record_hosted_zone_named_when_record_name_is_domain_name
  ]
}

run "pre_check_load_balancer_dns_record_only_one_uses_domain_name_per_hosted_zone" {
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

        dns_record_config = {
          name = "#{domain_name}"
          type = "alias"
          hosted_zone = {
            name = "mock-name.com"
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

      lb2-alb = {
        listeners = {
          list1 = {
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

        dns_record_config = {
          name = "#{domain_name}"
          type = "alias"
          hosted_zone = {
            name = "mock-name.com"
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
    null_resource.pre_check_load_balancer_dns_record_only_one_uses_domain_name_per_hosted_zone
  ]
}

run "pre_check_load_balancer_dns_record_ttl_only_if_cname_type" {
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

        dns_record_config = {
          type = "alias"
          ttl = 600
          hosted_zone = {
            id = "mock-id"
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
    null_resource.pre_check_load_balancer_dns_record_ttl_only_if_cname_type
  ]
}

run "pre_check_load_balancer_dns_record_assert" {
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

        dns_record_config = {
          type = "CNAME"
          name ="mock-name"
          ttl = 800
          hosted_zone = {
            id = "mock-id"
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
    condition = null_resource.pre_check_load_balancer_dns_record_ttl_only_if_cname_type != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades dns_record_config de los Load Balancers."
  }
}