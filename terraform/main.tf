
#################


resource "tls_private_key" "tls" {
  algorithm = "RSA"
  rsa_bits  = 4096
}


resource "aws_key_pair" "keypair" {
  key_name   = "application-keypair"
  public_key = tls_private_key.tls.public_key_openssh
}

#################


module "apps" {
    source = "./modules/application"
    for_each = {
      for app in local.applications : 
      app.app_name => app
    }

    app = each.value.app_name
    keypair = aws_key_pair.keypair.key_name
    backend_instance_type = each.value.backend.instance_type
    backend_ami = each.value.backend.ami
    database_instance_type = each.value.database.instance_type
    database_ami = each.value.database.ami

    providers = {
      aws = aws.london
    }
}


#################


output "private_key" {
    value = tls_private_key.tls.private_key_pem
    sensitive = true
}

output "public_ips" {
  value = {
    for app_name,app_module in module.apps :
    app_name => app_module.backend_ip
  }
}

output "database_ips" {
  value = {
    for app_name,app_module in module.apps :
    app_name => app_module.database_ip
  }
}

