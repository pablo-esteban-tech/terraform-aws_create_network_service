##################################################
# AUTO SCALING GROUP
##################################################

resource "aws_autoscaling_group" "auto_scaling_groups" {
  depends_on = [ 
    null_resource.pre_check_main_auto_scaling
  ]

  for_each = local.auto_scaling_groups_map

  name = each.key

  ##################################################
  # CAPACITY
  ##################################################

  max_size = each.value.capacity.max_size
  min_size = each.value.capacity.min_size

  desired_capacity = each.value.capacity.desired_units
  desired_capacity_type = each.value.capacity.desired_capacity_type

  wait_for_capacity_timeout = each.value.capacity.wait_for_capacity_timeout

  min_elb_capacity = each.value.capacity.elb_capacity.min_capacity_on_creation
  wait_for_elb_capacity = each.value.capacity.elb_capacity.wait_for_elb_capacity_on_update

  availability_zone_distribution {
    capacity_distribution_strategy = each.value.capacity.capacity_distribution_strategy
  }

  ##################################################
  # GENERAL SCALING
  ##################################################

  termination_policies = each.value.scaling.termination_policies

  protect_from_scale_in = each.value.scaling.enable_scale_in_protection

  default_cooldown = each.value.scaling.secs_between_scaling_actions

  # usamos un bloque dinamico, aunque esto solamente pueda tener una posicion, porque instance_maintenance_policy puede no ser declarado
  dynamic "instance_maintenance_policy" {
    for_each = each.value.scaling.instance_maintenance_policy

    content {
      min_healthy_percentage = instance_maintenance_policy.value.min_healthy_percentage
      max_healthy_percentage = instance_maintenance_policy.value.max_healthy_percentage
    }
  }

  ##################################################
  # SCALING POLICIES
  ##################################################

  # TODO hacerlo una vez acabe co las opciones de este recurso 

  ##################################################
  # PLACEMENT
  ##################################################

  vpc_zone_identifier = each.value.placement.subnet_ids

  ##################################################
  # INSTANCE CONFIG 
  ##################################################

  metrics_granularity = each.value.instance_config.improved_metrics_granularity

  max_instance_lifetime = each.value.instance_config.max_lifetime

  default_instance_warmup = each.value.instance_config.default_warmup

  ##################################################
  # INSTANCE CONFIG - LAUNCH TEMPLATE
  ##################################################

  dynamic "launch_template" {
    for_each = each.value.instance_config.launch_template_block_enabled

    content {
      id = aws_launch_template.launch_templates[each.value.instance_config.launch_template_name].id

      version = (
        # segun el valor proporcionado, se indica algo distinto en cuanto a la version de la LT asociada
        # con always_instance_refresh siempre tendra lugar un refresco de las instancias cada vez que se aplique el codigo terraform
        each.value.instance_config.launch_template.version_behavior == "always_instance_refresh" ?
          aws_launch_template.launch_templates[each.value.instance_config.launch_template_name].latest_version
        :
          # con latest_version, las siguientes instancias lanzadas tendran la ultima version de la LT asociada, pero las que hay actualmente no serán sustituidas, a menos que haya cambios
          each.value.instance_config.launch_template.version_behavior == "latest_version" ?
            "$Latest"
          :
            each.value.instance_config.launch_template.version_behavior == "default_version" ?
              "$Default"
            : 
              # con version:<id> se selecciona una version concreta
              split(
                ":",
                each.value.instance_config.launch_template.version_behavior
              )[1]
      )
    }
  }

  ##################################################
  # INSTANCE CONFIG - MIXED INSTANCE
  ##################################################

  dynamic "mixed_instances_policy" {
    for_each = each.value.instance_config.mixed_instances_policy_block_enabled

    content {
      launch_template {
        launch_template_specification {
          launch_template_id = aws_launch_template.launch_templates[each.value.instance_config.launch_template_name].id

          version = (
            # segun el valor proporcionado, se indica algo distinto en cuanto a la version de la LT asociada
            # con always_instance_refresh siempre tendra lugar un refresco de las instancias cada vez que se aplique el codigo terraform
            each.value.instance_config.launch_template.version_behavior == "always_instance_refresh" ?
              aws_launch_template.launch_templates[each.value.instance_config.launch_template_name].latest_version
            :
              # con latest_version, las siguientes instancias lanzadas tendran la ultima version de la LT asociada, pero las que hay actualmente no serán sustituidas, a menos que haya cambios
              each.value.instance_config.launch_template.version_behavior == "latest_version" ?
                "$Latest"
              :
                each.value.instance_config.launch_template.version_behavior == "default_version" ?
                  "$Default"
                : 
                  # con version:<id> se selecciona una version concreta
                  split(
                    ":",
                    each.value.instance_config.launch_template.version_behavior
                  )[1]
          )
        }

        dynamic "override" {
          for_each = mixed_instances_policy.value.override

          content {
            instance_type = override.value.type
            weighted_capacity = override.value.weighted_capacity

            dynamic "instance_requirements" {
              for_each = override.value.requirements

              content {
                ##################################################
                # CPU
                ##################################################

                vcpu_count {
                  min = instance_requirements.value.cpu.count.min
                  max = instance_requirements.value.cpu.count.max
                }

                cpu_manufacturers = instance_requirements.value.cpu.manufacturers

                ##################################################
                # MEMORY
                ##################################################

                memory_mib {
                  min = instance_requirements.value.memory.size_mib.min
                  max = instance_requirements.value.memory.size_mib.max
                }

                dynamic "memory_gib_per_vcpu" {
                  for_each = instance_requirements.value.memory.gib_per_cpu

                  content {
                    min = memory_gib_per_vcpu.value.min
                    max = memory_gib_per_vcpu.value.max
                  }
                }

                ##################################################
                # ACCELERATOR
                ##################################################

                dynamic "accelerator_count" {
                  for_each = instance_requirements.value.accelerator.count

                  content {
                    min = accelerator_count.value.min
                    max = accelerator_count.value.max
                  }
                }

                accelerator_manufacturers = instance_requirements.value.accelerator.manufacturers

                dynamic "accelerator_total_memory_mib" {
                  for_each = instance_requirements.value.accelerator.memory_mib

                  content {
                    min = accelerator_total_memory_mib.value.min
                    max = accelerator_total_memory_mib.value.max
                  }
                }

                accelerator_types = instance_requirements.value.accelerator.types

                ##################################################
                # INSTANCE
                ##################################################

                instance_generations = instance_requirements.value.instance_generations

                allowed_instance_types = instance_requirements.value.instance_types.allowed

                excluded_instance_types = instance_requirements.value.instance_types.excluded

                bare_metal = instance_requirements.value.bare_metal

                burstable_performance = instance_requirements.value.burstable_performance

                require_hibernate_support = instance_requirements.value.require_hibernate_support

                ##################################################
                # STORAGE
                ##################################################

                dynamic "baseline_ebs_bandwidth_mbps" {
                  for_each = instance_requirements.value.ebs_bandwidth_mbps

                  content {
                    min = baseline_ebs_bandwidth_mbps.value.min
                    max = baseline_ebs_bandwidth_mbps.value.max
                  }
                }

                local_storage = instance_requirements.value.local_storage.spec

                local_storage_types = instance_requirements.value.local_storage.types

                dynamic "total_local_storage_gb" {
                  for_each = instance_requirements.value.local_storage.total_size_gb

                  content {
                    min = total_local_storage_gb.value.min
                    max = total_local_storage_gb.value.max
                  }
                }

                ##################################################
                # NETWORK
                ##################################################

                dynamic "network_bandwidth_gbps" {
                  for_each = instance_requirements.value.network.bandwidth_gbps

                  content {
                    min = network_bandwidth_gbps.value.min
                    max = network_bandwidth_gbps.value.max
                  }
                }

                dynamic "network_interface_count" {
                  for_each = instance_requirements.value.network.interface_count

                  content {
                    min = network_interface_count.value.min
                    max = network_interface_count.value.max
                  }
                }

                ##################################################
                # PRICE
                ##################################################

                max_spot_price_as_percentage_of_optimal_on_demand_price = instance_requirements.value.spot_max_price.percentage_of_on_demand_optimal_price

                spot_max_price_percentage_over_lowest_price = instance_requirements.value.spot_max_price.percentage_over_spot_lowest_price

                on_demand_max_price_percentage_over_lowest_price = instance_requirements.value.on_demand_max_price.percentage_over_lowest_price
              }
            }
          }
        }

        ##########################

        # indicar un tipo de manera estatica y en otro override requirements
        # NO SE PUEDE, PRE CHECK

        # override {
        #   instance_type = "t3.micro"
        # }

        # override {
        #   instance_requirements {
        #     memory_mib {
        #       min = 1024
        #       max = 2048
        #     }

        #     vcpu_count {
        #       min = 1
        #       max = 2
        #     }
        #   }
        # }

        ##########################

        # indicar varios tipos de manera estatica 

        # override {
        #   instance_type = "t3.micro"
        # }

        # override {
        #   instance_type = "t3.nano"
        # }

        # override {
        #   instance_type = "t3.small"
        # }

        ##########################

        # indicar varios requirements distintos, parece que solo se queda con el primero que se declara, hacer que solo se declare uno

        # hacer pre check para que no se indique weighted_capacity al usar este tipo de cosa, porque es ignorado

        # override {
        #   instance_requirements {
        #     memory_mib {
        #       min = 1024
        #       max = 2048
        #     }

        #     vcpu_count {
        #       min = 1
        #       max = 2
        #     }
        #   }

        #   # weighted_capacity = 3
        # }
      }

      dynamic "instances_distribution" {
        for_each = mixed_instances_policy.value.distribution

        content {
          on_demand_base_capacity = instances_distribution.value.on_demand_base_capacity

          on_demand_percentage_above_base_capacity = instances_distribution.value.on_demand_added_capacity.percentage

          on_demand_allocation_strategy = instances_distribution.value.on_demand_added_capacity.allocation_strategy

          spot_allocation_strategy = instances_distribution.value.spot_added_capacity.allocation_strategy

          spot_max_price = instances_distribution.value.spot_added_capacity.max_price

          spot_instance_pools = instances_distribution.value.spot_added_capacity.instance_pools
        }
      }
    }
  }

  capacity_rebalance = each.value.instance_config.capacity_rebalance

  ##################################################
  # INSTANCE CONFIG - HEALTH CHECK
  ##################################################

  health_check_type = each.value.instance_config.health_check_config.type

  health_check_grace_period = each.value.instance_config.health_check_config.grace_period  

  ##################################################
  # INSTANCE CONFIG - INSTANCE REFRESH
  ##################################################

  dynamic "instance_refresh" {
    for_each = each.value.instance_config.instance_refresh

    content {
      strategy = instance_refresh.value.strategy

      triggers = instance_refresh.value.triggers 

      preferences {
        checkpoint_delay = instance_refresh.value.preferences.checkpoint_delay
        checkpoint_percentages = instance_refresh.value.preferences.checkpoint_percentages
        
        max_healthy_percentage = instance_refresh.value.preferences.max_healthy_percentage

        min_healthy_percentage = instance_refresh.value.preferences.min_healthy_percentage

        skip_matching = instance_refresh.value.preferences.skip_matching

        auto_rollback = instance_refresh.value.preferences.auto_rollback        

        scale_in_protected_instances = instance_refresh.value.preferences.scale_in_protected_instances

        standby_instances = instance_refresh.value.preferences.standby_instances

        dynamic "alarm_specification" {
          for_each = instance_refresh.value.preferences.cloudwatch_alarms

          content {
            alarms = alarm_specification.value
          }          
        }
      }
    }
  }

  ##################################################
  # INITIAL LIFECYCLE HOOK
  ##################################################

  dynamic "initial_lifecycle_hook" {
    for_each = each.value.initial_lifecycle_hook

    content {
      name = initial_lifecycle_hook.key

      lifecycle_transition = initial_lifecycle_hook.value.lifecycle_transition

      default_result = initial_lifecycle_hook.value.timeout_or_failure_result

      heartbeat_timeout = initial_lifecycle_hook.value.timeout_seconds

      notification_metadata = initial_lifecycle_hook.value.notification.metadata
      notification_target_arn = initial_lifecycle_hook.value.notification.target_arn
      role_arn = initial_lifecycle_hook.value.notification.role_arn
    }
  }

  ##################################################
  # MISC
  ##################################################

  force_delete = each.value.force_delete
  suspended_processes = each.value.suspended_processes
  enabled_metrics = each.value.enabled_metrics

  dynamic "tag" {
    for_each = each.value.tags 

    content {
      key = tag.key
      value = tag.value
      propagate_at_launch = true
    }
  }
}