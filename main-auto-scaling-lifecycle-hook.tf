##################################################
# AUTO SCALING - LIFECYCLE HOOKS
##################################################

resource "aws_autoscaling_lifecycle_hook" "auto_scaling_lifecycle_hooks" {
  depends_on = [ 
    null_resource.pre_check_main_auto_scaling_complement
  ]

  for_each = local.auto_scaling_common_lifecycle_hooks_per_hook

  name = each.value.lifecycle_hook_name
  autoscaling_group_name = each.value.auto_scaling_group_name

  lifecycle_transition = each.value.lifecycle_transition

  default_result = each.value.timeout_or_failure_result

  heartbeat_timeout = each.value.timeout_seconds

  notification_metadata = each.value.notification.metadata
  notification_target_arn = each.value.notification.target_arn
  role_arn = each.value.notification.role_arn
}