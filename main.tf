locals {
  kubeadm_config_patches = [for patch in fileset(path.module, "kubeadm-config-patches/*.yaml") : file(patch)]
}

resource "kind_cluster" "default" {
  name            = "terraform-ansible-kind"
  node_image      = "kindest/node:v1.27.1"
  kubeconfig_path = pathexpand("/tmp/config")
  wait_for_ready  = true

  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    node {
      role = "control-plane"

      kubeadm_config_patches = local.kubeadm_config_patches

      extra_port_mappings {
        container_port = 80
        host_port      = 80
      }

      extra_port_mappings {
        container_port = 443
        host_port      = 443
      }
    }

    node {
      role = "worker"
    }

    node {
      role = "worker"
    }
  }
}
