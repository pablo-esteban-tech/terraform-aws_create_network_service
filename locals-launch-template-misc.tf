locals {
  ##################################################
  # LAUNCH TEMPLATE - GENERAL
  ##################################################

  launch_template_iam_instance_profile_properties = [
    "name",
    "arn"
  ]

  ##################################################
  # LAUNCH TEMPLATE - NETWORK
  ##################################################

  launch_template_hostname_type_allowed_values = [
    "ip-name",
    "resource-name"
  ]
  
  ##################################################
  # LAUNCH TEMPLATE - STORAGE - ADDITIONAL VOLUMES
  ##################################################

  launch_template_volume_type_allowed_values = [
    "standard", 
    "gp2", 
    "gp3", 
    "io1", 
    "io2", 
    "sc1", 
    "st1"
  ]

  launch_template_volume_iops_allowed_values = [
    "gp3", 
    "io1", 
    "io2"
  ]

  ##################################################
  # LAUNCH TEMPLATE - STATE OPTIONS
  ##################################################

  launch_template_shutdown_behavior_allowed_values = [
    "stop", 
    "terminate"
  ]

  launch_template_automatic_recovery_allowed_values = [
    "default", 
    "disabled"
  ]

  ##################################################
  # LAUNCH TEMPLATE - MARKET OPTIONS
  ##################################################

  launch_template_market_type_allowed_values = [
    "spot"
  ]

  launch_template_market_options_instance_interruption_behavior_allowed_values = [
    "stop",
    "terminate",
    "hibernate"
  ]

  launch_template_market_options_request_type_allowed_values = [
    "one-time",
    "persistent"
  ]
}