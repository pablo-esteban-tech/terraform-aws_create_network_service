locals {
  ##################################################
  # LAUNCH TEMPLATE - NETWORK - SSH KEYS
  ##################################################

  # nombres de las claves SSH nuevas declaradas 
  launch_template_new_ssh_keys_names = keys(var.launch_template_new_ssh_key_config)

  # nombres de las claves SSH existentes declaradas 
  launch_template_existing_ssh_keys_names = toset([
    for key, value in var.launch_template_config :
    value.key_pair_options.existing.key_name 
    if (
      (
        value.key_pair_options != null
      ) && (
        value.key_pair_options.existing != null 
      )
    )
  ])

  # map donde las claves son los nombres de las claves SSH nuevas, y sus valores son un array con los nombres de las launch templates que las tienen asignadas (OJO solo aparecen claves SSH nuevas aqui, las existentes no)
  launch_template_new_ssh_key_association = {
    for i in local.launch_template_new_ssh_keys_names :
    i => [
      for key, value in var.launch_template_config :
      key
      if (
        (
          value.key_pair_options != null 
        ) && (
          value.key_pair_options.new != null 
        ) && (
          value.key_pair_options.new.key_name == i
        )
      )
    ]
  }

  # map donde las claves son los nombres de las claves SSH existentes, y sus valores son un array con los nombres de las launch templates que las tienen asignadas (OJO solo aparecen claves SSH existentes aqui, las nuevas no)
  launch_template_existing_ssh_key_association = {
    for i in local.launch_template_existing_ssh_keys_names :
    i => [
      for key, value in var.launch_template_config :
      key
      if (
        (
          value.key_pair_options != null 
        ) && (
          value.key_pair_options.existing != null 
        ) && (
          value.key_pair_options.existing.key_name == i
        )
      )
    ]
  }

  # map donde las claves son los nombres de las claves SSH, y sus valores son un array con los nombres de las launch templates que tienen asignada a cada una
  # en este map se incluyen tanto las claves existentes como las nuevas
  launch_template_ssh_key_association = merge(
    local.launch_template_new_ssh_key_association, 
    local.launch_template_existing_ssh_key_association
  )

  # map con la configuracion de los valores de entrada sin manipular, pero que no tiene ninguna clave SSH declarada en caso de que se active validate_only
  launch_template_ssh_key_map_for_creation = (
    ! var.validate_only ?
      var.launch_template_new_ssh_key_config
    :
      {}
  )

  ##################################################
  # LAUNCH TEMPLATE - NETWORK - SSH KEYS - OUTPUT
  ##################################################

  output_launch_template_ssh_keys_map = module.launch_template_ssh_keys.ssh_keys
}