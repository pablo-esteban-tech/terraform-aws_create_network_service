##################################################
# VALIDATION - AUTO SCALING - LIFECYCLE HOOKS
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

run "pre_check_auto_scaling_lifecycle_hook_timeout_or_failure_result_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        lifecycle_hook_config = {
          hook1 = {
            lifecycle_transition = "autoscaling:EC2_INSTANCE_TERMINATING"
            timeout_or_failure_result = "invalid-timeout_or_failure_result"
          }          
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
    null_resource.pre_check_auto_scaling_lifecycle_hook_timeout_or_failure_result_value
  ]
}

run "pre_check_auto_scaling_lifecycle_hook_lifecycle_transition_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        lifecycle_hook_config = {
          hook1 = {
            lifecycle_transition = "invalid-lifecycle_transition"
          }          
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
    null_resource.pre_check_auto_scaling_lifecycle_hook_lifecycle_transition_value
  ]
}

run "pre_check_auto_scaling_lifecycle_hook_only_one_initial_hook" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        lifecycle_hook_config = {
          hook1 = {
            lifecycle_transition = "autoscaling:EC2_INSTANCE_TERMINATING"
            initial_hook = true
          }
          hook2 = {
            lifecycle_transition = "autoscaling:EC2_INSTANCE_TERMINATING"
            initial_hook = true
          } 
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
    null_resource.pre_check_auto_scaling_lifecycle_hook_only_one_initial_hook
  ]
}

run "auto_scaling_lifecycle_hook_assert" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        lifecycle_hook_config = {
          hook1 = {
            lifecycle_transition = "autoscaling:EC2_INSTANCE_TERMINATING"
          }
          hook2 = {
            lifecycle_transition = "autoscaling:EC2_INSTANCE_TERMINATING"
            initial_hook = true
          } 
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
    condition = null_resource.pre_check_auto_scaling_lifecycle_hook_only_one_initial_hook != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de lifecycle hooks de ASGs."
  }
}