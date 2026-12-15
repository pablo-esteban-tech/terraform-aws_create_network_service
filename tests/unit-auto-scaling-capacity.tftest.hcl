##################################################
# VALIDATION - AUTO SCALING - CAPACITY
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

run "pre_check_auto_scaling_capacity_max_greater_than_min_size" {
  command = plan

  variables { 
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 5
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
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_capacity_max_greater_than_min_size
  ]
}

run "pre_check_auto_scaling_capacity_desired_units_between_min_and_max_size_lower" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
          desired_units = 1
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
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_capacity_desired_units_between_min_and_max_size
  ]
}

run "pre_check_auto_scaling_capacity_desired_units_between_min_and_max_size_higher" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
          desired_units = 5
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
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_capacity_desired_units_between_min_and_max_size
  ]
}

run "pre_check_auto_scaling_capacity_distribution_strategy_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
          capacity_distribution_strategy = "invalid-capacity_distribution_strategy"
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
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_capacity_distribution_strategy_value
  ]
}

run "auto_scaling_capacity_assert" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
          desired_units = 2
          capacity_distribution_strategy = "balanced-only"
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
  }

  assert {
    condition = null_resource.pre_check_launch_template_cpu_options_threads_per_core_value != null 
    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de capacity de Auto Scaling Groups."
  }
}
