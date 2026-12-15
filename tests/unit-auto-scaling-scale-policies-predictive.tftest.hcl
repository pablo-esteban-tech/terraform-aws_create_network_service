##################################################
# VALIDATION - AUTO SCALING - SCALING - PREDICTIVE POLICIES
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

run "pre_check_auto_scaling_policies_predictive_conflict_with_desired_units" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10

              act_on_scaling = true

              metric_config = {
                target_value = 1
                pair_spec = {
                  metric_type = "ASGCPUUtilization"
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
    null_resource.pre_check_auto_scaling_policies_predictive_conflict_with_desired_units
  ]
}

run "pre_check_auto_scaling_policies_predictive_at_most_one_policy_acts_on_scaling" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 3
          min_size = 1
        }

        policies = {
          predictive_policies = {
            pol1 = {
              target_value = 10

              act_on_scaling = true

              metric_config = {
                target_value = 1
                pair_spec = {
                  metric_type = "ASGCPUUtilization"
                  resource_label = {
                    target_group_name = "tg1"
                    load_balancer_name = "lb1-alb"
                  }
                }
              }
            }
            pol2 = {
              act_on_scaling = true

              metric_config = {
                target_value = 1
                pair_spec = {
                  metric_type = "ASGCPUUtilization"
                  resource_label = {
                    target_group_name = "tg1"
                    load_balancer_name = "lb-1-alb"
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
    null_resource.pre_check_auto_scaling_policies_predictive_at_most_one_policy_acts_on_scaling
  ]
}

run "pre_check_auto_scaling_policies_predictive_scheduling_buffer_time_value" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              scheduling_buffer_time = -1

              metric_config = {
                target_value = 1
                pair_spec = {
                  metric_type = "ASGCPUUtilization"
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
    null_resource.pre_check_auto_scaling_policies_predictive_scheduling_buffer_time_value
  ]
}

run "pre_check_auto_scaling_policies_predictive_forecast_reaching_max_capacity_behavior_value" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              forecast_reaching_max_capacity = {
                behavior = "invalid-behavior"
              }

              metric_config = {
                target_value = 1
                pair_spec = {
                  metric_type = "ASGCPUUtilization"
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
    null_resource.pre_check_auto_scaling_policies_predictive_forecast_reaching_max_capacity_behavior_value
  ]
}

run "pre_check_auto_scaling_policies_predictive_forecast_reaching_max_capacity_buffer_value" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              forecast_reaching_max_capacity = {
                behavior = "HonorMaxCapacity"
                buffer = 101
              }

              metric_config = {
                target_value = 1
                pair_spec = {
                  metric_type = "ASGCPUUtilization"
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
    null_resource.pre_check_auto_scaling_policies_predictive_forecast_reaching_max_capacity_buffer_value
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_load_and_scaling_spec_have_value_together" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_and_scaling_spec_have_value_together
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_exclusive_to_load_and_scaling_spec" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                pair_spec = {                  
                  metric_type = "ASGCPUUtilization"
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_exclusive_to_load_and_scaling_spec
  ]
}

##################################################
# VALIDATION - AUTO SCALING - SCALING - PREDICTIVE POLICIES - LOAD SPEC
##################################################

run "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_exclusive_with_custom" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }

                  custom_data_queries = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    }
                  ]
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_exclusive_with_custom
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_metric_type_value" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "invalid-metric_type"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_metric_type_value
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_tg_name_valid" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "invalid-target_group_name"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_tg_name_valid
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_tg_name_is_attached" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg3"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_tg_name_is_attached
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_lb_name_valid" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "invalid-load_balancer_name"
                    }
                  }
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_lb_name_valid
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_list_length" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  custom_data_queries = [                    
                  ]
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_list_length
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_id_unique" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  custom_data_queries = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                    },
                    {
                      id = "m1"
                      expression = "mock-expression"
                    },
                  ]
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_id_unique
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_only_one_returns_data_both_false" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  custom_data_queries = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                      return_data = false
                    },
                    {
                      id = "m2"
                      expression = "mock-expression"
                      return_data = false
                    },
                  ]
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_only_one_returns_data
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_only_one_returns_data_both_true" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  custom_data_queries = [
                    {
                      id = "m1"
                      expression = "mock-expression"
                      return_data = true
                    },
                    {
                      id = "m2"
                      expression = "mock-expression"
                      return_data = true
                    },
                  ]
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_only_one_returns_data
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_expression_exclusive_with_metric_stat" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  custom_data_queries = [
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

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_expression_exclusive_with_metric_stat
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_metric_stat_value" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  custom_data_queries = [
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

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_metric_stat_value
  ]
}

##################################################
# VALIDATION - AUTO SCALING - SCALING - PREDICTIVE POLICIES - SCALING SPEC
##################################################

run "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_exclusive_with_custom" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }

                  custom_data_queries = [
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_exclusive_with_custom
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_metric_type_value" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "invalid-metric_type"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_metric_type_value
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_tg_name_valid" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "invalid-target_group_name"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_tg_name_valid
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_tg_name_is_attached" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg3"
                      load_balancer_name = "lb1-alb"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_tg_name_is_attached
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_lb_name_valid" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  predefined = {
                    metric_type = "ASGAverageCPUUtilization"
                    resource_label = {
                      target_group_name = "tg2"
                      load_balancer_name = "invalid-load_balancer_name"
                    }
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_lb_name_valid
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_list_length" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  custom_data_queries = [                    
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_list_length
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_id_unique" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  custom_data_queries = [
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_id_unique
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_only_one_returns_data_both_false" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  custom_data_queries = [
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_only_one_returns_data
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_only_one_returns_data_both_true" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  custom_data_queries = [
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_only_one_returns_data
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_expression_exclusive_with_metric_stat" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  custom_data_queries = [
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_expression_exclusive_with_metric_stat
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_metric_stat_value" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  custom_data_queries = [
                    {
                      id = "m1"

                      metric_stat = {
                        stat = "invalid-metric_stat"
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_metric_stat_value
  ]
}

run "auto_scaling_policies_predictive_metric_config_load_and_scaling_spec_assert" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                load_spec = {
                  predefined = {
                    metric_type = "ASGTotalCPUUtilization"
                    resource_label = {
                      target_group_name = "tg1"
                      load_balancer_name = "lb1-alb"
                    }
                  }
                }

                scaling_spec = {
                  custom_data_queries = [
                    {
                      id = "m1"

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

  assert {
    condition = null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_metric_stat_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de políticas de autoescalado predictivas de ASGs."
  }
}


##################################################
# VALIDATION - AUTO SCALING - SCALING - PREDICTIVE POLICIES - SCALING SPEC
##################################################

run "pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_metric_type_value" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                pair_spec = {                  
                  metric_type = "invalid-metric_type"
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_metric_type_value
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_tg_name_valid" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                pair_spec = {                  
                  metric_type = "ASGCPUUtilization"
                  resource_label = {
                    target_group_name = "invalid-target_group_name"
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_tg_name_valid
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_tg_name_is_attached" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                pair_spec = {                  
                  metric_type = "ASGCPUUtilization"
                  resource_label = {
                    target_group_name = "tg3"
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_tg_name_is_attached
  ]
}

run "pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_lb_name_valid" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                pair_spec = {                  
                  metric_type = "ASGCPUUtilization"
                  resource_label = {
                    target_group_name = "tg2"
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
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_lb_name_valid
  ]
}

run "auto_scaling_policies_predictive_metric_config_pair_spec_assert" {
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
          predictive_policies = {
            pol1 = {
              target_value = 10
              
              metric_config = {
                target_value = 1
                pair_spec = {                  
                  metric_type = "ASGCPUUtilization"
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

  assert {
    condition = null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_lb_name_is_attached != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de políticas de autoescalado predictivas de ASGs."
  }
}
