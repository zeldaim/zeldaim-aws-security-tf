# aws-security-tf

AWS 보안 서비스를 코드로 만드는 Terraform 실습 (WAFv2 · GuardDuty · CloudTrail · Route 53 Resolver DNS Firewall).
메가존클라우드 보안 관제 운영 직무(Terraform 으로 관리하는 AWS 보안 구성)를 겨냥한 포트폴리오 조각이다.

## 무엇을 만드나 (23개 리소스)
| 파일 | 내용 |
|---|---|
| `waf.tf` | WAFv2 웹 ACL(REGIONAL): 관리형 규칙 4종(Common · SQLi · KnownBadInputs · IP 평판) + IP 별 요청 수 제한, CloudWatch Logs 로깅(authorization 헤더 가림) |
| `guardduty.tf` | GuardDuty 탐지기(S3 데이터 이벤트 · EBS 악성코드 보호) + 심각도 7 이상 -> EventBridge -> SNS(이메일 선택) |
| `cloudtrail.tf` | 다중 리전 트레일(로그 파일 무결성 검증) + 암호화·공개 차단·TLS 강제 S3 버킷 |
| `dns_firewall.tf` | DNS Firewall: 사용자 지정 도메인 목록 NXDOMAIN 차단, VPC 연결, fail closed |

## 검증 상태 (2026-12-22) - 정직하게
- ✅ `terraform fmt` · `terraform validate` 통과 (Terraform 1.17.3, aws provider ~> 5.0)
- ✅ `terraform plan` 23개 추가 계획 생성 — **가짜 키와 `-var offline_plan=true` 로 자격 증명 · 계정 조회를 건너뛴 오프라인 plan** 이다.
- ❌ **`apply` 는 하지 않았다.** 실제 AWS 계정에 배포한 증거가 없다. 그래서 다음은 **확인하지 못했다**: 실제 API 가 받아들이는지(속성 · 기능 이름 · 서비스 가용성 · 권한), WAF 로그 전달 정책의 동작, GuardDuty 기능 이름(`S3_DATA_EVENTS` · `EBS_MALWARE_PROTECTION`), 비용.
- ❌ 탐지·차단이 **실제로 동작하는지**(WAF 가 SQLi 를 막는지, DNS Firewall 이 NXDOMAIN 을 주는지)는 시험하지 못했다.

## 쓰는 법
```bash
# 오프라인 검증 (계정 필요 없음)
export AWS_ACCESS_KEY_ID=AKIAFAKEFAKEFAKE0000 AWS_SECRET_ACCESS_KEY=fakefakefakefakefakefakefakefakefake00
terraform init && terraform validate
terraform plan -var account_id=000000000000 -var offline_plan=true

# 실제 배포 (자기 계정 · 자격 증명 필요, 비용 발생 가능)
terraform apply -var account_id=<12자리 계정 ID> [-var alert_email=you@example.com]
terraform destroy -var account_id=<12자리 계정 ID>     # 끝나면 반드시 정리
```

## 알아 둘 점
- 관리형 DNS 목록(예: `AWSManagedDomainsBotnetCommandandControl`)은 리전마다 목록 ID 가 달라 이 코드는 사용자 지정 목록만 쓴다. 관리형 목록은 `aws route53resolver list-firewall-domain-lists` 로 ID 를 찾아 규칙에 추가하면 된다.
- `force_destroy = true`(CloudTrail 버킷)는 실습용이다. 운영에서는 끄고 보존 정책을 둔다.
- GuardDuty · CloudTrail 은 이미 켜져 있는 계정에서는 중복 생성 오류가 날 수 있다 (`terraform import` 필요).
- `*.tfstate` · `*.tfvars` 는 커밋하지 않는다 (`.gitignore`).
