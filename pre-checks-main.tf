# este recurso se usa para agrupar todos los pre checks que se realizan, y que todos los recursos de aws dependan de éste. De esa manera que no se crea ningun recurso útil antes de que todas las comprobaciones se hayan realizado

##################################################
# LAUNCH TEMPLATES - SSH KEYS
##################################################

resource "null_resource" "pre_check_main_launch_template_ssh_keys_validate" {
  depends_on = [
    null_resource.pre_check_launch_template_ssh_keys_new_names_declared
  ]
}

resource "null_resource" "pre_check_main_launch_template_ssh_keys" {
  depends_on = [
    null_resource.pre_check_launch_template_ssh_keys_new_names_declared,
    module.launch_template_ssh_keys_validate
  ]
}

##################################################
# LAUNCH TEMPLATES
##################################################

resource "null_resource" "pre_check_main_launch_template_pre_checks" {
  depends_on = [
    null_resource.pre_check_launch_template_iam_instance_profile_iam_conflicts_with_name,
    null_resource.pre_check_launch_template_storage_kms_key_id_only_if_encrypted,
    null_resource.pre_check_launch_template_cpu_options_threads_per_core_value,
    null_resource.pre_check_launch_template_automatic_recovery_value,
    null_resource.pre_check_launch_template_market_options_spot_opts_request_type_persistent_shutdown_behavior_value,
    null_resource.pre_check_launch_template_hostname_type_value,
    null_resource.pre_check_main_launch_template_ssh_keys
  ]
}

resource "null_resource" "pre_check_main_launch_template" {
  depends_on = [
    null_resource.pre_check_main_launch_template_pre_checks,
    time_static.launch_template_creation,
    time_static.launch_template_modification
  ]
}

##################################################
# AUTO SCALING - MAIN
##################################################

resource "null_resource" "pre_check_main_auto_scaling_pre_checks" {
  depends_on = [
    null_resource.pre_check_auto_scaling_instance_maintenance_policy_max_healthy_percentage_value,
    null_resource.pre_check_auto_scaling_policies_simple_scaling_min_magnitude_only_when_percentchangeincapacity_type,
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_metric_stat_value,
    null_resource.pre_check_auto_scaling_policies_step_scaling_upper_bound_greater_than_lower_bound,
    null_resource.pre_check_auto_scaling_policies_step_scaling_min_magnitude_only_when_percentchangeincapacity_type,
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_stat_value,
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_metric_stat_value,
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_metric_stat_value,
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_lb_name_is_attached,
    null_resource.pre_check_auto_scaling_instance_refresh_standby_instances_value,
    null_resource.pre_check_auto_scaling_lifecycle_hook_only_one_initial_hook,
    null_resource.pre_check_auto_scaling_notifications_topic_arn_only_when_events_has_values,
    null_resource.pre_check_auto_scaling_schedule_start_time_required_if_not_recurrence,
    null_resource.pre_check_auto_scaling_misc_max_50_tags,
    null_resource.pre_check_auto_scaling_placement_subnets_id_unique,
    null_resource.pre_check_auto_scaling_capacity_distribution_strategy_value
  ]
}

resource "null_resource" "pre_check_main_auto_scaling" {
  depends_on = [
    null_resource.pre_check_main_auto_scaling_pre_checks,
    aws_launch_template.launch_templates,
    time_static.auto_scaling_creation,
    time_static.auto_scaling_modification
  ]
}

resource "null_resource" "pre_check_main_auto_scaling_complement" {
  depends_on = [
    null_resource.pre_check_main_auto_scaling,
    aws_autoscaling_group.auto_scaling_groups
  ]
}

##################################################
# AUTO SCALING - SCALING - POLICIES
##################################################

resource "null_resource" "pre_check_main_auto_scaling_policies_simple_scaling_alarms" {
  depends_on = [
    null_resource.pre_check_main_auto_scaling_complement,
    aws_autoscaling_policy.auto_scaling_policies_simple_scaling
  ]
}

resource "null_resource" "pre_check_main_auto_scaling_policies_step_scaling_alarms" {
  depends_on = [
    null_resource.pre_check_main_auto_scaling_complement,
    aws_autoscaling_policy.auto_scaling_policies_step_scaling
  ]
}

##################################################
# TARGET GROUPS
##################################################

resource "null_resource" "pre_check_main_target_group_pre_checks" {
  depends_on = [
    null_resource.pre_check_all_target_groups_attached,
    null_resource.pre_check_target_group_target_config_attachment_asg_names_valid,
    null_resource.pre_check_target_group_lb_config_stickiness_cookie_duration_value,
  ]
}

resource "null_resource" "pre_check_main_target_group" {
  depends_on = [
    null_resource.pre_check_main_target_group_pre_checks,
    null_resource.pre_check_main_auto_scaling,
    time_static.target_group_creation,
    time_static.target_group_modification
  ]
}

resource "null_resource" "pre_check_main_target_group_complement" {
  depends_on = [
    null_resource.pre_check_main_target_group,
    aws_lb_target_group.target_groups
  ]
}
 
##################################################
# LOAD BALANCERS
##################################################

resource "null_resource" "pre_check_main_load_balancer_pre_checks" {
  depends_on = [
    null_resource.pre_check_load_balancer_alb_config_conflicts_with_nlb_config,
    null_resource.pre_check_load_balancer_listener_rules_transform_url_rewrite_replace_value,
    null_resource.pre_check_load_balancer_security_at_least_one_sg,
    null_resource.pre_check_load_balancer_network_client_keep_alive_value,
    null_resource.pre_check_load_balancer_alb_config_xff_header_processing_mode_value,
    null_resource.pre_check_load_balancer_logging_health_check_logs_prefix_regex,
    null_resource.pre_check_load_balancer_nlb_config_secondary_ips_auto_assigned_per_subnet_value,
    null_resource.pre_check_load_balancer_dns_record_ttl_only_if_cname_type,
  ]
}

resource "null_resource" "pre_check_main_load_balancer" {
  depends_on = [
    null_resource.pre_check_main_load_balancer_pre_checks,
    null_resource.pre_check_main_target_group,
    data.http.load_balancer_listener_fixed_response_rules_message_body_web_content,
    data.aws_route53_zone.load_balancer_dns_record_hosted_zone,
    time_static.load_balancer_creation,
    time_static.load_balancer_modification
  ]
}

resource "null_resource" "pre_check_main_load_balancer_complement" {
  depends_on = [
    null_resource.pre_check_main_load_balancer,
    aws_lb.application_load_balancers,
    aws_lb.network_load_balancers
  ]
}

    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.,
    # null_resource.
