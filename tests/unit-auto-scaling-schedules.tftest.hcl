##################################################
# VALIDATION - AUTO SCALING - SCHEDULES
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

##################################################
# VALIDATION - AUTO SCALING - SCHEDULES - CAPACITY
##################################################

run "pre_check_auto_scaling_schedule_min_size_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        schedule = {
          sched1 = {
            capacity = {
              min_size = -2
            }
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
    null_resource.pre_check_auto_scaling_schedule_min_size_value
  ]
}

run "pre_check_auto_scaling_schedule_max_size_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        schedule = {
          sched1 = {
            capacity = {
              max_size = -2
            }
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
    null_resource.pre_check_auto_scaling_schedule_max_size_value
  ]
}

run "pre_check_auto_scaling_schedule_max_size_greater_than_min_size" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        schedule = {
          sched1 = {
            capacity = {
              max_size = 3
              min_size = 4
            }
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
    null_resource.pre_check_auto_scaling_schedule_max_size_greater_than_min_size
  ]
}

run "pre_check_auto_scaling_schedule_desired_size_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        schedule = {
          sched1 = {
            capacity = {
              desired_size = -2
            }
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
    null_resource.pre_check_auto_scaling_schedule_desired_size_value
  ]
}

run "pre_check_auto_scaling_schedule_desired_size_between_min_and_max_size" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        schedule = {
          sched1 = {
            capacity = {
              desired_size = 1

              min_size = 2
              max_size = 3
            }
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
    null_resource.pre_check_auto_scaling_schedule_desired_size_between_min_and_max_size
  ]
}

##################################################
# VALIDATION - AUTO SCALING - SCHEDULES - TIME
##################################################

run "pre_check_auto_scaling_schedule_start_time_utc_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        schedule = {
          sched1 = {
            capacity = {
              desired_size = 2
              min_size = 2
              max_size = 3
            }

            time = {
              start_time_utc = "invalid-start_time_utc"
            }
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
    null_resource.pre_check_auto_scaling_schedule_start_time_utc_value
  ]
}

run "pre_check_auto_scaling_schedule_end_time_utc_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        schedule = {
          sched1 = {
            capacity = {
              desired_size = 2
              min_size = 2
              max_size = 3
            }

            time = {
              end_time_utc = "invalid-end_time_utc"
            }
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
    null_resource.pre_check_auto_scaling_schedule_end_time_utc_value
  ]
}

run "pre_check_auto_scaling_schedule_start_time_before_end_time" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        schedule = {
          sched1 = {
            capacity = {
              desired_size = 2
              min_size = 2
              max_size = 3
            }

            time = {
              start_time_utc = "2026-08-20T18:20:00Z"
              end_time_utc = "2026-08-20T18:10:00Z"
            }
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
    null_resource.pre_check_auto_scaling_schedule_start_time_before_end_time
  ]
}

run "pre_check_auto_scaling_schedule_recurrence_cron_expr_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        schedule = {
          sched1 = {
            capacity = {
              desired_size = 2
              min_size = 2
              max_size = 3
            }

            time = {
              recurrence_cron_expr = "invalid-recurrence_cron_expr"
            }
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
    null_resource.pre_check_auto_scaling_schedule_recurrence_cron_expr_value
  ]
}

run "pre_check_auto_scaling_schedule_start_time_required_if_not_recurrence" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        schedule = {
          sched1 = {
            capacity = {
              desired_size = 2
              min_size = 2
              max_size = 3
            }

            time = {
            }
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
    null_resource.pre_check_auto_scaling_schedule_start_time_required_if_not_recurrence
  ]
}

run "auto_scaling_schedule_assert" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        schedule = {
          sched1 = {
            capacity = {
              desired_size = 2
              min_size = 2
              max_size = 3
            }

            time = {
              start_time_utc = "2021-05-20T00:00:00Z"
              end_time_utc = "2021-06-01T00:00:00Z"
              recurrence_cron_expr = "* * * * *"
            }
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
    condition = null_resource.pre_check_auto_scaling_schedule_recurrence_cron_expr_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de schedules de ASGs."
  }
}