locals {
  ##################################################
  # AUTO SCALING - LIFECYCLE HOOKS
  ##################################################

  # map donde se almacenan los lifecycle hooks de cada ASG, por cada ASG, ademas se pulen los objetos para dejarlos listos para procesado posterior
  auto_scaling_lifecycle_hooks_per_asg = {
    for key, value in var.auto_scaling_config :
    key => {
      for key_hook, value_hook in value.lifecycle_hook_config :
      key_hook => merge(
        value_hook,
        {
          # como el objeto notification puede ser null en los valores de entrada, lo recreamos
          notification = (
            value_hook.notification != null ?
              value_hook.notification
            :
              {
                target_arn = null 
                role_arn = null
                metadata = null
              }
          )

          auto_scaling_group_name = key
          lifecycle_hook_name = key_hook
        }
      )
    }
  }

  # map donde las claves son los nombres de los ASGs, y apuntan a un objeto, donde se indica por un lado el hook inicial del ASG (si existe), y por otro el resto de hooks
  auto_scaling_lifecycle_hooks_per_asg_initial_common_separated = {
    for key, value in local.auto_scaling_lifecycle_hooks_per_asg :
    key => {
      # se obtiene el hook inicial
      initial_hook = {
        for key_hook, value_hook in value :
        key_hook => value_hook
        if (
          value_hook.initial_hook 
        )
      }

      # se obtiene el resto de hooks que no son el inicial
      common_hooks = {
        for key_hook, value_hook in value :
        key_hook => value_hook
        if (
          ! value_hook.initial_hook 
        )
      }
    }
  }

  # un map donde los lifecycle hooks comunes (los que no son iniciales) se organizan en un map con una estructura plana, es decir, no hay claves con los nombres de los ASGs, sino que las claves son la concatenacion del nombre del ASG, y el de cada hook
  auto_scaling_common_lifecycle_hooks_per_hook = (
    ! var.validate_only ?
      merge([
        for key, value in local.auto_scaling_lifecycle_hooks_per_asg_initial_common_separated :
        {
          for key_hook, value_hook in value.common_hooks :
          "${join(
            "_",
            [
              key,
              key_hook
            ]
          )}" => value_hook
        }
      ]...)
    :
      {}
  )

  ##################################################
  # AUTO SCALING - LIFECYCLE HOOKS - OUTPUT
  ##################################################

  # map donde se disponen todos los lifecycle hooks comunes (no iniciales) creados y se añaden algunas propiedades para facilitar la operacion con ellos
  output_auto_scaling_common_lifecycle_hooks_map = {
    for key, value in local.auto_scaling_common_lifecycle_hooks_per_hook :
    key => merge(
      aws_autoscaling_lifecycle_hook.auto_scaling_lifecycle_hooks[key],
      {
        auto_scaling_group_name = value.auto_scaling_group_name
        lifecycle_hook_name = value.lifecycle_hook_name
      }
    )
  }

  # map donde se exponen los mismos objetos que el map anterior, pero se organizan segun el ASG al que pertenecen
  output_auto_scaling_common_lifecycle_hooks_per_asg = {
    for key, value in local.auto_scaling_lifecycle_hooks_per_asg_initial_common_separated :
    key => {
      for key_hook, value_hook in value.common_hooks :
      key_hook => aws_autoscaling_lifecycle_hook.auto_scaling_lifecycle_hooks[
        join(
          "_",
          [
            key,
            key_hook
          ]
        )
      ]
    }
  }
}