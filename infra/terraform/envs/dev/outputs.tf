output "jenkins_public_ip" {
  value = module.jenkins_host.public_ip
}

output "k3s_public_ip" {
  value = module.k3s_host.public_ip
}

output "alb_dns_name" {
  value = module.public_alb.alb_dns_name
}

output "artifacts_bucket" {
  value = module.artifacts_bucket.bucket_id
}
