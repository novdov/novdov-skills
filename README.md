# novdov-skills

개인 작업 워크플로에서 사용하는 Claude Code 스킬을 배포하는 플러그인 마켓플레이스

- 에이전트에게 구현을 맡기는 개발 방식에서 사용해 온 규칙을 공개용으로 분리
- 중심 플러그인은 `spec-workflow`. 나머지 플러그인은 에이전트가 작성하는 글과 코드에 규칙을 적용

## 플러그인 목록

- `korean-writing`: 에이전트가 작성하는 한국어 글(문서, 커밋 메시지, PR 등)에 문체 규칙 적용
- `spec-workflow`: 스펙 작성부터 리뷰, 작업 시작, 구현 검증, PR 생성과 머지까지 스펙 기반 작업 흐름 제공
- `github-actions`: GitHub Actions 워크플로에 action 버전 피닝과 보안 규칙 적용
- `test-design`: 테스트 코드가 외부에서 관찰할 수 있는 결과로 계약을 검증하도록 테스트 설계 규칙 적용
- `python`: 에이전트가 작성하는 Python 코드에 문법, 타입 힌트, import 규칙 적용

## spec-workflow가 다루는 문제

에이전트가 작성한 코드를 사람이 모두 다시 읽지 않고도 검증할 수 있도록 구현 전에 결정과 완료 기준을 확정하고 스펙을 리뷰

- 에이전트가 사용자 결정 없이 설계를 확정하거나 구현 중에 결정을 추측
  - 스펙에 결정마다 출처(사용자 답변, 사용자 지시, 에이전트 제안), 이유, 기각한 대안을 기록. 사용자가 승인하지 않은 에이전트 제안은 사용자 결정이 필요한 항목으로 분류
- 스펙을 작성한 에이전트가 작성 과정의 대화 맥락을 유지한 채 리뷰하면 자신의 해석만 다시 확인
  - 리뷰 서브 에이전트에는 스펙 전문만 전달하고 작성 과정의 대화 맥락은 전달하지 않음. 별도 서브 에이전트가 각 지적을 스펙과 대조하여 다시 판정하고 스펙을 오독했거나 근거가 없는 지적을 기각
- 테스트가 통과해도 실제 버그를 검출하는지 알 수 없음
  - 완료 기준마다 그 기준으로 검출할 버그를 특정. 기대값은 구현 결과가 아니라 요구사항에서 도출
  - 기대값을 원본에서 복제해 같은 값끼리 비교하는 테스트는 금지
  - 구현을 마치면 완료 기준을 실행하여 변경이 없을 때와 있을 때 결과가 달라지는지 확인

## spec-workflow 작업 흐름

`write-spec` → `review-spec` → `start-work` → 구현 → `verify-spec` → `submit-pr` → `finish-pr`

- `write-spec`: 사용자 인터뷰로 결정을 확정하고 계약(시그니처, 데이터 구조, 동작 변화)과 완료 기준을 기술
  - 변경이 기계적이거나 작으면 스펙 없이 바로 구현할지 사용자에게 먼저 질문
- `review-spec`: 구현자가 결정을 추측하지 않고 구현할 수 있는지 리뷰. 리뷰 지적의 반영은 `write-spec`이 담당. `write-spec`은 지적 중 사용자 결정이 필요한 항목을 사용자에게 질문
- `start-work`: 작업 브랜치를 생성하고 스펙을 기준으로 작업 단위를 분할
- `verify-spec`: 구현한 변경을 스펙과 대조하고 완료 기준을 실행하여 검증
- `submit-pr`: 현재 브랜치의 변경 사항으로 정해진 제목 형식과 본문 템플릿에 맞춰 PR 생성
- `finish-pr`: CI 통과까지 대기한 뒤 현재 브랜치의 PR을 Squash Merge하고 로컬 브랜치 정리
- `review-test`: 테스트가 완료 기준을 정확하게 검증하는지와 유지할 가치가 있는지 리뷰. 흐름과 별개로 필요할 때 실행

## 설치

Claude Code에서 마켓플레이스를 추가한 뒤 필요한 플러그인 설치

```
/plugin marketplace add novdov/novdov-skills
/plugin install korean-writing@novdov-skills
/plugin install spec-workflow@novdov-skills
/plugin install github-actions@novdov-skills
/plugin install test-design@novdov-skills
/plugin install python@novdov-skills
```

- `spec-workflow`만 설치해도 `korean-writing`까지 사용 가능
  - Claude Code가 `spec-workflow`를 설치할 때 의존 플러그인인 `korean-writing`을 함께 설치
- `python`만 설치해도 `test-design`까지 사용 가능
  - Claude Code가 `python`을 설치할 때 의존 플러그인인 `test-design`을 함께 설치

## 스킬 구성

### korean-writing

- `korean-writing`: 에이전트가 한국어 글을 작성하거나 수정할 때 참조하는 문체 규칙
- `review-korean-style`: 한국어 문서가 `korean-writing` 규칙을 따르는지 리뷰하고 위반 사항을 보고

### github-actions

- `github-actions`: 워크플로를 작성하거나 수정할 때 참조하는 action 버전 피닝, 권한 최소화, 명령어 인젝션 방지 규칙

### test-design

- `test-design-convention`: 테스트 코드를 작성하거나 수정할 때 참조하는 테스트 범위, assertion 대상, 테스트 더블 선택과 Fake 설계 규칙

### python

- `python-convention`: Python 코드를 작성하거나 수정할 때 참조하는 문법, 타입 힌트, import, 테스트 함수 구조 규칙
