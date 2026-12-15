##################################################
# VALIDATION - AUTO SCALING - NOTIFICATIONS
##################################################
 
mock_provider "aws" {}

test { 
  parallel = true
} 

variables {
  launch_template_config = {
    launch_template_1 = {
      ami = "mock-ami"
      instance_type = "mock-instance_type"

      networking = {
        security_groups = {
          sg1 = {
            id = "mock-sg-id"
          }
        }
      }
    }
  }
}

run "pre_check_auto_scaling_notifications_events_value" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        notifications = {
          events = [
            "invalid-events"
          ]
        }

        placement = {
          subnets = {
            subn1 = {
              id = "subn1"
            }
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_notifications_events_value
  ]
}

run "pre_check_auto_scaling_notifications_topic_arn_only_when_events_has_values" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        notifications = {
          topic_arn = "arn:aws:sns:us-west-2:123456789012:mock-topic"
        }

        placement = {
          subnets = {
            subn1 = {
              id = "subn1"
            }
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }
        }
      }
    }
  }

  expect_failures = [ 
    null_resource.pre_check_auto_scaling_notifications_topic_arn_only_when_events_has_values
  ]
}

run "auto_scaling_notifications_assert" {
  command = plan

  variables {
    auto_scaling_config = {
      asg1 = {
        capacity = {
          max_size = 4
          min_size = 2
        }

        notifications = {
          events = [
            "autoscaling:EC2_INSTANCE_LAUNCH_ERROR"
          ]
          topic_arn = "arn:aws:sns:us-west-2:123456789012:mock-topic"
        }

        placement = {
          subnets = {
            subn1 = {
              id = "subn1"
            }
          }
        }

        instance_config = {
          launch_template = {
            name = "launch_template_1"
          }
        }
      }
    }
  }

  assert {
    condition = null_resource.pre_check_auto_scaling_notifications_topic_arn_only_when_events_has_values != null 

    error_message = "TEST ERROR: Ha habido algún problema en la validación de las propiedades de notificaciones de ASGs."
  }
}