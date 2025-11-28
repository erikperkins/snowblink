provider aws {
  profile = terraform
  region = us-east-1
}

provider kubernetes {
  config_path = "~/.kube/config"
  config_context = rag
}

provider helm {
  kubernetes = {
    config_path = "~/.kube/config"
  }
}