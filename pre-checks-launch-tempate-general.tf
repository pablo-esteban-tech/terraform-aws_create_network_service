##################################################
# LAUNCH TEMPLATE - GENERAL
##################################################

resource "null_resource" "pre_check_launch_template_iam_instance_profile_iam_conflicts_with_name" {
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.launch_template_config :
          false 
          if (
            (
              value.iam_instance_profile != null
            ) && (
              length([
                for i in local.launch_template_iam_instance_profile_properties :
                true 
                if (
                  value.iam_instance_profile[i] != null
                )
              ]) != 1
            )
          )
        ],
        false
      )

      error_message = "ERROR: en la configuración de iam_instance_profile para alguna de las Launch Templates, o bien se ha dado valor tanto a iam_instance_profile.name como a iam_instance_profile.arn , o no se ha dado valor a ninguno. En caso de indicar iam_instance_profile , es necesario dar valor a una de las dos propiedades, pero no ambas."
    }
  }
}
