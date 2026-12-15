##################################################
# AUTO SCALING - SCHEDULES
##################################################

resource "aws_autoscaling_schedule" "auto_scaling_schedules" {
  depends_on = [ 
    null_resource.pre_check_main_auto_scaling_complement
  ]

  for_each = local.auto_scaling_schedules_map

  autoscaling_group_name = each.value.auto_scaling_group_name
  scheduled_action_name = each.value.schedule_name

  ##################################################
  # CAPACITY
  ##################################################

  min_size = each.value.capacity.min_size
  max_size = each.value.capacity.max_size
  desired_capacity = each.value.capacity.desired_size

  ##################################################
  # TIME
  ##################################################

  start_time = each.value.time.start_time_utc
  end_time = each.value.time.end_time_utc

  recurrence = each.value.time.recurrence_cron_expr
  time_zone = each.value.time.recurrence_expr_time_zone
}