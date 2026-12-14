---
name: github-actions
description: GitHub Actions 워크플로 작성 규칙(action 최신 버전 확인, commit SHA 피닝, 권한 최소화, 명령어 인젝션 방지). .github/workflows/*.yml 파일을 작성하거나 수정할 때, 워크플로에 uses:로 action을 추가하거나 action 버전을 갱신할 때, matrix, 캐싱(actions/cache), workflow_dispatch, reusable workflow, 릴리즈/배포 워크플로를 구성할 때, 사용자가 GitHub Actions나 CI 파이프라인 자동화를 언급할 때 사용
---

# GitHub Actions 워크플로 작성 규칙

## Action 버전 확인 절차

워크플로에서 사용하는 모든 action에 다음 절차를 적용

### 1. 최신 릴리즈 태그 조회

GitHub API로 최신 릴리즈 태그 조회. WebSearch는 결과가 비결정적이므로 사용 금지

```bash
gh api repos/{owner}/{action}/releases/latest --jq .tag_name
```

releases가 없는 action(404 응답)은 tags API로 조회

```bash
gh api repos/{owner}/{action}/tags --jq '.[].name' | grep -E '^v[0-9]+(\.[0-9]+)*$' | head -20
```

조회 결과에서 최신 메이저 버전 태그 식별 (예: `v4.2.0`이 최신이면 메이저 태그는 `v4`)

### 2. 메이저 태그의 commit SHA 조회

메이저 태그의 ref를 조회하고 annotated tag이면 commit SHA까지 역참조

```bash
gh api repos/{owner}/{action}/git/ref/tags/{tag} --jq '.object | "\(.type) \(.sha)"'
```

- `commit {sha}` 출력: lightweight tag이므로 해당 SHA를 그대로 사용
- `tag {sha}` 출력: annotated tag이므로 tag object를 역참조하여 commit SHA 획득

```bash
gh api repos/{owner}/{action}/git/tags/{tag_object_sha} --jq .object.sha
```

### 3. 워크플로 파일에 SHA와 버전 코멘트 적용

아래 버전 표기 규칙에 따라 `uses:` 값을 작성

## 버전 표기

- commit SHA 피닝 사용: `actions/checkout@b4ffde65f46336ab88eb53be808477a3936bae11 # v4`
- SHA 옆에 버전 코멘트 필수. 코멘트가 없으면 독자가 SHA만으로 버전을 식별할 수 없음
- 메이저 버전 태그(`actions/checkout@v4`) 사용 금지. 태그는 변경 가능하여 supply chain 공격에 취약

## 확인 대상

`uses:`로 참조하는 모든 action이 대상

- GitHub 공식 action: `actions/*`, `github/*`
- 서드파티 action: `aws-actions/*`, `docker/*` 등
- 로컬 action(`./.github/actions/*`)은 대상 아님

## 권한 최소화

- 모든 워크플로에 `permissions` 블록 명시
- 최상위에 빈 permissions(`permissions: {}`)를 선언하고 job 수준에서 필요한 권한만 부여
- 필요한 권한만 최소로 부여 (예: 코드 읽기만 필요하면 `contents: read`)
- reusable workflow 호출 시 불필요한 `secrets: inherit` 사용 금지

## 명령어 인젝션 방지

- `run:` 블록에서 `${{ }}` 표현식 직접 사용 금지. 셸 인젝션에 취약
- 외부 입력(`inputs.*`, `github.event.*` 등)은 `env`로 전달한 뒤 환경변수로 참조

```yaml
# Bad - 셸 인젝션 가능
- run: echo "${{ inputs.name }}"

# Good - env로 전달
- env:
    NAME: ${{ inputs.name }}
  run: echo "$NAME"
```
