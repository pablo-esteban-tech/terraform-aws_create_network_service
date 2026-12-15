##################################################
# APPLY - TARGET GROUP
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

run "integration_target_group_alb" {
  variables {
    # un TG enlazado a un ALB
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

        load_balancing_config = {
          load_balancing_algorithm_type = "round_robin"
          slow_start = 60

          dns_failover = {
            minimum_healthy_targets_percentage = 50
          }

          stickiness = {
            enabled = true 
            type = "lb_cookie"
            cookie_duration = "7200"
          }
        }
      }
    }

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
  }

  assert {
    condition = (
      (
        length(
          keys(local.output_target_groups_map)
        ) == 1
      ) && (
        tolist(local.output_target_groups_map["tg-alb-apache"].stickiness)[0].type == "lb_cookie"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración."
  }
}

run "integration_target_group_nlb" {
  variables {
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

    load_balancing_config = {
      nlb-mysql = {
        listeners = {
          main = {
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

        network_lb_config = {}
      }
    }
  }

  assert {
    condition = (
      (
        length(
          keys(local.output_target_groups_map)
        ) == 1
      ) && (
        tolist(local.output_target_groups_map["tg-nlb-mysql"].stickiness)[0].type == "source_ip"
      )
    )

    error_message = "Ha habido algún problema validando la configuración de Autoscaling Groups, en tests de integración."
  }
}