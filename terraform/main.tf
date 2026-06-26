terraform{
    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "~> 5.0"
        }
    }
}

provider "aws" {
    region = "us-east-1"
}

# WEB SERVER using for_each to avoid repetition
module "web_server"{
    source = "./modules/ec2"
    ami = "ami-0b6d9d3d33ba97d99"
    instance_type = "t3.micro"
    key_name = "ansible-key"
    
    #name is the only variable that changes 
    for_each = toset(["web-server-1","web-server-2","web-server-3"])
    name =each.value
}

#Control Server - seperate block, different role
module "control_server"{
    source = "./modules/ec2"
    ami = "ami-0b6d9d3d33ba97d99"
    instance_type = "t3.micro"
    key_name = "ansible-key"

    name = "ansible-control-server"

}

