locals {
  ##################################################
  # LAUNCH TEMPLATE - MAIN
  ##################################################

  # map donde se preparan las launch templates para presentar correctamente la informacion al recurso aws_launch_template. Las claves son los nombres de los LTs
  __launch_templates_map = {
    for key, value in var.launch_template_config :
    key => {
      ##################################################
      # LAUNCH TEMPLATE - GENERAL
      ##################################################

      ami = value.ami
      instance_type = value.instance_type
      iam_instance_profile = {
        name = (
          value.iam_instance_profile != null ?
            value.iam_instance_profile.name
          :
            null
        )

        arn = (
          value.iam_instance_profile != null ?
            value.iam_instance_profile.arn
          :
            null
        )
      }
      update_default_version = true

      ##################################################
      # LAUNCH TEMPLATE - NETWORKING
      ##################################################

      private_dns_name_options = {
        enable_resource_name_dns_a_record = true
        hostname_type = value.hostname_type
      }

      # en los valores de entrada esta propiedad es un map, lo convertimos en un array donde solo queda lo que nos interesa
      security_group_ids = [
        for key_sg, value_sg in value.networking.security_groups : 
        value_sg.id
      ]

      networking = merge(
        value.networking,
        {
          delete_on_termination = true
        }
      )

      ##################################################
      # LAUNCH TEMPLATE - SSH KEY
      ##################################################

      # obtener el nombre de la clave SSH que se ha utilizado, independientemente de si es preexistente o si es nueva
      key_name = (
        value.key_pair_options != null ?
          (
            value.key_pair_options.existing != null ?
              value.key_pair_options.existing.key_name
            :
              value.key_pair_options.new.key_name
          )
        :
          null
      )

      ##################################################
      # LAUNCH TEMPLATE - STORAGE
      ##################################################

      ebs_optimized = value.storage.ebs_optimized

      additional_ebs_volumes = value.storage.additional_ebs_volumes

      ##################################################
      # LAUNCH TEMPLATE - METADATA
      ##################################################

      metadata_service = {
        enabled = (
          value.metadata_service.enabled ?
            "enabled"
          :
            "disabled"
        )

        require_tokens = (
          value.metadata_service.require_tokens ?
            "required"
          :
            "optional"
        )

        access_tags = (
          value.metadata_service.access_tags ?
            "enabled"
          :
            "disabled"
        )

        http_protocol_ipv6 = "disabled"
        http_put_response_hop_limit = 32
      }

      ##################################################
      # LAUNCH TEMPLATE - STATE OPTIONS
      ##################################################

      state_options = value.state_options

      ##################################################
      # LAUNCH TEMPLATE - MISC
      ##################################################

      cpu_options = value.cpu_options

      # no se usa un bloque dinamico para indicar las market_options sino que se indica siempre, de esa manera es posible editar esta configuracion de cualquier LT en caliente
      market_options = {
        market_type = value.market_options.market_type 
        spot_options = {
          # estos valores dependen de si se ha dado valor a las spot_options o no
          max_price = (
            value.market_options.spot_options != null ?
              value.market_options.spot_options.max_price
            :
              null
          )

          instance_interruption_behavior = (
            value.market_options.spot_options != null ?
              value.market_options.spot_options.instance_interruption_behavior
            :
              null
          )

          request_type = (
            value.market_options.spot_options != null ?
              value.market_options.spot_options.request_type
            :
              null
          )
        }
      }

      user_data = (
        value.user_data != null ?
          # si se puede decodificar el user_data, significa que ya está en formato Base64, y por tanto no se codifica de nuevo
          can(base64decode(value.user_data)) ?
            value.user_data
          :
            base64encode(value.user_data)
        :
          null
      )

      tags = merge(
        {
          Name = key

          ami = value.ami

          instance_type = value.instance_type

          iam_instance_profile_name = (
            value.iam_instance_profile != null ?
              value.iam_instance_profile.name
            :
              null
          )

          iam_instance_profile_arn = (
            value.iam_instance_profile != null ?
              value.iam_instance_profile.arn
            :
              null
          )

          security_group_names = join(
            ",",
            keys(value.networking.security_groups)
          )

          ssh_key_is_new = (
            value.key_pair_options != null ?
              (
                value.key_pair_options.existing != null ?
                  false
                :
                  true
              )
            :
              false
          )

          ebs_optimized = value.storage.ebs_optimized

          stop_protection = value.state_options.stop_protection
          termination_protection = value.state_options.termination_protection
          shutdown_behavior = value.state_options.shutdown_behavior
          support_hibernation = value.state_options.support_hibernation
          automatic_recovery = value.state_options.automatic_recovery
          detailed_monitoring = value.state_options.detailed_monitoring

          cpu_core_count = value.cpu_options.core_count
          cpu_threads_per_core = value.cpu_options.threads_per_core

          metada_service_enabled = value.metadata_service.enabled
          metada_service_require_tokens = value.metadata_service.require_tokens
          metada_service_access_tags = value.metadata_service.access_tags

          market_type = value.market_options.market_type

          spot_max_price = (
            value.market_options.spot_options != null ?
              value.market_options.spot_options.max_price
            :
              null
          )

          spot_instance_interruption_behavior = (
            value.market_options.spot_options != null ?
              value.market_options.spot_options.instance_interruption_behavior
            :
              null
          )

          spot_request_type = (
            value.market_options.spot_options != null ?
              value.market_options.spot_options.request_type
            :
              null
          ) 

          created_on = time_static.launch_template_creation[key].rfc3339
        },
        value.tags
      )

      instance_tags = value.instance_tags
    }
  }

  # map que avanza sobre los objetos construidos en local.__launch_templates_map , simplemente los pule un poco mas y añade un par de etiquetas
  launch_templates_map = (
    ! var.validate_only ?
      {
        for key, value in local.__launch_templates_map :
        key => merge(
          value,
          {
            # tags para la launch template
            tags = merge(
              {
                ssh_key_name = value.key_name 
                spot_max_price = value.market_options.spot_options.max_price
                modified_on = time_static.launch_template_modification[key].rfc3339
              },
              value.tags            
            )

            # tags para las instancias creadas a partit de la launch template
            tag_specifications = {
              resource_type = "instance"

              tags = merge(
                value.tags,
                {
                  ssh_key_name = value.key_name 
                  spot_max_price = value.market_options.spot_options.max_price
                  created_on = null
                  launch_template_name = key
                  Name = null
                },
                value.instance_tags            
              )
            }
          }
        )
      }
    :
      {}
  )

  ##################################################
  # LAUNCH TEMPLATE - OUTPUT
  ##################################################

  # map con los LTs creados y una propiedad añadida, ssh_key, con el objeto que representa el recurso creado por aws_key_pair para su clave SSH, solo en caso de que sea una clave nueva
  output_launch_templates_map = {
    for key, value in aws_launch_template.launch_templates :
    key => merge(
      value,
      {
        # solo se da valor a este objeto si el LT usaba una clave SSH y es nueva
        ssh_key = (
          (
            (
              value.tags.ssh_key_is_new != null
            ) && (
              tobool(value.tags.ssh_key_is_new)
            )
          ) ?
            (
              value.key_name != null ?
                local.output_launch_template_ssh_keys_map[value.key_name]
              :
                null
            )
          :
            null
        )
      }
    )
  }
}