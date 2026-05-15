moved {
  from = module.tomcat_test_project_vpc
  to   = module.dev.module.tomcat_test_project_vpc
}

moved {
  from = module.tomcat_test_project_sg
  to   = module.dev.module.tomcat_test_project_sg
}

moved {
  from = module.tomcat_test_project_alb
  to   = module.dev.module.tomcat_test_project_alb
}

moved {
  from = module.autoscaling
  to   = module.dev.module.autoscaling
}

moved {
  from = aws_lb_target_group.tomcat_test_project_target_group
  to   = module.dev.aws_lb_target_group.tomcat_test_project_target_group
}

moved {
  from = aws_iam_role.ec2_role
  to   = module.dev.aws_iam_role.ec2_role
}

moved {
  from = aws_iam_instance_profile.ec2_profile
  to   = module.dev.aws_iam_instance_profile.ec2_profile
}
