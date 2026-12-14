---
name: python-code-quality
description: >
  Mandatory Python coding standards. Must be consulted whenever writing, editing,
  refactoring, or reviewing Python code in any context: .py files, notebooks,
  test code, or Python snippets inside other tasks - even for small one-line
  changes and even when Python is only a minor part of a larger task.
  Key rules: X | Y union types (never Optional), kwargs-style calls, is not None,
  walrus operator (:=), except as exc, early return, no assert in production (use cast for narrowing),
  compare full objects in tests, module-level test functions only (no test classes),
  lowercase class vars, meaningful loop vars.
user-invocable: false
---

## 문법/스타일

- 프로젝트의 Python 버전에서 지원하는 최신 문법 적극 사용 (예: union 타입 `X | Y`)
- 패턴 매칭이 조건문보다 더 효과적인 경우 패턴 매칭 사용
- `None`은 `is`로 비교
- `T | None` 값의 존재 여부를 확인하는 조건문에서는 truthiness(`if x:`) 대신 `is not None` 사용
- 기본값 대입 등 표현식에서는 truthiness 기반 단축 평가 허용 (예: `x or default`, `x and something(x)`). 단 `x`가 `0`, `""`, `[]` 등 falsy 값을 가질 수 있는 타입이면 표현식에서도 `is not None` 기반으로 작성
- 할당 표현식 (`:=`) 선호. 단 가독성을 오히려 해치는 경우에는 사용하지 않음
- 조기 종료 패턴 선호
- 반복문 변수는 의미 있는 이름 사용: 축약 금지, 컬렉션이 복수형이면 단수형 사용 (예: `for item in items`, `for user in active_users`)
  - 단 통용 관례 (인덱스 반복 `i` 등)는 허용
- 불변 연산 선호: 원본을 변이하는 메서드 대신 새 객체를 반환하는 함수/메서드 사용 (예: `list.sort()` 대신 `sorted()`, `list.reverse()` 대신 `reversed()`)
- 매직 넘버 대신 상수 또는 도메인 객체 사용
- 의미 있는 값은 값 타입으로 래핑하여 의미 부여 및 검증을 타입에 위임 (예: `class Money(int)`, `class PositiveInt(int)`)
- 함수/메서드 호출 시 kwargs 스타일 우선 사용 (호출부에서 각 인자의 의미가 드러나고 인자 순서 변경에 안전)
  - 인자가 1개이면 args 스타일 사용 가능
- 함수 인자 선언 시 `/`, `*`는 반드시 필요한 상황에서만 사용
- 인자 타입이 `T | None`이면 인자 기본값을 `None`으로 설정
- pathlib.Path 경로 결합 시 `/` 연산자 사용. 단 다중 세그먼트나 리스트 언패킹 시에는 `joinpath()` 사용
- 에러 핸들링 시의 에러 객체명: `exc` (예: `except Exception as exc`)
- 프로덕션 코드에서 `assert` 사용 금지 (`-O` 플래그로 제거됨)
  - 런타임 검증: 명시적 예외 사용 (`ValueError`, `TypeError` 등)
  - 타입 narrowing: `cast()` 사용 (`assert isinstance(...)` 금지)
  - 명시적 타입 변환이 가능한 경우 `cast()` 대신 생성자 호출 우선 (예: `cast(Path, s)` 대신 `Path(s)`)

## 모듈 참조

- 표준 라이브러리 참조 시 `import x` 스타일 선호
  - `from x import y`는 해당 컨벤션이 표준처럼 사용되는 경우에만 사용 (예: `from typing import ...`, `from pathlib import Path`)
- 상대 경로 import 우선 사용. 단 3단계 이상(`...`)은 절대 경로로 변경

## 타입 힌트

- `Optional[X]`, `Union[X, Y]` 대신 `X | None`, `X | Y` 사용
- 자기 자신을 리턴하는 경우 `Self` 타입 사용
- 클래스 변수는 `ClassVar` 명시
- 클래스 변수명은 클래스 레벨 상수를 포함하여 소문자 사용. UPPER_CASE는 모듈 레벨 상수에만 사용
- 내장 프로토콜 타입은 `collections.abc`에서 참조
- 타입을 자명하게 추론할 수 있는 경우 타입 힌트 생략

## 테스트 작성

- 테스트는 반드시 모듈 레벨 함수로 작성 (클래스 내부 테스트 메서드 금지)
- 결과 검증 시 기대 객체를 생성하여 직접 비교 (필드별 개별 비교보다 객체 비교 선호)
- 테스트 함수명: 현재형/능동태, 3인칭 단수 생략 (예: `test_create_user`, `test_raise_error_when_invalid`)
  - 실패 테스트: `test_cannot_xxx` (예: `test_cannot_create_skip_with_negative`)
- 상세 설계 규칙(테스트 단위, mock/fake 전략, 구조 등)은 test-design-convention 스킬 참조
