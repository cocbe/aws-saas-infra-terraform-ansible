#!/bin/bash

set -euo pipefail

rm -f key.pem


cd terraform

echo "Terraform applying...." 


terraform init -input=false
terraform apply -auto-approve

terraform output -raw private_key > ../key.pem;


chmod 400 ../key.pem


echo "Terraform done. A private key is created!" 


public_ips=$(terraform output -json public_ips)
database_ips=$(terraform output -json database_ips)

mapfile -t apps < <( echo $public_ips | jq -r "keys[]") 

echo ${apps[@]}


inventory="all:\n"
inventory+="  children:\n"
inventory+="    backend:\n"
inventory+="      hosts:\n"

for name in "${apps[@]}"; do
    inventory+="        \"$name\":\n"
    inventory+="          ansible_host: $(echo "$public_ips" | jq -r ".${name}")\n"
done

inventory+="    database:\n"
inventory+="      hosts:\n"

for name in "${apps[@]}"; do
    inventory+="        \"${name}-db\":\n"
    inventory+="          ansible_host: $(echo "$database_ips" | jq -r ".${name}")\n"
    inventory+="          ansible_ssh_common_args: '-o ProxyCommand=\"ssh -i ../key.pem -W %h:%p ubuntu@$(echo "$public_ips" | jq -r ".${name}")\"'\n"
done

inventory+="  vars:\n"
inventory+="    ansible_user: ubuntu\n"
inventory+="    ansible_ssh_private_key_file: ../key.pem\n"
echo "Ansible inventory created!"


sleep 0.5 

cd ..

printf '%b' "$inventory" > ansible/inventory/inventory.yml

echo "Servers configuration using ansible..."

cd ansible 

ansible-playbook -i inventory/inventory.yml playbook.yml

echo "Servers configuration is done..."

echo "SERVERS :-"

for name in "${apps[@]}"; do
    echo "$name :- http://$(echo "$public_ips" | jq -r ".${name}") "
done