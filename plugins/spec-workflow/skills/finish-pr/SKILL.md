---
name: finish-pr
description: CI 통과를 기다린 뒤 현재 브랜치의 PR을 Squash Merge하고 로컬 브랜치를 정리. 사용자가 PR 머지를 요청할 때 사용
allowed-tools: Bash(bash:*)
argument-hint: "[--update] [--deploy] [--admin]"
---

# PR Merge 워크플로우

`bash ${CLAUDE_SKILL_DIR}/scripts/finish-pr.sh $ARGUMENTS` 실행

## 인자

- `--update`: base 브랜치 변경 사항을 현재 브랜치에 반영 후 머지
- `--deploy`: 머지 후 base 브랜치를 `release` 브랜치에 push. `release` 브랜치로 배포하는 저장소에서 사용
- `--admin`: 저장소 관리자 권한으로 브랜치 보호 규칙(필수 리뷰 등)을 우회하여 머지

## 출력

- 머지한 PR 번호를 출력
- 아래 사항이 있을 때만 해당 사항을 PR 번호 뒤에 추가. 사용자는 `finish-pr.sh`가 수행하는 단계(CI 대기, 머지, 브랜치 정리, release push)를 알고 있으므로 `finish-pr.sh`가 정상 수행한 단계는 출력하지 않음
  - 실패했거나 수행하지 못한 단계
  - 머지 후 사용자가 수행해야 할 후속 작업 (다른 저장소 변경, 수동 검증 등)
  - 에이전트가 실행한 뒤 종료하지 않은 프로세스 (dev server 등)
- 정상 수행 결과(CI 통과, 머지 커밋 SHA, pre-push 훅 결과)와 문제가 없음을 확인한 사항은 출력하지 않음
