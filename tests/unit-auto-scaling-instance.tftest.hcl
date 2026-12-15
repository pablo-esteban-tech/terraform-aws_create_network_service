##################################################
# VALIDATION - AUTO SCALING - INSTANCE CONFIG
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

run "pre_check_auto_scaling_instance_launch_template_invalid_names" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "invalid-launch_template"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_launch_template_invalid_names
  ]
}

run "pre_check_auto_scaling_instance_max_lifetime_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }
          max_lifetime = 32
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_max_lifetime_value
  ]
}

##################################################
# VALIDATION - AUTO SCALING - INSTANCE CONFIG - MIXED INSTANCES - SPECIFICATION
##################################################

run "pre_check_auto_scaling_instance_mixed_instance_specification_conflicting_options" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances = {
            specification = {
              # types = []

              # requirements = {
              #   cpu = {
              #     count = {
              #       min = 1
              #     }
              #   }

              #   memory = {
              #     size_mib = {
              #       min = 1024
              #     }
              #   }
              # }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_conflicting_options
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_types_length" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances = {
            specification = {
              types = []
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_types_length
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_count_min_less_or_equal_to_max" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances = {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 2
                    max = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_count_min_less_or_equal_to_max
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_manufacturers_length" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }

                  manufacturers = []
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_manufacturers_length
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_manufacturers_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }

                  manufacturers = [
                    "invalid-manufacturers"
                  ]
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_manufacturers_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_memory_size_mib_min_less_or_equal_to_max" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                    max = 512
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_memory_size_mib_min_less_or_equal_to_max
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_memory_gib_per_cpu_min_less_or_equal_to_max" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }

                  gib_per_cpu = {
                    min = 2
                    max = 1
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_memory_gib_per_cpu_min_less_or_equal_to_max
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_count_min_less_or_equal_to_max" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                accelerator = {
                  count = {
                    min = 2
                    max = 1
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_count_min_less_or_equal_to_max
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_manufacturers_length" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                accelerator = {
                  manufacturers = []
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_manufacturers_length
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_manufacturers_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                accelerator = {
                  manufacturers = [
                    "invalid-manufacturers"
                  ]
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_manufacturers_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_memory_mib_min_less_or_equal_to_max" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                accelerator = {
                  memory_mib = {
                    min = 1024
                    max = 512
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_memory_mib_min_less_or_equal_to_max
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_types_length" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                accelerator = {
                  types = []
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_types_length
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_types_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                accelerator = {
                  types = [
                    "invalid-types"
                  ]
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_types_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_bare_metal_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                bare_metal = "invalid-bare_metal"
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_bare_metal_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_burstable_performance_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                burstable_performance = "invalid-burstable_performance"
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_burstable_performance_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_generations_length" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                instance_generations = []
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_generations_length
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_generations_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                instance_generations = [
                  "invalid-instance_generations"
                ]
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_generations_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_conflicting_properties" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                instance_types = {
                  allowed = []
                  excluded = []
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_conflicting_properties
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_allowed_length" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                instance_types = {
                  allowed = []
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_allowed_length
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_excluded_length" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                instance_types = {
                  excluded = []
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_excluded_length
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_ebs_bandwidth_mbps_min_less_or_equal_to_max" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                ebs_bandwidth_mbps = {
                  min = 1000
                  max = 500
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_ebs_bandwidth_mbps_min_less_or_equal_to_max
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_spec_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                local_storage = {
                  spec = "invalid-spec"
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_spec_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_types_length" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                local_storage = {
                  types = []
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_types_length
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_types_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                local_storage = {
                  types = [
                    "invalid-types"
                  ]
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_types_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_total_size_gb_min_less_or_equal_to_max" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                local_storage = {
                  total_size_gb = {
                    min = 4
                    max = 2
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_total_size_gb_min_less_or_equal_to_max
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_network_bandwidth_gbps_min_less_or_equal_to_max" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                network = {
                  bandwidth_gbps = {
                    min = 2
                    max = 1
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_network_bandwidth_gbps_min_less_or_equal_to_max
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_network_interface_count_min_less_or_equal_to_max" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                network = {
                  interface_count = {
                    min = 2
                    max = 1
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_network_interface_count_min_less_or_equal_to_max
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_conflicting_properties" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                spot_max_price = {
                  percentage_of_on_demand_optimal_price = "20"
                  percentage_over_spot_lowest_price = "20"
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_conflicting_properties
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_percentage_of_on_demand_optimal_price_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                spot_max_price = {
                  percentage_of_on_demand_optimal_price = "invalid-percentage_of_on_demand_optimal_price"
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_percentage_of_on_demand_optimal_price_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_percentage_over_spot_lowest_price_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                spot_max_price = {
                  percentage_over_spot_lowest_price = "invalid-percentage_over_spot_lowest_price"
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_percentage_over_spot_lowest_price_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_on_demand_max_price_percentage_over_lowest_price_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                on_demand_max_price = {
                  percentage_over_lowest_price = "invalid-percentage_over_lowest_price"
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_on_demand_max_price_percentage_over_lowest_price_value
  ]
}

##################################################
# VALIDATION - AUTO SCALING - INSTANCE CONFIG - MIXED INSTANCE - DISTRIBUTION
##################################################

run "pre_check_auto_scaling_instance_mixed_distribution_requires_launch_template_shutdown_behavior_terminate" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            distribution = {
              on_demand_added_capacity = {
                percentage = 70
              }
            }

            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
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

        state_options = {
          shutdown_behavior = "stop"
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_requires_launch_template_shutdown_behavior_terminate
  ]
}

run "pre_check_auto_scaling_instance_mixed_distribution_conflicts_with_launch_template_spot_options" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            distribution = {
              on_demand_added_capacity = {
                percentage = 70
              }
            }

            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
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

        market_options = {
          market_type = "spot"
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_conflicts_with_launch_template_spot_options
  ]
}

run "pre_check_auto_scaling_instance_mixed_distribution_on_demand_base_capacity_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            distribution = {
              on_demand_base_capacity = 5
              on_demand_added_capacity = {
                percentage = 100
              }
            }

            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_on_demand_base_capacity_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_percentage_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            distribution = {
              on_demand_added_capacity = {
                percentage = 101
              }
            }

            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_percentage_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_allocation_strategy_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            distribution = {
              on_demand_added_capacity = {
                percentage = 70
                allocation_strategy = "invalid-allocation_strategy"
              }
            }

            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_allocation_strategy_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_allocation_strategy_prioritized_only_when_not_instance_requirements" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            distribution = {
              on_demand_added_capacity = {
                percentage = 70
                allocation_strategy = "prioritized"
              }
            }

            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_allocation_strategy_prioritized_only_when_not_instance_requirements
  ]
}

run "pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_allocation_strategy_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            distribution = {
              on_demand_added_capacity = {
                percentage = 70
              }

              spot_added_capacity = {
                allocation_strategy = "invalid-allocation_strategy"
              }
            }

            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_allocation_strategy_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_instance_pools_only_when_allocation_strategy_lowest_price" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            distribution = {
              on_demand_added_capacity = {
                percentage = 70
              }

              spot_added_capacity = {
                allocation_strategy = "capacity-optimized"
                instance_pools = 2
              }
            }

            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_instance_pools_only_when_allocation_strategy_lowest_price
  ]
}

run "pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_instance_pools_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            distribution = {
              on_demand_added_capacity = {
                percentage = 70
              }

              spot_added_capacity = {
                allocation_strategy = "lowest-price"
                instance_pools = 21
              }
            }

            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_instance_pools_value
  ]
}

run "pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_rebalance_only_when_allocation_strategy_not_lowest_price" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances= {
            distribution = {
              on_demand_added_capacity = {
                percentage = 70
              }

              spot_added_capacity = {
                allocation_strategy = "lowest-price"
                capacity_rebalance = true
              }
            }

            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_rebalance_only_when_allocation_strategy_not_lowest_price
  ]
}

run "auto_scaling_instance_config_mixed_instances_assert" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          mixed_instances = {
            distribution = {
              on_demand_base_capacity = 1

              on_demand_added_capacity = {
                percentage = 70
              }

              spot_added_capacity = {
                allocation_strategy = "lowest-price"
                instance_pools = 8
                capacity_rebalance = false
              }
            }
            
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                  }
                }

                accelerator = {
                  types = ["gpu"]

                  count = {
                    min = 1
                  }
                }

                local_storage = {
                  spec = "required"

                  types = ["ssd"]

                  total_size_gb = {
                    min = 10
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_instance_pools_only_when_allocation_strategy_lowest_price != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de instance_config.mixed_instances de ASGs."
  }
}


##################################################
# VALIDATION - AUTO SCALING - INSTANCE CONFIG - HEALTH CHECK
##################################################

run "pre_check_auto_scaling_instance_health_check_type_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          health_check_config = {
            type = "invalid_type"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_health_check_type_value
  ]
}

run "pre_check_auto_scaling_instance_health_check_type_elb_only_if_asg_used_by_target_group" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          health_check_config = {
            type = "ELB"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_health_check_type_elb_only_if_asg_used_by_target_group
  ]
}

##################################################
# VALIDATION - AUTO SCALING - INSTANCE CONFIG - INSTANCE REFRESH
##################################################

run "pre_check_auto_scaling_instance_refresh_max_healthy_percentage_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          instance_refresh = {
            preferences = {
              max_healthy_percentage = 201
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_refresh_max_healthy_percentage_value
  ]
}

run "pre_check_auto_scaling_instance_refresh_min_healthy_percentage_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          instance_refresh = {
            preferences = {
              min_healthy_percentage = 101
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_refresh_min_healthy_percentage_value
  ]
}

run "pre_check_auto_scaling_instance_refresh_scale_in_protected_instances_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          instance_refresh = {
            preferences = {
              scale_in_protected_instances = "invalid-scale_in_protected_instances"
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_refresh_scale_in_protected_instances_value
  ]
}

run "pre_check_auto_scaling_instance_refresh_standby_instances_value" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          instance_refresh = {
            preferences = {
              standby_instances = "invalid-standby_instances"
            }
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_instance_refresh_standby_instances_value
  ] 
}

run "auto_scaling_instance_config_assert" {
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
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }

          instance_refresh = {
            preferences = {
              standby_instances = "Terminate"
            }
          }
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_auto_scaling_instance_refresh_standby_instances_value != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de instance_config de ASGs."
  }
}