locals {
  ##################################################
  # AUTO SCALING - CAPACITY
  ##################################################

  auto_scaling_capacity_distribution_strategy_allowed_values = [
    "balanced-only",
    "balanced-best-effort"
  ]
  
  auto_scaling_termination_policies_allowed_values = [
    "OldestInstance", 
    "NewestInstance", 
    "OldestLaunchConfiguration", 
    "ClosestToNextInstanceHour", 
    "OldestLaunchTemplate", 
    "AllocationStrategy", 
    "Default"
  ]

  ##################################################
  # AUTO SCALING - SCALING - POLICIES
  ##################################################

  auto_scaling_policies_types = [
    "simple_scaling",
    "step_scaling",
    "target_tracking_scaling"
  ]

  auto_scaling_policies_simple_scaling_type_allowed_values = [
    "ChangeInCapacity", 
    "ExactCapacity", 
    "PercentChangeInCapacity"
  ]

  auto_scaling_policies_simple_step_scaling_alarm_operator_allowed_values = [
    "GreaterThanOrEqualToThreshold", 
    "GreaterThanThreshold", 
    "LessThanThreshold", 
    "LessThanOrEqualToThreshold", 
    "LessThanLowerOrGreaterThanUpperThreshold", 
    "LessThanLowerThreshold", 
    "GreaterThanUpperThreshold"
  ]

  auto_scaling_policies_step_scaling_type_allowed_values = [
    "ChangeInCapacity", 
    "ExactCapacity", 
    "PercentChangeInCapacity"
  ]

  # este es el paso previo para ordenar los rangos cubiertos por los steps de las politicas de autoescalado de tipo step_scaling, es un map donde las claves son los nombres de cada politica de outoescalado de tipo step_scaling, y apuntan a arrays donde aparecen los valores de los upper_bound declarados, o en caso de que sea null, la letra "z", representando +infinito
  auto_scaling_policies_step_scaling_steps_upper_bounds_sorted_per_policy = {
    for key, value in local.__auto_scaling_policies_step_scaling_map : 
    key => sort([
      for i in value.step_scaling.adjustment.steps : 
      tostring(coalesce(i.upper_bound, "z"))
    ])
  }

  # map donde las claves spn los nombres de las politicas de autoescalado de tipo step_scaling, y apuntan a un array donde aparecen los steps de la politica, ordenados en base al upper_bound
  # este valor es usado por pre checks para comprobar si el rango es cubierto completamente de principio a fin, y sin que un step pise a otro
  auto_scaling_policies_step_scaling_steps_sorted_per_policy = {
    for key, value in local.__auto_scaling_policies_step_scaling_map : 
    key => [
      for i in range(length(value.step_scaling.adjustment.steps)) : 
      [
        for j in value.step_scaling.adjustment.steps :
        j
        if (
          j.upper_bound == (
            local.auto_scaling_policies_step_scaling_steps_upper_bounds_sorted_per_policy[key][i] == "z" ?
              null 
            :
              tonumber(local.auto_scaling_policies_step_scaling_steps_upper_bounds_sorted_per_policy[key][i])
          )
        )
      ][0]
    ]
  }

  auto_scaling_policies_custom_metrics_stat_allowed_values = [
    "Sum",
    "Average", 
    "Maximum", 
    "Minimum",
    "SampleCount"
  ]

  auto_scaling_policies_custom_metrics_period_allowed_values = [
    10,
    30,
    60
  ]

  auto_scaling_policies_target_tracking_scaling_predefined_type_allowed_values = [
    "ASGAverageCPUUtilization", 
    "ASGAverageNetworkOut", 
    "ASGAverageNetworkIn", 
    "ALBRequestCountPerTarget"
  ]

  auto_scaling_policies_target_tracking_scaling_predefined_resource_label_required_type = [
    "ALBRequestCountPerTarget"
  ]

  auto_scaling_policies_predictive_scaling_forecast_reaching_max_capacity_behavior_allowed_values = [
    "HonorMaxCapacity", 
    "IncreaseMaxCapacity"
  ]

  auto_scaling_policies_predictive_scaling_custom_data_queries_metrics_stat_allowed_values = [
    "Sum",
    "Average", 
    "Maximum", 
    "Minimum"
  ]

  auto_scaling_policies_predictive_scaling_load_predefined_metric_type_allowed_values = [
    "ASGTotalCPUUtilization", 
    "ASGTotalNetworkIn", 
    "ASGTotalNetworkOut", 
    "ALBTargetGroupRequestCount"
  ]

  auto_scaling_policies_predictive_scaling_scaling_predefined_metric_type_allowed_values = [
    "ASGAverageCPUUtilization", 
    "ASGAverageNetworkIn", 
    "ASGAverageNetworkOut", 
    "ALBRequestCountPerTarget"
  ]

  auto_scaling_policies_predictive_scaling_pair_spec_metric_type_allowed_values = [
    "ASGCPUUtilization", 
    "ASGNetworkIn", 
    "ASGNetworkOut", 
    "ALBRequestCount"
  ]



  ##################################################
  # AUTO SCALING - INSTANCE CONFIG
  ##################################################

  auto_scaling_instance_config_health_check_type_allowed_values = [
    "EC2",
    "ELB"
  ]

  auto_scaling_instance_config_refresh_scale_in_protected_instances_allowed_values = [
    "Refresh", 
    "Ignore", 
    "Wait"
  ]

  auto_scaling_instance_config_refresh_standby_instances_allowed_values = [
    "Terminate", 
    "Ignore", 
    "Wait"
  ]

  auto_scaling_instance_config_launch_template_version_behavior_regex = "(^always_instance_refresh$)|(^latest_version$)|(^default_version$)|(^version:[0-9]+$)"

  auto_scaling_instance_config_mixed_instance_spec_allowed_values = [
    "types",
    "requirements"
  ]

  auto_scaling_instance_config_mixed_instance_spec_requirements_cpu_manufacturers_allowed_values = [
    "amazon-web-services",
    "amd",
    "intel"
  ]

  auto_scaling_instance_config_mixed_instance_spec_requirements_accelerator_manufacturers_allowed_values = [
    "amazon-web-services",
    "amd",
    "nvidia",
    "xilinx"
  ]

  auto_scaling_instance_config_mixed_instance_spec_requirements_accelerator_types_allowed_values = [
    "fpga",
    "gpu",
    "inference"
  ]

  auto_scaling_instance_config_mixed_instance_spec_requirements_bare_metal_allowed_values = [
    "excluded",
    "included",
    "required"
  ]

  auto_scaling_instance_config_mixed_instance_spec_requirements_burstable_performance_allowed_values = [
    "excluded",
    "included",
    "required"
  ]

  auto_scaling_instance_config_mixed_instance_spec_requirements_instance_generations_allowed_values = [
    "current",
    "previous"
  ]

  auto_scaling_instance_config_mixed_instance_spec_requirements_instance_types_conflicting_properties = [
    "allowed",
    "excluded"
  ]

  auto_scaling_instance_config_mixed_instance_spec_requirements_local_storage_spec_allowed_values = [
    "excluded",
    "included",
    "required"
  ]

  auto_scaling_instance_config_mixed_instance_spec_requirements_local_storage_types_allowed_values = [
    "hdd",
    "ssd"
  ]

  auto_scaling_instance_config_mixed_instance_spec_requirements_spot_max_price_conflicting_properties = [
    "percentage_of_on_demand_optimal_price",
    "percentage_over_spot_lowest_price"
  ]

  auto_scaling_instance_config_mixed_instance_distribution_on_demand_added_capacity_allocation_strategy_allowed_values = [
    "lowest-price",
    "prioritized"
  ]

  auto_scaling_instance_config_mixed_instance_distribution_spot_added_capacity_allocation_strategy_allowed_values = [
    "lowest-price",
    "capacity-optimized",
    "price-capacity-optimized"
  ]

  ##################################################
  # AUTO SCALING - LIFECYCLE HOOKS
  ##################################################

  auto_scaling_lifecycle_hook_timeout_or_failure_result_allowed_values = [
    "CONTINUE", 
    "ABANDON"
  ]

  auto_scaling_lifecycle_hook_lifecycle_transition_allowed_values = [
    "autoscaling:EC2_INSTANCE_LAUNCHING",
    "autoscaling:EC2_INSTANCE_TERMINATING"
  ]

  ##################################################
  # AUTO SCALING - NOTIFICATIONS
  ##################################################
  
  auto_scaling_notifications_events_allowed_values = [
    "autoscaling:EC2_INSTANCE_LAUNCH", 
    "autoscaling:EC2_INSTANCE_LAUNCH_ERROR", 
    "autoscaling:EC2_INSTANCE_TERMINATE", 
    "autoscaling:EC2_INSTANCE_TERMINATE_ERROR", 
    "autoscaling:TEST_NOTIFICATION"
  ]

  ##################################################
  # AUTO SCALING - SCHEDULE
  ##################################################

  auto_scaling_schedule_time_utc_regex = "^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-2][0-9]:[0-5][0-9]:[0-5][0-9]Z$"

  auto_scaling_schedule_recurrence_cron_expr_regex = "^(0|[1-5]?\\d|\\*|(\\*\\/[1-5]?\\d))(,(0|[1-5]?\\d|\\*|(\\*\\/[1-5]?\\d)))* (0|1?\\d|2[0-3]|\\*|(\\*\\/([1-9]|1?\\d|2[0-3])))(,(0|1?\\d|2[0-3]|\\*|(\\*\\/([1-9]|1?\\d|2[0-3]))))* (\\*|[0-2]?\\d|3)(,(\\*|[0-2]?\\d|3))* (\\*|0?[1-9]|1[0-2])(,(\\*|0?[1-9]|1[0-2]))* (\\*|[0-6])(,(\\*|[0-6]))*$"   

  ##################################################
  # AUTO SCALING - MISC
  ##################################################

  auto_scaling_suspended_processes_allowed_values = [
    "Launch", 
    "Terminate", 
    "HealthCheck", 
    "ReplaceUnhealthy", 
    "AZRebalance", 
    "AlarmNotification", 
    "ScheduledActions", 
    "AddToLoadBalancer", 
    "InstanceRefresh"
  ]
}