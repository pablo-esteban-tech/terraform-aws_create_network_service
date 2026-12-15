locals { 
  ##################################################
  # LAUNCH TEMPLATE - TIME
  ##################################################

  # un map donde aparecen todos los launch templates, y muchas de sus propiedades, pero convertidad en strings y valores escalares para poder ser procesados correctamente por el recurso time_static.auto_scaling_modification
  auto_scaling_for_time_trigger_map = {
    for key, value in local.__auto_scaling_groups_map :
    key => {
      ##################################################
      # CAPACITY
      ##################################################

      max_size = value.tags.max_size
      min_size = value.tags.min_size
      desired_units = value.tags.desired_units

      secs_between_scaling_actions = value.scaling.secs_between_scaling_actions

      capacity_distribution_strategy = value.tags.capacity_distribution_strategy
      
      elb_min_capacity_on_creation = value.tags.elb_min_capacity_on_creation

      wait_for_elb_capacity_on_update = value.capacity.elb_capacity.wait_for_elb_capacity_on_update

      instance_maintenance_policy_max_healthy_percentage = value.tags.instance_maintenance_policy_max_healthy_percentage

      instance_maintenance_policy_min_healthy_percentage = value.tags.instance_maintenance_policy_min_healthy_percentage

      ##################################################
      # SCALING
      ##################################################

      instance_refresh_enabled = value.tags.instance_refresh_enabled

      termination_policies = join(
        ",",
        value.scaling.termination_policies
      )

      ##################################################
      # POLICIES
      ##################################################

      auto_scaling_policies_names = value.tags.auto_scaling_policies_names

      auto_scaling_policies_simple_scaling_names = join(
        ",",
        keys(
          local.__auto_scaling_policies_simple_scaling_per_asg[key]
        )
      )
      auto_scaling_policies_step_scaling_names = join(
        ",",
        keys(
          local.__auto_scaling_policies_step_scaling_per_asg[key]
        )
      )

      auto_scaling_policies_target_tracking_scaling_names = join(
        ",",
        keys(
          local.__auto_scaling_policies_target_tracking_scaling_per_asg[key]
        )
      )

      auto_scaling_policies_target_tracking_scaling_predefined_metrics_names = join(
        ",",
        keys(
          local.__auto_scaling_policies_target_tracking_scaling_predefined_metrics_per_asg[key]
        )
      )

      auto_scaling_policies_target_tracking_scaling_custom_metrics_names = join(
        ",",
        keys(
          local.__auto_scaling_policies_target_tracking_scaling_custom_metrics_per_asg[key]
        )
      )

      predictive_policies_names = value.tags.predictive_policies_names

      ##################################################
      # PLACEMENT
      ##################################################

      subnet_ids = value.tags.subnet_ids
      subnets_names = value.tags.subnets_names

      ##################################################
      # INSTANCE CONFIG
      ##################################################

      launch_template_name = value.tags.launch_template_name

      launch_template_version_behavior = value.instance_config.launch_template.version_behavior

      default_warmup = value.instance_config.default_warmup

      max_lifetime = value.instance_config.max_lifetime

      improved_metrics_granularity = value.instance_config.improved_metrics_granularity

      health_check_type = value.tags.health_check_type

      health_check_grace_period = value.instance_config.health_check_config.grace_period

      instance_refresh_enabled = (
        length(value.instance_config.instance_refresh) > 0 ?
          value.instance_config.instance_refresh[0].enabled
        : null
      )

      instance_refresh_triggers = (
        length(value.instance_config.instance_refresh) > 0 ?
          join(
            ",",
            value.instance_config.instance_refresh[0].triggers
          )
        : null
      )
      
      checkpoint_delay = (
        length(value.instance_config.instance_refresh) > 0 ?
          value.instance_config.instance_refresh[0].preferences.checkpoint_delay
        : null
      )

      checkpoint_percentages = (
        length(value.instance_config.instance_refresh) > 0 ?
          join(
            ",",
            value.instance_config.instance_refresh[0].preferences.checkpoint_percentages
          )
        : null
      )

      instance_refresh_max_healthy_percentage = (
        length(value.instance_config.instance_refresh) > 0 ?
          value.instance_config.instance_refresh[0].preferences.max_healthy_percentage
        : null
      )
      
      instance_refresh_min_healthy_percentage = (
        length(value.instance_config.instance_refresh) > 0 ?
          value.instance_config.instance_refresh[0].preferences.min_healthy_percentage
        : null
      )

      instance_refresh_skip_matching = (
        length(value.instance_config.instance_refresh) > 0 ?
          value.instance_config.instance_refresh[0].preferences.skip_matching
        : null
      )

      instance_refresh_auto_rollback = (
        length(value.instance_config.instance_refresh) > 0 ?
          value.instance_config.instance_refresh[0].preferences.auto_rollback
        : null
      )

      instance_refresh_scale_in_protected_instances = (
        length(value.instance_config.instance_refresh) > 0 ?
          value.instance_config.instance_refresh[0].preferences.scale_in_protected_instances
        : null
      )

      instance_refresh_standby_instances = (
        length(value.instance_config.instance_refresh) > 0 ?
          value.instance_config.instance_refresh[0].preferences.standby_instances
        : null
      )

      instance_refresh_cloudwatch_alarms = value.tags.instance_refresh_cloudwatch_alarms

      mixed_instance_policy_instance_spec_types = (
        (
          (
            value.instance_config.mixed_instances != null
          ) && (
            value.instance_config.mixed_instances.specification != null
          ) && (
            value.instance_config.mixed_instances.specification.types != null
          )
        ) ?
          join(
            ",",
            [
              for i in value.instance_config.mixed_instances.specification.types :
              i.type
            ]
          )
        :
          null
      )

      mixed_instance_policy_instance_spec_weights = (
        (
          (
            value.instance_config.mixed_instances != null
          ) && (
            value.instance_config.mixed_instances.specification != null
          ) && (
            value.instance_config.mixed_instances.specification.types != null
          )
        ) ?
          join(
            ",",
            compact([
              for i in value.instance_config.mixed_instances.specification.types :
              i.weighted_capacity
            ])
          )
        :
          null
      )

      mixed_instance_policy_instance_spec_requirements_keys_not_null = (
        (
          (
            value.instance_config.mixed_instances != null
          ) && (
            value.instance_config.mixed_instances.specification != null
          ) && (
            value.instance_config.mixed_instances.specification.requirements != null
          )
        ) ?
          join(
            ",",
            compact([
              for i in keys(value.instance_config.mixed_instances.specification.requirements) :
              (
                # comprobar si es un valor escalar o un objeto
                can(keys(
                  value.instance_config.mixed_instances.specification.requirements[i]
                )) ?
                  # si es un objeto, se explora el objeto en busca de valores
                  join(
                    ",",
                    compact([
                      for j in keys(
                        value.instance_config.mixed_instances.specification.requirements[i]
                      ) :
                      (
                        can(keys(
                          value.instance_config.mixed_instances.specification.requirements[i][j]
                        )) ?
                          join(
                            ",",
                            compact([
                              for k in keys(
                                value.instance_config.mixed_instances.specification.requirements[i][j]
                              ) :
                              (
                                can(tostring(
                                  value.instance_config.mixed_instances.specification.requirements[i][j][k]
                                )) ?
                                  k
                                :
                                  null
                              )
                              if (
                                value.instance_config.mixed_instances.specification.requirements[i][j][k] != null
                              )
                            ])
                          )
                        :
                          j
                      )
                      if (
                        value.instance_config.mixed_instances.specification.requirements[i][j] != null
                      )
                    ])
                  )
                :
                  # si es escalar, y no es null, se devuelve la clave
                  i
              )
              if (
                value.instance_config.mixed_instances.specification.requirements[i] != null
              )
            ])
          )
        :
          null
      )

      ##################################################
      # LIFECYCLE HOOKS
      ##################################################

      all_lifecycle_hook_names = value.tags.all_lifecycle_hook_names
      common_lifecycle_hook_names = value.tags.common_lifecycle_hook_names
      initial_lifecycle_hook_name = value.tags.initial_lifecycle_hook_name

      ##################################################
      # NOTIFICATIONS
      ##################################################

      notifications_events = value.tags.notifications_events
      notifications_topic_arn = value.tags.notifications_topic_arn

      ##################################################
      # SCHEDULES
      ##################################################

      schedules_names = value.tags.schedules_names

      ##################################################
      # MISC
      ##################################################

      tags_names = join(
        ",",
        keys(value.tags)
      )

      tags_values = join(
        ",",
        compact([
          for key_tag, value_tag in value.tags :
          value_tag
        ])
      )
    }
  }
}