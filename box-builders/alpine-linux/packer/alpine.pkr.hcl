packer {
  required_plugins {
    virtualbox = {
      source  = "github.com/hashicorp/virtualbox"
      version = ">= 1.1.4"
    }
  }
}

variable "alpine_iso_file" {
  type = string
}

variable "alpine_iso_sha256" {
  type = string
}

variable "root_ssh_private_key_file" {
  type = string
}

source "virtualbox-iso" "alpine" {
  guest_os_type = "Linux_64"
  iso_url       = "https://dl-cdn.alpinelinux.org/alpine/latest-stable/releases/x86_64/${var.alpine_iso_file}"
  iso_checksum  = "sha256:${var.alpine_iso_sha256}"

  vm_name              = "alpine-vagrant"
  cpus                 = 1
  memory               = 512
  disk_size            = 4096
  headless             = true
  http_directory       = "${path.root}/http"
  http_bind_address    = "0.0.0.0"
  boot_wait            = "25s"
  ssh_username         = "root"
  ssh_private_key_file = var.root_ssh_private_key_file
  ssh_timeout          = "30m"
  shutdown_command     = "poweroff"

  boot_command = [
    "root<enter><wait5>",
    "setup-interfaces -a<enter><wait10>",
    "rc-service networking start<enter><wait10>",
    "wget -O /root/answers http://{{ .HTTPIP }}:{{ .HTTPPort }}/answers<enter><wait5>",
    "wget -O /root/packer-root.pub http://{{ .HTTPIP }}:{{ .HTTPPort }}/rootkey<enter><wait3>",
    "printf 'ROOTSSHKEY=\"%s\"\\n' \"$(cat /root/packer-root.pub)\" >> /root/answers<enter><wait2>",
    "setup-alpine -f /root/answers<enter><wait30>",
    "VagrantBuild123<enter><wait2>",
    "VagrantBuild123<enter><wait30>",
    "vagrant<enter><wait2>",
    "vagrant<enter><wait2>",
    "VagrantBuild123<enter><wait2>",
    "VagrantBuild123<enter><wait60>",
    "y<enter><wait60>",
    "reboot<enter>"
  ]
}

build {
  sources = ["source.virtualbox-iso.alpine"]

  provisioner "file" {
    source      = "${path.root}/http/vagrant.pub"
    destination = "/tmp/vagrant.pub"
  }

  provisioner "shell" {
    script = "${path.root}/provision.sh"
  }

  post-processor "vagrant" {
    output = "${path.root}/../output/alpine-virtualbox.box"
  }
}
