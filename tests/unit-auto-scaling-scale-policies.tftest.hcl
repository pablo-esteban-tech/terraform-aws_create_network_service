##################################################
# VALIDATION - AUTO SCALING - SCALING - POLICIES
##################################################
 
mock_provider "aws" {}

test { 
  parallel = true
} 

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
                    target_groups = [
                      {
                        name = "tg1"
                      }
                    ]
                  }
                }
              ]
            }
          }
        }

        list2 = {
          port = 81
          protocol = "HTTP"

          rules = {
            rule1 = {
              actions = [
                {
                  forward = {
                    target_groups = [
                      {
                        name = "tg2"
                      }
                    ]
                  }
                }
              ]
            }
          }
        }

        list3 = {
          port = 82
          protocol = "HTTP"

          rules = {
            rule1 = {
              actions = [
                {
                  forward = {
                    target_groups = [
                      {
                        name = "tg3"
                      }
                    ]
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

      security_config = {
        security_groups = {
          sg1 = {
            id = "mock-id"
          }
        }
      }

      application_lb_config = {}
    }
  }

  target_group_config = {
    tg1 = {
      target_config = {
        protocol = "HTTP"
        instance_port = 80

        attachment = {
          autoscaling_groups = [
            "asg1"
          ]
        }
      }
    }

    tg2 = {
      target_config = {
        protocol = "HTTP"
        instance_port = 81

        attachment = {
          autoscaling_groups = [
            "asg1"
          ]
        }
      }
    }

    tg3 = {
      target_config = {
        protocol = "HTTP"
        instance_port = 82

        attachment = {
          autoscaling_groups = []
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

run "pre_check_auto_scaling_policies_conflict_with_desired_units" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
          desired_units = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 1
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1

                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_conflict_with_desired_units
  ]
}

run "pre_check_auto_scaling_policies_scaling_type_empty" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {}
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
    null_resource.pre_check_auto_scaling_policies_scaling_type
  ]
}

run "pre_check_auto_scaling_policies_scaling_type_over_provisioned" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 1
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1

                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }

              step_scaling = {
                adjustment = {
                  steps = [
                    {
                      value = 1
                      upper_bound = 1
                    },
                    {
                      value = 1
                      lower_bound = 1
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_scaling_type
  ]
}

run "pre_check_auto_scaling_policies_instance_warmup_incompatible_with_simple_scaling" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              instace_warmup = 10
              
              simple_scaling = {
                adjustment = {
                  value = 1
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1

                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_instance_warmup_incompatible_with_simple_scaling
  ]
}

##################################################
# VALIDATION - AUTO SCALING - SCALING - POLICIES - SIMPLE SCALING
##################################################

run "pre_check_auto_scaling_policies_simple_scaling_type_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 1
                  type = "invalid-type"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_type_value
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_value_when_changeincapacity_type_error" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 4
                  type = "ChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_value_when_changeincapacity_type
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_value_when_changeincapacity_type_assert" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 2 # 3 - 1 = 2
                  type = "ChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    condition = null_resource.pre_check_auto_scaling_policies_simple_scaling_value_when_changeincapacity_type != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de la propiedad simple_scaling.adjustment.value de políticas de autoescalado de ASGs."
  }
}

run "pre_check_auto_scaling_policies_simple_scaling_value_when_exactcapacity_type_error" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 4
                  type = "ExactCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_value_when_exactcapacity_type
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_value_when_exactcapacity_type_assert" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 1
                  type = "ExactCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    condition = null_resource.pre_check_auto_scaling_policies_simple_scaling_value_when_exactcapacity_type != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de la propiedad simple_scaling.adjustment.value de políticas de autoescalado de ASGs."
  }
}

run "pre_check_auto_scaling_policies_simple_scaling_value_when_percentchangeincapacity_type_error" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 101
                  type = "PercentChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_value_when_percentchangeincapacity_type
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_value_when_percentchangeincapacity_type_assert" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 50
                  type = "PercentChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    condition = null_resource.pre_check_auto_scaling_policies_simple_scaling_value_when_exactcapacity_type != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de la propiedad simple_scaling.adjustment.value de políticas de autoescalado de ASGs."
  }
}

run "pre_check_auto_scaling_policies_simple_scaling_min_magnitude_only_when_percentchangeincapacity_type_error" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 2
                  type = "ChangeInCapacity"
                  min_magnitude = 2
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_min_magnitude_only_when_percentchangeincapacity_type
  ]
}

##################################################
# VALIDATION - AUTO SCALING - SCALING - POLICIES - SIMPLE SCALING - ALARM
##################################################

run "pre_check_auto_scaling_policies_simple_scaling_alarm_operator_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 50
                  type = "PercentChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "invalid-comparison_operator"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_operator_value
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_amount_lower" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 50
                  type = "PercentChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [                    
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_amount
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_amount_higher" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 50
                  type = "PercentChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m2"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m3"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m4"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m5"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m6"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m7"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m8"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m9"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m10"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m10"
                      expression = "mock-expression"
                    },  
                    {
                      id = "m12"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m13"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m14"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m15"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m16"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m17"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m18"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m19"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m20"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m21"
                      expression = "mock-expression"
                    }        
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_amount
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_id_unique" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 50
                  type = "PercentChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }, 
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }      
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_id_unique
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_only_one_returns_data_both_true" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 50
                  type = "PercentChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                      return_data = true
                    }, 
                    {
                      id = "m2"
                      expression = "mock-expression"
                      return_data = true
                    }      
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_only_one_returns_data
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_only_one_returns_data_both_false" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 50
                  type = "PercentChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                      return_data = false
                    }, 
                    {
                      id = "m2"
                      expression = "mock-expression"
                      return_data = false
                    }      
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_only_one_returns_data
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_expression_conflicts_with_metric_stat" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 50
                  type = "PercentChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      
                      expression = "mock-expression"

                      metric_stat = {
                        stat = "Average"
                        namespace = "mock-namespace" 
                        metric_name = "mock-metric_name" 
                      }
                    }      
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_expression_conflicts_with_metric_stat
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_metric_stat_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 50
                  type = "PercentChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      
                      metric_stat = {
                        stat = "invalid-stat"
                        namespace = "mock-namespace" 
                        metric_name = "mock-metric_name" 
                      }
                    }      
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_metric_stat_value
  ]
}

run "pre_check_auto_scaling_policies_simple_scaling_alarm" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              simple_scaling = {
                adjustment = {
                  value = 50
                  type = "PercentChangeInCapacity"
                }
                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      
                      metric_stat = {
                        stat = "Average"
                        namespace = "AWS/EC2" 
                        metric_name = "CPUUtilization" 
                        dimensions = {
                          name = "AutoScalingGroupName"
                          value = "mock-asg"
                        }
                      }
                    }      
                  ]
                }
              }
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
    condition = null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_metric_stat_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de la propiedad simple_scaling de políticas de autoescalado de ASGs."
  }
}

##################################################
# VALIDATION - AUTO SCALING - SCALING - POLICIES - STEP SCALING
##################################################

run "pre_check_auto_scaling_policies_step_scaling_at_least_one_step_declared" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  steps = [
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_at_least_one_step_declared
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_at_least_one_bound_declared" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_at_least_one_bound_declared
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_steps_upper_bound_unique" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                      upper_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_steps_upper_bound_unique
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_steps_lower_bound_unique" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 0
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_steps_lower_bound_unique
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_steps_range_fully_covered" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 12
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_steps_range_fully_covered
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_must_one_step_with_only_upper_bound_if_negative_bounds" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = -10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_must_one_step_with_only_upper_bound_if_negative_bounds
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_must_one_step_with_only_lower_bound_if_positive_bounds" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_must_one_step_with_only_lower_bound_if_positive_bounds
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_type_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "invalid-type"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_type_value
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_value_when_changeincapacity_type_error" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 4
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_value_when_changeincapacity_type
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_value_when_changeincapacity_type_assert" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    condition = null_resource.pre_check_auto_scaling_policies_step_scaling_value_when_changeincapacity_type != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de la propiedad step_scaling.adjustment.steps de políticas de autoescalado de ASGs."
  }
}

run "pre_check_auto_scaling_policies_step_scaling_value_when_exactcapacity_type_error" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ExactCapacity"
                  steps = [
                    {
                      value = 4
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_value_when_exactcapacity_type
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_value_when_exactcapacity_type_assert" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ExactCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    condition = null_resource.pre_check_auto_scaling_policies_step_scaling_value_when_exactcapacity_type != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de la propiedad step_scaling.adjustment.steps de políticas de autoescalado de ASGs."
  }
}

run "pre_check_auto_scaling_policies_step_scaling_value_when_percentchangeincapacity_type_error" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "PercentChangeInCapacity"
                  steps = [
                    {
                      value = 101
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 50
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_value_when_percentchangeincapacity_type
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_value_when_percentchangeincapacity_type_assert" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "PercentChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 50
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    condition = null_resource.pre_check_auto_scaling_policies_step_scaling_value_when_percentchangeincapacity_type != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de la propiedad step_scaling.adjustment.steps de políticas de autoescalado de ASGs."
  }
}

run "pre_check_auto_scaling_policies_step_scaling_min_magnitude_only_when_percentchangeincapacity_type" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  min_magnitude = 2
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_min_magnitude_only_when_percentchangeincapacity_type
  ]
}


##################################################
# VALIDATION - AUTO SCALING - SCALING - POLICIES - STEP SCALING - ALARM
##################################################

run "pre_check_auto_scaling_policies_step_scaling_alarm_operator_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "invalid-comparison_operator"
                  
                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_operator_value
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_amount_lower" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "LessThanThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_amount
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_id_unique" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "LessThanThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    },
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_id_unique
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_only_one_returns_data_both_false" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "LessThanThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      return_data = false
                      expression = "mock-expression"
                    },
                    {
                      id = "m2"
                      return_data = false
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_only_one_returns_data
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_only_one_returns_data_both_true" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "LessThanThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      return_data = true
                      expression = "mock-expression"
                    },
                    {
                      id = "m2"
                      return_data = true
                      expression = "mock-expression"
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_only_one_returns_data
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_expression_conflicts_with_metric_stat" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "LessThanThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"

                      expression = "mock-expression"

                      metric_stat = {
                        stat = "Average"
                        namespace = "mock-namespace" 
                        metric_name = "mock-metric_name"
                      }
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_expression_conflicts_with_metric_stat
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_metric_stat_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "LessThanThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"

                      metric_stat = {
                        stat = "invalid-stat"
                        namespace = "mock-namespace" 
                        metric_name = "mock-metric_name"
                      }
                    }
                  ]
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_metric_stat_value
  ]
}

run "pre_check_auto_scaling_policies_step_scaling_alarm" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              step_scaling = {
                adjustment = {
                  type = "ChangeInCapacity"
                  steps = [
                    {
                      value = 1
                      lower_bound = 0
                      upper_bound = 10
                    },
                    {
                      value = 1
                      lower_bound = 10
                    }
                  ]
                }

                cloudwatch_alarm = {
                  name = "alarm-simple-scaling-asg1"
                  comparison_operator = "GreaterThanOrEqualToThreshold"

                  threshold = 1
                  
                  custom_metrics = [
                    {
                      id = "m1"
                      
                      metric_stat = {
                        stat = "Average"
                        namespace = "AWS/EC2" 
                        metric_name = "CPUUtilization" 
                        dimensions = {
                          name = "AutoScalingGroupName"
                          value = "mock-asg"
                        }
                      }
                    }      
                  ]
                }
              }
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
    condition = null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_metric_stat_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de la propiedad simple_scaling de políticas de autoescalado de ASGs."
  }
}

##################################################
# VALIDATION - AUTO SCALING - SCALING - POLICIES - TARGET TRACKING SCALING
##################################################

run "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_or_custom_metric" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                predefined_metric = {
                  type = "mock_type"
                }

                custom_metrics = [
                  {
                    id = "m1"
                    expression = "mock-expression"
                  }
                ]
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_or_custom_metric
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_type_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                predefined_metric = {
                  type = "invalid-type"

                  resource_label = {
                    target_group_name = "tg1"
                    load_balancer_name = "lb1-alb"
                  }
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_type_value
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_only_if_allowed_type" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                predefined_metric = {
                  type = "ASGAverageNetworkIn"

                  resource_label = {
                    target_group_name = "tg1"
                    load_balancer_name = "lb1-alb"
                  }
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_only_if_allowed_type
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_required_in_type" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                predefined_metric = {
                  type = "ALBRequestCountPerTarget"
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_required_in_type
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_tg_name_valid" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                predefined_metric = {
                  type = "ALBRequestCountPerTarget"

                  resource_label = {
                    target_group_name = "invalid-target_group_name"
                    load_balancer_name = "invalid-load_balancer_name"
                  }
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_tg_name_valid
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_tg_name_is_attached" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                predefined_metric = {
                  type = "ALBRequestCountPerTarget"

                  resource_label = {
                    target_group_name = "tg3"
                    load_balancer_name = "invalid-load_balancer_name"
                  }
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_tg_name_is_attached
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_lb_name_valid" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                predefined_metric = {
                  type = "ALBRequestCountPerTarget"

                  resource_label = {
                    target_group_name = "tg1"
                    load_balancer_name = "invalid-load_balancer_name"
                  }
                }
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_lb_name_valid
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_at_least_one_metric" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                custom_metrics = [
                ]
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_at_least_one_metric
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_only_one_custom_metric_returns_data_both_false" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                custom_metrics = [
                  {
                    id = "m1"
                    return_data = false
                    expression = "mock-expression"
                  },
                  {
                    id = "m2"
                    return_data = false
                    expression = "mock-expression"
                  }
                ]
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_only_one_custom_metric_returns_data
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_only_one_custom_metric_returns_data_both_true" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                custom_metrics = [
                  {
                    id = "m1"
                    return_data = true
                    expression = "mock-expression"
                  },
                  {
                    id = "m2"
                    return_data = true
                    expression = "mock-expression"
                  }
                ]
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_only_one_custom_metric_returns_data
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_stat_or_expression" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                custom_metrics = [
                  {
                    id = "m1"
                    expression = "mock-expression"
                    metric_stat = {
                      stat = "Average"
                      namespace = "mock-namespace"
                      metric_name = "mock-metric_name"
                    }
                  }
                ]
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_stat_or_expression
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_unique_id" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                custom_metrics = [
                  {
                    id = "m1"
                    expression = "mock-expression"
                    return_data = false
                  },
                  {
                    id = "m1"
                    expression = "mock-expression"
                  },
                ]
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_unique_id
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_period_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                custom_metrics = [
                  {
                    id = "m1"

                    metric_stat = {
                      stat = "invalid-stat"
                      namespace = "mock-namespace"
                      metric_name = "mock-metric_name"
                      period = 40
                    }
                  }
                ]
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_period_value
  ]
}

run "pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_stat_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                custom_metrics = [
                  {
                    id = "m1"

                    metric_stat = {
                      stat = "invalid-stat"
                      namespace = "mock-namespace"
                      metric_name = "mock-metric_name"
                    }
                  }
                ]
              }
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
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_stat_value
  ]
}

run "auto_scaling_policies_target_tracking_scaling" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          auto_scaling_policies = {
            scaling_policy_1 = {
              target_tracking_scaling = {
                target_value = 1

                custom_metrics = [
                  {
                    id = "m1"
                    
                    metric_stat = {
                      stat = "Average"
                      namespace = "AWS/EC2" 
                      metric_name = "CPUUtilization" 
                      dimensions = {
                        name = "AutoScalingGroupName"
                        value = "mock-asg"
                      }
                    }
                  }
                ]
              }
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
    condition = null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_unique_id != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de la propiedad target_tracking_scaling de políticas de autoescalado de ASGs."
  }
}

