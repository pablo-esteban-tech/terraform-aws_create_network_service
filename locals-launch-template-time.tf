locals { 
  ##################################################
  # LAUNCH TEMPLATE - TIME
  ##################################################

  # un map donde aparecen todos los launch templates, y muchas de sus propiedades, pero convertidad en strings y valores escalares para poder ser procesados correctamente por el recurso time_static.launch_template_modification
  launch_template_for_time_trigger_map = {
    for key, value in local.__launch_templates_map :
    key => {
      ##################################################
      # GENERAL
      ##################################################
      ami = value.tags.ami
      instance_type = value.tags.instance_type
      iam_instance_profile_arn = value.tags.iam_instance_profile_arn
      iam_instance_profile_name = value.tags.iam_instance_profile_name

      ##################################################
      # NETWORKING
      ##################################################

      security_group_names = value.tags.security_group_names

      ##################################################
      # SSH KEY
      ##################################################

      ssh_key_is_new = value.tags.ssh_key_is_new
      ssh_key_name = value.key_name

      ##################################################
      # STORAGE
      ##################################################

      ebs_optimized = value.tags.ebs_optimized
      additional_ebs_volumes_names = join(
        ",",
        [
          for i in value.additional_ebs_volumes :
          i.device_name
        ]
      )

      additional_ebs_volumes_amount = length(value.additional_ebs_volumes)

      ##################################################
      # CPU OPTIONS
      ##################################################

      cpu_core_count = value.tags.cpu_core_count
      cpu_threads_per_core = value.tags.cpu_threads_per_core

      ##################################################
      # STATE OPTIONS
      ##################################################

      automatic_recovery = value.tags.automatic_recovery      
      detailed_monitoring = value.tags.detailed_monitoring
      shutdown_behavior = value.tags.shutdown_behavior      
      stop_protection = value.tags.stop_protection
      support_hibernation = value.tags.support_hibernation
      termination_protection = value.tags.termination_protection

      ##################################################
      # MARKET OPTIONS
      ##################################################
      
      market_type = value.tags.market_type
      spot_max_price = (
        value.market_options.spot_options != null ?
          value.market_options.spot_options.max_price
        :
          null
      )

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