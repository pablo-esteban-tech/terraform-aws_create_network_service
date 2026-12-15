##################################################
# LAUNCH TEMPLATE - SSH KEYS
##################################################

resource "null_resource" "pre_check_launch_template_ssh_keys_new_names_not_conflict_with_existing" {
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for i in local.launch_template_new_ssh_keys_names :
          false 
          if (
            contains(
              local.launch_template_existing_ssh_keys_names,
              i
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de la variable de entrada launch_template_new_ssh_key_config , alguna de las nuevas claves SSH a ser creadas tiene el mismo nombre que una clave existente. Estos nombres no deben repetirse."
    }
  }
}

resource "null_resource" "pre_check_launch_template_ssh_keys_not_both_new_and_existing_specified" {
  depends_on = [ 
    null_resource.pre_check_launch_template_ssh_keys_new_names_not_conflict_with_existing
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            ( 
              value.key_pair_options != null 
            ) && ( 
              value.key_pair_options.existing != null 
            ) && (
              value.key_pair_options.new != null 
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de alguna de las Launch Templates, los objetos key_pair_options.existing y key_pair_options.new no deben ser declarados simultáneamente. Solamente uno de ellos debe tener valor en una misma Launch Template."
    }
  }
}

resource "null_resource" "pre_check_launch_template_ssh_keys_new_names_declared" {
  depends_on = [ 
    null_resource.pre_check_launch_template_ssh_keys_not_both_new_and_existing_specified
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            ( 
              value.key_pair_options != null 
            ) && ( 
              value.key_pair_options.new != null 
            ) && (
              ! contains(
                local.launch_template_new_ssh_keys_names,
                value.key_pair_options.new.key_name
              )
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de alguna de las Launch Templates, la propiedad key_pair_options.new.key_name contiene un nombre de clave SSH que no hay sido declarado en var.launch_template_new_ssh_key_config ."
    }
  }
}