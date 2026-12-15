locals {
  ##################################################
  # AUTO SCALING - SCHEDULES
  ##################################################

  # map donde se almacenan los schedules de cada ASG, por cada ASG, ademas se pulen los objetos para dejarlos listos para procesado posterior
  auto_scaling_schedules_per_asg = (
    (
      (
        ! var.validate_only 
      ) && (
        null_resource.pre_check_auto_scaling_schedule_recurrence_cron_expr_value != null
      )
    ) ?
      {
        for key, value in var.auto_scaling_config :
        key => {
          for key_sched, value_sched in value.schedule :
          key_sched => merge(
            value_sched,
            {
              auto_scaling_group_name = key
              schedule_name = key_sched
            }
          )
          # se descartan los eventos cuya fecha de inicio o fin esté en el pasado, si tienen valor
          if (
            (
              # se aceptan los eventos donde no se ha indicado una fecha de inicio, pero cuya fecha de fin sea o bien igual a la actual o bien posterior, o bien no tenga valor
              ( 
                value_sched.time.start_time_utc == null
              ) && (
                (
                  (
                    value_sched.time.end_time_utc == null
                  ) || (
                    (
                      value_sched.time.end_time_utc != null
                    ) && (
                      timecmp(
                        value_sched.time.end_time_utc, 
                        local.current_plantimestamp
                      ) >= 0
                    )
                  )
                )
              )
            ) || (
              # se aceptan los eventos donde se ha indicado una fecha de inicio y es igual o posterior a la actual, si la fecha de fin o bien no tiene valor, o bien es posterior a la fecha actual
              (
                value_sched.time.start_time_utc != null
              ) && (
                timecmp(
                  value_sched.time.start_time_utc, 
                  local.current_plantimestamp
                ) >= 0
              ) && (
                (
                  value_sched.time.end_time_utc == null
                ) || (
                  (
                    value_sched.time.end_time_utc != null
                  ) && (
                    timecmp(
                      value_sched.time.end_time_utc, 
                      local.current_plantimestamp
                    ) >= 0
                  )
                )
              )
            )
          )
        }
      }
    :
      {}
  )

  # un map donde los schedules se organizan con una estructura plana, es decir, no hay claves con los nombres de los ASGs, sino que las claves son la concatenacion del nombre del ASG, y el de cada schedule
  auto_scaling_schedules_map = merge([
    for key, value in local.auto_scaling_schedules_per_asg :
    {
      for key_sched, value_sched in value :
      "${join(
        "_",
        [
          key,
          key_sched
        ]
      )}" => value_sched
    }
  ]...)

  ##################################################
  # AUTO SCALING - SCHEDULES - OUTPUT
  ##################################################

  # map donde se disponen todos los schedules creados y se añaden algunas propiedades para facilitar la operacion con ellos
  output_auto_scaling_schedules_map = {
    for key, value in local.auto_scaling_schedules_map :
    key => merge(
      aws_autoscaling_schedule.auto_scaling_schedules[key],
      {
        auto_scaling_group_name = value.auto_scaling_group_name
        schedule_name = value.schedule_name
      }
    )
  }

  # map donde se exponen los mismos objetos que el map anterior, pero se organizan segun el ASG al que pertenecen
  output_auto_scaling_schedules_per_asg = {
    for key, value in local.auto_scaling_schedules_per_asg :
    key => {
      for key_sched, value_sched in value :
      key_sched => aws_autoscaling_schedule.auto_scaling_schedules[
        join(
          "_",
          [
            key,
            key_sched
          ]
        )
      ]
    }
  }
}