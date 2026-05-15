output "environment_url" {
  value       = module.tomcat_test_project_alb.dns_name
  description = "DNS name from ALB"
}
