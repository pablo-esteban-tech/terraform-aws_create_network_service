##################################################
# VALIDATION - LAUNCH TEMPLATE - NETWORK
##################################################

mock_provider "aws" {}

test {
  parallel = true
}

variables {
}

run "pre_check_launch_template_hostname_type_value" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        hostname_type = "random-value"
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_launch_template_hostname_type_value
  ]
}

run "launch_template_network_assert" {
  command = plan

  variables {
    launch_template_config = {
      launch_template_1 = {
        ami = "mock-ami"
        instance_type = "mock-instance_type"

        hostname_type = "resource-name"
      }
    }
  }

  assert {
    condition = null_resource.pre_check_launch_template_hostname_type_value != null 
    error_message = "TEST ERROR: Ha habido algún problema en la validación de la propiedad hostname_type de Launch Templates."
  }
}