output "codeconnections_arn" {
  value = aws_codestarconnections_connection.github.arn
}

output "codebuild_project_name" {
  value = aws_codebuild_project.frontend.name
}

output "codepipeline_name" {
  value = aws_codepipeline.main.name
}
