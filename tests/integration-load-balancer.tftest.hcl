##################################################
# APPLY - LAUNCH TEMPLATE
##################################################

# tras pruebas, no es posible usar mock probivers en este caso
# mock_provider "aws" {
#   mock_resource "aws_launch_template" {
#     defaults = {
#       id = "lt-12345678"
#     }
#   }

#   mock_resource "aws_autoscaling_policy" {
#     defaults = {
#       arn = "arn:v:automate:v:ec2:stop"
#     }
#   }

#   mock_resource "aws_lb_target_group" {
#     defaults = {
#       arn = "arn:aws:elasticloadbalancing:us-north-1:123456789123:targetgroup/tg-alb/a123456789123456"
#     }
#   }

#   mock_resource "aws_lb" {
#     defaults = {
#       arn = "arn:aws:elasticloadbalancing:us-north-1:123456789123:loadbalancer/app/lb-alb/a123456789123456"
#     }
#   }

#   mock_resource "aws_lb_listener" {
#     defaults = {
#       arn = "arn:aws:elasticloadbalancing:us-north-1:123456789123:listener/app/lb-alb/a123456789123456/a123456789123456"
#     }
#   }
# }

# run para establecer el entorno, crear una VPC, subredes, grupo de seguridad por defecto
run "setup_vpc" {
  module {
    # TODO hacer que se obtenga el modulo de un repo de git, con esta sintaxis:
    # "git::https://<url_al_repo>"
    source = "../aws_create_vpc"
  }

  variables {
    vpc_config = {
      name = {
        fixed = "vpc_test_terraform_create_network_service"
      }
      address_range = "10.195.0.0"
      subnet_mask = 16
      dns_config = {
        enable_dns_hostnames = true
        domain_name = "test-domain.com"
      }
    }

    region = {
      region = "eu-south-2"
    }
    availability_zones = {
      names = [
        "eu-south-2a",
        "eu-south-2b",
        "eu-south-2c"
      ]
    }

    public_subnet_config = {
      name = {
        schema = [
          "static:subn_test_terraform_create_network_service",
          "reserved:profile_name",
          "reserved:cidr_block",
          "reserved:index"
        ]
      }
      cidr_config = {
        subnet_mask = 24
      }
      placement = {
        count_per_az = 1
      }
    }

    isolated_private_subnet_config = {
      name = {
        schema = [
          "static:subn_test_terraform_create_network_service",
          "reserved:profile_name",
          "reserved:cidr_block",
          "reserved:index"
        ]
      }
      cidr_config = {
        subnet_mask = 24
      }
      placement = {
        count_per_az = 1
      }
    }

    default_security_group_config = {
      ingress = [
        {
          description = "allow_port_tcp_443_from_any"
          ip_protocol = "tcp"
          ports = {
            port = 443
          }
          origin = {
            cidr_ipv4 = "0.0.0.0/0"
          }
        },
        {
          description = "allow_port_tcp_3306_from_any"
          ip_protocol = "tcp"
          ports = {
            port = 3306
          }
          origin = {
            cidr_ipv4 = "0.0.0.0/0"
          }
        },
      ]
      egress = [
        {
          description = "allow_any_to_any"
          ip_protocol = "-1"
          destination = {
            cidr_ipv4 = "0.0.0.0/0"
          }
        }
      ]
    }

    s3_gateway_endpoint_config = {
      enable = false
    }
  }
}

run "integration_load_balancer_alb_basic" {
  variables {
    # un ALB que utiliza HTTP en su unico listener, con accion de tipo forward
    load_balancing_config = {
      alb-apache = {
        listeners = {
          http = {
            port = 80
            protocol = "HTTP"

            rules = {
              default = {
                actions = [
                  {
                    forward = {
                      target_groups = [
                        {
                          name = "tg-alb-apache"
                        }
                      ]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            default_sg = {
              id = run.setup_vpc.default_security_group.id
            }
          }
        }

        network_config = {
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        application_lb_config = {}
      }
    }

    target_group_config = {
      tg-alb-apache = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80 

          health_check = {
            unhealthy_threshold = 2
            interval = 20
            matcher = "200"
          }

          attachment = {
            # autoscaling_groups = [
            #   "asg_apache"
            # ]
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        length(
          keys(local.output_load_balancers_map)
        ) == 1
      ) && (
        tolist(local.output_load_balancers_map["alb-apache"].listeners["http"].default_action)[0].forward != null
      ) && (
        local.output_load_balancers_map["alb-apache"].listeners["http"].protocol == "HTTP"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Load Balancers, en tests de integración."
  }
}

run "integration_load_balancer_alb_listener_rules" {
  variables {
    # un ALB que utiliza varios listeners, con varias reglas, y hace pruebas con las acciones y condiciones
    load_balancing_config = {
      alb-apache = {
        listeners = {
          https = {
            port = 443
            protocol = "HTTPS"

            tls_options = {
              certificate = {
                existing = {
                  arn = "arn:aws:acm:us-east-1:123456789123:certificate/12345678-1234-1234-1234-123456789123"
                }
              }
            }

            rules = {
              default = {
                actions = [
                  {
                    forward = {
                      target_groups = [
                        {
                          name = "tg-alb-apache"
                        }
                      ]
                    }
                  }
                ]
              }

              fixed_response = {
                is_default = false 

                conditions = {
                  source_ip = [
                    "10.98.0.0/16"
                  ]
                }

                actions = [
                  {
                    fixed_response = {
                      message_body = {
                        web_content = {
                          url = "https://kernel.org"
                        }
                      }
                    }
                  }
                ]
              }
            }
          }

          http_redirect = {
            port = 80
            protocol = "HTTP"

            rules = {
              default = {
                actions = [
                  {
                    redirect = {
                      port = 443
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            default_sg = {
              id = run.setup_vpc.default_security_group.id
            }
          }
        }

        network_config = {
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        application_lb_config = {}
      }
    }

    target_group_config = {
      tg-alb-apache = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80 

          health_check = {
            unhealthy_threshold = 2
            interval = 20
            matcher = "200"
          }

          attachment = {
            # autoscaling_groups = [
            #   "asg_apache"
            # ]
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        length(
          keys(local.output_load_balancers_map)
        ) == 1
      ) && (
        tolist(
          tolist(
            local.output_load_balancers_map["alb-apache"].listeners["https"].additional_rules["fixed_response"].action
          )[0].fixed_response
        )[0].status_code == "200"
      ) && (
        length(
          tolist(
            tolist(
              local.output_load_balancers_map["alb-apache"].listeners["https"].additional_rules["fixed_response"].condition
            )[0].source_ip
          )[0].values
        ) == 1
      ) && (
        tolist(
          tolist(
            local.output_load_balancers_map["alb-apache"].listeners["http_redirect"].default_action
          )[0].redirect
        )[0].port == "443"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración."
  }
}

run "integration_load_balancer_alb_dns_record" {
  variables {
    # un ALB que crea un record DNS
    load_balancing_config = {
      alb-apache = {
        listeners = {
          http = {
            port = 80
            protocol = "HTTP"

            rules = {
              default = {
                actions = [
                  {
                    forward = {
                      target_groups = [
                        {
                          name = "tg-alb-apache"
                        }
                      ]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            default_sg = {
              id = run.setup_vpc.default_security_group.id
            }
          }
        }

        network_config = {
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        application_lb_config = {}

        dns_record_config = {
          type = "alias"
          hosted_zone = {
            # que este test sea exitosa depende de tener una zona DNS con el nombre indicado
            name = "example.com"
          }
          name = "alb-apache-terraform-test"
        }
      }
    }

    target_group_config = {
      tg-alb-apache = {
        target_config = {
          protocol = "HTTP"
          instance_port = 80 

          health_check = {
            unhealthy_threshold = 2
            interval = 20
            matcher = "200"
          }

          attachment = {
            # autoscaling_groups = [
            #   "asg_apache"
            # ]
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        length(
          keys(local.output_load_balancers_map)
        ) == 1
      ) && (
        local.output_load_balancers_map["alb-apache"].dns_record.name == "alb-apache-terraform-test"
      ) && (
        local.output_load_balancers_map["alb-apache"].dns_record.type == "A"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración."
  }
}

run "integration_load_balancer_nlb" {
  variables {
    load_balancing_config = {
      nlb-mysql = {
        listeners = {
          forward = {
            port = 3306
            protocol = "TCP"

            rules = {
              default = {
                actions = [
                  {
                    forward = {
                      target_groups = [
                        {
                          name = "tg-nlb-mysql"
                        }
                      ]
                    }
                  }
                ]
              }
            }
          }
        }

        security_config = {
          security_groups = {
            default_sg = {
              id = run.setup_vpc.default_security_group.id
            }
          }
        }

        network_config = {
          subnets = run.setup_vpc.subnets_per_profile["public"]
        }

        network_lb_config = {
          enable_cross_zone_load_balancing = true
        }
      }
    }

    # un TG enlazado a un NLB
    target_group_config = {
      tg-nlb-mysql = {
        target_config = {
          protocol = "TCP"
          instance_port = 3306

          health_check = {
            unhealthy_threshold = 2
            interval = 20
          }

          attachment = {
            # autoscaling_groups = [
            #   "asg_mysql"
            # ]
          }
        }

        load_balancing_config = {
          dns_failover = {
            minimum_healthy_targets_percentage = 50
          }

          stickiness = {
            enabled = true 
            type = "source_ip"
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        length(
          keys(local.output_load_balancers_map)
        ) == 1
      ) && (
        tolist(local.output_load_balancers_map["nlb-mysql"].listeners["forward"].default_action)[0].forward != null
      ) && (
        local.output_load_balancers_map["nlb-mysql"].enable_cross_zone_load_balancing
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Load Balancers, en tests de integración."
  }
}