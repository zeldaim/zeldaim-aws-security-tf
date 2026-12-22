# Route 53 Resolver DNS Firewall: 사용자 지정 차단 목록 -> NXDOMAIN, VPC 에 연결.
# AWS 관리형 목록(예: AWSManagedDomainsBotnetCommandandControl)은 리전별 ID 로 규칙에 넣을 수 있다 (README 참고).
resource "aws_vpc" "lab" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "${var.name}-vpc" }
}

resource "aws_route53_resolver_firewall_domain_list" "blocked" {
  name    = "${var.name}-blocked-domains"
  domains = var.blocked_domains
}

resource "aws_route53_resolver_firewall_rule_group" "this" {
  name = "${var.name}-dns-firewall"
}

resource "aws_route53_resolver_firewall_rule" "block" {
  name                    = "block-custom-list"
  action                  = "BLOCK"
  block_response          = "NXDOMAIN"
  firewall_domain_list_id = aws_route53_resolver_firewall_domain_list.blocked.id
  firewall_rule_group_id  = aws_route53_resolver_firewall_rule_group.this.id
  priority                = 100
}

resource "aws_route53_resolver_firewall_rule_group_association" "lab" {
  name                   = "${var.name}-assoc"
  firewall_rule_group_id = aws_route53_resolver_firewall_rule_group.this.id
  vpc_id                 = aws_vpc.lab.id
  priority               = 101
  # fail open 은 VPC 구성에서 켠다 (아래). 가용성 우선이면 true.
}

resource "aws_route53_resolver_firewall_config" "lab" {
  resource_id        = aws_vpc.lab.id
  firewall_fail_open = "DISABLED" # 기본 fail closed(보안 우선). 가용성 우선이면 "ENABLED"
}
