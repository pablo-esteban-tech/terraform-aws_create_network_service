# pasos:

###### PARA LOAD BALANCER
# - crear scale group
# - crear load balancer
# - asociar instancias con load balancer

###### PARA SCALE GROUP
# - crear launch template
# - crear auto scale group (configurar)
# - si aplica, asociar scale group con load balancer (o con target group)

# podriamos haber hecho que todas las etiquetas que se ponen valgan o bien algo util, o bien "" en caso de ser null, pero hemos decidiso que si una etiqueta vale null, no se ponga, porque asi reducimos la cantidad de etiquetas a poner, permitiendo al usuario añadir más de las suyas


# un target group solo puede estar asociado a un LB a la vez
# un ASG puede estar asociado a más de un target group a la vez
# un LB puede tener multiples TGs asociados, aunque depende un poco de si es ALB o NLB. Los NLB deben tener un TG por listener, eso ya es la sintaxis de los listener_rules

variable "validate_only" {
  type = bool

  default = false

  description = "Si esta variable vale true, el módulo simplemente comprobará que los valores introducidos sean correctos, sin crear recursos."
}

##################################################
##################################################
# LOAD BALANCERS
##################################################
##################################################

variable "load_balancing_config" {
  type = map(object({
    internal = optional(bool, false)

    ##################################################
    # LISTENERS
    ##################################################

    # comentado en readme que los listeners de NLBs no pueden tener más de una regla, por limitaciones de la API de AWS y cómo funcionan los NLBs internamente (pre check ya hecho)

    # es un map, las claves son colocadas en la etiqueta Name del listener correspondiente
    listeners = optional(map(object({
      # valor entre 1 y 65536 (pre check ya hecho)
      # no depe repetirse para un mismo LB (pre check ya hecho)
      port = number

      # For Application Load Balancers, valid values are HTTP and HTTPS, with a default of HTTP. For Network Load Balancers, valid values are TCP, TLS, UDP, TCP_UDP, QUIC, and TCP_QUIC. (pre check hecho)
      protocol = string

      # este map solo puede tener valor si protocol vale TLS, ó HTTPS y en ese caso es obligatorio (pre check ya hecho)
      tls_options = optional(object({
        certificate = object({
          # new y existing no pueden tener valor a la vez (pre check ya hecho)
          new = optional(object({
            # TODO opciones para crear un nuevo certificado usando un recurso de tipo aws_acm_certificate
          }))

          existing = optional(object({
            arn = string
          }))
        })

        ssl_policy = optional(string, "ELBSecurityPolicy-2016-08")

        # posibles valores HTTP1Only, HTTP2Only, HTTP2Optional, HTTP2Preferred, and None , (pre check ya hecho)
        # solo puede tener valor si protocol vale TLS (pre check ya hecho), en ese caso el por defecto seria None
        alpn_policy = optional(string)
      })) 

      # esto solo debe tener valor si es un ALB (pre check hecho)
      routing_http_response = optional(object({
        server_enabled = optional(bool, true)

        # esto se mapea a la propiedad routing_http_response_strict_transport_security_header_value
        strict_transport_security_header_value = optional(string, "max-age=31536000; includeSubDomains; preload")

        # esto se mapea a la propiedad routing_http_response_content_security_policy_header_value
        content_security_policy_header_value = optional(string)

        access_control = optional(object({
          # esto se mapea a la propiedad routing_http_response_access_control_allow_origin_header_value
          # debe tener el formato de una URL: https://example.com (pre check ya hecho)
          allow_origin = optional(string)

          # esto se mapea a la propiedad routing_http_response_access_control_allow_methods_header_value
          # valores permitidos: GET, HEAD, POST, DELETE, CONNECT, OPTIONS, TRACE or PATCH , (pre check ya hecho)
          # tener en cuenta que esto es una string con los valores separados por comas, o por comas y espacios, comentarlo en el readme
          allow_methods = optional(string)

          # esto se mapea a la propiedad routing_http_response_access_control_allow_headers_header_value
          # valores permitidos: *, Accept, Accept-Language, Cache-Control, Content-Language, Content-Length, Content-Type, Expires, Last-Modified, Pragma , (pre check ya hecho)
          # tener en cuenta que esto es una string con los valores separados por comas, o por comas y espacios, comentarlo en el readme
          allow_headers = optional(string)

          # esto se mapea a la propiedad routing_http_response_access_control_allow_credentials_header_value
          # si esto vale false, el valor a pasarle al recurso creado es null, si es true, el valor a pasar es true
          allow_credentials = optional(bool, false)

          # esto se mapea a la propiedad routing_http_response_access_control_expose_headers_header_value
          # valores permitidos: *, Cache-Control, Content-Language, Content-Length, Content-Type, Expires, Last-Modified, or Pragma , (pre check ya hecho)
          # tener en cuenta que esto es una string con los valores separados por comas, o por comas y espacios, comentarlo en el readme
          expose_headers = optional(string)

          # esto se mapea a la propiedad routing_http_response_access_control_max_age_header_value
          # numero entre 0 y 86400 (pre check ya hecho)
          max_age = optional(number)
        }), {})
      }))

      # debe indicarse al menos una accion por cada listener (pre check ya hecho)
      rules = map(object({
        # numero entre 1 y 50000 (pre check ya hecho)
        # estos numeros, si se da valor, deben ser unicos (pre check ya hecho)
        # esta propiedad no puede tener valor en el caso de ser la accion por defecto (pre check ya hecho)
        priority = optional(number)

        # en cada map de reglas solo una puede ser la accion por defecto (pre check ya hecho)
        is_default = optional(bool, true)

        # debe ser un list entre 1 y 5000 posiciones (pre check ya hecho)
        # la propiedad order no la mostramos, se pone de manera implicita, la primera posicion es siempre la 1, la 2da la 2, etc
        # en un mismo array no puede haber más de una accion del mismo tipo, es decir, solo una de tipo forward, solo una de tipo fixed_response, etc (pre check ya hecho)
        actions = list(object({
          # en base a lo que se quiera hacer en esta accion, se debe dar valor solo a uno de los objetos fixed-response, forward, o redirect, y en cada caso la propiedad type del recurso terraform tendra un valor u otro
          # solo se puede dar valor simultaneamente a uno de esos tres bloques (pre check ya hecho)
          # para ALB: forward, redirect, fixed-response (pre check ya hecho)
          # para NLB: forward (pre check ya hecho)
          forward = optional(object({
            # aqui es un list donde deben indicarse nombres de target groups declarados en los valores de entrada de este modulo
            # debe indicarse al menos 1 TG, y como maximio 5 (pre check ya hecho)
            target_groups = optional(list(object({
              # este valor debe ser unico en el mismo list (pre check ya hecho)
              name = string 

              # valor entre 0 y 999 (pre check ya hecho)
              weight = optional(number)
            })), [])

            stickiness = optional(object({
              enabled = optional(bool, false)
              # posibles valores 1-604800  (pre check ya hecho)
              duration = optional(number, 3600)
            }), {})
          }))

          # este metodo solo esta disponible solo para ALB (pre check ya hecho)
          fixed_response = optional(object({
            # valores posibles text/plain, text/css, text/html, application/javascript and application/json (pre check ya hecho)
            content_type = optional(string, "text/plain")

            # se dan varias opciones para obtener el contenido a servir, o bien un archivo local, o bien directamente, o bien a traves de contenido web 
            message_body = object({
              # no debe darse valor simultaneamente a mas de uno de estos objetos (pre check ya hecho)

              # comprobar primero si la ruta introducida existe o no, antes de intentar leer el contenido (pre check ya hecho)
              local_file = optional(object({
                # solo se puede dar valor a uno de estos valores a la vez (pre check ya hecho)
                # comprobar pre check con las funciones: fileexists, y si no falla: can(file(ruta-archivo)) (hecho)

                # aqui se indica una ruta relativa al modulo padre, el que llama a este modulo
                # comprobar que esta ruta no comience por / (pre check ya hecho)
                relative_path = optional(string)

                # aqui se indica una ruta relativa al modulo hijo, el que se esta ejecutando llama a este modulo; se concatena con la variable ${path.module}
                # comprobar que esta ruta no comience por / (pre check ya hecho)
                relative_module_path = optional(string)

                # comprobar que esta ruta comience por / (pre check ya hecho)
                absolute_path = optional(string)
              }))

              # se usa esta opcion para incrustar directamente el contenido web en las variables del modulo
              content = optional(string)

              # data "http"
              web_content = optional(object({
                # aqui se usa el data source HTTP, y para comprobar si el contenido es obtenido o no se usa este ejemplo:
                # https://registry.terraform.io/providers/hashicorp/http/latest/docs/data-sources/http#usage-with-postcondition
                # esto tiene que tener formato de url completa (pre check ya hecho)
                url = string

                # este bloque no puede tener valor cuando la URL es http:// ; solamente cuando es https:// (pre check ya hecho)
                https_options = optional(object({
                  ca_cert_pem = optional(string)
                  client_cert_pem = optional(string)
                  client_key_pem = optional(string)

                  # cuando el protocolo de la url es https:// y esto no tenga valor, el valor por defecto sera false
                  insecure = optional(bool, false)
                }))

                request_options = optional(object({
                  # posibles valores GET, HEAD, POST (pre check ya hecho)
                  method = optional(string, "GET")
                  # esto se mapea a request_timeout_ms
                  timeout_ms = optional(number, 10000)
                  # esto se mapea a request_body
                  body = optional(string)
                }), {})

                # este array debe tener solamente codigos que empiecen por 2 y tengan longitud 3 (pre check ya hecho)
                status_codes_accepted = optional(list(number), [200, 201])
              }))
            })

            # este valor es un number que puede valer o bien 2XX, 4XX ó 5XX (pre check ya heccho)
            status_code = optional(string, "200")
          }))

          # este metodo solo esta disponible solo para ALB (pre check ya hecho)
          redirect = optional(object({
            # posibles valores HTTP_301 y HTTP_302 (pre check ya hecho)
            status_code = optional(string, "HTTP_301")

            host = optional(string, "#{host}")

            # debe empezar por /  (pre check ya hecho)
            path = optional(string, "/#{path}")

            # intentar convertir esto a un number y comprobar si vale entre 1 y 65535 (pre check ya hecho)
            port = optional(string, "#{port}")

            # posibles valores: HTTP, HTTPS, or #{protocol} (pre check ya hecho)
            protocol = optional(string, "#{protocol}")

            query = optional(string, "#{query}")
          }))

          # metodo solo para ALBs, y solo para listeners cuyo protocolo sea HTTPS (pre check ya hecho)
          # el tipo de accion es authenticate-oidc
          authenticate_oidc = optional(object({
            # debe tener formato de URL con https:// (pre check ya hecho)
            authorization_endpoint = string
            # debe tener formato de URL con https:// (pre check ya hecho)
            issuer = string 
            
            client_id = string 
            client_secret = string             

            # debe tener formato de URL con https:// (pre check ya hecho)
            token_endpoint = string
            # debe tener formato de URL con https:// (pre check ya hecho)
            user_info_endpoint = string

            # valores posibles deny, allow and authenticate (pre check ya hehco)
            on_unauthenticated_request = optional(string, "deny")

            # comentado en readme que esto es una string con los valores separados por espacios
            scope = optional(string)
            session_cookie_name = optional(string)
            session_timeout = optional(number)

            extra_params = optional(map(string), {})
          }))

          # metodo solo para ALBs, y solo para listeners cuyo protocolo sea HTTPS (pre check ya hehco)
          # el tipo de accion es jwt-validation
          jwt_validation = optional(object({
            # debe tener formato de URL con https:// (pre check ya hehco)
            issuer = string 
            # debe tener formato de URL con https:// (pre check ya hehco)
            jwks_endpoint = string

            claims = optional(list(object({
              # esto NO puede tener los valores exp, iss, nbf, iat (pre check ya hehco)
              name = string

              # esto debe tener al menos una posicion (pre check ya hecho)
              # estos valores no deben tener espacios (pre check ya hecho)
              values = list(string)
            })), [])
          }))
        }))

        # esta propiedad no puede tener valor en el caso de ser la accion por defecto (pre check ya hecho)
        # la propiedad debe tener valor en el caso de propiedades que no son la por defecto (pre chekc ya hecho)
        conditions = optional(object({
          # este bloque solo puede tener valor para ALBs (pre check ya hecho)
          host_header = optional(object({
            # o bien se indica regex, o iben value, pero no ambos a la vez (pre check ya hecho)
            # si se le da valor, debe haber al menos una posicion (pre check ya hecho)
            regex = optional(list(string))
            # en este array no debe haber duplicados (pre check ya hecho)
            # si se le da valor, debe haber al menos una posicion (pre check ya hecho)
            values = optional(list(string))
          }))

          # este bloque solo puede tener valor para ALBs (pre check ya hecho)
          # este bloque, si se le da valor, debe tener al menos una posicion (pre check ya hecho)
          http_header = optional(list(object({
            name = string
            # o bien se indica regex, o iben value, pero no ambos a la vez (pre check ya hecho)
            # si se le da valor, debe haber al menos una posicion (pre check ya hecho)
            regex = optional(list(string))
            # si se le da valor, debe haber al menos una posicion (pre check ya hecho)
            # en este array no debe haber duplicados (pre check ya hecho)
            values = optional(list(string))
          })))

          # este bloque solo puede tener valor para ALBs (pre check ya hecho)
          path_pattern = optional(object({
            # o bien se indica regex, o iben value, pero no ambos a la vez (pre check ya hecho)
            # si se le da valor, debe haber al menos una posicion (pre check ya hecho)
            regex = optional(list(string))
            # en este array no debe haber duplicados (pre check ya hecho)
            # si se le da valor, debe haber al menos una posicion (pre check ya hecho)
            values = optional(list(string))
          }))

          # este bloque solo puede tener valor para ALBs (pre check ya hecho)
          query_string = optional(list(object({
            key = string
            value = string
          })))

          # la longitud de este array debe ser al menos 1 (pre check ya hecho)
          source_ip = optional(list(string))
        }))

        # esto solo puede tener valor para ALBs (pre check ya hecho)
        # esta propiedad no puede tener valor en el caso de ser la accion por defecto (pre check ya hecho)
        transform = optional(object({
          # no hay problema por indicar ambos tipos de transform a la vez, creare un bloque dinamico, y sera un array con 0, 1 o 2 posiciones, segun cuantas de estas propiedades se hayan indicado

          # si se da valor al bloque host_header_rewrite, en su posicion del array que voy a crear para ser pasado al bloque dinamico, la propiedad type debe valer host-header-rewrite

          # si se da valor al bloque url_rewrite, en su posicion del array que voy a crear para ser pasado al bloque dinamico, la propiedad type debe valer url-rewrite

          host_header_rewrite = optional(object({
            # longitud entre 1 y 1024 caracteres (pre check ya hecho)
            regex = string
            # longitud entre 0 y 1024 caracteres (pre check ya hecho)
            replace = string
          }))

          url_rewrite = optional(object({
            # longitud entre 1 y 1024 caracteres (pre check ya hecho)
            regex = string
            # longitud entre 0 y 1024 caracteres (pre check ya hecho)
            replace = string
          }))
        }))
      }))

      # valor entre 60 y 6000, por defecto 350, solo si es un NLB con protocol = TCP  (pre check ya hecho)
      # si no es un NLB con protocol = TCP esto debe valer null (pre check ya hecho)
      tcp_idle_timeout_seconds = optional(number)

      tags = optional(map(string), {})
    })), {})

    ##################################################
    # SECURITY
    ##################################################

    security_config = optional(object({
      # posibles valores: monitor, defensive (default), strictest (pre check ya hecho)
      desync_mitigation_mode = optional(string, "defensive")

      # deben tener al menos un sg indicado en este map (pre check ya hecho)
      security_groups = optional(map(object({
        id = string
      })), {})
    }), {})

    ##################################################
    # NETWORKING
    ##################################################

    network_config = object({
      # comentado en readme que, si bien se puede aumentar o reducir la cantidad de subredes en cualquiera de los tipos de LB, si se reduce la cantidad de subredes de un NLB, fuerza su reemplazo, asi es coo funcionan los NLB, yo no puedo hacer nada (con los ALB no pasa eso, simplemente se actualiza el objeto in-place)
      # los ALB deben tener al menos 2 subredes, en distintas AZs (pre check ya hecho)
      subnets = map(object({
        # se debe indicar una subred al menos (pre check al menos)
        # los IDs deben ser unicos (pre check ya hecho)
        id = string
        # solo se puede indicar una subred por AZ (pre check ya hecho)
        availability_zone = string
        # este string debe ser igual para todas las subredes (pre check ya hecho)
        # este id que obtenemos aqui hay que mapearlo a los target groups asociados
        vpc_id = string

        # esta opcion no esta disponible para ALBs (pre check ya hecho)
        private_ipv4_address = optional(string)
      }))

      # debe ser un numero de valor entre 60-604800 (pre check ya hecho)
      client_keep_alive = optional(number, 600)
    })

    ##################################################
    # ALB CONFIG
    ##################################################

    # a esto solo se le deben dar valores si el LB es ALB (pre check ya hecho)
    application_lb_config = optional(object({
      # valores posibles 1-3600 (pre check ya hecho)
      idle_timeout = optional(number, 60)

      http_config = optional(object({
        enable_http2 = optional(bool, true)

        preserve_host_header = optional(bool, false)

        drop_invalid_header_fields = optional(bool, true)
        
        enable_tls_version_and_cipher_suite_headers = optional(bool, false)

        enable_xff_client_port = optional(bool, false)
        
        # valores posibles append, preserve, and remove (pre check ya hecho)
        xff_header_processing_mode = optional(string, "append")
      }), {})
    }))

    ##################################################
    # NLB CONFIG
    ##################################################

     # a esto solo se le deben dar valores si el LB es NLB (pre check ya hecho)
    network_lb_config = optional(object({
      enable_cross_zone_load_balancing = optional(bool, false)

      # posibles valores any_availability_zone, availability_zone_affinity, or partial_availability_zone_affinity ; (pre check ya hecho)
      dns_record_client_routing_policy = optional(string, "any_availability_zone")

      # valores posibles on y off ; (pre check ya hecho)
      enforce_security_group_inbound_rules_on_private_link_traffic = optional(string, "on")

      # valores de 0 a 7 incluidos ; (pre check ya hecho)
      secondary_ips_auto_assigned_per_subnet = optional(number, 0)
    }))

    ##################################################
    # LOGGING
    ##################################################

    logging_config = optional(object({
      access_logs = optional(object({
        enabled = optional(bool, false)

        # esto es el id del objeto aws_s3_bucket correspondiente
        # hay que darle valor en caso de que los access logs esten habilitados (pre check ya hecho)
        bucket = optional(string)

        # prefix no debe comenzar ni acabar por / (pre check ya hecho)
        prefix = optional(string, "")
      }), {})

      connection_logs = optional(object({
        enabled = optional(bool, false)

        # esto es el id del objeto aws_s3_bucket correspondiente
        # hay que darle valor en caso de que los connection logs esten habilitados (pre check ya hecho)
        bucket = optional(string)

        # prefix no debe comenzar ni acabar por / (pre check ya hecho)
        prefix = optional(string, "")
      }), {})

      # solo para ALBs (pre check ya hecho)
      health_check_logs = optional(object({
        enabled = optional(bool, false)

        # esto es el id del objeto aws_s3_bucket correspondiente
        # hay que darle valor en caso de que los health check logs esten habilitados (pre check ya hecho)
        bucket = optional(string)

        # prefix no debe comenzar ni acabar por / (pre check ya hecho)
        prefix = optional(string, "")
      }), {})
    }), {}) 

    ##################################################
    # DNS RECORD
    ##################################################

    # si este objeto vale null, no se crea el record, si tiene valor, se crea y se realizan pre checks
    dns_record_config = optional(object({
      # posibles valores CNAME (entonces type del resource vale CNAME) y alias (entonces type = "A") (pre check ya hecho)
      type = optional(string, "alias")

      # posibles valores: #{lb_name} que indica que se coge el mismo nombre que el nombre dado al LB en las claves de var.load_balancing_config , #{domain_name} (solo disponible para records alias) que indica que se coge el nombre del dominio de la zona, o cualquier string que cumpla con el regex que hay por algun sitio (pre checks ya hechos)
      name = optional(string, "#{lb_name}")

      hosted_zone = object({
        # se debe indicar una de las dos opciones, pero no ambas (pre check ya hecho)
        # cuando se indica nombre tipo domain_name, se obliga a que en hosted_zone se use la propiedad name (pre check ya hecho)
        # si un LB tiene su record con domain_name en el nombre, ningun otro puede (pre check ya hecho)
        id = optional(string)
        name = optional(string)
      })

      # esto no debe tener valor para records de tipo alias, y para records tipo CNAME del valor por defecto es 600 (pre check ya hecho)
      ttl = optional(number)
    }))

    ##################################################
    # MISC
    ##################################################

    minimum_capacity_units = optional(number)

    enable_deletion_protection = optional(bool, false)

    tags = optional(map(string), {})
  }))

  default = {}

  description = "Opciones para la configuración de load balancers."
}

##################################################
##################################################
# TARGET GROUPS
##################################################
##################################################

variable "target_group_config" {
  # todos los target groups deben estar enlazados a algun LB (pre check ya hecho)
  type = map(
    object({
      ##################################################
      # TARGET CONFIG
      ##################################################
      target_config = object({
        # esto valores permitidos: "HTTP", "HTTPS", "TCP", "TLS", "UDP", "TCP_UDP", "QUIC", "TCP_QUIC" (pre check ya hecho)
        # los ALB solo permiten TGs con protocol = HTTP, HTTPS (pre check ya hecho) 
        # los NLB solo permiten TGs con protocol = TCP, TLS, UDP, TCP_UDP, QUIC, TCP_QUIC (pre check ya hecho)
        protocol = string

        # esto se mapea a la propiedad port, puede ser los numeros del 1 al 65536 incluidos (pre check ya hecho)
        instance_port = number

        deregistration_delay = optional(number, 120)

        # esto solo debe tener valor cuando el TG esta asociado a un ALB, y debe valer entre 1 y 65536 (pre checks ya hechos)
        # esto se mapea a la propiedad target_control_port
        control_port = optional(number)

        ##################################################
        # TARGET CONFIG - HEALTH CHECK
        ##################################################

        health_check = optional(object({
          enabled = optional(bool, true)

          # los valores permitidos son:
          # cuando el TG esta enlazado a un NLB: TCP, HTTP, or HTTPS (pre check ya hecho)
          # cuando el TG esta enlazado a un ALB: HTTP, or HTTPS (pre check ya hecho)
          protocol = optional(string, "HTTP")

          # esto solo puede tener los valores traffic-port, o los numeros del 1 al 65536 incluidos (pre check ya hecho)
          port = optional(string, "traffic-port")

          # esto debe valer entre 2 y 10 incluidos (pre check ya hecho)
          healthy_threshold = optional(number, 3)

          # esto debe valer entre 2 y 10 incluidos (pre check ya hecho)
          unhealthy_threshold = optional(number, 3)

          # esto debe valer entre 5 y 300 incluidos (pre check ya hecho)
          interval = optional(number, 30)
          # esto no puede tener valor cuando health_check.protocol vale TCP (pre check ya hecho)
          # el valor por defecto para esto, cuando el protocolo del health check es HTTP ó HTTPS, debe ser "200"
          matcher = optional(string)

          # esto no puede tener valor cuando health_check.protocol vale TCP (pre check ya hecho)
          # el valor por defecto para esto, cuando el protocolo del health check es HTTP ó HTTPS, debe ser "/"
          path = optional(string)

          # esto debe ser un numero entre 2-120 incluidos (pre check ya hecho)
          # esto debe ser un numero menor al intervalo (pre check ya hecho)
          timeout = optional(number, 6)

          # esto solo debe tener valores para target groups asociados a NLBs (pre check ya hecho)
          # esto solo debe tener valores si var.target_group_config.protocol debe ser o bien TLS o bien TCP (pre check ya hecho) 
          target_health_state = optional(object({
            enable_unhealthy_connection_termination = optional(bool, true)

            # esto solo debe tener valor si enable_unhealthy_connection_termination vale false (pre check ya hecho)
            # esto es un numero entre 0-360000 (pre check ya hecho)
            unhealthy_draining_interval = optional(number)
          }))
        }), {})

        ##################################################
        # TARGET CONFIG - ATTACHMENT
        ##################################################

        # aqui se dan las opciones para enlazar targets al TG
        # estas opciones van mapeadas o bien al recurso aws_lb_target_group_attachment, en caso de que se enlacen instancias, o al recurso aws_autoscaling_traffic_source_attachment , en caso de que se enlacen ASGs
        attachment = optional(object({
          # map con las instancias a enlazar, se crea un recurso de attachment por cada uno, las calves son los nombres de las instancias 
          instances = optional(map(object({
            # los IDs deben ser unicos, dentro del mismo map (pre check ya hecho)
            id = string

            # esto debe ser o bien target_instance_port , para coger el valor de la propiedad que hay más arriba con el mismo nombre, o especificar un numero concreto entre 1 y 65536 (pre check ya hecho)
            port = optional(string, "target_instance_port")
          })), {})

          # comprobar que solo se introduzcan nombres validos de ASGs creados en este modulo en var.auto_scaling_config (pre check ya hecho)
          # esto se mapea al objeto aws_autoscaling_traffic_source_attachment, de la siguiente forma:
          # la propiedad identifier debe ser el ARN de este target group. La propiedad type para mí siempre valdrá "elbv2"
          autoscaling_groups = optional(list(string))
        }), {})
      })

      ##################################################
      # LOAD BALANCER CONFIG
      ##################################################

      load_balancing_config = optional(object({
        # esto solo puede tener valor cuando el TG esta asociado a un ALB (pre check ya hecho)
        # pre check para posibles vlaores: round_robin, least_outstanding_requests, weighted_random (pre check ya hecho)
        # el valor por defecto para TGs vinculados a ALBs seria round_robin
        load_balancing_algorithm_type = optional(string)

        # solo puede tener valor si load_balancing_algorithm_type vale weighted_random , valores on y off , por defecto vale off (pre checks ya hechos)
        load_balancing_anomaly_mitigation = optional(string)

        # esto puede tener un valor, o bien 0, o bien entre 30 y 900 ; 0 es que esta deshabilitado (pre check ya hecho)
        # esto solo puede tener valor si load_balancing_algorithm_type vale round_robin, y si el TG está asociado a un ALB (pre check ya hecho)
        slow_start = optional(number)

        dns_failover = optional(object({
          # estos dos valores son mutuamente excluyentes, no pueden valer algo ambos a la vez (pre check ya hecho)

          # este valor debe valer o bien off o bien un numero desde 1 hasta el numero maximo de targets (pre check ya hecho)
          minimum_healthy_targets_count = optional(string)

          # este valor debe valer o bien off o bien un numero desde 1 hasta 100 (pre check ya hecho)
          minimum_healthy_targets_percentage = optional(string)
        }), {})

        stickiness = optional(object({
          enabled = optional(bool, false)

          # si el stickiness esta habilitado esto debe tener valor (pre check ya hecho)
          # los posibles valores son lb_cookie, app_cookie for ALBs, source_ip for NLBs (pre check ya hecho)
          type = optional(string)

          # esto solo debe tener valor si type = lb_cookie  (pre check ya hecho)
          # valores entre 1-604800 incluidos (pre check ya hecho)
          # si type vale lb_cookie, y a este no se le da valor, el valor por defecto a ponerle es 86400
          cookie_duration = optional(number)

          # esta string solo puede tener valor cuando type es app_cookie, y no debe empezar por AWSALB, AWSALBAPP, and AWSALBTG (pre checks ya hechos)
          cookie_name = optional(string)
        }), {})
      }), {})

      ##################################################
      # MISC
      ##################################################

      tags = optional(map(string), {})
    })
  )

  default = {}

  description = "Opciones para la configuración de target groups."
}

##################################################
##################################################
# AUTO SCALING GROUPS
##################################################
##################################################

variable "auto_scaling_config" {
  type = map(
    object({
      ##################################################
      # CAPACITY
      ##################################################

      capacity = object({
        min_size = optional(number, 0)
        # max_size debe ser mayor o igual a min_size (pre check hecho)
        max_size = number
        # este valor, en caso de darle valor, debe estar dentro del rango entre min_size y max_size  (pre check hecho)
        desired_units = optional(number)

        # indicado que el modulo no comprueba la sintaxis de este parametro
        wait_for_capacity_timeout = optional(string, "10m")

        elb_capacity = optional(object({
          # esto se mapea a la propiedad min_elb_capacity
          min_capacity_on_creation = optional(number)

          # esto se mapea a la propiedad wait_for_elb_capacity
          wait_for_elb_capacity_on_update = optional(number)
        }), {})

        # esto se mapea al bloque availability_zone_distribution.capacity_distribution_strategy
        # valores balanced-best-effort y balanced-only  (pre check hecho)
        capacity_distribution_strategy = optional(string, "balanced-best-effort")
      })

      ##################################################
      # GENERAL SCALING
      ##################################################

      scaling = optional(object({
        # array con los siguientes posibles valores: "OldestInstance", "NewestInstance", "OldestLaunchConfiguration", "ClosestToNextInstanceHour", "OldestLaunchTemplate", "AllocationStrategy", "Default" (pre check hecho)
        # si se le da valor, Default debe ser la ultima posicion, si no se falla  (pre check hecho)
        termination_policies = optional(list(string), ["Default"])

        # esto se mapea a la propiedad protect_from_scale_in
        enable_scale_in_protection = optional(bool, false)

        # esto se mapea a la propiedad default_cooldown
        secs_between_scaling_actions = optional(number, 60)

        # este bloque puede no tener valor, y en ese caso no hay maintenance policy
        instance_maintenance_policy = optional(object({
          # numero entre 0-100  (pre check hecho)
          min_healthy_percentage = optional(number, 90)
          # numero entre 100-200 (pre check hecho)
          max_healthy_percentage = optional(number, 100)
        }))
      }), {})

      ##################################################
      # SCALING POLICIES
      ##################################################

      # estos objetos se crean a traves del recurso aws_autoscaling_policy
      policies = optional(object({
        # mientras esto valga null ó {}, desired_units sera el que dicte la cantidad deseada de replicas (pre check hecho)
        auto_scaling_policies = optional(map(object({
          enabled = optional(bool, true)

          # comentado en el README, si este valor es null, se usa el valor de instance_config.default_instance_warmup , pero yo no tengo que hacer nada
          # este valor solo es compatible con politicas step y target tracking (pre check ya hecho)
          instance_warmup = optional(number)

          # las politicas de tipo step scaling y simple scaling, sus recursos aws_autoscaling_policy generan un arn que hay que introducir en la propiedad alarm_actions del recurso aws_cloudwatch_metric_alarm. Proporcionar opciones para crear dicha alerta dentro de cada objeto simple_scaling y step_scaling

          # solo puede indicarse uno de los objetos siguientes  (pre check hecho)
          simple_scaling = optional(object({
            secs_between_scaling_actions = optional(number, 60)

            adjustment = object({
              # esto se mapea a la propiedad scaling_adjustment
              value = number

              # esto se mapea a la propiedad adjustment_type
              # posibles valores: "ChangeInCapacity", "ExactCapacity", "PercentChangeInCapacity" (pre check ya hecho)
              type = optional(string, "ChangeInCapacity") 

              # esto solo debe poder tener valor si type es PercentChangeInCapacity (pre check ya hecho), y en ese caso, si no se le inndica, el valor por defecto es 1
              min_magnitude = optional(number)  
            })

            # este es el objeto que se mapea al recurso de tipo aws_cloudwatch_metric_alarm
            cloudwatch_alarm = object({
              # si no se indica un nombre aqui, se usa <nombre_asg>_<nombre_politica>_alarm
              # estos nombres, si se les da valor, no deben repetirse (pre check ya hecho)
              name = optional(string) 
              description = optional(string)

              # posibles valores GreaterThanOrEqualToThreshold, GreaterThanThreshold, LessThanThreshold, LessThanOrEqualToThreshold, LessThanLowerOrGreaterThanUpperThreshold, LessThanLowerThreshold, GreaterThanUpperThreshold (pre check ya hecho)
              comparison_operator = string 

              threshold = number

              evaluation_periods = optional(number, 2)

              actions_linked = optional(object({
                # si esto vale true, el ARN de esta politica debe ser incluido en la propiedad insufficient_data_actions del recurso de la alerta
                insufficient_data = optional(bool, false)
                # si esto vale true, el ARN de esta politica debe ser incluido en la propiedad ok_actions del recurso de la alerta
                ok = optional(bool, false)
              }), {})              

              # en este list debe haber al menos un objeto, y como maximo 20 (pre check ya hecho)
              # cada objeto de estos se mapea a un bloque metric_query del recurso de la alerta
              custom_metrics = list(object({
                # este id debe ser unico en los objetos dentro de un mismo array (pre check ya hecho)
                id = string 
                label = optional(string) 
                
                # solo uno de los objetos de un mismo array puede tener esto valiendo true (pre check ya hecho)
                return_data = optional(bool, true)

                # metric_stat y expression no pueden tener valor al mismo tiempo (pre check ya hecho)
                metric_stat = optional(object({
                  # valores permitidos Sum, Average, Minimum, Maximum, SampleCount (pre check ya hecho)
                  stat = string
                  namespace = string 
                  metric_name = string 
                  period = optional(number, 300)                  
                  unit = optional(string)
                  dimensions = optional(object({
                    name = string 
                    value = string 
                  }))
                }))
                
                expression = optional(string)
              }))

              tags = optional(map(string), {})
            })              
          }))

          step_scaling = optional(object({
            adjustment = object({
              # esto se mapea a bloques step_adjustment
              # este array debe tener al menos una posicion  (pre check ya hecho)
              steps = list(object({
                # debe especificarse al menos una de las bounds (pre check ya hecho)
                # Only one step adjustment can have a null lower bound. ￼ (pre check ya hecho)
                # Only one step adjustment can have a null upper bound. (pre check ya hecho) ￼￼
                # Ranges must be contiguous and non-overlapping (pre check ya hecho)
                # lower y upper bound no deben repetirse (pre check ya hecho)
                # si lower o upper valen + , debe haber un step con upper = null (pre check ya hecho)
                # si lower o upper valen - , debe haber un step con lower = null (pre check ya hecho)

                # esto se mapea a la propiedad scaling_adjustment
                value = number
                lower_bound = optional(number)
                # esto, en caso de darle valor, debe ser mayor a lower_bound (pre check ya hecho)
                upper_bound = optional(number)
              }))

              # esto se mapea a la propiedad adjustment_type
              # posibles valores: "ChangeInCapacity", "ExactCapacity", "PercentChangeInCapacity" (pre check ya hecho)
              type = optional(string, "ChangeInCapacity") 

              # esto solo debe poder tener valor si type es PercentChangeInCapacity (pre check ya hecho), y en ese caso, si no se le inndica, el valor por defecto es 1
              min_magnitude = optional(number)  
            })

            # este es el objeto que se mapea al recurso de tipo aws_cloudwatch_metric_alarm
            cloudwatch_alarm = object({
              name = optional(string) 
              description = optional(string)

              # posibles valores GreaterThanOrEqualToThreshold, GreaterThanThreshold, LessThanThreshold, LessThanOrEqualToThreshold, LessThanLowerOrGreaterThanUpperThreshold, LessThanLowerThreshold, GreaterThanUpperThreshold (pre check ya hecho)
              comparison_operator = string 

              threshold = number

              evaluation_periods = optional(number, 2)              

              actions_linked = optional(object({
                insufficient_data = optional(bool, false)
                ok = optional(bool, false)
              }), {})              

              # en este list debe haber al menos un objeto, y como maximo 20 (pre check ya hecho)
              custom_metrics = list(object({
                # este id debe ser unico en los objetos dentro de un mismo array (pre check ya hecho)
                id = string 
                label = optional(string) 
                
                # solo uno de los objetos de un mismo array puede tener esto valiendo true (pre check ya hecho)
                return_data = optional(bool, true)

                # metric_stat y expression no pueden tener valor al mismo tiempo (pre check ya hecho)
                metric_stat = optional(object({
                  # valores permitidos Sum, Average, Minimum, Maximum, SampleCount (pre check ya hecho)
                  stat = string
                  period = optional(number, 300)
                  namespace = string 
                  metric_name = string 
                  unit = optional(string)
                  dimensions = optional(object({
                    name = string 
                    value = string 
                  }))
                }))
                
                expression = optional(string)
              }))

              tags = optional(map(string), {})
            })
          }))

          target_tracking_scaling = optional(object({
            target_value = number 

            disable_scale_in = optional(bool, false)

            # predefined_metric y custom_metrics no debe tener valor a la vez (pre check ya hecho)

            predefined_metric = optional(object({
              # posibles valores ASGAverageCPUUtilization, ASGAverageNetworkOut, ASGAverageNetworkIn, ALBRequestCountPerTarget (pre check ya hecho)
              type = string
              # resource_label solo es necesario en este caso cuando type vale ALBRequestCountPerTarget (pre check ya hecho)
              # en vez de obligar al usuario a computar el valor resource_label, lo hacemos nosotros
              # las instrucciones de cómo hacerlo están en: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_policy#resource_label-2
              # en el caso de target tracking scaling este valor es opcional, en otros casos no
              resource_label = optional(object({
                # debe ser un LB declarado en este modulo (pre check ya hecho)
                # validar que el LB esté enlazado al TG (pre check ya hecho)
                # esto para todos los tipos de resource labels, solo pueden indicarse nombres de ALBs (pre check ya hecho)
                load_balancer_name = string
                # validar que sea un TG declarado en este modulo (pre check ya hecho)
                # validar que sea un TG al que el ASG esté enlazado (pre check ya hecho)
                target_group_name = string
              }))
            }))

            # las claves se mapean a cada propiedad metric_name de los bloques customized_metric_specification
            # este array tiene entre 1 y 10 posiciones, si se le da valor (pre check ya hecho)
            custom_metrics = optional(list(object({
              # este id debe ser unico en los objetos dentro de un mismo array  (pre check ya hecho)
              id = string 
              label = optional(string) 
              
              # solo uno de los objetos de un mismo array puede tener esto valiendo true (pre check ya hecho)
              return_data = optional(bool, true)

              # metric_stat y expression no pueden tener valor al mismo tiempo  (pre check ya hecho)
              metric_stat = optional(object({
                # valores permitidos Sum, Average, Minimum, Maximum  (pre check ya hecho)
                stat = string
                # debe ser o bien 10, 30 o 60
                period = optional(number, 60)
                namespace = string 
                metric_name = string 
                dimensions = optional(object({
                  name = string 
                  value = string 
                }))
              }))
              
              expression = optional(string)
            })))
          }))
        })), {})

        # estas policies pueden convivir con el escalado manual, en principio, a menos que se configure que estas politicas afecten a la cantidad de instancias deseadas
        predictive_policies = optional(map(object({
          enabled = optional(bool, true)

          # si esta propiedad vale true, la propiedad mode vale ForecastAndScale , si vale false, mode vale ForecaastOnly
          # 0 ó una como maximo de las politicas indicadas aqui debe tener esto valiendo true  (pre check ya hecho)
          act_on_scaling = optional(bool, false)
          instance_warmup = optional(number)

          # valor 0 ó positivo  (pre check ya hecho)
          scheduling_buffer_time = optional(number, 300)

          forecast_reaching_max_capacity = optional(object({
            # valores permitidos HonorMaxCapacity, IncreaseMaxCapacity (pre check ya hecho)
            behavior = optional(string, "HonorMaxCapacity")
            # valor entre 0 y 100  (pre check ya hecho)
            buffer = optional(number)
          }), {})

          metric_config = object({
            target_value = number

            # hay que dar valor, o bien a load_spec y scaling_spec (juntos), o a pair_spec , los tres no pueden tener valor a la vez, los 2 primeros son excluyentes con el 3ero  (pre check ya hecho)
            load_spec = optional(object({
              # esto se mapea al bloque predefined_load_metric_specification
              predefined = optional(object({
                # valores permitidos "ASGTotalCPUUtilization", "ASGTotalNetworkIn", "ASGTotalNetworkOut", "ALBTargetGroupRequestCount" (pre check ya hecho)
                metric_type = string
                # las instrucciones están en: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_policy#resource_label-2
                resource_label = object({
                  # debe ser un LB declarado en este modulo (pre check ya hecho)
                  # validar que el LB esté enlazado al TG (pre check ya hecho)
                  load_balancer_name = string
                  # validar que sea un TG declarado en este modulo (pre check ya hecho)
                  # validar que sea un TG al que el ASG esté enlazado (pre check ya hecho)
                  target_group_name = string
                })
              }))

              # esto se mapea al bloque customized_load_metric_specification, dentro tiene entre 1 y 10 bloques metric_data_queries (pre check ya hecho), y dentro va el contenido definido aquí
              custom_data_queries = optional(list(object({
                # este id debe ser unico en los objetos dentro de un mismo array  (pre check ya hecho)
                id = string 
                label = optional(string)

                # solo uno de los objetos de un mismo array puede tener esto valiendo true (pre check ya hecho)
                return_data = optional(bool, true)

                # metric_stat y expression no pueden tener valor al mismo tiempo  (pre check ya hecho)
                expression = optional(string)

                metric_stat = optional(object({
                  # valores permitidos Sum, Average, Minimum, Maximum  (pre check ya hecho)
                  stat = string
                  namespace = string 
                  metric_name = string
                  unit = optional(string) 
                  dimensions = optional(object({
                    name = string 
                    value = string 
                  }))
                }))
              })))
            })) 

            scaling_spec = optional(object({
              # esto se mapea al bloque predefined_scaling_metric_specification
              predefined = optional(object({
                # valores permitidos: ASGAverageCPUUtilization,ASGAverageNetworkIn,ASGAverageNetworkOut,ALBRequestCountPerTarget (pre check ya hecho)
                metric_type = string
                # las instrucciones están en: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_policy#resource_label-2
                resource_label = object({
                  # debe ser un LB declarado en este modulo (pre check ya hecho)
                  # validar que el LB esté enlazado al TG (pre check ya hecho)
                  load_balancer_name = string
                  # validar que sea un TG declarado en este modulo (pre check ya hecho)
                  # validar que sea un TG al que el ASG esté enlazado (pre check ya hecho)
                  target_group_name = string
                })
              }))

              # esto se mapea al bloque customized_scaling_metric_specification, dentro tiene hasta 10 bloques metric_data_queries (pre check ya hecho), y dentro va el contenido definido aquí
              custom_data_queries = optional(list(object({
                id = string 
                label = optional(string)

                return_data = optional(bool, true)

                expression = optional(string)

                metric_stat = optional(object({
                  stat = string
                  namespace = string 
                  metric_name = string
                  unit = optional(string) 
                  dimensions = optional(object({
                    name = string 
                    value = string 
                  }))
                }))
              })))
            }))

            # esto se mapea al bloque predefined_metric_pair_specification
            pair_spec = optional(object({
              # valores posibles ASGCPUUtilization, ASGNetworkIn, ASGNetworkOut, or ALBRequestCount (pre check ya hecho)
              metric_type = string
              # las instrucciones de cómo hacerlo están en: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_policy#resource_label-2
              resource_label = object({
                # debe ser un LB declarado en este modulo (pre check ya hecho)
                # validar que el LB esté enlazado al TG (pre check ya hecho)
                load_balancer_name = string
                # validar que sea un TG declarado en este modulo (pre check ya hecho)
                # validar que sea un TG al que el ASG esté enlazado (pre check ya hecho)
                target_group_name = string
              })
            }))
          })
        })), {})
      }), {})

      ##################################################
      # PLACEMENT
      ##################################################

      placement = object({
        # esto se mapea a la propiedad vpc_zone_identifier y debe convertirse en un array de IDs
        subnets = map(object({
          # se debe indicar al menos una subred, y no debe haber IDs repetidos (pre checks ya hechos)
          id = string
        }))
      })

      ##################################################
      # INSTANCE CONFIG
      ##################################################

      instance_config = object({
        launch_template = object({
          # esto debe referirse a uno de los nombres de launch template indicado en el map var.launch_template_config  (pre check ya hecho)
          name = string

          # comentado que esto es una propieddad para que el usuario pueda indicar qué pasa cuando se crea una nueva version de la Launch template asociada (se crea una nueva version cada vez que se aplica el codigo terraform aunque no se haya cambiado nada)
          # posibles valores (pre check ya hecho):

          # - always_instance_refresh : valor por defecto, en el recurso aws_autoscaling_group, en la propiedad launch_template.version, se pone el valor: aws_launch_template.launch_templates[each.value.instance_config.launch_template_name].latest_version

          # - latest_version : Se supone que si , en el recurso aws_autoscaling_group, en la propiedad launch_template.version, se pone el valor: "$Latest" , no tiene lugar un instance refresh cada vez que se aplica el codigo terraform, pero no se si sera verdad o no, hasta que lo pruebe

          # - version:<numero>      de esta manera el usuario puede indicar una version concreta, indicar en readme que no se recomienda este metodo, porque el modulo no comprueba si dicha version existe o no, y porque puede dar lugar a problemas
          version_behavior = optional(string, "latest_version")
        })

        mixed_instances = optional(object({
          specification = object({
            # debe darse valor o bien a types o bien a requirements, pero no a ambos a la vez (pre check ya hecho)

            # este array debe tener al menos una posicion (pre check ya hecho)
            types = optional(list(object({
              type = string
              weighted_capacity = optional(number)
            })))

            requirements = optional(object({
              cpu = object({
                count = object({
                  min = number
                  max = optional(number)
                })

                # valores del array amazon-web-services, amd, intel  (pre check ya hecho)
                manufacturers = optional(list(string))
              })

              memory = object({
                size_mib = object({
                  min = number
                  max = optional(number)
                }) 

                gib_per_cpu = optional(object({
                  min = optional(number)
                  max = optional(number)
                }))
              })

              accelerator = optional(object({
                count = optional(object({
                  min = optional(number)
                  max = optional(number, 0)
                }))

                # posibles valores del array amazon-web-services, amd, nvidia, xilinx (pre check ya hecho)
                # si se da valor al array debe tener al menos una posicion (pre check ya hecho)
                manufacturers = optional(list(string))

                memory_mib = optional(object({
                  min = optional(number)
                  max = optional(number, 0)
                }))

                # posibles valores del array fpga, gpu, inference (pre check ya hecho)
                # si se da valor al array debe tener al menos una posicion (pre check ya hecho)
                types = optional(list(string))
              }), {})

              # posibles valores excluded, included, required (pre check ya hecho)
              bare_metal = optional(string, "excluded")

              # posibles valores excluded, included, required (pre check ya hecho)
              burstable_performance = optional(string, "excluded")

              # valores permitidos del array current, previous (pre check ya hecho)
              # si se da valor al array debe tener al menos una posicion (pre check ya hecho)
              instance_generations = optional(list(string))

              instance_types = optional(object({
                # solo una propiedad puede tener valor a la vez, aunque puede ser que ninguna lo tenga (pre check ya hecho)
                # si se da valor al array debe tener al menos una posicion (pre check ya hecho)
                allowed = optional(list(string))

                # si se da valor al array debe tener al menos una posicion (pre check ya hecho)
                excluded = optional(list(string))
              }), {})

              require_hibernate_support = optional(bool, false)

              ebs_bandwidth_mbps = optional(object({
                min = optional(number)
                max = optional(number)
              }))

              local_storage = optional(object({
                # posibles valores included, excluded, required (pre check ya hecho)
                # esto se mapea a la propiedad local_storage
                spec = optional(string, "included")

                # posibles valores hdd, ssd (pre check ya hecho)
                # si se da valor al array debe tener al menos una posicion (pre check ya hecho)
                types = optional(list(string))

                total_size_gb = optional(object({
                  min = optional(number)
                  max = optional(number)
                }))
              }), {})

              network = optional(object({
                bandwidth_gbps = optional(object({
                  min = optional(number)
                  max = optional(number)
                }))

                interface_count = optional(object({
                  min = optional(number)
                  max = optional(number)
                }))
              }), {})

              spot_max_price = optional(object({
                # solo se puede indicar una de estas dos propiedades, no ambas a la vez, aunque ambas pueden valer null a la vez (pre check ya hecho)

                # estas propiedades soportan o bien la string "disabled" o un numero positivo, si es disabled, el valor a pasar al recurso aws es 999999 (pre check ya hecho)
                percentage_of_on_demand_optimal_price = optional(string)
                percentage_over_spot_lowest_price = optional(string)
              }), {})

              on_demand_max_price = optional(object({
                # estas propiedades soportan o bien la string "disabled" o un numero positivo, si es disabled, el valor a pasar al recurso aws es 999999 (pre check ya hecho)
                percentage_over_lowest_price = optional(string)
              }), {})
            }))
          })

          distribution = optional(object({
            # este valor no debe ser mayor que la capacidad maxima del ASG (pre check ya hecho)
            on_demand_base_capacity = optional(number)

            on_demand_added_capacity = object({
              # un numero entre 0 y 100 (pre check ya hecho)
              # si esto valo algo que no sea 100, la launch template debe no incluir la config sobre el tema de las spot instances (pre check ya hecho)
              percentage = number

              # posibles valores prioritized, lowest-price (pre check ya hehco)
              # esto no puede tener el valor prioritized si se usan lo requirements (pre check ya hecho)
              allocation_strategy = optional(string, "lowest-price")
            })

            spot_added_capacity = optional(object({
              # posibles valores lowest-price, capacity-optimized, price-capacity-optimized (pre check ya hecho)
              allocation_strategy = optional(string, "price-capacity-optimized")

              max_price = optional(number)

              # solamente puede tener valor cuando allocation_strategy vale lowest-price , y en ese caso el por defecto es 2, el resto de las veces debe ser null (pre check ya hecho)
              # esto debe valer entre 1 y 20 (pre check ya hecho)
              instance_pools = optional(number)

              # esto no puede valer true en caso de que allocation_strategy valga lowest-price (pre check ya hecho)
              capacity_rebalance = optional(bool, true)
            }), {})
          }))
        }))

        default_warmup = optional(number, 30)

        # debe ser un número, o bien 0 o bien entre 86400 y 31536000 (pre check ya hecho)
        max_lifetime = optional(number, 0)

        # esto se mapea a la propiedad metrics_granularity, si el valor es false, el valor a pasar es null, si vale true, el valor a indicar es "1Minute"
        improved_metrics_granularity = optional(bool, false)
        
        health_check_config = optional(object({
          # valores permitidos EC2 y ELB (pre check ya hecho)
          type = optional(string, "EC2")
          grace_period = optional(number, 300)
        }), {})

        instance_refresh = optional(object({
          # si esto vale false, no se debe indicar siquiera un bloque instance_refresh en el recurso aws_autoscaling_group, y si vale true, al indicar el bloque la propiedad strategy vale "Rolling"
          enabled = optional(bool, true)

          # comentado en readme que no se comprueba la validez de los valores introducidos en este array
          triggers = optional(list(string), ["launch_template"])

          preferences = optional(object({
            checkpoint_delay = optional(number, 3000)
            checkpoint_percentages = optional(list(number), [])
            
            # valor de 100-200 (pre check ya hecho)
            max_healthy_percentage = optional(number, 100)

            # valor de 0-100  (pre check ya hecho)
            min_healthy_percentage = optional(number, 90) 

            skip_matching = optional(bool, false)

            auto_rollback = optional(bool, false)

            cloudwatch_alarms = optional(list(string), [])

            # posibles valores Ignore, Wait, Refresh  (pre check ya hecho)
            scale_in_protected_instances = optional(string, "Ignore")

            # posibles valores Ignore, Wait, Terminate  (pre check ya hecho)
            standby_instances = optional(string, "Ignore")
          }), {})
        }), {})
      })

      ##################################################
      # LIFECYCLE HOOKS
      ##################################################

      lifecycle_hook_config = optional(map(object({
        # valores permitidos "autoscaling:EC2_INSTANCE_LAUNCHING","autoscaling:EC2_INSTANCE_TERMINATING" (pre check ya hecho)
        lifecycle_transition = string

        # 0 ó 1 como maximo de los hooks indicados aqui debe tener esta propiedad valiendo true (pre check ya hecho)
        initial_hook = optional(bool, false)

        # esta propiedad se mapea a default_result
        # valores permitidos CONTINUE y ABANDON  (pre check ya hecho)
        timeout_or_failure_result = optional(string, "ABANDON")

        # se mapea a la propiedad heartbeat_timeout
        timeout_seconds = optional(number, 2000)        

        notification = optional(object({
          target_arn = string
          role_arn = string
          metadata = optional(string)
        }))        
      })), {})

      ##################################################
      # NOTIFICATIONS
      ##################################################

      notifications = optional(object({
        # esto se mapea a la propiedad notifications del recurso aws_autoscaling_notification
        # valores permitidos "autoscaling:EC2_INSTANCE_LAUNCH", "autoscaling:EC2_INSTANCE_LAUNCH_ERROR", "autoscaling:EC2_INSTANCE_TERMINATE", "autoscaling:EC2_INSTANCE_TERMINATE_ERROR", "autoscaling:TEST_NOTIFICATION" (pre check ya hecho)
        events = optional(list(string), [])

        # para poder dar valor a esto, events debe tener al menos un valor valido (pre check ya hecho)
        topic_arn = optional(string)
      }), {})

      ##################################################
      # SCHEDULES
      ##################################################

      # cada objeto de estos se mapea a un recurso tipo aws_autoscaling_schedule, y las claves van a la propiedad scheduled_action_name
      # comprobar si, al crear el ASG con acciones declaradas aquí, y aplicar el codigo terraform, se crean esas acciones en la consola AWS del navegador => si
      # comprobar tambien, si cuando alteramos el codigo terraform para quitar una accion de este map, y al volver a aplicar el codigo, la accion se quita de la lista de acciones planificadas => si, y no actua sobre el scaling
      # comprobar ademas si una vez que una accion ya se ha realizado, sigue siendo necesario que esté indicada en el codigo o no => no, de hecho no podemos hacer apply con codigo terraform que tiene acciones cuya fecha de inicio está en el pasado
      # por tanto no es posible por ejemplo editar la cantidad de instancias y demás con capacity.min_zise y max_size mientras hay un schedule activo, porque si esta activo, la fecha de inicio está en el pasado, y por tanto no se puede hacer apply. Para poder cambiar el min y max size, hay que o bien quitar la declaracion del schedule, o moverlo a un punto en el futuro. De esa manera no interactúa con el scaling fijo

      schedule = optional(map(object({
        capacity = optional(object({
          # los valores de esto son todos los positivos, y -1, y cuando vale -1 indica que no se hacen cambios al valor min_size del ASG (pre check hecho)
          min_size = optional(number, -1)

          # los valores de esto son todos los positivos, y -1, y cuando vale -1 indica que no se hacen cambios al valor max_size del ASG (pre check hecho)
          max_size = optional(number, -1)

          # los valores de esto son todos los positivos, y -1, y cuando vale -1 indica que no se hacen cambios al valor desired_capacity del ASG (pre check hecho)
          desired_size = optional(number, -1)
        }), {})

        time = optional(object({
          # la fecha de end_time debe ser posterior a start_time (pre check ya hecho)

          # esto esta en formato UTC: "YYYY-MM-DDThh:mm:ssZ" (e.g. "2021-06-01T00:00:00Z") (pre check hecho)
          # si no se da valor a recurrence_cron_expr (indicando que el schedule no es recurrente sino que ocurre una sola vez) es necesario indicar una hora de inicio (pre check ya hecho)
          start_time_utc = optional(string)

          # esto esta en formato UTC: "YYYY-MM-DDThh:mm:ssZ" (e.g. "2021-06-01T00:00:00Z") (pre check hecho)
          end_time_utc = optional(string)

          # esto es sintaxis Cron (pre check hecho)
          recurrence_cron_expr = optional(string)

          # en mi caso para que funcione tiene que ser "Europe/Madrid"
          recurrence_expr_time_zone = optional(string)
        }), {})
      })), {})

      ##################################################
      # MISC
      ##################################################

      force_delete = optional(bool, false)

      # valores permitidos Launch, Terminate, HealthCheck, ReplaceUnhealthy, AZRebalance, AlarmNotification, ScheduledActions, AddToLoadBalancer, InstanceRefresh (pre check hecho)
      suspended_processes = optional(list(string))

      # si no se le da valor, deberia valer null
      enabled_metrics = optional(list(string))

      # las etiquetas se indican a traves de un bloque dinamico, se usa el bloque tag {}, en mi caso la propiedad propagate_at_launch siempre va a valer true
      tags = optional(map(string), {})
    })
  )

  default = {}

  description = "Opciones para la configuración de auto scaling groups."
}

##################################################
##################################################
# LAUNCH TEMPLATES
##################################################
##################################################

variable "launch_template_config" {
  # comentado en README que, por como funciona el recurso aws_launch_template, cada vez que se aplica el codigo terraform se crea una nueva version del template, aunque no se haya hecho ningun cambio a los launch
  type = map(object({
    template_description = optional(string)
    
    ami = string

    # indicado en README que no se comprueba si esto tiene un valor correcto
    instance_type = string

    iam_instance_profile = optional(object({
      # estas dos propiedades no pueden tener valor a la vez, pero una si debe tenerlo (pre check ya hecho)
      name = optional(string)
      arn = optional(string)
    }))

    ##################################################
    # NETWORKING
    ##################################################

    # posibles valores ip-name resource-name (pre check ya hecho)
    hostname_type = optional(string, "ip-name")

    networking = optional(object({
      assign_public_ip_address = optional(bool, false)

      security_groups = optional(map(object({
        id = string
      })), {})
    }), {})

    ##################################################
    # SSH KEY
    ##################################################

    key_pair_options = optional(object({
      # esto simboliza, a grandes rasgos, un objeto de clave SSH creado con el recurso aws_key_pair
      # si ya se ha creado una clave SSH previamente y se quiere usar, simplemente se puede pasar usando este objeto
      existing = optional(object({
        key_name = string
      }))

      # si se quiere crear una clave SSH nueva, se da valor a este objeto y sus propiedades
      new = optional(object({
        # no se pueden indicar nombres squi que no existan en la var.launch_template_ssh_key_config  (pre check ya hecho)
        key_name = string
      }))
    })) 

    ##################################################
    # STORAGE
    ##################################################

    # tener en cuenta que las caracteristicas del volumen primario son especificadas por la AMI seleccionada, aqui se definen vollumene sadicionales solamente
    storage = optional(object({
      ebs_optimized = optional(bool, false)

      additional_ebs_volumes = optional(list(object({
        # este nombre debe ser unico en un mismo array (pre check ya hecho)
        device_name = string
        # este nombre debe ser unico en un mismo array (pre check ya hecho)
        # comentado en readme que el hecho de dar valor a esta propiedad convierte al volumen en uno te tipo instance store, temporal, y que hacer que no se pueda dar valor a volume_options, ni a snapshot_id, ni a encryption
        virtual_name = optional(string)

        snapshot_id = optional(string)

        delete_on_termination = optional(bool, true)

        volume_options = optional(object({
          size = optional(number, 8)
          # existen tipos predefinidos como gp3, standard,  (pre check ya hecho)
          type = optional(string, "standard")
          # solo se puede indicar iops en algunos tipos de volumenes como gp3  (pre check ya hecho)
          # el ratio entre iops / size no debe ser mayor que 50  (pre check ya hecho)
          iops = optional(number)
        }), {})

        encryption = optional(object({
          encrypted = optional(bool, false)
          # esto solo puede tener valor si encrypted vale true  (pre check ya hecho)
          kms_key_id = optional(string)
        }), {})
      })), [])
    }), {})

    ##################################################
    # METADATA
    ##################################################

    metadata_service = optional(object({
      # si vale true, se pasa el valor enabled , si vale false se pasa disabled
      enabled = optional(bool, true)

      # si vale true, se pasa el valor required, si vale false, se pasa optional
      require_tokens = optional(bool, true)

      # si vale true, se pasa el valor enabled , si vale false se pasa disabled
      access_tags = optional(bool, true)

      # de momento la pocion http_protocol_ipv6 siempre va a recibir la opcion disabled
      # de momento la opcion http_put_response_hop_limit va a valer siemre 32
    }), {})

    ##################################################
    # MISC
    ##################################################

    cpu_options = optional(object({
      core_count = optional(number)
      threads_per_core = optional(number)
    }), {})

    state_options = optional(object({
      stop_protection = optional(bool, false)
      termination_protection = optional(bool, false)
      # valores permitidos stop y terminate (pre check ya hecho)
      shutdown_behavior = optional(string, "terminate")
      support_hibernation = optional(bool, false)
      automatic_recovery = optional(string)
      detailed_monitoring = optional(bool, false)
    }), {})

    market_options = optional(object({
      # solo puede o bien valer null, o valer spot (pre check ya hecho)
      market_type = optional(string)

      # este objeto solo debe tener valor si market_type vale "spot" (pre check ya hecho)
      spot_options = optional(object({
        max_price = optional(number)
        
        # posibles valores hibernate, stop, or terminate (pre check ya hecho)
        instance_interruption_behavior = optional(string, "terminate")
        # posibles valores one-time, persistent (pre check ya hecho)
        
        # para que esta opcion valga one-time se tiene que configurar el shutdown_behavior para que valga terminate (pre check ya hecho)
        # para que esta opcion valga persistent se tiene que configurar el shutdown_behavior para que NO valga terminate (pre check ya hecho)
        request_type = optional(string, "one-time")
      }))
    }), {})

    # esto debe ser una string, y el módulo se encarga de pasarla a base64 si no lo está
    user_data = optional(string)

    # solo pueden introducirse valores escalares (pre check ya hecho)
    tags = optional(map(string), {})

    # solo pueden introducirse valores escalares (pre check ya hecho)
    instance_tags = optional(map(string), {})
  }))

  default = {}

  description = "Opciones para la configuración de launch templates."
}

##################################################
# LAUNCH TEMPLATES - SSH KEYS
##################################################

variable "launch_template_new_ssh_key_config" {
  # las claves de este map no deben coincidor en nombre con las claves indicadas en loso nombres de claves existentes de var.launch_template_config (pre check ya hecho)
  type = map(object({
    # si se quiere crear una clave SSH nueva, se da valor a este objeto y sus propiedades, y su nombr (las claves del map) se indican en el objeto ssh_key_pair.new.key_name del launch template correspondiente
    public_key = string 
    algorithm = optional(string)
    tags = optional(map(string))
  }))

  default = {}

  description = "Configuración para las claves SSH nuevas a crear por este módulo."
}
