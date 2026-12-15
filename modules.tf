##################################################
# LAUNCH TEMPLATES - SSH KEYS
##################################################

# primero se hace que el modulo encargado de crear las claves SSH valide los valores de entrada, antes de haberse creado ningun recurso, y una vez estemos seguros que no va a haber fallos, se comienza a crear recursos
module "launch_template_ssh_keys_validate" {
  depends_on = [ 
    null_resource.pre_check_main_launch_template_ssh_keys_validate
  ]

  source = "../aws_create_ssh_keys"

  validate_only = true

  ssh_keys_config = var.launch_template_new_ssh_key_config
}

module "launch_template_ssh_keys" {
  depends_on = [ 
    null_resource.pre_check_main_launch_template
  ]

  source = "../aws_create_ssh_keys"

  validate_only = false
  
  ssh_keys_config = local.launch_template_ssh_key_map_for_creation
}