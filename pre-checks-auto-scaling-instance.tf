##################################################
# AUTO SCALING - INSTANCE CONFIG
##################################################
 
resource "null_resource" "pre_check_auto_scaling_instance_launch_template_invalid_names" {
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            ! contains(
              keys(var.launch_template_config),
              value.instance_config.launch_template.name
            )      
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.launch_template.name , se ha indicado un nombre de un Launch Template que no ha sido declarado a través de la variable var.launch_template_config ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_launch_template_version_behavior_regex" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_instance_launch_template_invalid_names
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            ! can(regex(
              local.auto_scaling_instance_config_launch_template_version_behavior_regex,
              value.instance_config.launch_template.version_behavior
            ))
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.launch_template.version_behavior , se ha indicado un valor no permitido. El valor debe cumplir con esta expresión regular: ${local.auto_scaling_instance_config_launch_template_version_behavior_regex} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_max_lifetime_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_instance_launch_template_version_behavior_regex
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.max_lifetime != 0
            ) && (
              (
                value.instance_config.max_lifetime < 86400
              ) || (
                value.instance_config.max_lifetime > 31536000
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.max_lifetime , se ha indicado un valor no permitido. Debe ser un número que o bien vale 0, o bien vale entre 86400 y 31536000."
    }
  }
}

##################################################
# AUTO SCALING - INSTANCE CONFIG - MIXED INSTANCE - SPECIFICATION
##################################################

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_conflicting_options" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_instance_max_lifetime_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              length( 
                [
                  for i in local.auto_scaling_instance_config_mixed_instance_spec_allowed_values :
                  i
                  if (
                    value.instance_config.mixed_instances.specification[i] != null
                  )
                ]
              ) != 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification , se ha dado una configuración no permitida. Solamente debe darse valor a una de las propiedades de este objeto, ni a más de una, ni a ninguna: ${join(",",local.auto_scaling_instance_config_mixed_instance_spec_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_types_length" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_conflicting_options
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.types != null
            ) && (
              length(
                value.instance_config.mixed_instances.specification.types
              ) < 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.types , se ha dado una configuración no permitida. Este array de objetos debe tener al menos una posición."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_count_min_less_or_equal_to_max" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_types_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.cpu != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.cpu.count != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.cpu.count.min != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.cpu.count.max != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.cpu.count.max != 0
            ) && (
              value.instance_config.mixed_instances.specification.requirements.cpu.count.min > value.instance_config.mixed_instances.specification.requirements.cpu.count.max
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.cpu.count , se ha dado una configuración no permitida. El valor min debe ser menor o igual a max, en caso de que ambos tengan valor y max no sea 0."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_manufacturers_length" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_count_min_less_or_equal_to_max
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.cpu != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.cpu.manufacturers != null
            ) && (
              length(
                value.instance_config.mixed_instances.specification.requirements.cpu.manufacturers
              ) < 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, se ha dado valor a su propiedad instance_config.mixed_instances.specification.requirements.cpu.manufacturers , pero es un array vacío. Esto no está permitido, si se le da valor, debe tener al menos una posición."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_manufacturers_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_manufacturers_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.cpu != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.cpu.manufacturers != null
            ) && (
              contains(
                [
                  for i in value.instance_config.mixed_instances.specification.requirements.cpu.manufacturers :
                  true 
                  if (
                    ! contains(
                      local.auto_scaling_instance_config_mixed_instance_spec_requirements_cpu_manufacturers_allowed_values,
                      i
                    )
                  )
                ],
                true
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.cpu.manufacturers , se ha proporcionado algún valor que no coincide con los permitidos: ${join(",", local.auto_scaling_instance_config_mixed_instance_spec_requirements_cpu_manufacturers_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_memory_size_mib_min_less_or_equal_to_max" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_cpu_manufacturers_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory.size_mib != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory.size_mib.min != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory.size_mib.max != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory.size_mib.max != 0
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory.size_mib.min > value.instance_config.mixed_instances.specification.requirements.memory.size_mib.max
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.memory.size_mib , se ha dado una configuración no permitida. El valor min debe ser menor o igual a max, en caso de que ambos tengan valor y max no sea 0."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_memory_gib_per_cpu_min_less_or_equal_to_max" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_memory_size_mib_min_less_or_equal_to_max
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory.gib_per_cpu != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory.gib_per_cpu.min != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory.gib_per_cpu.max != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory.gib_per_cpu.max != 0
            ) && (
              value.instance_config.mixed_instances.specification.requirements.memory.gib_per_cpu.min > value.instance_config.mixed_instances.specification.requirements.memory.gib_per_cpu.max
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.memory.gib_per_cpu , se ha dado una configuración no permitida. El valor min debe ser menor o igual a max, en caso de que ambos tengan valor y max no sea 0."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_count_min_less_or_equal_to_max" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_memory_gib_per_cpu_min_less_or_equal_to_max
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.count != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.count.min != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.count.max != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.count.max != 0
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.count.min > value.instance_config.mixed_instances.specification.requirements.accelerator.count.max
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.accelerator.count , se ha dado una configuración no permitida. El valor min debe ser menor o igual a max, en caso de que ambos tengan valor y max no sea 0."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_manufacturers_length" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_count_min_less_or_equal_to_max
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.manufacturers != null
            ) && (
              length(
                value.instance_config.mixed_instances.specification.requirements.accelerator.manufacturers
              ) < 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, se ha dado valor a su propiedad instance_config.mixed_instances.specification.requirements.accelerator.manufacturers , pero es un array vacío. Esto no está permitido, si se le da valor, debe tener al menos una posición."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_manufacturers_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_manufacturers_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.manufacturers != null
            ) && (
              contains(
                [
                  for i in value.instance_config.mixed_instances.specification.requirements.accelerator.manufacturers :
                  true 
                  if (
                    ! contains(
                      local.auto_scaling_instance_config_mixed_instance_spec_requirements_accelerator_manufacturers_allowed_values,
                      i
                    )
                  )
                ],
                true
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.accelerator.manufacturers , se ha proporcionado algún valor que no coincide con los permitidos: ${join(",", local.auto_scaling_instance_config_mixed_instance_spec_requirements_accelerator_manufacturers_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_memory_mib_min_less_or_equal_to_max" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_manufacturers_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.memory_mib != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.memory_mib.min != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.memory_mib.max != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.memory_mib.max != 0
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.memory_mib.min > value.instance_config.mixed_instances.specification.requirements.accelerator.memory_mib.max
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.accelerator.memory_mib , se ha dado una configuración no permitida. El valor min debe ser menor o igual a max, en caso de que ambos tengan valor y max no sea 0."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_types_length" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_memory_mib_min_less_or_equal_to_max
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.types != null
            ) && (
              length(
                value.instance_config.mixed_instances.specification.requirements.accelerator.types
              ) < 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, se ha dado valor a su propiedad instance_config.mixed_instances.specification.requirements.accelerator.types , pero es un array vacío. Esto no está permitido, si se le da valor, debe tener al menos una posición."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_types_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_types_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.accelerator.types != null
            ) && (
              contains(
                [
                  for i in value.instance_config.mixed_instances.specification.requirements.accelerator.types :
                  true 
                  if (
                    ! contains(
                      local.auto_scaling_instance_config_mixed_instance_spec_requirements_accelerator_types_allowed_values,
                      i
                    )
                  )
                ],
                true
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.accelerator.types , se ha proporcionado algún valor que no coincide con los permitidos: ${join(",", local.auto_scaling_instance_config_mixed_instance_spec_requirements_accelerator_types_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_bare_metal_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_accelerator_types_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.bare_metal != null
            ) && (
              ! contains(
                local.auto_scaling_instance_config_mixed_instance_spec_requirements_bare_metal_allowed_values,
                value.instance_config.mixed_instances.specification.requirements.bare_metal
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.bare_metal , se ha proporcionado algún valor que no coincide con los permitidos: ${join(",", local.auto_scaling_instance_config_mixed_instance_spec_requirements_bare_metal_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_burstable_performance_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_bare_metal_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.burstable_performance != null
            ) && (
              ! contains(
                local.auto_scaling_instance_config_mixed_instance_spec_requirements_burstable_performance_allowed_values,
                value.instance_config.mixed_instances.specification.requirements.burstable_performance
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.burstable_performance , se ha proporcionado algún valor que no coincide con los permitidos: ${join(",", local.auto_scaling_instance_config_mixed_instance_spec_requirements_burstable_performance_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_generations_length" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_burstable_performance_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.instance_generations != null
            ) && (
              length(
                value.instance_config.mixed_instances.specification.requirements.instance_generations
              ) < 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, se ha dado valor a su propiedad instance_config.mixed_instances.specification.requirements.instance_generations , pero es un array vacío. Esto no está permitido, si se le da valor, debe tener al menos una posición."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_generations_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_generations_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.instance_generations != null
            ) && (
              contains(
                [
                  for i in value.instance_config.mixed_instances.specification.requirements.instance_generations :
                  true 
                  if (
                    ! contains(
                      local.auto_scaling_instance_config_mixed_instance_spec_requirements_instance_generations_allowed_values,
                      i
                    )
                  )
                ],
                true
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.instance_generations , se ha proporcionado algún valor que no coincide con los permitidos: ${join(",", local.auto_scaling_instance_config_mixed_instance_spec_requirements_instance_generations_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_conflicting_properties" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_generations_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.instance_types != null
            ) && (
              length(
                [
                  for i in local.auto_scaling_instance_config_mixed_instance_spec_requirements_instance_types_conflicting_properties :
                  i
                  if (
                    value.instance_config.mixed_instances.specification.requirements.instance_types[i] != null
                  )
                ]
              ) > 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.instance_types , se ha proporcionado una configuración incorrecta. O bien ninguna o bien solamente una de sus propiedades puede tener valor, no más de una simultáneamente: ${join(",", local.auto_scaling_instance_config_mixed_instance_spec_requirements_instance_types_conflicting_properties)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_allowed_length" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_conflicting_properties
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.instance_types != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.instance_types.allowed != null
            ) && (
              length(
                value.instance_config.mixed_instances.specification.requirements.instance_types.allowed
              ) < 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, se ha dado valor a su propiedad instance_config.mixed_instances.specification.requirements.instance_types.allowed , pero es un array vacío. Esto no está permitido, si se le da valor, debe tener al menos una posición."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_excluded_length" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_allowed_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.instance_types != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.instance_types.excluded != null
            ) && (
              length(
                value.instance_config.mixed_instances.specification.requirements.instance_types.excluded
              ) < 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, se ha dado valor a su propiedad instance_config.mixed_instances.specification.requirements.instance_types.excluded , pero es un array vacío. Esto no está permitido, si se le da valor, debe tener al menos una posición."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_ebs_bandwidth_mbps_min_less_or_equal_to_max" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_instance_types_excluded_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.ebs_bandwidth_mbps != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.ebs_bandwidth_mbps.min != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.ebs_bandwidth_mbps.max != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.ebs_bandwidth_mbps.max != 0
            ) && (
              value.instance_config.mixed_instances.specification.requirements.ebs_bandwidth_mbps.min > value.instance_config.mixed_instances.specification.requirements.ebs_bandwidth_mbps.max
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.ebs_bandwidth_mbps , se ha dado una configuración no permitida. El valor min debe ser menor o igual a max, en caso de que ambos tengan valor y max no sea 0."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_spec_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_ebs_bandwidth_mbps_min_less_or_equal_to_max
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage.spec != null
            ) && (
              ! contains(
                local.auto_scaling_instance_config_mixed_instance_spec_requirements_local_storage_spec_allowed_values,
                value.instance_config.mixed_instances.specification.requirements.local_storage.spec
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.local_storage.spec , se ha proporcionado algún valor que no coincide con los permitidos: ${join(",", local.auto_scaling_instance_config_mixed_instance_spec_requirements_local_storage_spec_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_types_length" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_spec_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage.types != null
            ) && (
              length(
                value.instance_config.mixed_instances.specification.requirements.local_storage.types
              ) < 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, se ha dado valor a su propiedad instance_config.mixed_instances.specification.requirements.local_storage.types , pero es un array vacío. Esto no está permitido, si se le da valor, debe tener al menos una posición."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_types_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_types_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage.types != null
            ) && (
              contains(
                [
                  for i in value.instance_config.mixed_instances.specification.requirements.local_storage.types :
                  true 
                  if (
                    ! contains(
                      local.auto_scaling_instance_config_mixed_instance_spec_requirements_local_storage_types_allowed_values,
                      i
                    )
                  )
                ],
                true
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.local_storage.types , se ha proporcionado algún valor que no coincide con los permitidos: ${join(",", local.auto_scaling_instance_config_mixed_instance_spec_requirements_local_storage_types_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_total_size_gb_min_less_or_equal_to_max" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_types_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage.total_size_gb != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage.total_size_gb.min != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage.total_size_gb.max != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage.total_size_gb.max != 0
            ) && (
              value.instance_config.mixed_instances.specification.requirements.local_storage.total_size_gb.min > value.instance_config.mixed_instances.specification.requirements.local_storage.total_size_gb.max
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.local_storage.total_size_gb , se ha dado una configuración no permitida. El valor min debe ser menor o igual a max, en caso de que ambos tengan valor y max no sea 0."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_network_bandwidth_gbps_min_less_or_equal_to_max" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_local_storage_total_size_gb_min_less_or_equal_to_max
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network.bandwidth_gbps != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network.bandwidth_gbps.min != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network.bandwidth_gbps.max != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network.bandwidth_gbps.max != 0
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network.bandwidth_gbps.min > value.instance_config.mixed_instances.specification.requirements.network.bandwidth_gbps.max
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.network.bandwidth_gbps , se ha dado una configuración no permitida. El valor min debe ser menor o igual a max, en caso de que ambos tengan valor y max no sea 0."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_network_interface_count_min_less_or_equal_to_max" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_network_bandwidth_gbps_min_less_or_equal_to_max
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network.interface_count != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network.interface_count.min != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network.interface_count.max != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network.interface_count.max != 0
            ) && (
              value.instance_config.mixed_instances.specification.requirements.network.interface_count.min > value.instance_config.mixed_instances.specification.requirements.network.interface_count.max
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.network.interface_count , se ha dado una configuración no permitida. El valor min debe ser menor o igual a max, en caso de que ambos tengan valor y max no sea 0."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_conflicting_properties" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_network_interface_count_min_less_or_equal_to_max
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.spot_max_price != null
            ) && (
              length(
                [
                  for i in local.auto_scaling_instance_config_mixed_instance_spec_requirements_spot_max_price_conflicting_properties :
                  i
                  if (
                    value.instance_config.mixed_instances.specification.requirements.spot_max_price[i] != null
                  )
                ]
              ) > 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.spot_max_price , se ha proporcionado una configuración incorrecta. O bien ninguna o bien solamente una de sus propiedades puede tener valor, no más de una simultáneamente: ${join(",", local.auto_scaling_instance_config_mixed_instance_spec_requirements_spot_max_price_conflicting_properties)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_percentage_of_on_demand_optimal_price_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_conflicting_properties
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.spot_max_price != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_of_on_demand_optimal_price != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_of_on_demand_optimal_price != "disabled"
            ) && (
              (
                ! can(tonumber(value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_of_on_demand_optimal_price))
              ) || (
                tonumber(value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_of_on_demand_optimal_price) < 0
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_of_on_demand_optimal_price , se ha proporcionado un valor incorrecto. O bien vale la string disabled , o bien un número positivo."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_percentage_over_spot_lowest_price_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_percentage_of_on_demand_optimal_price_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.spot_max_price != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_over_spot_lowest_price != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_over_spot_lowest_price != "disabled"
            ) && (
              (
                ! can(tonumber(value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_over_spot_lowest_price))
              ) || (
                tonumber(value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_over_spot_lowest_price) < 0
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_over_spot_lowest_price , se ha proporcionado un valor incorrecto. O bien vale la string disabled , o bien un número positivo."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_instance_specification_requirements_on_demand_max_price_percentage_over_lowest_price_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_spot_max_price_percentage_over_spot_lowest_price_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.on_demand_max_price != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.on_demand_max_price.percentage_over_lowest_price != null
            ) && (
              value.instance_config.mixed_instances.specification.requirements.on_demand_max_price.percentage_over_lowest_price != "disabled"
            ) && (
              (
                ! can(tonumber(value.instance_config.mixed_instances.specification.requirements.on_demand_max_price.percentage_over_lowest_price))
              ) || (
                tonumber(value.instance_config.mixed_instances.specification.requirements.on_demand_max_price.percentage_over_lowest_price) < 0
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.specification.requirements.on_demand_max_price.percentage_over_lowest_price , se ha proporcionado un valor incorrecto. O bien vale la string disabled , o bien un número positivo."
    }
  }
}

##################################################
# AUTO SCALING - INSTANCE CONFIG - MIXED INSTANCE - DISTRIBUTION
##################################################

resource "null_resource" "pre_check_auto_scaling_instance_mixed_distribution_requires_launch_template_shutdown_behavior_terminate" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_instance_specification_requirements_on_demand_max_price_percentage_over_lowest_price_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.distribution != null
            ) && (
              value.instance_config.mixed_instances.distribution.on_demand_added_capacity.percentage != 100
            ) && (
              var.launch_template_config[
                value.instance_config.launch_template.name
              ].state_options.shutdown_behavior != "terminate"
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, se ha proporcionado una configuración incorrecta. Si se da un valor a instance_config.mixed_instances.distribution.on_demand_added_capacity.percentage distinto de 100 (indicando que no todas las instancias a ser lanzadas por el ASG son a demanda, sino que algunas son de tipo Spot), en las opciones de ASGs, el Launch Template al que dicho ASG está enlazado debe tener su propiedad state_options.shutdown_behavior con valor 'terminate' ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_distribution_conflicts_with_launch_template_spot_options" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_requires_launch_template_shutdown_behavior_terminate
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.distribution != null
            ) && (
              value.instance_config.mixed_instances.distribution.on_demand_added_capacity.percentage != 100
            ) && (
              var.launch_template_config[
                value.instance_config.launch_template.name
              ].market_options.market_type == "spot"
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, se ha proporcionado una configuración incorrecta. Si se da un valor a instance_config.mixed_instances.distribution.on_demand_added_capacity.percentage distinto de 100 (indicando que no todas las instancias a ser lanzadas por el ASG son a demanda, sino que algunas son de tipo Spot), en las opciones de ASGs, el Launch Template al que dicho ASG está enlazado no puede tener activadas sus opciones para instancias de tipo Spot, en market_options ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_distribution_on_demand_base_capacity_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_conflicts_with_launch_template_spot_options
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.distribution != null
            ) && (
              value.instance_config.mixed_instances.distribution.on_demand_base_capacity != null
            ) && (
              value.instance_config.mixed_instances.distribution.on_demand_base_capacity > value.capacity.max_size
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.distribution.on_demand_base_capacity , se ha proporcionado un valor incorrecto. Debe ser un número igual o inferior a la capacidad máxima del ASG, expresada en capacity.max_size ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_percentage_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_on_demand_base_capacity_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.distribution != null
            ) && (
              value.instance_config.mixed_instances.distribution.on_demand_added_capacity != null
            ) && (
              value.instance_config.mixed_instances.distribution.on_demand_added_capacity.percentage != null
            ) && (
              (
                value.instance_config.mixed_instances.distribution.on_demand_added_capacity.percentage < 0
              ) || (
                value.instance_config.mixed_instances.distribution.on_demand_added_capacity.percentage > 100
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.distribution.on_demand_added_capacity.percentage , se ha proporcionado un valor incorrecto. Debe ser un número entre 0 y 100."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_allocation_strategy_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_percentage_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.distribution != null
            ) && (
              value.instance_config.mixed_instances.distribution.on_demand_added_capacity != null
            ) && (
              value.instance_config.mixed_instances.distribution.on_demand_added_capacity.allocation_strategy != null
            ) && (
              ! contains(
                local.auto_scaling_instance_config_mixed_instance_distribution_on_demand_added_capacity_allocation_strategy_allowed_values,
                value.instance_config.mixed_instances.distribution.on_demand_added_capacity.allocation_strategy
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.distribution.on_demand_added_capacity.allocation_strategy , se ha proporcionado un valor incorrecto. Debe ser uno de los valores permitidos: ${join(",",local.auto_scaling_instance_config_mixed_instance_distribution_on_demand_added_capacity_allocation_strategy_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_allocation_strategy_prioritized_only_when_not_instance_requirements" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_allocation_strategy_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.distribution != null
            ) && (
              value.instance_config.mixed_instances.distribution.on_demand_added_capacity != null
            ) && (
              value.instance_config.mixed_instances.distribution.on_demand_added_capacity.allocation_strategy == "prioritized"
            ) && (
              value.instance_config.mixed_instances.specification.requirements != null
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.distribution.on_demand_added_capacity.allocation_strategy , se ha proporcionado una configuración incorrecta. No debe tener el valor prioritized cuando se indican los tipos de instancias a utilizar a través de instance_config.mixed_instances.specification.requirements ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_allocation_strategy_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_on_demand_added_capacity_allocation_strategy_prioritized_only_when_not_instance_requirements
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.distribution != null
            ) && (
              value.instance_config.mixed_instances.distribution.spot_added_capacity != null
            ) && (
              value.instance_config.mixed_instances.distribution.spot_added_capacity.allocation_strategy != null
            ) && (
              ! contains(
                local.auto_scaling_instance_config_mixed_instance_distribution_spot_added_capacity_allocation_strategy_allowed_values,
                value.instance_config.mixed_instances.distribution.spot_added_capacity.allocation_strategy
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.distribution.spot_added_capacity.allocation_strategy , se ha proporcionado un valor incorrecto. Debe ser uno de los valores permitidos: ${join(",",local.auto_scaling_instance_config_mixed_instance_distribution_spot_added_capacity_allocation_strategy_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_instance_pools_only_when_allocation_strategy_lowest_price" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_allocation_strategy_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.distribution != null
            ) && (
              value.instance_config.mixed_instances.distribution.spot_added_capacity != null
            ) && (
              value.instance_config.mixed_instances.distribution.spot_added_capacity.instance_pools != null
            ) && (
              value.instance_config.mixed_instances.distribution.spot_added_capacity.allocation_strategy != "lowest-price"
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.distribution.spot_added_capacity.instance_pools , se ha proporcionado un valor en condiciones incorrectas. Solo debe tener valor en caso de que value.instance_config.mixed_instances.distribution.spot_added_capacity.allocation_strategy valga lowest-price ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_instance_pools_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_instance_pools_only_when_allocation_strategy_lowest_price
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.distribution != null
            ) && (
              value.instance_config.mixed_instances.distribution.spot_added_capacity != null
            ) && (
              value.instance_config.mixed_instances.distribution.spot_added_capacity.instance_pools != null
            ) && (
              (
                value.instance_config.mixed_instances.distribution.spot_added_capacity.instance_pools < 1
              ) || (
                value.instance_config.mixed_instances.distribution.spot_added_capacity.instance_pools > 20
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.distribution.spot_added_capacity.instance_pools , se ha proporcionado un valor incorrecto. Debe ser un número entre 1 y 20."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_rebalance_only_when_allocation_strategy_not_lowest_price" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_instance_pools_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.mixed_instances != null
            ) && (
              value.instance_config.mixed_instances.distribution != null
            ) && (
              value.instance_config.mixed_instances.distribution.spot_added_capacity != null
            ) && (
              value.instance_config.mixed_instances.distribution.spot_added_capacity.capacity_rebalance
            ) && (
              value.instance_config.mixed_instances.distribution.spot_added_capacity.allocation_strategy == "lowest-price"
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.mixed_instances.distribution.spot_added_capacity.capacity_rebalance , se ha proporcionado un valor incorrecto. No debe tener valor true en caso de que value.instance_config.mixed_instances.distribution.spot_added_capacity.allocation_strategy valga lowest-price ."
    }
  }
}

##################################################
# AUTO SCALING - INSTANCE CONFIG - HEALTH CHECK
##################################################

resource "null_resource" "pre_check_auto_scaling_instance_health_check_type_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_rebalance_only_when_allocation_strategy_not_lowest_price
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            ! contains(
              local.auto_scaling_instance_config_health_check_type_allowed_values,
              value.instance_config.health_check_config.type
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.health_check_config.type , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.auto_scaling_instance_config_health_check_type_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_health_check_type_elb_only_if_asg_used_by_target_group" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_instance_health_check_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.health_check_config.type == "ELB"
            ) && (
              length(
                local.__auto_scaling_groups_tg_attachment_per_asg[key]
              ) < 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.health_check_config.type , se ha indicado el valor 'ELB' , indicando que las instancias deben ser reemplazadas si no superan los health checks de salud de Target Groups asociados. Para poder proporcionar este valor, es necesario que el ASG esté enlazado a algún Target Group."
    }
  }
}

##################################################
# AUTO SCALING - INSTANCE CONFIG - INSTANCE REFRESH
##################################################

resource "null_resource" "pre_check_auto_scaling_instance_refresh_max_healthy_percentage_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_instance_health_check_type_elb_only_if_asg_used_by_target_group
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.instance_refresh.preferences.max_healthy_percentage < 100
            ) || (
              value.instance_config.instance_refresh.preferences.max_healthy_percentage > 200
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.instance_refresh.preferences.max_healthy_percentage , se ha indicado un valor no permitido. Debe ser un número comprendido entre 100 y 200."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_refresh_min_healthy_percentage_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_instance_refresh_max_healthy_percentage_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            (
              value.instance_config.instance_refresh.preferences.min_healthy_percentage < 0
            ) || (
              value.instance_config.instance_refresh.preferences.min_healthy_percentage > 100
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.instance_refresh.preferences.min_healthy_percentage , se ha indicado un valor no permitido. Debe ser un número comprendido entre 0 y 100."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_refresh_scale_in_protected_instances_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_instance_refresh_min_healthy_percentage_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            ! contains(
              local.auto_scaling_instance_config_refresh_scale_in_protected_instances_allowed_values,
              value.instance_config.instance_refresh.preferences.scale_in_protected_instances
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.instance_refresh.preferences.scale_in_protected_instances , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.auto_scaling_instance_config_refresh_scale_in_protected_instances_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_instance_refresh_standby_instances_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_instance_refresh_scale_in_protected_instances_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config : 
          false 
          if (
            ! contains(
              local.auto_scaling_instance_config_refresh_standby_instances_allowed_values,
              value.instance_config.instance_refresh.preferences.standby_instances
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, en su propiedad instance_config.instance_refresh.preferences.standby_instances , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.auto_scaling_instance_config_refresh_standby_instances_allowed_values)} ."
    }
  }
}