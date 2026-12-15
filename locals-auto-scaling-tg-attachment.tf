locals {
  ##################################################
  # AUTO SCALING GROUP - TG ATTACHMENT
  ##################################################

  # un map donde aparecen los nombres de los TGs como claves, y apuntan a un array donde aparecen los nombres de los ASGs que tengan enlazados
  __auto_scaling_groups_tg_attachment_per_tg = {
    for key, value in var.target_group_config :
    key => value.target_config.attachment.autoscaling_groups
  } 

  # un map donde aparecen los nombres de los ASGs como claves, y apuntan a un array donde aparecen los nombres de los TGs que estén enlazados a ellos
  __auto_scaling_groups_tg_attachment_per_asg = {
    for key, value in var.auto_scaling_config :
    key => [
      for key_tg, value_tg in var.target_group_config :
      key_tg 
      if (
        contains(
          (
            value_tg.target_config.attachment.autoscaling_groups != null ?
              [
                for i in value_tg.target_config.attachment.autoscaling_groups :
                true 
                if (
                  i == key
                )
              ]
            :
              []
          ),
          true
        )
      )
    ]
  }
  
}