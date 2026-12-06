
# app_name is the primary key 


locals {
  applications = [
    {
        app_name = "App1",

        backend = {
            instance_type = "t3.micro"
            ami = "ami-03ac8627e3c4ddf31"
        }

        database = {
            instance_type = "t3.micro"
            ami = "ami-03ac8627e3c4ddf31"
        }
    },
    # {
    #     app_name = "App2",

    #     backend = {
    #         instance_type = "t3.micro"
    #         ami = "ami-03ac8627e3c4ddf31"
    #     }

    #     database = {
    #         instance_type = "t3.micro"
    #         ami = "ami-03ac8627e3c4ddf31"
    #     }
    # },
  ]
}

