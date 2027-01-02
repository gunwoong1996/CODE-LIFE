# CODE LIFE · 구조와 실행

[인수인계](HANDOFF.md) · [현재 상태](STATUS.md) · [전체 파일](../README.md)

## 길잡이와 자취방

- `journey.gd`는 광장·자취방 J와 실습 화면의 목표 버튼에서 열린다. resolve는 기존 학점, 졸업 의뢰, 이력서와 채용 결과, 직장·프리랜서와 창업 기록을 읽는다. 별도 단계 저장이나 보상 지급 없이 기존 화면으로 연결한다. 수업 중 J는 코드 입력으로 유지한다. 길잡이의 Section 순서는 메인 퀘스트, 학교, 커리어, 프리랜서, 창업, 생활이다. 프리랜서 계약은 기존 커리어 과제 12~14를 열고 기업 외주는 창업 화면에 연결한다.
- `apartment.gd`가 자취방의 침구 표면과 침대, 러그, 책상 주변과 선반을 만든다. `room_textiles.gdshader`는 고정된 직물 UV에 무늬를 그린다. `oak_floor.gdshader`는 판재 이음새와 시간대별 창문 빛을 표현한다. 공통 재질 8은 실내 직물, 12는 야외 깃발이다.

## 야외 그래픽과 이동

- `scenery.gd`는 재질과 품질 설정을 관리하고 같은 형상의 소품을 MultiMesh로 묶는다. `interior.gd`가 이를 상속하고 광장도 같은 도구를 사용한다. `breeze.gdshaderinc`는 수목·잔디·물결에 쓰는 바람 함수다.
- `outdoors.gd`는 광장, 매장 외관, 도심 건물과 수변을 꾸민다. 외벽 부속은 건물 그룹에 넣고 간판은 facade_sign으로 벽면에 고정한다. street_view는 건물 경계에서 카메라의 수평 거리를 줄인다. 차양이나 나무 등만 선택적으로 숨긴다. 이동 고리는 안내용이고 전환은 F와 기존 버튼이 담당한다.
- `college.gd`는 실내에서 거리로 복귀할 때 목적지의 actions에서 건물 ID를 찾아 문 바깥쪽에 캐릭터를 놓는다. 대학가 실내 shop 번호는 거리 store 번호에 대응한다.

- `furnishings.gd`는 방을 완성하기 전 기존 가구 위치를 기준으로 전용 설비와 소품을 추가한다. 도심 첫 진입은 clear_arrival로 맑게 시작하고 실내 복귀 시 기존 상태를 복원한다.
- `--check-life`의 profile_route는 품질마다 대학가 → 도심 → 빵집 → 자취방 → 실습실을 연다. 준비 시간 합계와 장소당 60회 갱신 시간, 그리기 객체 수 합계와 디버그 엔진에서 마지막 시점의 Godot 정적 메모리를 출력한다. 릴리스 빌드의 메모리 항목은 unavailable로 표시한다. 화면을 그리지 않으므로 실제 FPS와 GPU 사용률은 별도 측정한다.

## 학생증 외형과 저장 호환

`campus.gd`의 read_profile은 기존 저장의 hair와 gear를 0, plaid를 true로 보완한다. college.gd는 학생증에서만 선택값을 미리 보여 주고, 닫을 때 town.look이 저장된 외형과 옷장 우선순위를 복원한다. 머리 장식은 head 뼈에 연결하고 선택이 바뀔 때만 다시 만든다.

## 추가 학습과 저장

- `python -B tools/build_practice.py --check`는 기존 175개 풀이의 구문 복잡도와 추가 문제 167개의 입력 1,002건을 게임 실행기로 다시 계산해 `game/course/extension.txt`와 대조한다. 내용을 바꾼 뒤에는 --check 없이 재생성한다.
- coach.gd에서 0~19는 프로젝트, 20~169는 단원별 실습이다. 변형 입력의 정답은 백그라운드에서 예시 풀이로 계산한다. town.training에는 최초 통과 ID만 저장하며 기존 세이브는 빈 목록으로 시작한다.
- 직전 저장은 progress.cfg.previous에 두고 기본 파일을 읽지 못하면 시작 시 복구한다. 자동 저장과 내보내기 전 백업은 별개다.
- campus.travel은 장면 교체 전후 입력을 잠그고 전환 중 이동을 중지한다. 테스트에서는 전환 애니메이션 자체를 검증하는 경우를 제외하고 즉시 이동한다.

## 코드 지도

| 경로 | 역할 |
|---|---|
| [프로젝트](../game/project.godot) → [시작 장면](../game/Campus.tscn) | Godot 4.4.1, Compatibility 렌더러, 1280×720 논리 해상도에 기본 창 최대 1024×576 |
| [campus.gd](../game/scripts/campus.gd) | 월드와 학생, 카메라, 수업·시간표, 채점, 파일 이전, 자동 검증 |
| [student_rig.gd](../game/scripts/student_rig.gd) | 주인공과 NPC가 동일한 골격과 메시를 사용한다. 표면별 재질을 분리해 머리와 셔츠 색상을 바꾼다. |
| [셰이더](../game/shaders) · [메뉴 아이콘](../game/scripts/menu_icon.gd) | 학생과 외곽선, 구름과 지면 재질, 벡터 메뉴 아이콘 |
| [college.gd](../game/scripts/college.gd) · [interior.gd](../game/scripts/interior.gd) | 학생증과 대화, 3D 실내를 관리한다. 광장 위 80m에 현재 구역 하나를 생성하고 카메라 원거리 평면을 실내 25m, 거리 37m로 제한한다. 가구는 평면 사각형으로 충돌 검사한다. 퇴실하면 광장 카메라와 위치를 복원하고 실습 중에는 3D를 끈다. 기존 축제 준비 5화와 별은 완료한 시험 30~34를 참조한다. 개인 이야기와 프로젝트는 별도 festival 필드를 사용한다. |
| [district.gd](../game/scripts/district.gd) | 대학가 건물과 나무의 카메라 처리 범위를 분리한다. 대학가와 1층 로비의 3D 구조, 출입 지점과 안내 데스크. 계단 12단의 높이와 폭은 interior.gd의 이동 계산과 함께 수정한다. |
| [study_ui.gd](../game/scripts/study_ui.gd) | 공용 버튼 스타일, 진행 막대와 구분선, 인물 아이콘 배치. 버튼별 스타일 변경은 공유 자원을 직접 수정하지 않고 decorate로 교체한다. |
| [settings.gd](../game/scripts/settings.gd) | 게임 화면 밝기 필터, 창 크기 및 PC별 환경 설정. 저장 데이터 버튼은 campus.gd의 transfer_controls를 호출한다. |
| [lessons.txt](../game/course/lessons.txt) | 한 줄에 제목, 지시, 시작 코드, 힌트, 풀이, 목표 출력, 필수 구문을 세로줄로 구분한다. 실습만 여덟 번째 칸에 해설을 둔다. 줄바꿈은 문자 그대로 `\n`이다. |
| [runner.py](../game/course/runner.py) | 내장 Python 프로세스에서 구문 트리를 검사하고 허용한 문법을 실행한다. 출력과 구문 태그 또는 오류를 반환한다. 작업 프로세스에 2초와 128MiB 제한을 둔다. OS 샌드박스가 아니다. |
| [모델](../game/models/) · [생성기](../tools/models.py) | GLB와 import 설정은 Git에 있다. Blender 4.3.2로 재생성하면 두 모델 파일을 덮어쓴다. 일반 빌드에는 Blender가 필요 없다. |

## 새 Windows PC에서 빌드

저장소 루트에서 작업한다. [Windows 릴리스 워크플로](../.github/workflows/windows.yml)에 도구 다운로드 경로와 체크섬이 있다. [Godot 4.4.1 파일](https://github.com/godotengine/godot-builds/releases/tag/4.4.1-stable) 중 Windows x64 표준판을 .tools에 풀고 export_templates.tpz에서 templates/windows_release_x86_64.exe를 .tools/templates에 둔다. 아래 경로는 [내보내기 프리셋](../game/export_presets.cfg)과 일치해야 한다.

```powershell
.\tools\prepare_python.ps1
New-Item -ItemType Directory -Force dist | Out-Null
$engine = '.\.tools\Godot_v4.4.1-stable_win64_console.exe'
& $engine --headless --path game --import
if ($LASTEXITCODE) { throw 'Import failed' }
& $engine --headless --path game --export-release Windows ../dist/CodeLife.exe
if ($LASTEXITCODE) { throw 'Export failed' }
$test = Start-Process .\dist\CodeLife.exe -ArgumentList '--headless --log-file verify.log -- --check-life' -WindowStyle Hidden -PassThru
if (-not $test.WaitForExit(180000)) { throw 'Test timeout' }
Get-Content verify.log -Tail 10
if ($test.ExitCode -ne 0 -or -not (Select-String -Quiet -Path verify.log -Pattern 'LIFE true completed=175')) { throw 'Smoke test failed' }
```

이 절차는 새 복제본용이다. 기존 EXE를 교체할 때는 별도 이름으로 먼저 빌드하고 검증 후 교체한다. [Python 준비 스크립트](../tools/prepare_python.ps1)는 Python 3.15.3 내장 패키지를 game/python.bin에 내려받고 해시를 확인한다. 편집기에서만 실행할 때는 이 단계 후 game/project.godot을 열고 F5를 누른다.

## 렌더링과 구역 전환

- interior.gd는 가구와 거리 소품을 모양별 MultiMesh로 묶는다. 가림 처리가 필요한 그룹 경계와 구역 생성 끝에 flush_geometry를 호출하고 발광 창문은 같은 그룹의 등과 묶는다.
- NPC 모델 캐시는 역할 두 개만 보관한다. 마지막 NPC 입장 45초 후 참조를 해제하며 화면에 남은 인물의 골격은 각 인스턴스가 관리한다.
- 설정의 3D 절전은 기본 꺼짐이다. 활성화하면 이동 화면 최대 30fps와 햇빛 그림자 끄기를 적용한다. 실습 대기 15fps, 비활성 5fps 정책은 그대로 유지한다.

## 기록과 호환성

- 사용자 폴더는 `%APPDATA%\Godot\app_userdata\CODE LIFE`이다. progress.cfg는 진도, settings.cfg는 PC별 설정이다. 불러오기는 기존 데이터를 백업한 뒤 교체한다.
- .clsave 형식 1의 선택 필드 profile에 student(0~12자)와 style(0~2)을 저장한다. 누락 시 빈 이름과 0을 사용한다. 문제 배열 위치를 식별자로 쓴다. 실습 0~29와 시험 30~34가 고정돼 있다. 순서나 개수를 바꾸면 기존 기록 변환, 메뉴 잠금, 점수, 테스트를 함께 검토한다.
- 자동 검증은 테스트용 설정과 진도 파일을 사용한다. 실제 입력기 조합, F11, 저장 대화상자, 3D 화면은 별도로 확인한다.

## 릴리스

[tools/VERSION](../tools/VERSION) 또는 Windows 워크플로 자체가 main에 변경되면 빌드와 릴리스가 시작된다. 새 릴리스에만 사용하지 않은 태그를 지정한다. 워크플로는 EXE 크기와 내보내기 결과를 확인하며 게임 자동 검증은 별도로 실행해야 한다. 문서 검사는 [별도 워크플로](../.github/workflows/handoff.yml)다.

자유 실습 코드는 progress.cfg와 .clsave의 선택 항목 scratch에 기록한다. 이전 파일에 이 항목이 없으면 예제로 시작한다.

[야외 지형](../game/scripts/hills.gd)은 광장과 대학가에서 같은 시드로 세 겹의 능선을 생성한다. 광장의 풀과 수관은 MultiMesh로 그린다.

플레이어는 [student_model.gd](../game/scripts/student_model.gd)에서 단면 곡선을 연결해 만들고 student_rig.gd의 기존 관절에 연결한다. NPC도 이 메시를 참조하며 기존 student.glb는 원본 자료로 보존한다.

플레이어의 머리와 눈 깜빡임 관절은 축소된 두상에 맞춘다. 옷깃은 spine에 고정하고 소매는 어깨와 팔꿈치 사이에서 관절 가중치를 섞는다.

.clsave 형식 2는 35칸 묶음 5개를 저장한다. 각 묶음의 앞 30칸은 실습, 뒤 5칸은 평가다. 각 슬롯은 완료 여부, 작성 코드, 열, 행, 제출 수, 오답 여부 순서다. 형식 1은 앞 35칸을 읽고 추가 통계는 빈 상태로 시작한다.

[suggestions.gd](../game/scripts/suggestions.gd)는 현재 커서 앞의 줄에서 이름을 찾고 내장 함수와 키워드를 더한다. 점 뒤에는 일반 메서드 또는 math 후보를 표시한다. 범위와 자료형 추론은 하지 않는다. --check-campus의 COMPLETION true를 확인한다.

[academics.gd](../game/scripts/academics.gd)는 completed에서 학사 정보를 재계산한다. 35칸마다 실습 30개는 각 2점, 평가 30·31·33번은 각 4점, 32번 중간은 12점, 34번 기말은 16점이다. 중간과 기말을 모두 통과하고 60점 이상이면 3학점을 얻는다. 60점 D(1.0)부터 5점마다 평점이 0.5씩 올라 95점 이상은 A+(4.5)다. 누적 평점은 이수한 학기만 반영한다. --check-life에서 ACADEMICS true를 확인한다.

[festival.gd](../game/scripts/festival.gd)는 별도 CodeEdit과 작업 스레드로 campus.gd의 evaluate를 호출한다. groups 또는 ticket 대입문을 한 줄 붙여 입력 세 건을 검사하고 모두 통과하면 첫 실행의 출력을 게시한다. 실습실 표지판과 광장 장식을 갱신하며 수업 슬롯은 바꾸지 않는다.

저장 형식 2의 선택 필드 festival은 code(초안 두 개), bond(한솔·유나 각각 0~3), total(입장 인원), winner(당첨자)를 가진다. 이전 파일에 필드가 없으면 초기값을 사용한다. 이전 버전에서 다시 저장하면 축제 기록이 사라질 수 있다. --check-life에서 FESTIVAL true를 확인한다.

## 생활과 의뢰

- [town.gd](../game/scripts/town.gd)는 생활 메뉴, 편집기와 졸업식, 매장 실행을 관리한다. [town_data.gd](../game/scripts/town_data.gd)는 과제 7개와 상품 10개, 입력 검증과 잔액 계산을 담당한다. 배열의 위치를 저장 ID로 쓰므로 새 항목은 끝에 추가하고, 기존 초안 배열을 이전하는 코드를 함께 작성한다.
- 저장 형식 2의 선택 필드 town에 동아리 가입, 최초 성공 ID, 구매 및 사용 ID, 초안, 액자와 협탁 위치를 기록한다. 이전 파일은 기본값으로 시작한다. 중복 ID, 미보유 장비 사용, 음수 잔액과 선행 조건 위반은 가져오기에서 거부한다.
- 장착 정보는 student_rig.gd의 셔츠 색상, 머리 뼈 장식과 interior.gd의 자취방 구성에 반영된다. district.gd의 매장 입구에서 F를 누르면 매장 실내로 이동한다. --check-life의 TOWN true를 확인한다.

## NPC와 공동 코딩

[contacts.gd](../game/scripts/contacts.gd)의 인물 ID 0~2는 광장, 3~5는 도심에서 사용한다. town.contacts는 bond 6개와 drafts 6개를 보관한다. 기존 저장은 기본값으로 시작한다. 0은 초면, 1은 첫 인사, 2는 과제 통과, 3은 검토 확인이다. 기존 한솔·유나의 친밀도는 festival에 유지한다. 생활 메뉴 17~18과 과제 31~36을 사용한다. --check-life의 CONTACTS 결과를 확인한다.

## 테스트 모드와 학습 도구

[tryout.gd](../game/scripts/tryout.gd)는 체험 전 원본 진도를 저장하고 학습·생활 상태를 메모리에 분리한다. 활성 중 save_progress는 초안만 갱신한다. load_progress, write_record, import_record와 파일 선택을 차단한다. trial_cash는 임시 생활 데이터에만 존재한다. 테스트 진도와 별개로 화면 설정은 기존처럼 PC에 저장한다.

[headquarters.gd](../game/scripts/headquarters.gd)는 studio와 executive 실내를 만든다. 사무실 단계와 출시 기록에서 외관을 정하고 선택 필드 town.studio.layout은 0~2의 배치 번호로 읽는다. 이전 저장 기본값은 0이다.

[coach.gd](../game/scripts/coach.gd)는 별도 스레드에서 runner.py의 --trace를 요청한다. 학습자의 main.py 프레임만 최대 100단계와 단계별 변수 8개까지 표시한다. 실제 주소를 노출하지 않고 컨테이너에 참조 번호를 부여한다. 일반 제출은 추적하지 않는다.

## 매장과 직장

[workplace.gd](../game/scripts/workplace.gd)는 interior의 shop0~4, foyer0~2, interview0~2, meet0~2와 office에 붙는다. 도심과 대학가에서는 college가 출입을 처리한다. 주문은 현재 초안으로 evaluate를 호출하고 회의실 리뷰는 grade를 사용한다. 두 작업 모두 별도 스레드에서 실행하고 보상을 지급하지 않는다. 직장별 협상은 town.career.deals 배열에 0(기본), 1(두 달 인상), 2(한 달 인상)로 기록한다. 누락된 구버전은 세 기업 모두 0으로 읽는다.

## 도심 실내와 공통 재질

- [storefront.gd](../game/scripts/storefront.gd)의 venue0~2는 서점·꽃집·빵집, venue3~5는 주택 전시 공간이다. 매장 전용 과제는 town.training의 170~172를 사용하며 최초 성공에 12,000원씩 지급한다. 기존 프로젝트·연습 번호와 주거 계약은 유지한다.
- [neighborhood.gd](../game/scripts/neighborhood.gd)가 공통 소품을 각 구역의 MultiMesh에 넣는다. [neighborhood.gdshader](../game/shaders/neighborhood.gdshader)의 재질은 기본형, 목재, 유리, 수면과 갈대다. 재질은 구역 안에서 공유한다.
- college.gd에서 도심의 계절, 시간, 목표와 카메라를 기억하고 매장·주택 출구에서 건물 앞으로 복귀한다. --check-life의 VENUES, CITY, CACHE 결과를 확인한다.

## 도심과 그래픽

[city.gd](../game/scripts/city.gd)는 interior.gd의 city 구역으로 생성한다. 고정 건물은 MultiMesh와 카메라 가림 그룹을 사용한다. 이동 시 방의 로컬 좌표를 사용하고 미니맵은 북쪽을 고정한다. college.gd가 M과 Esc를 처리한다. 도심의 하늘 재질을 복제하고 퇴장 시 광원과 카메라를 복원한다. 경량 설정은 기존 economy 값을 사용한다. 저장 형식 변경은 없다. --check-life에서 CITY true와 CACHE true를 확인한다.

## 창업

[studio.gd](../game/scripts/studio.gd)는 선택 필드 town.studio에 회사 이름, 과제 초안 9개와 순서가 있는 사건 ID를 기록한다. 출시·납품 0~8, 확장 9~10, 채용 11~13, 교육 14~16, 투자 17을 한 번씩 적용한다. 저장 복원 시 각 거래 당시의 직원과 투자 내역으로 매출과 지출을 다시 계산한다. 상점 지출은 마지막 잔액에서 확인한다. [studio_ui.gd](../game/scripts/studio_ui.gd)는 생활 메뉴 13~16을 사용하고 과제 ID 22~30은 기존 편집기를 공유한다. --check-life에서 STUDIO true를 확인한다.

## 커리어와 편집기

- [career.gd](../game/scripts/career.gd)는 기업과 과제, 급여 계산, 저장 데이터 검증을 맡는다. [career_ui.gd](../game/scripts/career_ui.gd)는 town.gd의 화면을 이용한다. 사무실은 interior.gd와 college.gd의 office 구역이다.
- town.career에 job(0 탐색, 1~3 회사, 4 프리랜서), intro, portfolio, passed, offers, drafts를 둔다. 과제 ID 0~2는 채용, 3~11은 기업별 3개 업무, 12~14는 독립 계약이다. 소득은 중복 없는 최초 통과 기록으로 재계산한다. 기존 파일에는 빈 경력을 부여한다. 이전 형식의 progress.cfg는 첫 저장 전 사용자 폴더에 before-v0.10.9-*.cfg로 복사하고 SHA-256을 비교한다. 이 파일은 원본 설정 백업이며 .clsave 가져오기 형식과 다르다.
- 수업과 의뢰는 campus.gd의 style_editor를 공유한다. 의뢰와 직장 과제는 분리된 초안에 저장한다. 자동 입력은 실행 시 Python 소스 첫 줄에 붙인다. 예시 실행은 보상이나 제출 기록을 변경하지 않는다.
- [career_checks.gd](../game/scripts/career_checks.gd)에서 의뢰 입력과 급여, 면접, 진로 전환 및 이전 저장 호환을 검사한다. --check-life에서 BOARD true와 CAREER true를 확인한다.

의뢰와 직장 과제는 town.gd의 task()로 같은 형식의 과제 정보를 만들고 town_data.gd의 grade()에서 예시와 제출을 처리한다. 입력별 결과와 문법 충족 여부를 분리한다. 예시 실행은 정답 보상을 주지 않으며, 제출 시에만 세 출력과 필수 문법을 모두 확인한다. career_checks.gd의 MULTI INPUT true는 정수 다중 대입을 사용한 편의점 사례를 검사한다.
