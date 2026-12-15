locals {
  ##################################################
  # TARGET GROUP - NLB - OUTPUT
  ##################################################

  # map donde solamente aparecen los target groups asociados a un NLB
  output_target_groups_linked_to_nlb_map = {
    for key, value in merge(local.target_groups_linked_to_nlb_map) :
    key => merge(
      (
        # esta comprobacion es por si el validate_only está habilitado
        contains(
          keys(aws_lb_target_group.target_groups),
          key
        ) ?
          aws_lb_target_group.target_groups[key]
        :
          null
      ),
      {
        # se obtienen las propiedades de los ASGs vinculados a este TG, y el objeto de la vinculacion
        auto_scaling_groups_attached = {
          for i in value.target_config.attachment.autoscaling_groups :
          "${i.auto_scaling_group_name}" => merge(
            # propiedades del ASG al completo, con sus complementos
            local.output_auto_scaling_groups_map[i.auto_scaling_group_name],
            {
              # el objeto de la asociacion del ASG al TG
              attachment = (
                # esta comprobacion es necesaria, por si el validate_only estuviera activado
                contains(
                  keys(local.output_target_groups_asg_attachment_per_tg),
                  key
                ) ?
                  local.output_target_groups_asg_attachment_per_tg[key]
                :
                  null
              )
            }
          )
          if (
            # esta comprobacion es por si el validate_only está habilitado
            contains(
              keys(local.output_auto_scaling_groups_map),
              i.auto_scaling_group_name
            )
          )
        }

        instance_attachment = (
          # esta comprobacion es por si el validate_only está activado
          contains(
            keys(local.output_target_groups_instance_attachment_per_tg),
            key
          ) ?
            local.output_target_groups_instance_attachment_per_tg[key]
          :
            {}
        )
      }
    )
  }

  # map donde las claves son los nombres de los NLBs,  y apuntan a maps con los nombres de los TGs que tengan vinculados
  output_target_groups_linked_to_nlb_per_lb = {
    for key, value in local.__target_groups_linked_to_nlb_per_lb_map :
    key => {
      for i in value :
      i => local.output_target_groups_linked_to_nlb_map[i]
      if (
        contains(
          keys(local.output_target_groups_linked_to_nlb_map),
          i
        )
      )
    }
  }

  ##################################################
  # TARGET GROUP - ALB - OUTPUT
  ##################################################

  # map donde solamente aparecen los target groups asociados a un ALB
  output_target_groups_linked_to_alb_map = {
    for key, value in merge(local.target_groups_linked_to_alb_map) :
    key => merge(
      (
        # esta comprobacion es por si el validate_only está habilitado
        contains(
          keys(aws_lb_target_group.target_groups),
          key
        ) ?
          aws_lb_target_group.target_groups[key]
        :
          null
      ),
      {
        # se obtienen las propiedades de los ASGs vinculados a este TG, y el objeto de la vinculacion
        auto_scaling_groups_attached = {
          for i in value.target_config.attachment.autoscaling_groups :
          "${i.auto_scaling_group_name}" => merge(
            # propiedades del ASG al completo, con sus complementos
            local.output_auto_scaling_groups_map[i.auto_scaling_group_name],
            {
              # el objeto de la asociacion del ASG al TG
              attachment = (
                # esta comprobacion es necesaria, por si el validate_only estuviera activado
                contains(
                  keys(local.output_target_groups_asg_attachment_per_tg),
                  key
                ) ?
                  local.output_target_groups_asg_attachment_per_tg[key]
                :
                  null
              )
            }
          )
          if (
            # esta comprobacion es por si el validate_only está habilitado
            contains(
              keys(local.output_auto_scaling_groups_map),
              i.auto_scaling_group_name
            )
          )
        }

        instance_attachment = (
          # esta comprobacion es por si el validate_only está activado
          contains(
            keys(local.output_target_groups_instance_attachment_per_tg),
            key
          ) ?
            local.output_target_groups_instance_attachment_per_tg[key]
          :
            {}
        )
      }
    )
  }

  # map donde las claves son los nombres de los ALBs, y apuntan a maps con los nombres de los TGs que tengan vinculados
  output_target_groups_linked_to_alb_per_lb = {
    for key, value in local.__target_groups_linked_to_alb_per_lb_map :
    key => {
      for i in value :
      i => local.output_target_groups_linked_to_alb_map[i]
      if (
        contains(
          keys(local.output_target_groups_linked_to_alb_map),
          i
        )
      )
    }
  }

  ##################################################
  # TARGET GROUP - ALL - OUTPUT
  ##################################################

  # map similar a output_target_groups_linked_to_alb_map y output_target_groups_linked_to_nlb_map, pero reúne a todos los TGs
  output_target_groups_map = merge(
    local.output_target_groups_linked_to_nlb_map,
    local.output_target_groups_linked_to_alb_map
  )

  # map similar a output_target_groups_linked_to_alb_per_lb y output_target_groups_linked_to_nlb_per_lb, pero reúne a todos los TGs
  output_target_groups_per_lb = merge(
    local.output_target_groups_linked_to_nlb_per_lb,
    local.output_target_groups_linked_to_alb_per_lb
  )

  ##################################################
  # TARGET GROUP - TARGET CONFIG - ATTACHMENT - INSTANCES - OUTPUT
  ##################################################

  # map donde los objetos de asociaciones de instancias a TGs están en una jerarquia plana, y las claves son una concatenacion del nombre del TG, y el de la instancia
  output_target_groups_instance_attachment_map = {
    for key, value in local.target_groups_instances_attached :
    key => merge(
      value,
      aws_lb_target_group_attachment.target_group_attachment_instances[key]
    )    
  }

  # map donde los objetos de asociaciones de instancias a TGs están organizados según el TG al que pertenecen
  # las claves son los nombres de los TGs, y apuntan a maps con los nombres de las instancias donde aparecen los objetos de asociacion
  output_target_groups_instance_attachment_per_tg = {
    for key, value in local.target_groups_main_map :
    key => {
      for key_inst, value_inst in value.target_config.attachment.instances :
      key_inst => local.output_target_groups_instance_attachment_map[
        join(
          "_",
          [
            key,
            key_inst
          ]
        )
      ]
    }
  }

  ##################################################
  # TARGET GROUP - TARGET CONFIG - ATTACHMENT - ASG - OUTPUT
  ##################################################

  # map donde los objetos de asociaciones de ASGs a TGs están en una jerarquia plana, y las claves son una concatenacion del nombre del TG, y el del ASG
  output_target_groups_asg_attachment_map = {
    for key, value in local.target_groups_asg_attachment :
    key => merge(
      value,
      aws_autoscaling_traffic_source_attachment.target_group_attachment_asg[key]
    )    
  }

  # map donde los objetos de asociaciones de ASGs a TGs están organizados según el TG al que pertenecen
  # las claves son los nombres de los TGs, y apuntan a maps con los nombres de los ASGs donde aparecen los objetos de asociacion
  output_target_groups_asg_attachment_per_tg = {
    for key, value in local.target_groups_main_map :
    key => {
      for i in value.target_config.attachment.autoscaling_groups :
      i.auto_scaling_group_name => local.output_target_groups_asg_attachment_map[
        join(
          "_",
          [
            key,
            i.auto_scaling_group_name
          ]
        )
      ]
    }
  }
}