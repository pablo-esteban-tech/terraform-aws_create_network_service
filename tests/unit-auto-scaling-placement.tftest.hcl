##################################################
# VALIDATION - AUTO SCALING - PLACEMENT
##################################################
 
mock_provider "aws" {}

test { 
  parallel = true
} 

variables {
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

run "pre_check_auto_scaling_placement_at_least_one_subnet" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        placement = {
          subnets = {
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_placement_at_least_one_subnet
  ]
}

run "pre_check_auto_scaling_placement_subnets_id_unique" {
  command = plan

  variables {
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
            subn2 = {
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
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_placement_subnets_id_unique
  ]
}

run "auto_scaling_placement_assert" {
  command = plan

  variables {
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
            subn2 = {
              id = "subn2"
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
  }

  assert {
    condition = null_resource.pre_check_auto_scaling_placement_subnets_id_unique != null 
    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de placement de Auto Scaling Groups."
  }
}
