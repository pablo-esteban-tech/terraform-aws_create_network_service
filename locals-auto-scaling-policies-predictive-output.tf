locals {
  ##################################################
  # AUTO SCALING - SCALING - POLICIES - PREDICTIVE SCALING - OUTPUT
  ##################################################

  # map con las politicas de autoescalado que usan predictive_scaling, donde las claves son los nombres completos de dichas politicas (concatenacion del nombre del ASG y el de la politica) y apuntan a los objetos devueltos por los recursos del proveedor AWS
  output_auto_scaling_policies_predictive_scaling_map = {
    for key, value in local.auto_scaling_policies_predictive_scaling_map :
    key => merge(
      aws_autoscaling_policy.auto_scaling_policies_predictive_scaling[key],
      {
        # este es el nombre de la politica, sin incluir el nombre del ASG al que pertenece
        policy_name = aws_autoscaling_policy.auto_scaling_policies_predictive_scaling[key].name

        # este es el nombre de la politica, incluyendo el nombre del ASG al que pertenece
        policy_compolete_name = key
      }
    )
  }


  # preparacion para local.output_auto_scaling_policies_predictive_scaling_per_asg
  __output_auto_scaling_policies_predictive_scaling_per_asg = {
    for key, value in local.output_auto_scaling_policies_predictive_scaling_map :
    value.autoscaling_group_name => {
      "${value.policy_name}" = local.output_auto_scaling_policies_predictive_scaling_map[key]
    }...
  }

  # map similar a local.output_auto_scaling_policies_predictive_scaling_map , pero los objetos de las politicas se organizan en un map por cada ASG
  # las claves son los nombres de los ASGs, y apuntan a maps con los nombres cortos de las politicas
  output_auto_scaling_policies_predictive_scaling_per_asg = {
    for key, value in local.__output_auto_scaling_policies_predictive_scaling_per_asg :
    key => merge(value...)
  }
}