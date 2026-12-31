# CODE LIFE · 다른 PC에서 이어가기

**2026.12.31 · 게임 v0.6.10 · 다음 목표 v0.7 학습 고도화**

새 채팅에서는 다음 요청으로 시작할 수 있다.

> gunwoong1996/CODE-LIFE의 main과 이 PC의 작업 폴더를 비교하고 AGENTS.md, docs/HANDOFF.md, docs/STATUS.md를 읽어 줘. 로컬에서만 수정한 내용은 보존하고, 최신 상태를 확인한 다음 내가 요청한 작업을 이어가 줘.

## 이번 작업과 다음 시작점

- **완료** — Python 3.15.3, F4 자유 실습실, 별도 코드 저장과 복원, 실행 제한과 한국어 오류 안내를 추가했다.
- **검증과 정리** — Windows EXE에서 창 없이 --check-life와 --check-campus 각 35문제 통과. 이전 EXE 108.99MB를 교체하고 임시 Python 사본과 테스트 로그를 삭제했다. dist에 CodeLife.exe만 남겼다.
- **남은 일** — 요청 전에는 GUI를 열지 않는다. 실제 화면 배치와 한글 입력, GPU 성능은 미검증이다.
- **다음 시작점** — v0.7 기존 35칸 기록 변환과 오답 복습 설계. 그래픽은 PROJECT.md의 정문 장면 기준을 참고한다.

## 개발 로드맵

| 목표 버전 | 개발 방향 | 주요 내용 |
|---|---|---|
| v0.7 | 학습 고도화 | 실습 150개 이상 목표, 오답 복습, 학습 통계, 중간·기말고사 |
| v0.8 | 실전 프로젝트 | 카페 주문, 계산기, 고객 관리 의뢰와 장비 업그레이드 |
| v0.9 | 취업과 창업 | 채용 시험, 회사 업무, 직원 채용과 프로젝트 수주 |
| v1.0 | 본편 완성 | 스토리와 교육 과정 마무리, 사운드, 업데이트 기능, 최적화와 안정성 검증 |

본편 완성 후 코딩의 탑, 코딩 파이트, 버그 찾기, 해커톤을 검토한다. 추가 언어와 계정·클라우드 동기화도 장기 후보로 둔다.

[상세 로드맵](ROADMAP.md)을 기준으로 계획이 바뀌면 이 표와 [README](../README.md)를 함께 갱신한다. 출시 날짜는 미정이다.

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
3. 검증 후 [파일 정리 목록](#cleanup)을 실행하고 결과를 첫 요약에 적는다. 관련 파일만 스테이징하고 `git diff --cached --check`, `python tools/check_handoff.py`를 실행한다. 플러그인으로 반영할 때 직전에 확인한 main SHA를 기준으로 사용한다. 다른 PC에서 먼저 올린 변경이 있으면 다시 비교한다.
4. GitHub main과 로컬 내용, Actions 검사 결과를 확인한다. 다음 작업 전에 실제로 올린 내용과 남은 로컬 작업을 구분한다.

개인 학습 진도는 게임의 **설정 → 저장 데이터**에서 직접 옮긴다. GitHub에 이미 공개된 파일은 2026.12.30 당시 사본이다.

<a id="cleanup"></a>
## 3. 매 업데이트 후 파일 정리 목록

- [ ] 검증 결과를 기록하고, 작업 루트 내부에서 직접 만든 임시 복제본, 테스트 전용 캐시, 중복 다운로드, 검증이 끝난 로그를 식별한다. 미해결 오류 분석에 필요한 자료는 남긴다.
- [ ] 압축본은 필요한 파일이 제대로 설치된 경우에만 삭제한다. 임시 폴더는 실제 경로와 내용을 확인하고 외부 경로로 이어지는 링크가 있으면 보류한다. 폴더 전체를 이름이나 확장자만 보고 일괄 삭제하지 않는다.
- [ ] 새 빌드 검증 후 dist에는 최신 CodeLife.exe를 유지한다. 실행 중인 구버전은 강제로 닫지 않고 종료 후 해당 구버전만 정리한다.
- [ ] 소스, Git 이력, 모델과 원본, 현재 사용 중인 개발 도구와 템플릿, game/python.bin, 개인 진도·설정·백업과 출처가 불분명한 파일은 보존한다.
- [ ] 정리 전후 Git 상태와 최신 실행 파일을 확인한다. 삭제한 항목, 확보 용량, 보류한 항목과 이유를 요약한다. 정리할 파일이 없으면 그 사실만 기록한다.
