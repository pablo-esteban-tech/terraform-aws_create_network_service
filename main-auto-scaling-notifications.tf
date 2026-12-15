##################################################
# AUTO SCALING - NOTIFICATIONS
##################################################

resource "aws_autoscaling_notification" "auto_scaling_notifications" {
  depends_on = [ 
    null_resource.pre_check_main_auto_scaling_complement
  ]

  for_each = local.auto_scaling_notifications_per_asg

  group_names = each.value.group_names

  notifications = each.value.events

  topic_arn = each.value.topic_arn
}