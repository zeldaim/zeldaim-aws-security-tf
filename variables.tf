variable "region" {
  type    = string
  default = "ap-northeast-2"
}

variable "name" {
  type        = string
  description = "리소스 이름 접두사"
  default     = "sec-lab"
}

variable "account_id" {
  type        = string
  description = "AWS 계정 ID (12자리). CloudTrail 버킷 정책의 SourceArn 에 쓴다. 계정 없이 plan 만 할 때는 000000000000."
  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id 는 12자리 숫자여야 한다."
  }
}

variable "offline_plan" {
  type        = bool
  default     = false
  description = "true 면 자격 증명 · 계정 조회를 건너뛴다(오프라인 plan 검증 전용). 실제 apply 에는 쓰지 않는다."
}

variable "alert_email" {
  type        = string
  default     = ""
  description = "GuardDuty 높음 심각도 알림을 받을 이메일. 비우면 구독을 만들지 않는다."
}

variable "blocked_domains" {
  type        = list(string)
  description = "DNS Firewall 로 차단할 도메인 (끝에 점 + 와일드카드 가능: *.example.test.)"
  default     = ["*.malware-test.example.", "bad-c2.example."]
}

variable "waf_rate_limit" {
  type        = number
  default     = 1000
  description = "5분당 IP 하나의 요청 수 상한 (WAF rate-based rule)"
}

variable "vpc_cidr" {
  type    = string
  default = "10.20.0.0/16"
}
