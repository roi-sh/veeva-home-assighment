resource "aws_security_group" "sg_group" {
  name_prefix = "${var.environment}-sg-${var.project_name}"
  description = "Security group for ${var.environment}"
  vpc_id      = aws_vpc.my_vpc.id

  tags = {
    Name        = "${var.environment}-sg"
    Environment = var.environment
  }
}

resource "aws_security_group_rule" "ssh_ingress" {
  count             = var.enable_ssh ? 1 : 0
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.sg_group.id
  description       = "SSH access from allowed IPs"
}