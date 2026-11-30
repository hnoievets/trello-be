resource "aws_ses_email_identity" "trello_email" {
  email = var.ses_email
}
