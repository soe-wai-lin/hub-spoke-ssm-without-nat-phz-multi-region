resource "aws_route53_record" "cloudfront_a" {
  provider = aws.singapore


  zone_id = var.hosted_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.alb_cf.domain_name
    zone_id                = aws_cloudfront_distribution.alb_cf.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "account_internal_lb" {
  provider = aws.singapore


  zone_id = var.hosted_zone_id
  name    = var.account_domain_name
  type    = "A"

  alias {
    name                   = aws_lb.account.dns_name
    zone_id                = aws_lb.account.zone_id
    evaluate_target_health = false
  }
}

