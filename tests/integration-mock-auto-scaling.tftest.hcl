##################################################
# APPLY - LAUNCH TEMPLATE
##################################################

mock_provider "aws" {
  mock_resource "aws_launch_template" {
    defaults = {
      id = "lt-12345678"
    }
  }

  mock_resource "aws_autoscaling_policy" {
    defaults = {
      arn = "arn:v:automate:v:ec2:stop"
    }
  }
}

variables {
  launch_template_config = {
    lt_apache = {
      # AMI de Ubuntu 24.04
      ami = "ami-04771ec42429a9425"
      instance_type = "t3.micro"

      networking = {
        security_groups = {
          default_sg = {
            id = run.setup_vpc.default_security_group.id
          }
        }
      }

      key_pair_options = {
        new = {
          key_name = "ssh_key_1"
        }
      }

      user_data = <<-EOF
        #!/bin/bash
        apt update
        apt install apache2 -y
      EOF
    }
  }

  launch_template_new_ssh_key_config = {
    ssh_key_1 = {
      public_key = "mock-public_key"
    }
  }
}

# run para establecer el entorno, crear una VPC, subredes, grupo de seguridad por defecto
run "setup_vpc" {
  module {
    # TODO hacer que se obtenga el modulo de un repo de git, con esta sintaxis:
    # "git::https://<url_al_repo>"
    source = "../aws_create_vpc"
  }

  variables {
    vpc_config = {
      name = {
        fixed = "vpc_test_aws_create_network_service_test_apply_launch_template"
      }
      address_range = "10.195.0.0"
      subnet_mask = 16
      dns_config = {
        enable_dns_hostnames = true
        domain_name = "test-domain.com"
      }
    }

    region = {
      region = "eu-south-2"
    }
    availability_zones = {
      names = [
        "eu-south-2a",
        "eu-south-2b",
        "eu-south-2c"
      ]
    }

    public_subnet_config = {
      name = {
        schema = [
          "static:subn_test_aws_create_network_service_test_apply_launch_template",
          "reserved:profile_name",
          "reserved:cidr_block",
          "reserved:index"
        ]
      }
      cidr_config = {
        subnet_mask = 24
      }
      placement = {
        count_per_az = 1
      }
    }

    isolated_private_subnet_config = {
      name = {
        schema = [
          "static:subn_test_aws_create_network_service_test_apply_launch_template",
          "reserved:profile_name",
          "reserved:cidr_block",
          "reserved:index"
        ]
      }
      cidr_config = {
        subnet_mask = 24
      }
      placement = {
        count_per_az = 1
      }
    }

    default_security_group_config = {
      ingress = [
        {
          description = "allow_port_443_from_any"
          ip_protocol = "tcp"
          ports = {
            port = 443
          }
          origin = {
            cidr_ipv4 = "0.0.0.0/0"
          }
        }
      ]
      egress = [
        {
          description = "allow_any_to_any"
          ip_protocol = "-1"
          destination = {
            cidr_ipv4 = "0.0.0.0/0"
          }
        }
      ]
    }

    s3_gateway_endpoint_config = {
      enable = false
    }
  }
}

run "integration_auto_scaling_basic" {
  variables {
    auto_scaling_config = {
      asg_apache = {
        capacity = {
          min_size = 1
          max_size = 1
          desired_units = 1
        }

        placement = {
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        instance_config = {
          launch_template = {
            name = "lt_apache"
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        local.output_auto_scaling_groups_map["asg_apache"].name == "asg_apache"
      ) && (
        length(
          keys(local.output_auto_scaling_groups_map["asg_apache"].scaling_policies_predictive)
        ) == 0
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración con mock providers."
  }
}

run "integration_auto_scaling_policies_simple" {
  variables {
    auto_scaling_config = {
      asg_apache = {
        capacity = {
          min_size = 1
          max_size = 4
        }

        # politicas de autoescalado simple en base al consumo de CPU, una para incrementar y otra para decrementar la cantidad deseada de instancias
        policies = {
          auto_scaling_policies = {
            pol_simple_cpu_up = {
              simple_scaling = {
                adjustment = {
                  value = 1
                }
                cloudwatch_alarm = {
                  comparison_operator = "GreaterThanOrEqualToThreshold"
                  threshold = 75
                  custom_metrics = [
                    {
                      id = "m1"
                      metric_stat = {
                        stat = "Average"
                        namespace = "AWS/EC2"
                        metric_name = "CPUUtilization"
                        dimensions = {
                          name = "AutoScalingGroupName"
                          value = "asg_apache"
                        }
                      }
                    }
                  ]
                }
              }
            }

            pol_simple_cpu_down = {
              simple_scaling = {
                adjustment = {
                  value = -1
                }
                cloudwatch_alarm = {
                  comparison_operator = "LessThanThreshold"
                  threshold = 75
                  custom_metrics = [
                    {
                      id = "m1"
                      metric_stat = {
                        stat = "Average"
                        namespace = "AWS/EC2"
                        metric_name = "CPUUtilization"
                        dimensions = {
                          name = "AutoScalingGroupName"
                          value = "asg_apache"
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
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        instance_config = {
          launch_template = {
            name = "lt_apache"
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        length(
          keys(local.output_auto_scaling_groups_map["asg_apache"].scaling_policies)
        ) == 2
      ) && (
        local.output_auto_scaling_groups_map["asg_apache"].scaling_policies["pol_simple_cpu_up"].cloudwatch_alarm.comparison_operator == "GreaterThanOrEqualToThreshold"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración con mock providers."
  }
}

run "integration_auto_scaling_policies_step" {
  variables {
    auto_scaling_config = {
      asg_apache = {
        capacity = {
          min_size = 1
          max_size = 4
        }

        # politicas de autoescalado step en base al consumo de CPU, una para incrementar y otra para decrementar la cantidad deseada de instancias
        policies = {
          auto_scaling_policies = {
            pol_step_cpu_up = {
              instance_warmup = 30

              step_scaling = {
                adjustment = {
                  steps = [
                    {
                      value = 2
                      lower_bound = 10
                    },
                    {
                      value = 1
                      upper_bound = 10
                      lower_bound = 0
                    }
                  ]
                }
                cloudwatch_alarm = {
                  comparison_operator = "GreaterThanOrEqualToThreshold"
                  threshold = 10
                  custom_metrics = [
                    {
                      id = "m1"
                      metric_stat = {
                        stat = "Average"
                        namespace = "AWS/EC2"
                        metric_name = "CPUUtilization"
                        dimensions = {
                          name = "AutoScalingGroupName"
                          value = "asg_apache"
                        }
                      }
                    }
                  ]
                }
              }
            }

            pol_step_cpu_down = {
              instance_warmup = 30

              step_scaling = {
                adjustment = {
                  steps = [
                    {
                      value = -2
                      upper_bound = -10
                    },
                    {
                      value = -1
                      lower_bound = -10
                      upper_bound = 0
                    }
                  ]
                }
                cloudwatch_alarm = {
                  comparison_operator = "GreaterThanOrEqualToThreshold"
                  threshold = 10
                  custom_metrics = [
                    {
                      id = "m1"
                      metric_stat = {
                        stat = "Average"
                        namespace = "AWS/EC2"
                        metric_name = "CPUUtilization"
                        dimensions = {
                          name = "AutoScalingGroupName"
                          value = "asg_apache"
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
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        instance_config = {
          launch_template = {
            name = "lt_apache"
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        length(
          keys(local.output_auto_scaling_groups_map["asg_apache"].scaling_policies)
        ) == 2
      ) && (
        local.output_auto_scaling_groups_map["asg_apache"].scaling_policies["pol_step_cpu_up"].cloudwatch_alarm.comparison_operator == "GreaterThanOrEqualToThreshold"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración con mock providers."
  }
}

run "integration_auto_scaling_policies_target_tracking" {
  variables {
    auto_scaling_config = {
      asg_apache = {
        capacity = {
          min_size = 1
          max_size = 4
        }

        # politicas de autoescalado simple en base al consumo de CPU, una para incrementar y otra para decrementar la cantidad deseada de instancias
        policies = {
          auto_scaling_policies = {
            pol_track_cpu = {
              instance_warmup = 30

              target_tracking_scaling = {
                target_value = 75

                custom_metrics = [
                  {
                    id = "m1"
                    metric_stat = {
                      stat = "Average"
                      period = 10
                      namespace = "AWS/EC2"
                      metric_name = "CPUUtilization"
                      dimensions = {
                        name = "AutoScalingGroupName"
                        value = "asg_apache"
                      }
                    }
                  }
                ]
              }
            }
          }
        }

        placement = {
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        instance_config = {
          launch_template = {
            name = "lt_apache"
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        length(
          keys(local.output_auto_scaling_groups_map["asg_apache"].scaling_policies)
        ) == 1
      ) && (
        tolist(local.output_auto_scaling_policies_target_tracking_scaling_per_asg["asg_apache"]["pol_track_cpu"].target_tracking_configuration[0].customized_metric_specification[0].metrics)[0].id == "m1"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración con mock providers."
  }
}

run "integration_auto_scaling_mixed_instances_types" {
  variables {
    auto_scaling_config = {
      asg_apache = {
        capacity = {
          min_size = 1
          max_size = 4
        }

        placement = {
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        instance_config = {
          launch_template = {
            name = "lt_apache"
          }

          mixed_instances = {
            specification = {
              types = [
                {
                  type = "t3.small"
                  weighted_capacity = 2
                },
                {
                  type = "t3.medium"
                  weighted_capacity = 3
                }
              ]
            }

            distribution = {
              on_demand_added_capacity = {
                percentage = 70
              }
            }
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        length(
          [
            for i in local.output_auto_scaling_groups_map["asg_apache"].mixed_instances_policy[0].launch_template[0].override :
            i.instance_type
          ]
        ) == 2
      ) && (
        local.output_auto_scaling_groups_map["asg_apache"].mixed_instances_policy[0].instances_distribution[0].on_demand_percentage_above_base_capacity == 70
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración con mock providers."
  }
}

run "integration_auto_scaling_mixed_instances_requirements" {
  variables {
    auto_scaling_config = {
      asg_apache = {
        capacity = {
          min_size = 1
          max_size = 4
        }

        placement = {
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        instance_config = {
          launch_template = {
            name = "lt_apache"
          }

          mixed_instances = {
            specification = {
              requirements = {
                cpu = {
                  count = {
                    min = 1
                    max = 4
                  }
                }

                memory = {
                  size_mib = {
                    min = 1024
                    max = 4096
                  }
                }

                accelerator = {
                  count = {
                    min = 1
                  }
                }
              }
            }

            distribution = {
              on_demand_added_capacity = {
                percentage = 70
              }

              spot_added_capacity = {
                allocation_strategy = "lowest-price"
                capacity_rebalance = false
              }
            }
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        local.output_auto_scaling_groups_map["asg_apache"].mixed_instances_policy[0].launch_template[0].override[0].instance_requirements[0].memory_mib[0].max == 4096
      ) && (
        local.output_auto_scaling_groups_map["asg_apache"].mixed_instances_policy[0].launch_template[0].override[0].instance_requirements[0].accelerator_count[0].min == 1
      ) && (
        local.output_auto_scaling_groups_map["asg_apache"].mixed_instances_policy[0].instances_distribution[0].spot_allocation_strategy == "lowest-price"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración con mock providers."
  }
}

run "integration_auto_scaling_lifecycle_hooks" {
  variables {
    auto_scaling_config = {
      asg_apache = {
        capacity = {
          min_size = 1
          max_size = 4
        }

        placement = {
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        instance_config = {
          launch_template = {
            name = "lt_apache"
          }
        }

        lifecycle_hook_config = {
          lch_initial_launch = {
            initial_hook = true 

            lifecycle_transition = "autoscaling:EC2_INSTANCE_LAUNCHING"
          }

          lch_common_terminate = {
            lifecycle_transition = "autoscaling:EC2_INSTANCE_TERMINATING"
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        tolist(local.output_auto_scaling_groups_map["asg_apache"].initial_lifecycle_hook)[0].name == "lch_initial_launch"
      ) && (
        local.output_auto_scaling_groups_map["asg_apache"].common_lifecycle_hooks["lch_common_terminate"].lifecycle_transition == "autoscaling:EC2_INSTANCE_TERMINATING"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración con mock providers."
  }
}

run "integration_auto_scaling_schedules" {
  variables {
    auto_scaling_config = {
      asg_apache = {
        capacity = {
          min_size = 1
          max_size = 4
        }

        placement = {
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        instance_config = {
          launch_template = {
            name = "lt_apache"
          }
        }

        schedule = {
          # un schedule sin recurrencia, simplemente fecha de inicio y de fin
          sched-non-recurrent = {
            capacity = {
              min_size = 1
              max_size = 2
              desired_size = 1
            }

            time = {
              start_time_utc = "2100-01-01T00:00:00Z"
              end_time_utc = "2100-01-01T00:01:00Z"
            }
          }

          # un schedule solamente con recurrencia
          sched-recurrent = {
            capacity = {
              min_size = 1
              max_size = 2
              desired_size = 2
            }

            time = {
              recurrence_cron_expr = "*/2 * * * *"
            }
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        length(
          keys(local.output_auto_scaling_groups_map["asg_apache"].schedules)
        ) == 2
      ) && (
        local.output_auto_scaling_groups_map["asg_apache"].schedules["sched-non-recurrent"].start_time == "2100-01-01T00:00:00Z"
      ) && (
        local.output_auto_scaling_groups_map["asg_apache"].schedules["sched-recurrent"].recurrence == "*/2 * * * *"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración con mock providers."
  }
}