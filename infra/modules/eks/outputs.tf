output "cluster_name" {
  value = aws_eks_cluster.this.name

  # El módulo k8s no puede empezar hasta que haya un nodo
  depends_on = [aws_eks_node_group.this]
}
