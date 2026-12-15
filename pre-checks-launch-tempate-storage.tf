##################################################
# LAUNCH TEMPLATE - STORAGE - ADDITIONAL VOLUMES
##################################################

resource "null_resource" "pre_check_launch_template_storage_unique_device_name" {
  lifecycle {
    precondition {
      condition = length(
        flatten([
          for key, value in var.launch_template_config :
          [
            for i in value.storage.additional_ebs_volumes : 
            i.device_name
          ]
        ])
      ) == length(toset(
        flatten([
          for key, value in var.launch_template_config :
          [
            for i in value.storage.additional_ebs_volumes : 
            i.device_name
          ]
        ])
      ))

      error_message = "ERROR: en la configuración de los volúmenes adicionales para alguna de las Launch Templates, se ha indicado varias veces el mismo valor para la propiedad device_name . Estos valores deben ser únicos de cada volumen."
    }
  }
}

resource "null_resource" "pre_check_launch_template_storage_unique_virtual_name" {
  depends_on = [
    null_resource.pre_check_launch_template_storage_unique_device_name
  ]

  lifecycle {
    precondition {
      condition = length(
        flatten([
          for key, value in var.launch_template_config :
          [
            for i in value.storage.additional_ebs_volumes : 
            i.virtual_name
            if (
              i.virtual_name != null
            )
          ]
        ])
      ) == length(toset(
        flatten([
          for key, value in var.launch_template_config :
          [
            for i in value.storage.additional_ebs_volumes : 
            i.virtual_name
            if (
              i.virtual_name != null
            )
          ]
        ])
      ))

      error_message = "ERROR: en la configuración de los volúmenes adicionales para alguna de las Launch Templates, se ha indicado varias veces el mismo valor para la propiedad virtual_name . Estos valores deben ser únicos de cada volumen."
    }
  }
}

# TODO test
resource "null_resource" "pre_check_launch_template_storage_instance_store_devices_conflicts_with_volume_config" {
  depends_on = [
    null_resource.pre_check_launch_template_storage_unique_virtual_name
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.launch_template_config :
          [
            for i in value.storage.additional_ebs_volumes : 
            false
            if (
              (
                i.virtual_name != null
              ) && (
                (
                  i.snapshot_id != null
                ) || (
                  i.volume_options.iops != null
                ) || (
                  i.encryption.encrypted 
                )
              )
            )
          ]
        ]),
        false
      )

      error_message = "ERROR: en la configuración de los volúmenes adicionales para alguna de las Launch Templates, se ha declarado algún volumen de tipo Instance Store (temporal), y en él se han realizado configuraciones incompatibles con este tipo de volúmenes. Solamente deben indicarse las propiedades device_name y virtual_name en este tipo de volúmenes."
    }
  }
}

resource "null_resource" "pre_check_launch_template_storage_type_value" {
  depends_on = [ 
    null_resource.pre_check_launch_template_storage_instance_store_devices_conflicts_with_volume_config
  ]
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.launch_template_config :
          [
            for i in value.storage.additional_ebs_volumes : 
            false 
            if (
              (
                i.volume_options.type != null
              ) && (
                ! contains(
                  local.launch_template_volume_type_allowed_values,
                  i.volume_options.type
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguna de las Launch Templates, en alguno de los volúmenes adicionales, la propiedad volume_options.type no tiene un valor correcto. Los valores permitidos son: ${join(",",local.launch_template_volume_type_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_launch_template_storage_iops_then_type_not_null" {
  depends_on = [ 
    null_resource.pre_check_launch_template_storage_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.launch_template_config :
          [
            for i in value.storage.additional_ebs_volumes : 
            false 
            if (
              (
                i.volume_options.iops != null
              ) && (
                i.volume_options.type == null
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguna de las Launch Templates, en alguno de los volúmenes adicionales, si se da valor a la propiedad volume_options.iops, la propiedad volume_options.type no debe ser null."
    }
  }
}

resource "null_resource" "pre_check_launch_template_storage_iops_only_if_type_supports_it" {
  depends_on = [ 
    null_resource.pre_check_launch_template_storage_iops_then_type_not_null 
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.launch_template_config :
          [
            for i in value.storage.additional_ebs_volumes : 
            false 
            if (
              (
                i.volume_options.iops != null
              ) && (
                ! contains(
                  local.launch_template_volume_iops_allowed_values,
                  i.volume_options.type
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguna de las Launch Templates, en de los volúmenes adicionales, si se da valor a la propiedad volume_options.iops , la propiedad volume_options.type debe tener uno de los valores permitidos: ${join(",",local.launch_template_volume_iops_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_launch_template_storage_iops_to_storage_ratio" {
  depends_on = [ 
    null_resource.pre_check_launch_template_storage_iops_only_if_type_supports_it 
  ]

  lifecycle {
    precondition {
     condition = ! contains(
      flatten([
        for key, value in var.launch_template_config :
        [
          for i in value.storage.additional_ebs_volumes : 
          false 
          if (
            (
              i.volume_options.iops != null
            ) && (
              (
                i.volume_options.iops / i.volume_options.size
              ) > 50
            )
          )
        ]
      ]),
      false 
     )

     error_message = "ERROR: en la configuración de alguna de las Launch Templates, en alguno de los volúmenes adicionales, el ratio iops/almacenamiento es demasiado alto. El máximo permitido es 50."
    }
  }
}

resource "null_resource" "pre_check_launch_template_storage_kms_key_id_only_if_encrypted" {
  depends_on = [ 
    null_resource.pre_check_launch_template_storage_iops_to_storage_ratio 
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.launch_template_config :
          [
            for i in value.storage.additional_ebs_volumes : 
            false 
            if (
              (
                i.encryption.encrypted == false 
              ) && (
                i.encryption.kms_key_id != null
              )
            )
          ]
        ]),
        false
      )

      error_message = "ERROR: en la configuración de algún Launch Template, la propiedad storage.additional_ebs_volumes.encryption.kms_key_id solamente debe tener valor en caso de que storage.additional_ebs_volumes.encryption.encrypted valga true."
    }
  }
}