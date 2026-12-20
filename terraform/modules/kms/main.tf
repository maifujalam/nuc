resource "aws_kms_key" "kms" {
  multi_region            = true
  deletion_window_in_days = var.deletion_window_in_days
  tags = {
    Name       = var.kms_name
    Owner      = var.owner
    project    = var.project
    createdBy  = "terraform"
    ModulePath = path.module
    CWD        = path.cwd
    Primary    = "True"

  }
}
resource "aws_kms_alias" "kms-alias" {
  name          = "alias/${var.kms_name_alias}"
  target_key_id = aws_kms_key.kms.id
}
# resource "aws_kms_replica_key" "key-replica" {
#   deletion_window_in_days = var.deletion_window_in_days
#   primary_key_arn         = aws_kms_key.kms.arn
#   provider                = aws.secondary_region
# }
# resource "aws_kms_alias" "kms-replica-alias" {
#   name          = "alias/${var.kms_name_alias}"
#   target_key_id = aws_kms_replica_key.key-replica.id
#   provider      = aws.secondary_region
# }