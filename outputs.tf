##################################################
# LAUNCH TEMPLATES
##################################################

output "launch_templates" {
  value = local.output_launch_templates_map
}

output "launch_template_ssh_keys" {
  value = local.output_launch_template_ssh_keys_map
}

##################################################
# AUTO SCALING - MAIN
##################################################

output "auto_scaling_groups" {
  value = local.output_auto_scaling_groups_map
}

##################################################
# AUTO SCALING - LIFECYCLE HOOKS
##################################################

output "auto_scaling_common_lifecycle_hooks" {
  value = local.output_auto_scaling_common_lifecycle_hooks_map
}

output "auto_scaling_common_lifecycle_hooks_per_asg" {
  value = local.output_auto_scaling_common_lifecycle_hooks_per_asg
}

##################################################
# AUTO SCALING - NOTIFICATIONS
##################################################

output "auto_scaling_notifications_per_asg" {
  value = local.output_auto_scaling_notifications_per_asg
}

##################################################
# AUTO SCALING - SCHEDULES
##################################################

output "auto_scaling_schedule" {
  value = local.output_auto_scaling_schedules_map
}

output "auto_scaling_schedules_per_asg" {
  value = local.output_auto_scaling_schedules_per_asg
}

##################################################
# AUTO SCALING - SCALE - POLICIES - SIMPLE SCALING
##################################################

output "auto_scaling_policies_simple_scaling" {
  value = local.output_auto_scaling_policies_simple_scaling_map
}

output "auto_scaling_policies_simple_scaling_per_asg" {
  value = local.output_auto_scaling_policies_simple_scaling_per_asg
}

##################################################
# AUTO SCALING - SCALE - POLICIES - STEP SCALING
##################################################

output "auto_scaling_policies_step_scaling" {
  value = local.output_auto_scaling_policies_step_scaling_map
}

output "auto_scaling_policies_step_scaling_per_asg" {
  value = local.output_auto_scaling_policies_step_scaling_per_asg
}

##################################################
# AUTO SCALING - SCALE - POLICIES - TARGET TRACKING SCALING
##################################################

output "auto_scaling_policies_target_tracking_scaling" {
  value = local.output_auto_scaling_policies_target_tracking_scaling_map
}

output "auto_scaling_policies_target_tracking_scaling_per_asg" {
  value = local.output_auto_scaling_policies_target_tracking_scaling_per_asg
}

##################################################
# AUTO SCALING - SCALE - POLICIES - ALL
##################################################

output "auto_scaling_policies" {
  value = local.output_auto_scaling_policies_map
}

output "auto_scaling_policies_per_asg_classified" {
  value = local.output_auto_scaling_policies_per_asg_classified
}

output "auto_scaling_policies_per_asg" {
  value = local.output_auto_scaling_policies_per_asg
}

##################################################
# AUTO SCALING - SCALE - POLICIES - PREDICTIVE SCALING
##################################################

output "auto_scaling_policies_predictive_scaling" {
  value = local.output_auto_scaling_policies_predictive_scaling_map
}

output "auto_scaling_policies_predictive_scaling_per_asg" {
  value = local.output_auto_scaling_policies_predictive_scaling_per_asg
}

##################################################
# TARGET GROUP - MAIN
##################################################

output "target_groups" {
  value = local.output_target_groups_map
}

output "target_groups_linked_to_nlb" {
  value = local.output_target_groups_linked_to_nlb_map
}

output "target_groups_linked_to_alb" {
  value = local.output_target_groups_linked_to_alb_map
}

output "target_groups_per_lb" {
  value = local.output_target_groups_per_lb
}

output "target_groups_linked_to_nlb_per_lb" {
  value = local.output_target_groups_linked_to_nlb_per_lb
}

output "target_groups_linked_to_alb_per_lb" {
  value = local.output_target_groups_linked_to_alb_per_lb
}

##################################################
# TARGET GROUP - TARGET CONFIG - ATTACHMENT - INSTANCES
##################################################

output "target_groups_instance_attachment" {
  value = local.output_target_groups_instance_attachment_map
}

output "target_groups_instance_attachment_per_tg" {
  value = local.output_target_groups_instance_attachment_per_tg
}

##################################################
# TARGET GROUP - TARGET CONFIG - ATTACHMENT - ASG
##################################################

output "target_groups_asg_attachment" {
  value = local.output_target_groups_asg_attachment_map
}

output "target_groups_asg_attachment_per_tg" {
  value = local.output_target_groups_asg_attachment_per_tg
}

##################################################
# LOAD BALANCER
##################################################

output "load_balancers" {
  value = nonsensitive(local.output_load_balancers_map)
}

output "application_load_balancers" {
  value = nonsensitive(local.output_application_load_balancers_map)
}

output "network_load_balancers" {
  value = nonsensitive(local.output_network_load_balancers_map)
}

##################################################
# LOAD BALANCER - LISTENERS
##################################################

output "load_balancer_listeners" {
  value = nonsensitive(local.output_load_balancer_listeners_map)
}

output "load_balancer_listeners_per_lb" {
  value = nonsensitive(local.output_load_balancer_listeners_per_lb_map)
}

##################################################
# LOAD BALANCER - LISTENERS - ALB
##################################################

output "application_load_balancer_listeners" {
  value = nonsensitive(local.output_application_load_balancer_listeners_map)
}

output "application_load_balancer_listeners_per_lb" {
  value = nonsensitive(local.output_application_load_balancer_listeners_per_lb_map)
}

##################################################
# LOAD BALANCER - LISTENERS - NLB
##################################################

output "network_load_balancer_listeners" {
  value = nonsensitive(local.output_network_load_balancer_listeners_map)
}

output "network_load_balancer_listeners_per_lb" {
  value = nonsensitive(local.output_network_load_balancer_listeners_per_lb_map)
}

##################################################
# LOAD BALANCER - LISTENERS - RULES - ALB
##################################################

output "application_load_balancer_listener_additional_rules" {
  value = nonsensitive(local.output_application_load_balancer_listener_additional_rules_map)
}

output "application_load_balancer_listener_additional_rules_per_listener" {
  value = nonsensitive(local.output_application_load_balancer_listener_additional_rules_per_listener_map)
}

##################################################
# LOAD BALANCER - DNS RECORDS
##################################################

output "load_balancer_dns_record" {
  value = local.output_load_balancer_dns_record_map
}
