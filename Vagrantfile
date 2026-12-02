require "securerandom"

Vagrant.configure("2") do |config|
  token_file = File.join(__dir__, ".k3s-token")
  unless File.exist?(token_file)
    File.write(token_file, "#{SecureRandom.hex(32)}\n")
  end
  cluster_token = File.read(token_file).strip

  config.vm.box = "alpine-virtualbox"
  config.vm.box_url = File.expand_path(
    "../kubernetes-cluster-alpine-linux/output/alpine-virtualbox.box",
    __dir__
  )
  config.vm.box_check_update = false
  config.ssh.username = "vagrant"
  config.ssh.password = "vagrant"
  config.ssh.insert_key = true
  config.ssh.shell = "/bin/ash"
  config.vm.synced_folder ".", "/vagrant", disabled: true

  nodes = {
    "master" => { ip: "192.168.56.10", memory: 2048, role: "server" },
    "slave1" => { ip: "192.168.56.11", memory: 1024, role: "agent" },
    "slave2" => { ip: "192.168.56.12", memory: 1024, role: "agent" }
  }

  nodes.each do |name, node|
    config.vm.define name do |machine|
      machine.vm.hostname = "k8s-#{name}"
      machine.vm.network "private_network", ip: node[:ip]
      machine.vm.provision "shell",
        path: "scripts/provision-node.sh",
        args: [node[:role], node[:ip]],
        env: { "K3S_CLUSTER_TOKEN" => cluster_token }

      machine.vm.provider "virtualbox" do |vb|
        vb.name = "k8s-#{name}"
        vb.memory = node[:memory]
        vb.cpus = 1
      end
    end
  end
end
