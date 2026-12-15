##################################################
# VALIDATION - LAUNCH TEMPLATE - NETWORK - SSH KEYS
##################################################

mock_provider "aws" {}

test {
  parallel = true
}

variables {
  launch_template_new_ssh_key_config = {
    ssh_key_1 = {
      public_key = "mock-public-key"
      algorithm = "rsa"
    }
  }
}

run "pre_check_launch_template_ssh_keys_new_names_not_conflict_with_existing" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        key_pair_options = {
          existing = {
            key_name = "ssh_key_1"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_ssh_keys_new_names_not_conflict_with_existing
  ]
}

run "pre_check_launch_template_ssh_keys_not_both_new_and_existing_specified" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        key_pair_options = {
          existing = {
            key_name = "mock_key_name"
          }

          new = {
            key_name = "mock_key_name"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_ssh_keys_not_both_new_and_existing_specified
  ]
}

run "pre_check_launch_template_ssh_keys_new_names_declared" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        key_pair_options = {
          new = {
            key_name = "unexisting_key_name"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_ssh_keys_new_names_declared
  ]
}

run "launch_template_ssh_keys_assert" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        key_pair_options = {
          new = {
            key_name = "ssh_key_1"
          }
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_launch_template_ssh_keys_new_names_declared != null 
    error_message = "TEST ERROR: Ha habido algún problema en la validación de la declaración de nuevas claves SSH a ser utilizadas por Launch Templates."
  }
}