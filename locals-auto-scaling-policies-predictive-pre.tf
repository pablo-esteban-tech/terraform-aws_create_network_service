locals {
  ##################################################
  # AUTO SCALING - SCALING - POLICIES - PREDICTIVE SCALING
  ##################################################

  # map donde se almacenan todas las politicas de autoescalado predictivas. Las claves son los nombres de los ASGs, que apuntan a maps con las politicas, organizadas por nombre
  __auto_scaling_policies_predictive_scaling_per_asg = {
    for key, value in var.auto_scaling_config :
    key => {
      for key_pol, value_pol in value.policies.predictive_policies :
      key_pol => value_pol
    }
  }

  # map que almacena las politicas de autoescalado predictivas, donde las claves son una concatenacion: <nombre_asg>_<nombre_politica>
  __auto_scaling_policies_predictive_scaling_map = merge([
    for key, value in local.__auto_scaling_policies_predictive_scaling_per_asg : 
    {
      for key_pol, value_pol in value : 
      "${
        join(
          "_",
          [
            key,
            key_pol
          ]
        )
      }" => merge(
        value_pol,
        {
          auto_scaling_group_name = key
          policy_name = key_pol
        }
      )
    }
  ]...)
}