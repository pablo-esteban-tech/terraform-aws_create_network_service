locals {
  ##################################################
  # AUTO SCALING GROUP
  ##################################################

  # map con los ASGs donde se perfilan la mayoria de sus propiedades, las claves son los nombres de los ASGs y los valores, los objetos creados para los recursos autoscaling_group
  __auto_scaling_groups_map = (
    null_resource.pre_check_auto_scaling_instance_mixed_distribution_spot_added_capacity_rebalance_only_when_allocation_strategy_not_lowest_price != null ?
      {
        for key, value in var.auto_scaling_config :
        key => {
          ##################################################
          # AUTO SCALING GROUP - CAPACITY
          ##################################################

          capacity = merge(
            value.capacity,
            {
              desired_capacity_type = "units"
            }
          )

          ##################################################
          # AUTO SCALING GROUP - GENERAL SCALING
          ##################################################

          scaling = merge(
            value.scaling,
            {
              # como esta propiedad se mapea a un bloque dinamico, si en los valores de entrada vale null, el valor a pasarle al bloque dinamico es un array vacio [], y si vale algo, encapsulamos el valor en un array 
              instance_maintenance_policy = (
                value.scaling.instance_maintenance_policy != null ?
                  [
                    value.scaling.instance_maintenance_policy
                  ]
                :
                  []
              )
            }
          )

          ##################################################
          # AUTO SCALING GROUP - PLACEMENT
          ##################################################

          placement = {
            subnets_map = value.placement.subnets
            subnet_ids = [
              for key, value in value.placement.subnets :
              value.id
            ]
          }

          ##################################################
          # AUTO SCALING GROUP - INSTANCE CONFIG
          ##################################################

          instance_config = merge(
            value.instance_config,
            {
              # valor que es pasado al bloque launch_template a traves de un bloque dinamico. Este valor decide si el bloque dinamico da una vuelta o ninguna, en base a si se da valor a mixed_instances (en ese caso el bloque launch_template no debe tener valor) o no
              launch_template_block_enabled = (
                value.instance_config.mixed_instances != null ?
                  []
                :
                  [1]
              )

              # valor que es pasado al bloque mixed_instances_policy a traves de un bloque dinamico. Este valor decide si el bloque dinamico da una vuelta o ninguna, en base a si se da valor a mixed_instances (en ese caso el bloque mixed_instances_policy debe tener valor) o no
              # ademas se definen dentro la arquitectura a usar para los bloques override
              mixed_instances_policy_block_enabled = (
                value.instance_config.mixed_instances != null ?
                  [
                    {
                      # para obtener la información a ser pasada a los bloques override, depende de si se han indicado de manera fija los tipos de instancia a utilizar, a traves de types, o si se han indicado por atributos, a traves de requirements
                      override = (
                        (
                          (
                            value.instance_config.mixed_instances != null
                          ) && (
                            value.instance_config.mixed_instances.specification != null
                          )
                        ) ?
                          value.instance_config.mixed_instances.specification.types != null ?
                            [
                              for i in value.instance_config.mixed_instances.specification.types :
                              merge(
                                i,
                                {
                                  requirements = []
                                }
                              )
                            ]
                          :
                            value.instance_config.mixed_instances.specification.requirements != null ? 
                              (
                                # como requirements es un objeto, debemos encapsularlo en un array para que el bloque dinamico de una vuelta
                                tolist([
                                  {
                                    type = null
                                    weighted_capacity = null
                                    # se pulen algunos de los objetos de requirements para que sean aptos para ser procesados por bloques dinamicos, ancapsulandolos en arrays
                                    requirements = [
                                      merge(
                                        value.instance_config.mixed_instances.specification.requirements,
                                        {
                                          memory = merge(
                                            value.instance_config.mixed_instances.specification.requirements.memory,
                                            {
                                              gib_per_cpu = (
                                                value.instance_config.mixed_instances.specification.requirements.memory.gib_per_cpu != null ?
                                                  [
                                                    value.instance_config.mixed_instances.specification.requirements.memory.gib_per_cpu
                                                  ]
                                                :
                                                  []
                                              )
                                            }
                                          )

                                          accelerator = merge(
                                            value.instance_config.mixed_instances.specification.requirements.accelerator,
                                            {
                                              count = (
                                                value.instance_config.mixed_instances.specification.requirements.accelerator.count != null ?
                                                  [
                                                    value.instance_config.mixed_instances.specification.requirements.accelerator.count
                                                  ]
                                                :
                                                  []
                                              )

                                              memory_mib = (
                                                value.instance_config.mixed_instances.specification.requirements.accelerator.memory_mib != null ?
                                                  [
                                                    value.instance_config.mixed_instances.specification.requirements.accelerator.memory_mib
                                                  ]
                                                :
                                                  []
                                              )
                                            }
                                          )

                                          ebs_bandwidth_mbps = (
                                            value.instance_config.mixed_instances.specification.requirements.ebs_bandwidth_mbps != null ?
                                              [
                                                value.instance_config.mixed_instances.specification.requirements.ebs_bandwidth_mbps
                                              ]
                                            :
                                              []
                                          )

                                          local_storage = merge(
                                            value.instance_config.mixed_instances.specification.requirements.local_storage,
                                            {
                                              total_size_gb = (
                                                value.instance_config.mixed_instances.specification.requirements.local_storage.total_size_gb != null ?
                                                  [
                                                    value.instance_config.mixed_instances.specification.requirements.local_storage.total_size_gb
                                                  ]
                                                :
                                                  []
                                              )
                                            }
                                          )

                                          network = merge(
                                            value.instance_config.mixed_instances.specification.requirements.network,
                                            {
                                              bandwidth_gbps = (
                                                value.instance_config.mixed_instances.specification.requirements.network.bandwidth_gbps != null ?
                                                  [
                                                    value.instance_config.mixed_instances.specification.requirements.network.bandwidth_gbps
                                                  ]
                                                :
                                                  []
                                              )

                                              interface_count = (
                                                value.instance_config.mixed_instances.specification.requirements.network.interface_count != null ?
                                                  [
                                                    value.instance_config.mixed_instances.specification.requirements.network.interface_count
                                                  ]
                                                :
                                                  []
                                              )
                                            }
                                          )

                                          spot_max_price = merge(
                                            value.instance_config.mixed_instances.specification.requirements.spot_max_price,
                                            {
                                              percentage_of_on_demand_optimal_price = (
                                                value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_of_on_demand_optimal_price != null ?
                                                  (
                                                    # si esta propiedad vale la clausula disabled, se traduce a 999999, de lo contrario se pasa el número que se haya dado como valor, convertido en numero
                                                    value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_of_on_demand_optimal_price == "disabled" ?
                                                      999999
                                                    :
                                                      tonumber(value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_of_on_demand_optimal_price)
                                                  )
                                                :
                                                  null
                                              )

                                              percentage_over_spot_lowest_price = (
                                                value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_over_spot_lowest_price != null ?
                                                  (
                                                    # si esta propiedad vale la clausula disabled, se traduce a 999999, de lo contrario se pasa el número que se haya dado como valor, convertido en numero
                                                    value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_over_spot_lowest_price == "disabled" ?
                                                      999999
                                                    :
                                                      tonumber(value.instance_config.mixed_instances.specification.requirements.spot_max_price.percentage_over_spot_lowest_price)
                                                  )
                                                :
                                                  null
                                              )
                                            }
                                          )

                                          on_demand_max_price = merge(
                                            value.instance_config.mixed_instances.specification.requirements.on_demand_max_price,
                                            {
                                              percentage_over_lowest_price = (
                                                value.instance_config.mixed_instances.specification.requirements.on_demand_max_price.percentage_over_lowest_price != null ?
                                                  (
                                                    # si esta propiedad vale la clausula disabled, se traduce a 999999, de lo contrario se pasa el número que se haya dado como valor, convertido en numero
                                                    value.instance_config.mixed_instances.specification.requirements.on_demand_max_price.percentage_over_lowest_price == "disabled" ?
                                                      999999
                                                    :
                                                      tonumber(value.instance_config.mixed_instances.specification.requirements.on_demand_max_price.percentage_over_lowest_price)
                                                  )
                                                :
                                                  null
                                              )
                                            }
                                          )
                                        }
                                      )
                                    ]
                                  }
                                ])
                              )
                            :
                              []
                        :
                          []
                      )

                      # para obtener la información a ser pasada al bloque instances_distribution, depende de si se le ha dado valor en los valores de entrada
                      # ademas se pulen algunas propiedades
                      distribution = (
                        value.instance_config.mixed_instances.distribution != null ?
                          [
                            merge(
                              value.instance_config.mixed_instances.distribution,
                              {
                                spot_added_capacity = merge(
                                  value.instance_config.mixed_instances.distribution.spot_added_capacity,
                                  {
                                    # en caso de que instance_pools no tenga valor, y allocation_strategy valga lowest-price, el valor por defecto es 2
                                    instance_pools = (
                                      value.instance_config.mixed_instances.distribution.spot_added_capacity.allocation_strategy == "lowest-price" ?
                                        coalesce(
                                          value.instance_config.mixed_instances.distribution.spot_added_capacity.instance_pools,
                                          2
                                        )
                                      :
                                        null
                                    )
                                  }
                                )
                              }
                            )
                          ]
                        :
                          []
                      )
                    }
                  ]
                :
                  []
              )

              # en caso de que se haya dado valor a esta propiedad en los valores se entrada dentro de las propiedades de instancias tipo spot en mixed_instances, se coloca el mismo valor en una ubicacion diferente, mas sencilla de acceder
              capacity_rebalance = (
                (
                  (
                    value.instance_config.mixed_instances != null
                  ) && (
                    value.instance_config.mixed_instances.distribution != null
                  ) && (
                    value.instance_config.mixed_instances.distribution.spot_added_capacity != null
                  ) && (
                    value.instance_config.mixed_instances.distribution.spot_added_capacity.allocation_strategy != "lowest-price"
                  )
                ) ?
                  value.instance_config.mixed_instances.distribution.spot_added_capacity.capacity_rebalance
                :
                  null
              )

              launch_template_name = value.instance_config.launch_template.name

              # si el valor de entrada es false, este valor es null, si vale true, el valor a indicar es "1Minute"
              improved_metrics_granularity = (
                value.instance_config.improved_metrics_granularity ?
                  "1Minute"
                :
                  null
              )

              instance_refresh = (
                # si el instance refresh no está habilitado, no se debe indicar siquiera un bloque instance_refresh en el recurso aws_autoscaling_group, y silo está, al indicar el bloque la propiedad strategy vale "Rolling" siempre
                value.instance_config.instance_refresh.enabled ?
                  [
                    merge(
                      value.instance_config.instance_refresh,
                      {
                        strategy = "Rolling"

                        preferences = merge(
                          value.instance_config.instance_refresh.preferences,
                          {
                            # como el bloque de las alarmas, en el momento de realizar este modulo tiene un bug, hacemos un workaround para declarar dicho bloque dinamicamente solo en caso de que se haya facilitado el nombre de alguna alarma
                            cloudwatch_alarms = (
                              # si se ha indicado al menos una alarma, se encapsula el valor en un array de una posicion para ejecutar el bloque una sola vez, si no tiene valores, se indica un array vacio para que el bloque dinamico no sea ejecutado
                              length(value.instance_config.instance_refresh.preferences.cloudwatch_alarms) > 0 ?
                                [
                                  value.instance_config.instance_refresh.preferences.cloudwatch_alarms
                                ]
                              :
                                []
                            )
                          }
                        )
                      }
                    )                  
                  ]
                : 
                  []
              )
            }
          )

          ##################################################
          # AUTO SCALING GROUP - INITIAL LIFECYCLE HOOK
          ##################################################

          # el valor del hook inicial (en caso de que lo haya)
          # la estructura de la que se obtiene el valor es un map, que tiene una clave en caso de que haya un hook inicial para este ASG, ó 0 claves si no lo hay, por tanto esa estructura ya está preparada para ser usada en un bloque dinámico, sin tener que encapsularla en un array
          initial_lifecycle_hook = local.auto_scaling_lifecycle_hooks_per_asg_initial_common_separated[key].initial_hook

          ##################################################
          # AUTO SCALING GROUP - MISC
          ##################################################

          force_delete = value.force_delete
          suspended_processes = value.suspended_processes
          enabled_metrics = value.enabled_metrics

          tags = merge(
            {
              Name = key

              created_on = time_static.auto_scaling_creation[key].rfc3339

              ##################################################
              # CAPACITY
              ##################################################

              min_size = value.capacity.min_size
              max_size = value.capacity.max_size
              desired_units = value.capacity.desired_units

              elb_min_capacity_on_creation = value.capacity.elb_capacity.min_capacity_on_creation

              capacity_distribution_strategy = value.capacity.capacity_distribution_strategy

              ##################################################
              # SCALING
              ##################################################

              instance_maintenance_policy_min_healthy_percentage = (
                value.scaling.instance_maintenance_policy != null ?
                  value.scaling.instance_maintenance_policy.min_healthy_percentage
                :
                  null
              )
              instance_maintenance_policy_max_healthy_percentage = (
                value.scaling.instance_maintenance_policy != null ?
                  value.scaling.instance_maintenance_policy.max_healthy_percentage
                :
                  null
              )

              ##################################################
              # SCALING POLICIES
              ##################################################

              auto_scaling_policies_names = join(
                ",",
                keys(value.policies.auto_scaling_policies)
              )

              predictive_policies_names = join(
                ",",
                keys(value.policies.predictive_policies)
              )

              ##################################################
              # PLACEMENT
              ##################################################

              subnets_names = join(
                ",",
                keys(value.placement.subnets)
              )

              subnet_ids = join(
                ",",
                [
                  for key_subn, value_subn in value.placement.subnets :
                  value_subn.id
                ]
              )

              ##################################################
              # INSTANCE CONFIG
              ##################################################

              launch_template_name = value.instance_config.launch_template.name
              health_check_type = value.instance_config.health_check_config.type
              
              instance_refresh_enabled = value.instance_config.instance_refresh.enabled

              instance_refresh_cloudwatch_alarms = (
                value.instance_config.instance_refresh.preferences.cloudwatch_alarms != null ?
                  join(
                    ",",
                    value.instance_config.instance_refresh.preferences.cloudwatch_alarms
                  )
                :
                  null
              )

              uses_mixed_instance_policy = (
                value.instance_config.mixed_instances != null ?
                  true
                :
                  false
              )

              uses_mixed_instance_policy_instance_spec_requirements = (
                (
                  (
                    value.instance_config.mixed_instances != null
                  ) && (
                    value.instance_config.mixed_instances.specification != null
                  ) && (
                    value.instance_config.mixed_instances.specification.requirements != null
                  )
                ) ?
                  true
                :
                  false
              )

              mixed_instance_policy_instance_spec_types = (
                (
                  (
                    value.instance_config.mixed_instances != null
                  ) && (
                    value.instance_config.mixed_instances.specification != null
                  ) && (
                    value.instance_config.mixed_instances.specification.types != null
                  )
                ) ?
                  join(
                    ",",
                    [
                      for i in value.instance_config.mixed_instances.specification.types :
                      i.type
                    ]
                  )
                :
                  null
              )

              mixed_instance_policy_distribution_on_demand_base_capacity = (
                (
                  (
                    value.instance_config.mixed_instances != null
                  ) && (
                    value.instance_config.mixed_instances.distribution != null
                  ) && (
                    value.instance_config.mixed_instances.distribution.on_demand_base_capacity != null
                  )
                ) ?
                  value.instance_config.mixed_instances.distribution.on_demand_base_capacity
                :
                  null
              )

              mixed_instance_policy_distribution_on_demand_capacity_percentage = (
                (
                  (
                    value.instance_config.mixed_instances != null
                  ) && (
                    value.instance_config.mixed_instances.distribution != null
                  )
                ) ?
                  value.instance_config.mixed_instances.distribution.on_demand_added_capacity.percentage
                :
                  null
              )

              mixed_instance_policy_distribution_on_demand_capacity_allocation_strategy = (
                (
                  (
                    value.instance_config.mixed_instances != null
                  ) && (
                    value.instance_config.mixed_instances.distribution != null
                  )
                ) ?
                  value.instance_config.mixed_instances.distribution.on_demand_added_capacity.allocation_strategy
                :
                  null
              )

              mixed_instance_policy_distribution_spot_capacity_allocation_strategy = (
                (
                  (
                    value.instance_config.mixed_instances != null
                  ) && (
                    value.instance_config.mixed_instances.distribution != null
                  ) && (
                    value.instance_config.mixed_instances.distribution.spot_added_capacity != null
                  )
                ) ?
                  value.instance_config.mixed_instances.distribution.spot_added_capacity.allocation_strategy
                :
                  null
              )

              mixed_instance_policy_distribution_spot_capacity_rebalance = (
                (
                  (
                    value.instance_config.mixed_instances != null
                  ) && (
                    value.instance_config.mixed_instances.distribution != null
                  ) && (
                    value.instance_config.mixed_instances.distribution.spot_added_capacity != null
                  ) && (
                    value.instance_config.mixed_instances.distribution.spot_added_capacity.allocation_strategy != "lowest-price"
                  )
                ) ?
                  value.instance_config.mixed_instances.distribution.spot_added_capacity.capacity_rebalance
                :
                  null
              )

              ##################################################
              # LIFECYCLE HOOKS
              ##################################################

              all_lifecycle_hook_names = join(
                ",",
                keys(value.lifecycle_hook_config)
              )

              initial_lifecycle_hook_name = join(
                ",",
                keys(local.auto_scaling_lifecycle_hooks_per_asg_initial_common_separated[key].initial_hook)
              )

              common_lifecycle_hook_names = join(
                ",",
                keys(local.auto_scaling_lifecycle_hooks_per_asg_initial_common_separated[key].common_hooks)
              )

              ##################################################
              # NOTIFICATIONS
              ##################################################

              notifications_events = join(
                ",",
                value.notifications.events
              )
              notifications_topic_arn = value.notifications.topic_arn

              ##################################################
              # SCHEDULES
              ##################################################

              schedules_names = join(
                ",",
                keys(value.schedule)
              )
            },            
            value.tags
          )
        }
      }
    : 
      {}
  )

  # map muy similar a local.__auto_scaling_groups_map , solo que solventa un problema cuando las etiquetas valen null, haciendo que esas etiquetas no sean añadidas. Ademas se añade la etiqueta modified_on
  auto_scaling_groups_map = {
    for key, value in local.__auto_scaling_groups_map :
    key => merge(
      value,
      {
        tags = {
          for key_tag, value_tag in merge(
            value.tags,
            {
              modified_on = time_static.auto_scaling_modification[key].rfc3339
            }
          ) :
          key_tag => value_tag
          if (
            value_tag != null
          )
        }
      }
    )
    if (
      # esta no es la manera optima de hacerlo, pero de  no hacerlo de esta forma daba lugar a numerosos problemas cuando un ASG requeria un remplazo
      ! var.validate_only
    )
  }

  ##################################################
  # AUTO SCALING GROUP - OUTPUT
  ##################################################

  # un map donde aparecen los ASGs ordenados por sus nombres, y se añaden propiedades como los lifecycle hooks comunes enlazados, las notificaciones, políticas de autoescalado, etc
  output_auto_scaling_groups_map = {
    for key, value in aws_autoscaling_group.auto_scaling_groups :
    key => merge( 
      value,
      {
        # obtener las politicas de autoescalado predictivas asignadas a este ASG
        scaling_policies_predictive = (
          contains(
            keys(local.output_auto_scaling_policies_predictive_scaling_per_asg),
            key
          ) ?
            local.output_auto_scaling_policies_predictive_scaling_per_asg[key]
          :
            {}
        )

        # obtener las politicas de autoescalado asignadas a este ASG
        scaling_policies = (
          contains(
            keys(local.output_auto_scaling_policies_per_asg),
            key
          ) ?
            local.output_auto_scaling_policies_per_asg[key]
          :
            {}
        )

        # obtener lifecycle hooks comunes enlazados
        common_lifecycle_hooks = local.output_auto_scaling_common_lifecycle_hooks_per_asg[key]

        # obtener el objeto de notificacion asociado al ASG, en caso de que lo haya, si no lo hay, se pone null
        notification = (
          contains(
            keys(local.output_auto_scaling_notifications_per_asg),
            key
          ) ?
            local.output_auto_scaling_notifications_per_asg[key]
          :
            null
        )

        # obtener los schedules aplicados al ASG
        schedules = local.output_auto_scaling_schedules_per_asg[key]
      }
    )
  }
}
