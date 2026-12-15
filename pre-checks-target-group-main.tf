##################################################
# TARGET GROUP - MAIN
##################################################

resource "null_resource" "pre_check_target_group_names_characters" {
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            ! can(regex(
              local.target_group_naming_regex,
              key
            ))
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se han facilitado nombres incorrectos. Los nombres de Target Groups deben contener únicamente caracteres alfanuméricos y guiones, y no deben comenzar o terminar por guiones."
    }
  }
}

resource "null_resource" "pre_check_target_group_one_attachment_to_lb_per_tg" {
  depends_on = [
    null_resource.pre_check_target_group_names_characters
  ]

  lifecycle {
    precondition {
      condition = (
        length(flatten([
          for key, value in local.__target_groups_per_lb_map : 
          [
            for i in value :
            i
          ]
        ])) == length(toset(flatten([
          for key, value in local.__target_groups_per_lb_map : 
          [
            for i in value :
            i
          ]
        ])))
      )

      error_message = "ERROR: en la configuración de la asignación de Target Groups a Listeners de Load Balancers, no es posible asignar un mismo Target Group a más de un Listener. Para asignar un ASG o instancias a más de un Listener, es necesario crear múltiples Target Groups, y asociar el ASG o instancias a los TGs definidos."
    }
  }
}

resource "null_resource" "pre_check_all_target_groups_attached" {
  depends_on = [
    null_resource.pre_check_target_group_one_attachment_to_lb_per_tg
  ]

  lifecycle {
    precondition {
      condition = (
        length(
          (keys(local.__target_groups_objects_linked_to_alb_map))
        ) + length(
          (keys(local.__target_groups_objects_linked_to_nlb_map))
        )
      ) == length(
        keys(var.target_group_config)
      )

      error_message = "ERROR: en los valores de entrada para Target Groups, var.target_group_config , se ha declarado algún Target Group que no está asignado a ningún Load Balancer. Esto no está permitido, todos los Target Groups deben estar asignados a algún Listener de Load Balancer."
    }
  }
}