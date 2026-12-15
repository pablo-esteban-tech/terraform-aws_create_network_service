##################################################
# VALIDATION - TARGET GROUP - MAIN
##################################################
  
mock_provider "aws" {}

test { 
  parallel = true
} 

variables {
  load_balancing_config = {
    lb1-nlb = {
      listeners = {
        list1 = {
          port = 43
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

      network_config = {
        subnets = {
          subn1 = {
            id = "mock-id"
            availability_zone = "mock-availability_zone"
            vpc_id = "mock-vpc_id"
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

      network_lb_config = {}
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

run "pre_check_target_group_names_characters" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-nlb = {
        listeners = {
          list1 = {
            port = 43
            protocol = "TCP"

            rules = {
              rule1 = {
                actions = [
                  {
                    forward = {
                      target_groups = [{
                        name = "tg_1"
                      }]
                    }
                  }
                ]
              }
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

        security_config = {
          security_groups = {
            sg1 = {
              id = "mock-id"
            }
          }
        }

        network_lb_config = {}
      }
    }

    target_group_config = {
      tg_1 = {
        target_config = {
          protocol = "TCP"
          instance_port = 80
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_target_group_names_characters
  ]
}

run "pre_check_target_group_one_attachment_to_lb_per_tg" {
  command = plan

  variables {
    load_balancing_config = {
      lb1-nlb = {
        listeners = {
          list1 = {
            port = 43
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

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id"
              availability_zone = "mock-availability_zone"
              vpc_id = "mock-vpc_id"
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

        network_lb_config = {}
      }

      lb2-nlb = {
        listeners = {
          list1 = {
            port = 443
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

        network_config = {
          subnets = {
            subn1 = {
              id = "mock-id"
              availability_zone = "mock-availability_zone"
              vpc_id = "mock-vpc_id"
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

        network_lb_config = {}
      }
    }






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
    null_resource.pre_check_target_group_one_attachment_to_lb_per_tg
  ]
}

run "pre_check_all_target_groups_attached" {
  command = plan

  variables {
    load_balancing_config = {}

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
    null_resource.pre_check_all_target_groups_attached
  ]
}

run "target_group_main_assert" {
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

  assert {
    condition = null_resource.pre_check_all_target_groups_attached != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de asignación de TGs a LBs."
  }
}