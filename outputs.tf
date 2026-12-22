output "web_acl_arn" { value = aws_wafv2_web_acl.this.arn }
output "guardduty_detector_id" { value = aws_guardduty_detector.this.id }
output "cloudtrail_bucket" { value = aws_s3_bucket.trail.id }
output "dns_firewall_rule_group_id" { value = aws_route53_resolver_firewall_rule_group.this.id }
output "vpc_id" { value = aws_vpc.lab.id }
