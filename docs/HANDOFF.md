# CODE LIFE · 다른 PC에서 이어가기

**2026.12.31 · 게임 v0.4.0 · 개발 인수인계 정리**

새 채팅에서는 다음 요청으로 시작할 수 있다.

> gunwoong1996/CODE-LIFE의 main과 이 PC의 작업 폴더를 비교하고 AGENTS.md, docs/HANDOFF.md, docs/STATUS.md를 읽어 줘. 로컬에서만 수정한 내용은 보존하고, 최신 상태를 확인한 다음 내가 요청한 작업을 이어가 줘.

## 이번 작업과 다음 시작점

- **완료** — [작업 규칙](../AGENTS.md)에 문서 관리 절차를 추가하고 문서 6개를 정리했다. 게임 버전은 유지했다.
- **검증** — 게임 소스 기준점은 [1084a33](https://github.com/gunwoong1996/CODE-LIFE/commit/1084a33bbea31e910a4bab6924a73267ac3f1623)이다. 별도 소스 사본의 EXE에서 35문제 검증을 통과했다. 이 커밋으로 되돌리지 말고 매번 최신 main을 확인한다.
- **남은 일** — 다른 PC의 독립 프로젝트에만 있는 수정은 아직 대조하지 않았다. 실제 한글 입력기와 모델 가져오기 관련 주의점은 [현재 상태](STATUS.md)에 있다.
- **다음 시작점** — 다른 PC의 변경부터 비교한다. 다음 기능은 미정이다. [로드맵](ROADMAP.md)은 제안이며 미니게임은 본편 완성 후로 미룬다.

## 1. 폴더 상태부터 확인

PowerShell에서 기존 프로젝트 폴더로 이동해 확인한다. 원격 주소에 인증 정보가 있으면 문서나 채팅에 복사하지 않는다.

```powershell
git rev-parse --show-toplevel
git status -sb
git remote get-url origin
git log -1 --oneline
```

| 확인 결과 | 이어가는 방법 |
|---|---|
| 새 PC이거나 폴더가 Git 저장소가 아님 | 기존 폴더를 보존하고 상위 폴더에서 아래 새 복제 절차를 사용한다. |
| origin이 다른 저장소이거나 두 이력의 공통 조상이 없음 | 원격을 바꾸지 않고 별도 복제본과 비교한다. |
| 같은 저장소이며 main이 깨끗하고 뒤처지기만 함 | 아래 최신화 절차로 앞선 커밋만 가져온다. |
| 미커밋 파일, 로컬 전용 커밋, 다른 브랜치 또는 갈라진 이력이 있음 | 먼저 변경을 보존한다. 양쪽 차이를 검토하고 필요한 수정만 별도 작업 브랜치에 통합한다. 충돌하는 의도는 사용자에게 확인한다. |

### 새 복제

아직 존재하지 않는 이름을 사용한다. GitHub의 소스 ZIP은 Git 이력을 포함하지 않는다.

```powershell
git -c credential.helper= -c credential.interactive=false clone https://github.com/gunwoong1996/CODE-LIFE.git CODE-LIFE-main
Set-Location CODE-LIFE-main
```

독립 프로젝트는 두 폴더의 소스, 학습 자료, 설정, 모델을 비교한다. 예전 구조에서는 루트의 campus.gd가 현재 game/scripts/campus.gd에 해당한다. `git diff --no-index -- <기존파일> <새파일>`의 종료 코드 1은 차이가 있다는 뜻이다. .git, .godot, .tools, dist, python.bin과 개인 기록은 통째로 복사하지 않는다.

### 기존 복제본 최신화

origin이 이 프로젝트임을 확인한 뒤 실행한다. 첫 숫자는 로컬 전용, 둘째 숫자는 원격 전용 커밋 수다.

```powershell
git -c credential.helper= -c credential.interactive=false fetch origin main
git rev-list --left-right --count HEAD...origin/main
git log --left-right --oneline HEAD...origin/main
```

깨끗한 main에서 첫 숫자가 0이고 둘째 숫자가 양수일 때만 `git merge --ff-only origin/main`을 실행한다. 두 숫자가 모두 0이면 최신 상태다. 원격 확인이 실패하면 인증 창을 띄우지 말고 GitHub 플러그인으로 main을 확인한다.

## 2. 작업과 인수인계

1. [프로젝트 목표](PROJECT.md)와 [결정 기록](DECISIONS.md)을 확인한다. [환경 설정·빌드·테스트](ARCHITECTURE.md)에 따라 실행한다.
2. 업데이트마다 [README](../README.md)와 이 문서의 첫 요약을 갱신한다. 코드와 도구가 바뀌면 [현재 상태](STATUS.md)도 갱신한다. 관련 문서의 변경 기준은 [작업 규칙](../AGENTS.md)을 따른다.
3. 관련 파일만 스테이징하고 `git diff --cached --check`, `python tools/check_handoff.py`를 실행한다. 플러그인으로 반영할 때 직전에 확인한 main SHA를 기준으로 사용한다. 다른 PC에서 먼저 올린 변경이 있으면 다시 비교한다.
4. GitHub main과 로컬 내용, Actions 검사 결과를 확인한다. 다음 작업 전에 실제로 올린 내용과 남은 로컬 작업을 구분한다.

개인 학습 진도는 게임의 **설정 → 저장 데이터**에서 직접 옮긴다. GitHub에 이미 공개된 파일은 2026.12.30 당시 사본이다.
