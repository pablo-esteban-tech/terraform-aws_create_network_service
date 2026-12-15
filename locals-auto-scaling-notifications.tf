locals {
  ##################################################
  # AUTO SCALING - NOTIFICATIONS
  ##################################################

  # map donde se almacenan las propiedades de cada ASG donde se haya declarado, por cada ASG, ademas se pulen los objetos para dejarlos listos para procesado posterior
  auto_scaling_notifications_per_asg = (
    var.validate_only == false ?
      {
        for key, value in var.auto_scaling_config :
        key => {
          group_names = [key]

          events = value.notifications.events

          topic_arn = value.notifications.topic_arn
        }
        # solamente se incluyen en el map aquellos ASGs que tengan al menos un evento indicado
        if (
          length(value.notifications.events) > 0
        )
      }
    :
      {}
  )

  ##################################################
  # AUTO SCALING - NOTIFICATIONS - OUTPUT
  ##################################################

  # map donde se disponen todos los recursos de notificacion, y las claves son el nombre del ASG al que pertenecen
  output_auto_scaling_notifications_per_asg = aws_autoscaling_notification.auto_scaling_notifications
}