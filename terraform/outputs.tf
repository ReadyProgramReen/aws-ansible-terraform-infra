
# Expose the public IPs of all 3 web servers to the terminal
# Uses a for expression to loop through the web_server module (for_each group)
# and map each server name to its public IP — similar to .map() in JavaScript
output "web_server_ips" {
    description = "Public IPs of all web servers"
    value = { for k, v in module.web_server : k => v.instance_ip}
}

# Expose the public IP of the Ansible control server to the terminal
# Simple single value — no loop needed since control_server is a single resource
output "control_server_ip" {
    description = "Public IP of the Ansible control server"
    value = module.control_server.instance_ip
}