##################################################
# LOAD BALANCER - LOGGING
##################################################

resource "null_resource" "pre_check_load_balancer_logging_access_logs_bucket_with_value_if_enabled" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_alb_config_conflicts_with_nlb_config
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (              
              value.logging_config.access_logs.bucket == null
            ) && (
              value.logging_config.access_logs.enabled
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta. Si los access logs están habilitados, a través de logging_config.access_logs.enabled = true , debe indicarse un bucket S3 donde almacenar los logs, a través de logging_config.access_logs.bucket ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_logging_access_logs_prefix_regex" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_logging_access_logs_bucket_with_value_if_enabled
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              can(regex(
                local.load_balancer_logging_prefix_regex,
                value.logging_config.access_logs.prefix
              ))
            ) && (
              value.logging_config.access_logs.prefix != null
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta. Si en los access logs se configura un prefijo, a través de logging_config.access_logs.prefix , debe indicarse una string que ni comience ni termine con / ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_logging_connection_logs_bucket_with_value_if_enabled" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_logging_access_logs_prefix_regex
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (              
              value.logging_config.connection_logs.bucket == null
            ) && (
              value.logging_config.connection_logs.enabled
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta. Si los access logs están habilitados, a través de logging_config.connection_logs.enabled = true , debe indicarse un bucket S3 donde almacenar los logs, a través de logging_config.connection_logs.bucket ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_logging_connection_logs_prefix_regex" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_logging_connection_logs_bucket_with_value_if_enabled
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              can(regex(
                local.load_balancer_logging_prefix_regex,
                value.logging_config.connection_logs.prefix
              ))
            ) && (
              value.logging_config.connection_logs.prefix != null
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta. Si en los connection logs se configura un prefijo, a través de logging_config.connection_logs.prefix , debe indicarse una string que ni comience ni termine con / ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_logging_health_check_logs_only_on_alb" {
  depends_on = [
    null_resource.pre_check_load_balancer_logging_connection_logs_prefix_regex
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              value.application_lb_config == null
            ) && (
              (
                value.logging_config.health_check_logs.enabled
              ) || (
                value.logging_config.health_check_logs.bucket != null
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado configuración para el logging de health checks a través de logging_config.health_check_logs , un un Load Balancer que no es ALB. Esto no está permitido, la configuración de health check logs es exclusiva para ALBs."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_logging_health_check_logs_bucket_with_value_if_enabled" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_logging_health_check_logs_only_on_alb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (              
              value.logging_config.health_check_logs.bucket == null
            ) && (
              value.logging_config.health_check_logs.enabled
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta. Si los access logs están habilitados, a través de logging_config.health_check_logs.enabled = true , debe indicarse un bucket S3 donde almacenar los logs, a través de logging_config.health_check_logs.bucket ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_logging_health_check_logs_prefix_regex" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_logging_health_check_logs_bucket_with_value_if_enabled
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.load_balancing_config : 
          false 
          if (
            (
              can(regex(
                local.load_balancer_logging_prefix_regex,
                value.logging_config.health_check_logs.prefix
              ))
            ) && (
              value.logging_config.health_check_logs.prefix != null
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, se ha proporcionado una configuración incorrecta. Si en los healthcheck logs se configura un prefijo, a través de logging_config.health_check_logs.prefix , debe indicarse una string que ni comience ni termine con / ."
    }
  }
}