##################################################
# AUTO SCALING - SCHEDULE - CAPACITY
##################################################
 
resource "null_resource" "pre_check_auto_scaling_schedule_min_size_value" {
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_sched, value_sched in value.schedule : 
            false 
            if (
              value_sched.capacity.min_size < -1
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad schedule[*].capacity.min_size no tiene un valor correcto. Debe ser mayor o igual que -1"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_schedule_max_size_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_schedule_min_size_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_sched, value_sched in value.schedule : 
            false 
            if (
              value_sched.capacity.max_size < -1
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad schedule[*].capacity.max_size no tiene un valor correcto. Debe ser mayor o igual que -1"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_schedule_max_size_greater_than_min_size" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_schedule_max_size_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_sched, value_sched in value.schedule : 
            false 
            if (
              value_sched.capacity.max_size < value_sched.capacity.min_size
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, las propiedades schedule[*].capacity.max_size y schedule[*].capacity.min_size no son coherentes. La primera debe tener un valor igual o mayor a la segunda."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_schedule_desired_size_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_schedule_max_size_greater_than_min_size
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_sched, value_sched in value.schedule : 
            false 
            if (
              value_sched.capacity.desired_size < -1
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad schedule[*].capacity.desired_size no tiene un valor correcto. Debe ser mayor o igual que -1"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_schedule_desired_size_between_min_and_max_size" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_schedule_desired_size_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_sched, value_sched in value.schedule : 
            false 
            if (
              (
                value_sched.capacity.desired_size < value_sched.capacity.min_size
              ) || (
                value_sched.capacity.desired_size > value_sched.capacity.max_size
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad schedule[*].capacity.desired_size no tiene un valor correcto. Debe quedar dentro del rango establecido entre schedule[*].capacity.min_size y schedule[*].capacity.max_size ."
    }
  }
}

##################################################
# AUTO SCALING - SCHEDULE - TIME
##################################################

resource "null_resource" "pre_check_auto_scaling_schedule_start_time_utc_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_schedule_desired_size_between_min_and_max_size
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_sched, value_sched in value.schedule : 
            false 
            if (
              (
                value_sched.time.start_time_utc != null
              ) && (
                ! can(regex(
                  local.auto_scaling_schedule_time_utc_regex,
                  value_sched.time.start_time_utc
                ))
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad schedule[*].time.start_time_utc no tiene un valor correcto. Debe seguir la sintaxis: YYYY-MM-DDThh:mm:ssZ (e.g. 2021-06-01T00:00:00Z)"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_schedule_end_time_utc_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_schedule_start_time_utc_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_sched, value_sched in value.schedule : 
            false 
            if (
              (
                value_sched.time.end_time_utc != null
              ) && (
                ! can(regex(
                  local.auto_scaling_schedule_time_utc_regex,
                  value_sched.time.end_time_utc
                ))
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad schedule[*].time.end_time_utc no tiene un valor correcto. Debe seguir la sintaxis: YYYY-MM-DDThh:mm:ssZ (e.g. 2021-06-01T00:00:00Z)"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_schedule_start_time_before_end_time" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_schedule_end_time_utc_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_sched, value_sched in value.schedule : 
            false 
            if (
              (
                value_sched.time.end_time_utc != null
              ) && (
                value_sched.time.start_time_utc != null
              ) && (
                timecmp(
                  value_sched.time.start_time_utc,
                  value_sched.time.end_time_utc
                ) > 0
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad schedule[*].time.end_time_utc tiene una fecha anterior a schedule[*].time.start_time_utc . Para que schedule[*].time.end_time_utc . Esto no está permitido, la fecha de fin de un Schedule debe ser posterior o igual a la de inicio."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_schedule_recurrence_cron_expr_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_schedule_start_time_before_end_time
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_sched, value_sched in value.schedule : 
            false 
            if (
              (
                value_sched.time.recurrence_cron_expr != null
              ) && (
                ! can(regex(
                  local.auto_scaling_schedule_recurrence_cron_expr_regex,
                  value_sched.time.recurrence_cron_expr
                ))
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad schedule[*].time.recurrence_cron_expr no tiene un valor correcto. Debe seguir la sintaxis habitual de una expresión Cron."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_schedule_start_time_required_if_not_recurrence" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_schedule_recurrence_cron_expr_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_sched, value_sched in value.schedule : 
            false 
            if (
              (
                value_sched.time.recurrence_cron_expr == null
              ) && (
                value_sched.time.start_time_utc == null
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad schedule[*].time.start_time_utc necesita tener valor en caso de que no se haya querido configurar un Schedule recurrente, es decir, con su propiedad schedule[*].time.recurrence_cron_expr también sin valor."
    }
  }
}