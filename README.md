# novdov-skills

개인 작업 워크플로에서 사용하는 Claude Code 스킬을 배포하는 플러그인 마켓플레이스

- `korean-writing`: 에이전트가 작성하는 한국어 글(문서, 커밋 메시지, PR 등)에 일관된 문체 규칙 적용
- `spec-workflow`: 스펙 작성부터 리뷰, 작업 시작, 구현 검증까지 스펙 기반 작업 흐름 제공

## 설치

Claude Code에서 마켓플레이스를 추가한 뒤 필요한 플러그인 설치

```
/plugin marketplace add novdov/novdov-skills
/plugin install korean-writing@novdov-skills
/plugin install spec-workflow@novdov-skills
```

- `spec-workflow`만 설치해도 `korean-writing`까지 사용 가능
  - Claude Code가 `spec-workflow`를 설치할 때 의존 플러그인인 `korean-writing`을 함께 설치

## 스킬 구성

### korean-writing

- `korean-writing`: 한국어 글의 종결 문체, 문장 부호, 어휘, 문장 구조, 문장 태도 규칙 정의
  - 사용자가 직접 호출하지 않고 에이전트가 한국어 글을 작성하거나 수정할 때 참조
- `review-korean-style`: 한국어 문서가 `korean-writing` 규칙을 따르는지 리뷰하고 위반 사항을 보고
  - 파일을 수정하지 않고 리뷰 결과만 보고

### spec-workflow

- `write-spec`: 신규 스펙 작성, 기존 스펙 보강
- `review-spec`: 구현자가 결정을 추측하지 않고 구현할 수 있는지 코드베이스 일치, 완성도, 완료 기준 관점에서 스펙 리뷰
- `start-work`: 작업 브랜치를 생성하고 작업 단위를 분할하여 작업 시작
- `verify-spec`: 구현을 완료한 브랜치의 변경을 스펙과 대조하고 스펙의 완료 기준을 실행하여 검증
- `review-test`: 테스트 코드와 스펙 완료 기준의 정확성과 가치를 리뷰하고 저가치 테스트를 삭제하거나 개선하는 방향을 제안
