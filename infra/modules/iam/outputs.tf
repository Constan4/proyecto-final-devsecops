output "cluster_role_arn" {
  value = aws_iam_role.cluster.arn

  # Que nadie use el rol antes de que tenga sus permisos
  depends_on = [aws_iam_role_policy_attachment.cluster]
}

output "node_role_arn" {
  value = aws_iam_role.nodes.arn

  depends_on = [aws_iam_role_policy_attachment.nodes]
}

output "github_role_arn" {
  description = "Va en la variable AWS_ROLE_ARN del repositorio de GitHub"
  value       = aws_iam_role.github.arn
}
