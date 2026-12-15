##################################################
# APPLY - LAUNCH TEMPLATE
##################################################

mock_provider "aws" {}

variables {
  launch_template_new_ssh_key_config = {
    ssh_key_1 = {
      public_key = "mock-public_key"
    }
  }
}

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
        fixed = "vpc_test_aws_create_network_service_test_apply_launch_template"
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
          "static:subn_test_aws_create_network_service_test_apply_launch_template",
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
          "static:subn_test_aws_create_network_service_test_apply_launch_template",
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
          description = "allow_port_443_from_any"
          ip_protocol = "tcp"
          ports = {
            port = 443
          }
          origin = {
            cidr_ipv4 = "0.0.0.0/0"
          }
        }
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

run "integration_launch_template_basic" {
  variables {
    launch_template_config = {
      lt_apache = {
        # AMI de Ubuntu 24.04
        ami = "ami-04771ec42429a9425"
        instance_type = "t3.micro"

        networking = {
          security_groups = {
            default_sg = {
              id = run.setup_vpc.default_security_group.id
            }
          }
        }

        key_pair_options = {
          new = {
            key_name = "ssh_key_1"
          }
        }

        user_data = <<-EOF
          #!/bin/bash
          apt update
          apt install apache2 -y
        EOF
      }
    }
  }

  assert {
    condition = (
      (
        local.output_launch_templates_map["lt_apache"].instance_type == "t3.micro"
      ) && (
        local.output_launch_templates_map["lt_apache"].key_name == "ssh_key_1"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Launch Templates, en tests de integración con mock providers."
  }
}

run "integration_launch_template_storage" {
  variables {
    launch_template_config = {
      lt_apache = {
        # AMI de Ubuntu 24.04
        ami = "ami-04771ec42429a9425"
        instance_type = "c5d.large"

        networking = {
          security_groups = {
            default_sg = {
              id = run.setup_vpc.default_security_group.id
            }
          }
        }

        key_pair_options = {
          new = {
            key_name = "ssh_key_1"
          }
        }

        storage = {
          ebs_optimized = true 
          additional_ebs_volumes = [
            # volumen sencillo
            {
              device_name = "/dev/sdc"
            },
            # volumen que personaliza opciones del volumen y configura IOPS
            {
              device_name = "/dev/sdd"
              volume_options = {
                size = 100
                type = "io2"
                iops = 3000
              }
            },
            # volumen que personaliza opciones de encriptado
            {
              device_name = "/dev/sde"
              encryption = {
                encrypted = true
              }
            },
            # volumen de tipo instance store
            {
              device_name = "/dev/sdf"
              virtual_name = "ephemeral0"
            }
          ]
        }

        user_data = <<-EOF
          #!/bin/bash
          apt update
          apt install apache2 -y
        EOF
      }
    }
  }

  assert {
    condition = (
      (
        length(local.output_launch_templates_map["lt_apache"].block_device_mappings) == 4
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Launch Templates, en tests de integración con mock providers."
  }
}

run "integration_launch_template_market_options" {
  variables {
    launch_template_config = {
      lt_apache = {
        # AMI de Ubuntu 24.04
        ami = "ami-04771ec42429a9425"
        instance_type = "t3.micro"

        networking = {
          security_groups = {
            default_sg = {
              id = run.setup_vpc.default_security_group.id
            }
          }
        }

        key_pair_options = {
          new = {
            key_name = "ssh_key_1"
          }
        }

        user_data = <<-EOF
          #!/bin/bash
          apt update
          apt install apache2 -y
        EOF

        state_options = {
          shutdown_behavior = "stop"
        }

        market_options = {
          market_type = "spot"

          spot_options = {
            instance_interruption_behavior = "stop"

            request_type = "persistent"
          }
        }
      }
    }
  }

  assert {
    condition = (
      (
        local.output_launch_templates_map["lt_apache"].instance_market_options[0].spot_options[0].spot_instance_type == "persistent"
      )
    )
    error_message = "Ha habido algún problema validando la configuración de Launch Templates, en tests de integración con mock providers."
  }
}