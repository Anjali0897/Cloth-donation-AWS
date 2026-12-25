resource "aws_ecr_repository" "app" {
  name                 = "clothbank"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true
  image_scanning_configuration { scan_on_push = true }
}
resource "aws_db_subnet_group" "db" {
  name       = "clothbank-db"
  subnet_ids = aws_subnet.private[*].id
}
resource "aws_security_group" "db" {
  name   = "clothbank-db"
  vpc_id = aws_vpc.main.id
  ingress {
    protocol        = "tcp"
    from_port       = 3306
    to_port         = 3306
    security_groups = [aws_eks_cluster.main.vpc_config[0].cluster_security_group_id]
  }
}
resource "aws_db_instance" "db" {
  identifier                  = "clothbank-db"
  engine                      = "mysql"
  engine_version              = "8.4"
  instance_class              = "db.t4g.micro"
  allocated_storage           = 20
  storage_encrypted           = true
  db_name                     = "clothbank"
  username                    = "admin"
  manage_master_user_password = true
  db_subnet_group_name        = aws_db_subnet_group.db.name
  vpc_security_group_ids      = [aws_security_group.db.id]
  skip_final_snapshot         = true
}
output "db_host" { value = aws_db_instance.db.address }
output "ecr_url" { value = aws_ecr_repository.app.repository_url }
output "db_secret_arn" { value = aws_db_instance.db.master_user_secret[0].secret_arn }
