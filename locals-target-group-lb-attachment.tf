locals {
  ##################################################
  # TARGET GROUP - LB ATTACHMENT - NLB
  ##################################################

  # un map donde aparecen los nombres de los NLBs declarados, y cada uno apunta a un list con los nombres de target groups enlazados en listeners con reglas de tipo forward
  __target_groups_linked_to_nlb_per_lb_map = {
    for key, value in {
      for key_act, value_act in local.__load_balancer_listeners_forward_actions_nlb_map :
      value_act.lb_name => [
        for i in value_act.forward.target_groups : 
        i.name
      ]...
    } :
    key => flatten(value)
  }

  # map similar al anterior, pero en lugar de que los valores sean arrays con los nombres de los TGs asociados a cada NLB, los valores son un map donde las claves son los nombres de los TGs asociados a cada NLB, y apuntan al objeto de las variables de entrada que los representa
  __target_groups_objects_linked_to_nlb_per_lb_map = (
    (
      (
        null_resource.pre_check_load_balancer_listener_rules_forward_target_groups_valid_names != null
      ) && (
        null_resource.pre_check_load_balancer_listener_rules_forward_target_groups_names_unique != null
      ) && (
        null_resource.pre_check_target_group_one_attachment_to_lb_per_tg != null
      )
    ) ?
      {
        for key, value in local.__target_groups_linked_to_nlb_per_lb_map :
        key => {
          for i in value :
          i => merge(
            var.target_group_config[i],
            {
              linked_lb = key
              linked_lb_config = var.load_balancing_config[key]
            }
          )
        }
      }
    :
      null
  )

  # map donde solamente aparecen los target groups asociados a un NLB, y el objeto del TG
  __target_groups_objects_linked_to_nlb_map = merge([
    for key, value in local.__target_groups_objects_linked_to_nlb_per_lb_map :
    {
      for key_tg, value_tg in value :
      key_tg => value_tg
    }
  ]...) 

  ##################################################
  # TARGET GROUP - LB ATTACHMENT - ALB
  ##################################################

  # un map donde aparecen los nombres de los ALBs declarados, y cada uno apunta a un list con los nombres de target groups enlazados en listeners con reglas de tipo forward
  __target_groups_linked_to_alb_per_lb_map = {
    for key, value in {
      for key_lb, value_lb in local.__load_balancer_listeners_forward_actions_alb_map :
      value_lb.lb_name => [
        for i in value_lb.forward.target_groups : 
        i.name
      ]...
    } :
    key => flatten(value)
  }

  # map similar al anterior, pero en lugar de que los valores sean arrays con los nombres de los TGs asociados a cada ALB, los valores son un map donde las claves son los nombres de los TGs asociados a cada ALB, y apuntan al objeto de las variables de entrada que los representa
  __target_groups_objects_linked_to_alb_per_lb_map = (
    (
      (
        null_resource.pre_check_load_balancer_listener_rules_forward_target_groups_valid_names != null
      ) && (
        null_resource.pre_check_load_balancer_listener_rules_forward_target_groups_names_unique != null
      ) && (
        null_resource.pre_check_target_group_one_attachment_to_lb_per_tg != null
      )
    ) ?
      {
        for key, value in local.__target_groups_linked_to_alb_per_lb_map :
        key => {
          for i in value :
          i => merge(
            var.target_group_config[i],
            {
              linked_lb = key
              linked_lb_config = var.load_balancing_config[key]
            }
          )
        }
      }
    :
      null
  )

  # map donde solamente aparecen los target groups asociados a un ALB
  __target_groups_objects_linked_to_alb_map = merge([
    for key, value in local.__target_groups_objects_linked_to_alb_per_lb_map :
    {
      for key_tg, value_tg in value :
      key_tg => value_tg
    }
  ]...)

  ##################################################
  # TARGET GROUP - LB ATTACHMENT - MAIN
  ##################################################
  
  # map donde aparecen los nombres de todos los LBs declarados, y apuntan a arrays con los nombres de los TGs que tienen asociados a sus listeners con reglas de tipo forward
  __target_groups_per_lb_map = merge(
    local.__target_groups_linked_to_nlb_per_lb_map,
    local.__target_groups_linked_to_alb_per_lb_map
  )
}