##################################################
# AUTO SCALING - NOTIFICATIONS
##################################################
 
resource "null_resource" "pre_check_auto_scaling_notifications_events_value" {
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for i in value.notifications.events : 
            false 
            if (
              ! contains(
              local.auto_scaling_notifications_events_allowed_values,
              i
            )
            )
          ]
          if (
            value.notifications != null
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, el list notifications.events no tiene un valor correcto en alguna de sus posiciones. Los valores permitidos son: ${join(",",local.auto_scaling_notifications_events_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_notifications_topic_arn_only_when_events_has_values" {
  depends_on = [
    null_resource.pre_check_auto_scaling_notifications_events_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.auto_scaling_config :
          false
          if (
            (
              value.notifications != null
            ) && (
              length(value.notifications.events) > 0
            ) && (
              value.notifications.topic_arn == null
            )
          ) || (
            (
              value.notifications != null
            ) && (
              length(value.notifications.events) == 0
            ) && (
              value.notifications.topic_arn != null
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad notifications.topic_arn solo puede tener valor cuando el list notifications.events tiene el menos una posición, y en ese caso debe tener valor."
    }
  }
}