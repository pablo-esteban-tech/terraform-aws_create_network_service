##################################################
# VALIDATION - LAUNCH TEMPLATE - MISC - CPU OPTIONS
##################################################

mock_provider "aws" {}

test { 
  parallel = true
}

variables {
}

run "pre_check_launch_template_cpu_options_threads_per_core_value_lower" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        cpu_options = {
          threads_per_core = 0
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_cpu_options_threads_per_core_value
  ]
}

run "pre_check_launch_template_cpu_options_threads_per_core_value_higher" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        cpu_options = {
          threads_per_core = 3
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_cpu_options_threads_per_core_value
  ]
}

run "launch_template_cpu_options_assert" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        cpu_options = {
          core_count = 2
          threads_per_core = 2
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_launch_template_cpu_options_threads_per_core_value != null 
    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de cpu_options de Launch Templates."
  }
}

##################################################
# VALIDATION - LAUNCH TEMPLATE - MISC - STATE OPTIONS
##################################################

run "pre_check_launch_template_shutdown_behavior_value" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        state_options = {
          shutdown_behavior = "invalid-shutdown_behavior"
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_shutdown_behavior_value
  ]
}

run "pre_check_launch_template_automatic_recovery_value" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        state_options = {
          automatic_recovery = "invalid-automatic_recovery"
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_automatic_recovery_value
  ]
}

run "launch_template_state_options_assert" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        state_options = {
          shutdown_behavior = "terminate"
          automatic_recovery = "disabled"
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_launch_template_automatic_recovery_value != null 
    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de state_options de Launch Templates."
  }
}

##################################################
# VALIDATION - LAUNCH TEMPLATE - MISC - MARKET OPTIONS
##################################################

run "pre_check_launch_template_market_options_market_type_value" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        market_options = {
          market_type = "invalid-market_type"
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_market_options_market_type_value
  ]
}

run "pre_check_launch_template_market_options_spot_opts_market_type_value" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        market_options = {
          market_type = null

          spot_options = {
            max_price = 2
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_market_options_spot_opts_market_type_value
  ]
}

run "pre_check_launch_template_market_options_spot_opts_instance_interruption_behavior_value" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        market_options = {
          market_type = "spot"

          spot_options = {
            instance_interruption_behavior = "invalid-instance_interruption_behavior"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_market_options_spot_opts_instance_interruption_behavior_value
  ]
}

run "pre_check_launch_template_market_options_spot_opts_request_type_one_time_shutdown_behavior_value" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        state_options = {
          shutdown_behavior = "stop"
        }

        market_options = {
          market_type = "spot"

          spot_options = {
            request_type = "one-time"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_market_options_spot_opts_request_type_one_time_shutdown_behavior_value
  ]
}

run "pre_check_launch_template_market_options_spot_opts_request_type_persistent_shutdown_behavior_value" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        state_options = {
          shutdown_behavior = "terminate"
        }

        market_options = {
          market_type = "spot"

          spot_options = {
            request_type = "persistent"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_market_options_spot_opts_request_type_persistent_shutdown_behavior_value
  ]
}

run "pre_check_launch_template_market_options_spot_opts_request_type_value" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        market_options = {
          market_type = "spot"

          spot_options = {
            request_type = "invalid-request_type"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_market_options_spot_opts_request_type_value
  ]
}

run "launch_template_market_options_assert" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        state_options = {
          shutdown_behavior = "stop"
        }

        market_options = {
          market_type = "spot"

          spot_options = {
            max_price = 0.1
            instance_interruption_behavior = "terminate"
            request_type = "persistent"
          }
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_launch_template_market_options_spot_opts_request_type_value != null 
    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de market_options de Launch Templates."
  }
}