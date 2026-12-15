##################################################
# VALIDATION - LAUNCH TEMPLATE - STORAGE - ADDITIONAL VOLUMES
##################################################

mock_provider "aws" {}

test {
  parallel = true
}

variables {
}

run "pre_check_launch_template_storage_unique_device_name" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        storage = {
          additional_ebs_volumes = [
            {
              device_name = "/dev/sdc"
            },
            {
              device_name = "/dev/sdc"
            }
          ]
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_storage_unique_device_name
  ]
}

run "pre_check_launch_template_storage_unique_virtual_name" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        storage = {
          additional_ebs_volumes = [
            {
              device_name = "/dev/sdc"
              virtual_name = "ephemeral0"
            },
            {
              device_name = "/dev/sdd"
              virtual_name = "ephemeral0"
            }
          ]
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_storage_unique_virtual_name
  ]
}

run "pre_check_launch_template_storage_instance_store_devices_conflicts_with_volume_config" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        storage = {
          additional_ebs_volumes = [
            {
              device_name = "/dev/sdc"
              virtual_name = "ephemeral0"

              encryption = {
                encrypted = true
              }
            }
          ]
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_storage_instance_store_devices_conflicts_with_volume_config
  ]
}

run "pre_check_launch_template_storage_type_value" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        storage = {
          additional_ebs_volumes = [
            {
              device_name = "/dev/sdc"
              volume_options = {
                type = "unexisting-type"
              }
            }
          ]
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_storage_type_value
  ]
}

run "pre_check_launch_template_storage_iops_only_if_type_supports_it" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        storage = {
          additional_ebs_volumes = [
            {
              device_name = "/dev/sdc"
              volume_options = {
                # sabemos que el tipo estandar no soporta especificar IOPS
                type = "standard"
                iops = 654
              }
            }
          ]
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_storage_iops_only_if_type_supports_it
  ]
}

run "pre_check_launch_template_storage_iops_to_storage_ratio" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        storage = {
          additional_ebs_volumes = [
            {
              device_name = "/dev/sdc"
              volume_options = {
                type = "io1"
                iops = 2000
                size = 4
              }
            }
          ]
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_storage_iops_to_storage_ratio
  ]
}

run "pre_check_launch_template_storage_kms_key_id_only_if_encrypted" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        storage = {
          additional_ebs_volumes = [
            {
              device_name = "/dev/sdc"
              
              encryption = {
                encrypted = false 
                kms_key_id = "mock-kms_key_id"
              }
            }
          ]
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_storage_kms_key_id_only_if_encrypted
  ]
}

run "launch_template_storage_assert" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        storage = {
          additional_ebs_volumes = [
            {
              device_name = "/dev/sdc"

              volume_options = {
                type = "io2" 
                iops = 400
                size = 20
              }
              
              encryption = {
                encrypted = true 
                kms_key_id = "mock-kms_key_id"
              }
            },
            {
              device_name = "/dev/sdd"
            }
          ]
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_launch_template_storage_kms_key_id_only_if_encrypted != null 
    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de almacenamiento de Launch Templates."
  }
}