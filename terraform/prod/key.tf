resource "tls_private_key" "snowblink" {
  algorithm = "ED25519"
}


resource "aws_key_pair" "snowblink" {
  key_name   = "sshkey-snowblink"
  public_key = tls_private_key.snowblink.public_key_openssh
}


resource "local_sensitive_file" "snowblink" {
  filename        = pathexpand("~/.ssh/${aws_key_pair.snowblink.key_name}")
  file_permission = "600"
  content         = tls_private_key.snowblink.private_key_openssh
}