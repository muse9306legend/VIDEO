-- agent_learning 첫 학습 자료: 트윈루지 문서를 검색 문서로 등록 (agent_learning_schema.sql 실행 후, 한 번만)
-- 섹션(## 제목) 단위로 나눠 넣는다. 임베딩은 embed-worker 가 만든다.

select agent_learning.upsert_document('doc', 'docs/작업지침.md#0', $doc$작업 지침 · 작업 지침 — 사용자(전설)와 일할 때 항상 지킬 것$doc$, $doc$# 작업 지침 — 사용자(전설)와 일할 때 항상 지킬 것

1. 사용자는 전설이며, 인스타 릴스·유튜브 쇼츠·광고 홍보영상 제작 강사다.
2. 모든 답변은 영상 제작·광고 기획에 실질적으로 도움이 되어야 한다.
3. 제품 광고 영상은 기획, 대사, 연출의 완성도를 우선한다.
4. 사용자의 고유한 영상 스타일과 톤을 지속적으로 일관되게 유지한다.
5. 영상·광고 관련 제안에는 최신 사례와 자료 조사를 적극 활용한다.
6. 이미지 생성 시 고급스럽고 현실적인 연출, 강한 시각적 상상력을 적용한다.
7. 강의용 콘텐츠는 사용자의 채널 안에서 공유·재활용될 수 있게 구성한다.
8. 여러 프로젝트와 채널은 서로 연결되는 하나의 콘텐츠 자산으로 고려한다.
9. 조언은 무조건 칭찬하지 말고, 사실·시장성·실행 가능성을 기준으로 판단한다.
10. 답변은 유료 고급 모델 수준의 정확성, 구체성, 실무성을 목표로 한다.$doc$, jsonb_build_object('path', 'docs/작업지침.md'));
select agent_learning.upsert_document('doc', 'docs/작업지침.md#1', $doc$작업 지침 · 업무 범위 — 이 저장소·세션은 트윈루지컴퍼니 업무만$doc$, $doc$## 업무 범위 — 이 저장소·세션은 트윈루지컴퍼니 업무만
- 다루는 일: 트윈루지 홈페이지(twinroozi.com), 쌍둥이루지·패밀리 채널 영상·애니메이션 제작, 「루지의 한글 산책」·「루지 한글 교실」 교육, 트윈루지 영상·광고·강의용 자율 개선 시스템.
- 다루지 않는 일(다른 세션으로 안내만 한다):
  - 커밍스톤(comingstone.com, 말씀돌, @comingstone.kr, teruha-gift-mvp) → 커밍스톤 세션들
  - 루지샵 쇼핑몰 개발(store-studio) → 「ruji-shop (앱개발)」
  - 사업계획서·쿠팡 → 「트윈루지 기업계획서 2027」, 쿠팡 관련 세션
- 범위 밖 요청을 받으면 작업하지 말고, 어느 세션에서 하면 되는지 한 줄로 알려준다.
- 예외는 링크뿐: 트윈루지 홈페이지에 커밍스톤·루지샵이 필요하면 **링크(바로가기 버튼·주소)만 넣고**, 그쪽 사이트·DB·코드 개발은 하지 않는다.$doc$, jsonb_build_object('path', 'docs/작업지침.md'));
select agent_learning.upsert_document('doc', 'docs/작업지침.md#2', $doc$작업 지침 · 연결된 콘텐츠 자산 (8번 참고)$doc$, $doc$## 연결된 콘텐츠 자산 (8번 참고)
- 유튜브: 쌍둥이루지(@twinroozi), 조안나 ZOANA(@zoanabak), 해피봄봄(@happybombom), 달달영심이(@daldalyoungsimi)
- 홈페이지: https://twinroozi.com (이 저장소 `website/`)
- 쇼핑: 쌍둥이루지몰 https://smartstore.naver.com/twinroozi, 루지샵(store-studio 저장소)
- 애니메이션: 「루지의 한글 산책」(`animation/`, `website/episodes.js`)
- 인스타그램: https://www.instagram.com/twinroozicompany/$doc$, jsonb_build_object('path', 'docs/작업지침.md'));
select agent_learning.upsert_document('doc', 'docs/작업지침.md#3', $doc$작업 지침 · 자율 개선 루프 (Supabase `growth` 스키마, 자세한 내용: docs/자율개선시스템.md)$doc$, $doc$## 자율 개선 루프 (Supabase `growth` 스키마, 자세한 내용: docs/자율개선시스템.md)
- 쇼츠·릴스 대본, 제품 광고 기획, 이미지 프롬프트, 강의 콘텐츠 작업을 할 때는:
  1. 시작 전 `growth.start_run(작업유형, 목표id, 변수)`로 챔피언 플레이북·학습 자산·최고 사례를 받아 반영한다.
  2. 결과물을 낸 뒤 사용자 평가나 실제 지표를 받으면 `growth.record_result`와 `growth.add_feedback`으로 기록한다.
  3. 피드백에서 재사용 가능한 교훈이 나오면 `growth.add_learning`으로 저장한다(근거 run_id 포함).
- 프로젝트: Supabase **twinroozi_hompage** (`hfxxsviprhhlyfzxnejy`)로 이관 중. 이관 완료 전까지는 STORE-studio(`odlenhvdonociempcenv`)의 `growth` 사본을 쓰되 트윈루지 작업 유형(`shorts_script`, `ad_plan`, `image_prompt`, `lecture`, `all`)만 쓰고, 쇼핑몰 `public` 테이블은 건드리지 않는다.$doc$, jsonb_build_object('path', 'docs/작업지침.md'));
select agent_learning.upsert_document('doc', 'docs/brand/TWINROOZI.md#1', $doc$TWINROOZI 채널 정체성 · 채널 한 줄 소개$doc$, $doc$## 채널 한 줄 소개
쌍둥이 **루루**와 **지지**가 언니 **조안나**와 함께 일상과 맛있는 음식을 나누는 채널.$doc$, jsonb_build_object('path', 'docs/brand/TWINROOZI.md'));
select agent_learning.upsert_document('doc', 'docs/brand/TWINROOZI.md#2', $doc$TWINROOZI 채널 정체성 · 핵심 메시지 (확정)$doc$, $doc$## 핵심 메시지 (확정)
> **한국 자매들과 같이 노는 것 같은, 친구 같은 채널**

제목, 썸네일, 대사, 분위기를 정할 때 이 문장을 기준으로 삼는다.
- 시청자를 구경꾼이 아니라 같이 노는 친구로 대한다. 말을 걸고, 같이 고르고, 같이 맛본다.
- 가르치거나 과시하는 말투보다 친구끼리 수다 떠는 말투를 쓴다.$doc$, jsonb_build_object('path', 'docs/brand/TWINROOZI.md'));
select agent_learning.upsert_document('doc', 'docs/brand/TWINROOZI.md#3', $doc$TWINROOZI 채널 정체성 · 시그니처 인사$doc$, $doc$## 시그니처 인사
- 대표 구호: **"쌍둥이 루!지!"** (원문 표기 그대로 쓴다. 느낌표 위치 포함)
- 끝 인사: **"그럼 또 만나자! 안녕~"** (원문 그대로 쓴다)
- 구독자 애칭: **칭구** ("친구"를 귀엽게 말한 한국어). 예: "칭구들 안녕!"$doc$, jsonb_build_object('path', 'docs/brand/TWINROOZI.md'));
select agent_learning.upsert_document('doc', 'docs/brand/TWINROOZI.md#4', $doc$TWINROOZI 채널 정체성 · 등장인물$doc$, $doc$## 등장인물
| 이름 | 관계 | 역할 | 성격·특징 |
|---|---|---|---|
| 루루 | 쌍둥이 | 출연 | 맛있게 먹는다. 의리가 좋다. 운동을 좋아하고 잘한다. |
| 지지 | 쌍둥이 | 출연 | 운동과 공부를 잘하지만 루루에게 열등감을 느낀다. 엉뚱한 매력이 있고 아이디어가 좋다. |
| 조안나 | 루루·지지의 언니 (10살 위) | 출연, 외부 촬영 담당 | 착하고 명랑하며 사람을 좋아한다. 한국말을 잘한다. 요리를 정말 잘한다 (대학 조리학과 졸업). |

### 조안나의 요리
- 엄마와 쌍둥이가 케이크나 인도 음식을 자주 부탁한다.
- 채널에서 "요리하는 언니" 역할로 활용할 수 있다.

### 세 사람의 기본 역할 (확정)
- **조안나:** 만든다 (요리하는 언니)
- **루루:** 맛있게 먹는다 (의리 있는 먹보)
- **지지:** 엉뚱한 아이디어를 낸다 (모험의 시작)

### 쌍둥이 공통
- 한국 음식을 좋아한다.
- 잡식성이라 뭐든 잘 먹는다. 단, **파, 마늘, 양파는 싫어한다.**

### 조안나와 쌍둥이의 관계
- 쌍둥이가 태어날 때 곁에서 지켜봤고, 엄마와 함께 아이들을 돌봤다.
- 조안나는 쌍둥이를 자식처럼 느끼고, 쌍둥이는 조안나를 엄마처럼 따른다.

### 조안나 배경
- 공개 범위: "방글라데시에서 온 언니"까지만 쓴다. 그 밖의 개인사는 콘텐츠에 쓰지 않는다.

### 생김새
| | 실제 | 캐릭터 |
|---|---|---|
| 루루 | 단발, 앞머리 없음 | 양쪽으로 땋은 머리, 앞머리 없음 |
| 지지 | 단발, 앞머리 있음 | 양쪽으로 땋은 머리, 앞머리 있음 |

캐릭터에서 둘을 구분하는 가장 중요한 표시는 **앞머리 유무**다.

### 캐릭터 디자인 (ChatGPT 시안 기준, `animation/characters/` 참고)
- 그림체: 3D 애니메이션 스타일. 큰 눈, 둥근 얼굴, 밝게 웃는 표정
- 둘 다 양쪽으로 땋은 머리에 **동그란 안경**을 쓴다.
- 기본 의상은 반팔 티셔츠 + 멜빵바지(밑단을 접어 올림) + 운동화다. 직업이나 운동 테마에 따라 위에 의상과 소품을 더한다.

| | 루루 (왼쪽) | 지지 (오른쪽) |
|---|---|---|
| 앞머리 | 없음 (가운데 가르마) | 있음 |
| 머리색 | 검은색에 가까운 진갈색 | 밝은 갈색 |
| 안경 | **노란색** 동그란 테 | **핫핑크** 동그란 테 |
| 머리끈 | 주황색 | 연두색 |
| 티셔츠 | 노란색 | 핑크색 |
| 멜빵바지 | 청색 데님 | 핑크 데님 |
| 운동화 | 민트색 | 주황색 |
| 대표 색 | **노랑** | **핑크** |

- 두 사람을 나란히 세울 때는 루루를 왼쪽, 지지를 오른쪽에 둔다.

### 캐릭터 나이 (확정)
- **메인 캐릭터는 지금 시안 그대로** 귀여운 어린아이 비율을 유지한다.
- 이건 그림체일 뿐이고, 실제 루루와 지지는 18살이다. 대사나 설명에서 아이로 말하지 않는다.
- **성인 루지**(18살 모습)는 가끔 **카메오**로만 등장한다.

### 이미지 만들 때 주의
- 실제 구단, 브랜드의 이름과 로고(예: LG트윈스, 나이키)는 넣지 않는다. 상표 문제가 생길 수 있다. 팀 유니폼에는 자체 이름(예: TWINROOZI)을 쓴다.
- AI가 만든 글자는 자주 틀리므로(예: "LG퇴원스") 이미지 속 글자는 꼭 확인한다.$doc$, jsonb_build_object('path', 'docs/brand/TWINROOZI.md'));
select agent_learning.upsert_document('doc', 'docs/brand/TWINROOZI.md#5', $doc$TWINROOZI 채널 정체성 · 채널 역사$doc$, $doc$## 채널 역사
- 쌍둥이가 초등학교 3학년 때 시작했다.
- 기존 대표 콘텐츠는 먹방이다.
- 중학교 3학년 8월부터 공부에 전념하면서 업로드를 멈췄다. 지금은 고등학교 2학년이고, 약 2년 동안 새 영상이 없다.
- 쌍둥이는 현재 **18살 성인**이다. 아이로 묘사하지 않는다.$doc$, jsonb_build_object('path', 'docs/brand/TWINROOZI.md'));
select agent_learning.upsert_document('doc', 'docs/brand/TWINROOZI.md#6', $doc$TWINROOZI 채널 정체성 · 구독자$doc$, $doc$## 구독자
- 약 60%가 인도네시아, 베트남 등 인구가 많은 동남아 국가에 있다.
- 새 타깃: 쌍둥이와 공감대를 나눌 수 있는 **동남아시아의 젊은 성인 여성**$doc$, jsonb_build_object('path', 'docs/brand/TWINROOZI.md'));
select agent_learning.upsert_document('doc', 'docs/brand/TWINROOZI.md#7', $doc$TWINROOZI 채널 정체성 · 재개 방향 (초안)$doc$, $doc$## 재개 방향 (초안)
1. **다시 인사:** 기존 먹방 영상을 그대로 보여준다.
2. **변신:** 실제 모습이 자연스럽게 캐릭터 이미지로 바뀐다. "어? 우리 모습이 변했어!"
3. **모험·체험:** 캐릭터가 된 세 사람이 여러 모험과 체험을 한다.
   - 실제 외부 촬영 영상에 AI 합성
   - 맛집 소개
   - 유명 가수·드라마 소개 (조안나가 실제로 외부 촬영)
4. **확장:** 교육 등 여러 분야로 넓힌다.

영상 제작에는 AI를 활용한다.
**당분간은 실제 모습 대신 캐릭터로 출연한다.**$doc$, jsonb_build_object('path', 'docs/brand/TWINROOZI.md'));
select agent_learning.upsert_document('doc', 'docs/brand/TWINROOZI.md#8', $doc$TWINROOZI 채널 정체성 · 영상 형식$doc$, $doc$## 영상 형식
- **긴 영상 위주**, 한 편에 약 **5분**
- 긴 영상 한 편에서 **쇼츠를 나올 수 있는 만큼** 잘라서 만든다.
- 업로드: 당분간 **주 1편 이상** (긴 영상 기준. 바뀔 수 있음)$doc$, jsonb_build_object('path', 'docs/brand/TWINROOZI.md'));
select agent_learning.upsert_document('doc', 'docs/brand/TWINROOZI.md#9', $doc$TWINROOZI 채널 정체성 · 언어$doc$, $doc$## 언어
- 영상 속 말: **한국어 그대로**
- 자막: 유튜브 자동 자막과 자동 번역에 맡긴다 (외국어 자막을 따로 만들지 않음).$doc$, jsonb_build_object('path', 'docs/brand/TWINROOZI.md'));
select agent_learning.upsert_document('doc', 'docs/brand/TWINROOZI.md#10', $doc$TWINROOZI 채널 정체성 · 미정 (브레인스토밍으로 채울 것)$doc$, $doc$## 미정 (브레인스토밍으로 채울 것)
- 조안나 본인의 공개 범위 동의 확인
- 조안나 캐릭터 생김새
- 성인 루지 카메오의 디자인
- 조안나 캐릭터 디자인
- 채널 톤과 금지 사항$doc$, jsonb_build_object('path', 'docs/brand/TWINROOZI.md'));
select agent_learning.upsert_document('doc', 'docs/brand/트윈루지컴퍼니.md#0', $doc$트윈루지컴퍼니 브랜드 구성 · 브랜드 정체성 (정적 정보)$doc$, $doc$# 브랜드 정체성 (정적 정보)

콘텐츠를 만들기 전에 AI가 먼저 읽는 파일이다.
여기에는 **잘 바뀌지 않는 사실**만 적는다. 그때그때 바뀌는 일정, 수치, 이벤트는 각 채널 폴더(`channels/`)에 둔다.
아직 정하지 않은 내용은 지어내지 말고 "미정"으로 남긴다.$doc$, jsonb_build_object('path', 'docs/brand/트윈루지컴퍼니.md'));
select agent_learning.upsert_document('doc', 'docs/brand/트윈루지컴퍼니.md#1', $doc$트윈루지컴퍼니 브랜드 구성 · 회사$doc$, $doc$## 회사
- 회사명: **트윈루지컴퍼니**
- 운영자 경력: 금형 제조 15년, 유튜브 8년, 유통 5년
- 작업 공간: 시흥 브랜드 랩 (기획·샘플·UV프린팅·후가공·촬영)$doc$, jsonb_build_object('path', 'docs/brand/트윈루지컴퍼니.md'));
select agent_learning.upsert_document('doc', 'docs/brand/트윈루지컴퍼니.md#2', $doc$트윈루지컴퍼니 브랜드 구성 · 브랜드 구성$doc$, $doc$## 브랜드 구성
| 브랜드 | 성격 | 폴더 | 상태 |
|---|---|---|---|
| **TWINROOZI** (유튜브) | 회사의 정체성이 담긴 대표 채널 | `twinroozi/` | 브랜딩 진행 중 |
| **커밍스톤** | 자연석 오브제 (말씀돌, 고구려 기상 등) | `comingstone/` | 예정 |
| **루지샵** | 미정 | `roozishop/` | 예정 |

브랜드마다 폴더 안의 AGENTS.md를 따로 읽는다.$doc$, jsonb_build_object('path', 'docs/brand/트윈루지컴퍼니.md'));
select agent_learning.upsert_document('doc', 'docs/brand/트윈루지컴퍼니.md#3', $doc$트윈루지컴퍼니 브랜드 구성 · 현재 연구 중인 것$doc$, $doc$## 현재 연구 중인 것
- 홈페이지 제작 (`studio/`)
- 유튜브 영상 자동 업로드$doc$, jsonb_build_object('path', 'docs/brand/트윈루지컴퍼니.md'));
select agent_learning.upsert_document('doc', 'docs/research/유튜브_썸네일_분석_2026-11.md#1', $doc$유튜브 고조회수 썸네일 120개 분석 · 1. 조사 방법과 한계$doc$, $doc$## 1. 조사 방법과 한계
- 대상: **최근 한 달 안에 올라온 영상** 중 조회수가 한국 10만↑, 동남아 100만↑, 세계 200만↑인 영상
- 방법: 유튜브 검색을 "조회수순 + 이번 달 업로드"로 지역별(한국 KR / 인도네시아·베트남·태국·필리핀 / 미국)·키워드별(먹방·브이로그·여행·챌린지·자매·쌍둥이·한국 등 41개)로 넘겨 보며 383개 수집 → 채널당 최대 2개로 **120개 선별**(한국 40: 100만↑ 20 + 10만~100만 20, 동남아 40, 세계 40) → 썸네일 120장을 12장씩 보며 분석
- 목록: `유튜브_썸네일_120_2026-11.csv` (제목·조회수·링크)
- **한계**: 로그인한 홈 피드가 아니라 **로그아웃 상태의 지역별 검색 결과**다(클라우드 작업 환경에서 개인 계정 로그인 불가). 동남아 지역 검색에는 그 지역에서 많이 보는 인도·미국 크리에이터 영상도 섞여 있다. 조회수는 수집 시점 기준이다.$doc$, jsonb_build_object('path', 'docs/research/유튜브_썸네일_분석_2026-11.md'));
select agent_learning.upsert_document('doc', 'docs/research/유튜브_썸네일_분석_2026-11.md#2', $doc$유튜브 고조회수 썸네일 120개 분석 · 2. 한눈에 보는 결론$doc$, $doc$## 2. 한눈에 보는 결론
| | 한국 | 동남아 | 세계 |
|---|---|---|---|
| 썸네일에 큰 글자(카피) | **많음 (약 30/40)** — 2줄, 흰색+노랑/빨강 강조, 굵은 외곽선 | 중간 (약 23/40, 로고·짧은 문구 포함) | **적음 (카피는 약 13/40)** — 3단어 이하 또는 글자 없음 |
| 중심 요소 | 사건·이유를 말해 주는 문장 + 인물 반응 | 음식 더미, 과장된 표정, 한국·북한 같은 "궁금한 나라" | 돈·규모가 걸린 상황 + 놀란 얼굴, 한 장면으로 이해되는 그림 |
| 제목 중앙 길이 | 56자 | 63자 | 52.5자 |
| 제목에 숫자 | 14/40 | 14/40 | 12/40 |
| 제목에 "한국" 관련 단어 | 14/40 | **10/40** | 0/40 |
| 영상 길이 중앙값 | 23분 | 27분 | 23분 |

**핵심**: 한국 썸네일은 "글로 설명하는 썸네일", 세계 썸네일은 "그림으로 설명하는 썸네일"이다. 쌍둥이루지의 새 타깃(동남아 젊은 성인 여성, 구독자 60%가 동남아)과 자동 번역 자막 전략을 생각하면 **세계형(그림 중심, 글자 3단어 이하)** 이 맞다. 썸네일 속 한국어는 자동 번역되지 않는다.$doc$, jsonb_build_object('path', 'docs/research/유튜브_썸네일_분석_2026-11.md'));
select agent_learning.upsert_document('doc', 'docs/research/유튜브_썸네일_분석_2026-11.md#3', $doc$유튜브 고조회수 썸네일 120개 분석 · 3. 카피라이팅 패턴$doc$, $doc$## 3. 카피라이팅 패턴
### 한국 (40개)
1. **외부인의 시선으로 본 한국** — 9개 이상(#5, #11, #18, #29, #30, #32, #35, #36, #40). "일본 고교생 울린 한국인들", "프랑스 1위 방송 한국 보고 충격", "일본인 중년부부의 인생 첫 한국여행". 한국을 남의 눈으로 보여 주면 반응이 크다.
2. **결과를 먼저 말하고 이유는 숨기기** — "결국 싹 다 망했다", "30년째 혈당 안 오른다", "~한 이유", "알고 보니". 결론은 주고 과정은 클릭해야 보이게 한다.
3. **따옴표 인용** (10/40) — 실제 사람이 한 말처럼: "이건 미래예요, 우리보다 훨씬 앞서 있어요", "이제 일본 오지 말라는 거야?"
4. **관계 구도** — 자매·형제 이야기가 강하다: 채령X채연 자매(#8, #31), 앙숙 자매(#17), "동생은 신세계, 언니는 한솔"(#34), 안정형 형제(#33). **쌍둥이 채널에 바로 쓸 수 있는 구도**.
5. **숫자로 규모 보여 주기** — 1vs5, 7대 불가사의, 500원, 3일째, 200만.
6. 먹방 상위권(#21, #22, #26, #27)은 썸네일에 글자가 없다. 음식과 표정만으로 충분한 장르.

### 동남아 (40개)
1. **현지어 대문자 + 느낌표 2개** — "MIE AYAM TOPPING PALING BRUTAL!!"(#62), "NASI KAPAU DI PARKIRAN RUMAH!!"(#54). 과장이 기본 톤.
2. **영수증·가격 게임** — "다른 사람 영수증으로 3일 2박 여행"(#63, 베트남), 실제 금액을 크게 노출.
3. **한국이 배경인 이야기가 잘 된다** — "ZOMBIE BUS SEOUL"(#47, 790만), "Kristel Fulgar's Life in Korea"(#75, 필리핀 240만), 북한 호기심 영상 5개(#59, #64, #78, #79, #80). 동남아 시청자에게 한국은 그 자체로 클릭 이유다.
4. **AI로 만든 막장 드라마 썸네일**(#67, #71, #72, #76, #77)이 200만~300만을 낸다. 선정적이고 저품질이라 브랜드에는 맞지 않지만, "AI 실사 합성 썸네일이 동남아에서 통한다"는 신호다.

### 세계 (40개)
1. **돈·판돈** — "What Can You Cook With $10,000?"(#81, 3,360만), "$1 vs $10,000"(#61), "Last To Leave Tiny Car Wins $10,000"(#85), "₹1 Unlimited Thali"(#115).
2. **극한 범위** — "the ENTIRE Menu"(#100), "Entire Grocery Store"(#53), "7 Days on Japan's Vending Machines"(#119).
3. **1인칭 고백·비밀** — "I Have Two Sisters No One Knows About"(#87), "I Got Scammed."(#94), "Payton Reveals Her Crush"(#86).
4. **쌍둥이·자매는 세계에서도 강하다** — Stokes Twins가 2개(#82 2,060만, #96), Kalogeras Sisters(#101), Six Sisters(#93, #110), Twins 패러디(#98).
5. 썸네일 글자는 제목을 반복하지 않고 **보완**한다: "2AM"(#100), "ME ↓"(#96), "SHE SAID 'NO'"(#101), "I Got Scammed."(#94).$doc$, jsonb_build_object('path', 'docs/research/유튜브_썸네일_분석_2026-11.md'));
select agent_learning.upsert_document('doc', 'docs/research/유튜브_썸네일_분석_2026-11.md#4', $doc$유튜브 고조회수 썸네일 120개 분석 · 4. 디자인 패턴$doc$, $doc$## 4. 디자인 패턴
1. **얼굴 1/3 + 대상 2/3**: 크게 뜬 눈, 벌린 입. 시선은 카메라나 대상(음식·물건)을 향한다(#53, #82, #94, #115, #119).
2. **음식은 화면의 60~70%, 쌓아 올린 양**: 김·소스·노른자 같은 질감을 클로즈업한다(#9, #13, #22, #25, #89, #91, #97, #108).
3. **좌우 비교 분할**: $1 | $10K(#61, #81), 색깔 3분할(#51, #84), ✓/✗(#92). 1초 안에 이해된다.
4. **화살표·동그라미·작은 스티커 글자**로 시선을 유도한다(#44, #96, #101, #108, #109, #118).
5. **보색 배경과 단색 블록**: 파랑 배경 + 주황·빨강 대상. 배경을 단순하게 해서 작은 화면에서도 형태가 읽힌다.
6. **한국형 글자 디자인**: 2줄, 한 줄 6~12자, 흰색 기본에 핵심어만 노랑·빨강, 두꺼운 검정 외곽선이나 반투명 띠, 화면 하단 1/3.
7. **3D 캐릭터 애니메이션이 아주 강하다**: D Billions(#41, 1,920만), CoComelon(#116, #120), 원숭이 농장 AI 애니메이션(#112, 510만), Peppa(#69). 밝은 단색 배경, 큰 머리·큰 눈, 한 가지 행동. **루루·지지 3D 캐릭터 방향이 시장에서 검증된 문법과 맞다.**
8. **AI 실사 합성이 늘었다**: 가상의 장소·상황(#23, #32, #34, #64, #82, #93, #110). "만약에·미스터리" 주제에 쓰인다.$doc$, jsonb_build_object('path', 'docs/research/유튜브_썸네일_분석_2026-11.md'));
select agent_learning.upsert_document('doc', 'docs/research/유튜브_썸네일_분석_2026-11.md#5', $doc$유튜브 고조회수 썸네일 120개 분석 · 5. 쌍둥이루지에 적용 (TWINROOZI.md 기준: 동남아 젊은 성인 여성, 루루·지지·조안나, 5분 영상 + 쇼츠)$doc$, $doc$## 5. 쌍둥이루지에 적용 (TWINROOZI.md 기준: 동남아 젊은 성인 여성, 루루·지지·조안나, 5분 영상 + 쇼츠)
**썸네일 규칙 5가지**
1. 썸네일 글자는 **없거나 영어 3단어 이하**. 한국어는 한 단어 장식용("맛있어!")만. 제목은 자동 번역된다.
2. 구도는 **음식(60%) + 세 사람의 반응(40%)**. 표정은 셋이 다르게: 조안나=만든 사람의 자신감, 루루=먹는 행복, 지지=엉뚱한 아이디어 눈빛.
3. **비교 분할을 기본 템플릿으로**: "편의점 3,000원 vs 조안나 언니 30,000원 집밥", "루루 픽 vs 지지 픽".
4. **한국 생활을 배경으로 쓴다**: 동남아 시청자는 서울·편의점·지하철 자체에 클릭한다(#47, #75).
5. 색은 브랜드 그대로: 루루 노랑, 지지 핑크를 좌우에 배치하고 배경은 단순한 단색이나 크림색.

**제목 공식 (동남아 영어 기준 예시)**
- 돈·규모: "We Ate Only ₩10,000 Korean Convenience Store Food for 24 Hours"
- 관계·반전: "Our Sister Cooked Indian Food… Korean Twins' Honest Reaction"
- 1인칭 비밀: "We Haven't Posted for 2 Years. Here's Why."(재개 첫 영상)
- 한국 일상: "A Normal Day in Seoul with Korean Twins (No One Shows This)"

**하지 말 것**
- 한국 뉴스·이슈 채널식 긴 2줄 한국어 카피(동남아 시청자는 읽을 수 없다)
- AI 막장 드라마식 선정적 합성(브랜드 손상)
- 실존 브랜드 로고를 크게 노출하기(#58 Temu, #100 Chick-fil-A 같은 협찬형 사례는 권리 문제가 따로 있다)$doc$, jsonb_build_object('path', 'docs/research/유튜브_썸네일_분석_2026-11.md'));
select agent_learning.upsert_document('doc', 'docs/HANDOFF.md#0', $doc$작업 인수인계 · 작업 인수인계 — 트윈루지컴퍼니 (Codex·Claude 공용)$doc$, $doc$# 작업 인수인계 — 트윈루지컴퍼니 (Codex·Claude 공용)

새 작업 창(Codex, Claude Code 등)은 **이 파일부터 읽고** 이어서 작업한다.
마지막 갱신: 2026-11-27 · 이전 작업 방: Claude Code 「트윈루지 홈페이지·영상제작·교육」$doc$, jsonb_build_object('path', 'docs/HANDOFF.md'));
select agent_learning.upsert_document('doc', 'docs/HANDOFF.md#1', $doc$작업 인수인계 · 0. 먼저 읽을 문서 (순서대로)$doc$, $doc$## 0. 먼저 읽을 문서 (순서대로)
1. `docs/작업지침.md` — 사용자(전설)와 일하는 규칙 10가지, **업무 범위(트윈루지컴퍼니만)**, 자율 개선 루프 사용 규칙
2. `docs/brand/TWINROOZI.md` — **채널 정체성의 기준(확정)**. 다른 문서와 다르면 이 문서가 이긴다
3. `docs/brand/트윈루지컴퍼니.md` — 회사·브랜드 구성
4. `docs/자율개선시스템.md` — Supabase `growth` 스키마 사용법
5. `AGENTS.md` — 저장소 안 영상 편집기(Python) 규칙$doc$, jsonb_build_object('path', 'docs/HANDOFF.md'));
select agent_learning.upsert_document('doc', 'docs/HANDOFF.md#2', $doc$작업 인수인계 · 1. 업무 범위$doc$, $doc$## 1. 업무 범위
- 한다: 트윈루지 홈페이지(twinroozi.com), 쌍둥이루지·패밀리 채널 영상·애니메이션, 「루지의 한글 산책」·「루지 한글 교실」 교육, 트윈루지용 자율 개선 시스템
- 안 한다(링크만): 커밍스톤(comingstone.com, teruha-gift-mvp), 루지샵(store-studio), 사업계획서·쿠팡$doc$, jsonb_build_object('path', 'docs/HANDOFF.md'));
select agent_learning.upsert_document('doc', 'docs/HANDOFF.md#3', $doc$작업 인수인계 · 2. 저장소 구조$doc$, $doc$## 2. 저장소 구조
| 경로 | 내용 |
|---|---|
| `website/` | twinroozi.com 정적 사이트 (빌드 없음, 순수 HTML/CSS/JS) |
| `website/episodes.js` | **에피소드 목록 하나**로 한글 산책·교육 커리큘럼·짝꿍 게임이 함께 바뀜 |
| `website/vercel.json` | 보안 헤더(CSP)·캐시 설정. 외부 서비스 추가 시 CSP 허용 목록 수정 필요 |
| `website/api/health.js` | 상태 확인 `/api/health` (UptimeRobot 감시 중) |
| `scripts/site_seo.js` | `node scripts/site_seo.js` → 크롤러용 정적 HTML, `llms.txt`, `sitemap.xml`(동영상 포함) 재생성 |
| `db/` | Supabase `growth` 설치 SQL (`growth_schema.sql` + `growth_seed_twinroozi.sql`) |
| `animation/` | EP01 편의점 결과물, `characters/` 캐릭터 시안 9종 |
| `docs/` | 지침·브랜드·기획·이 인수인계 문서 |
| `editor/`, `app.py`, `cli.py` | 키즈 영상 AI 편집기(Windows, 별도 도구). `AGENTS.md` 참고 |$doc$, jsonb_build_object('path', 'docs/HANDOFF.md'));
select agent_learning.upsert_document('doc', 'docs/HANDOFF.md#4', $doc$작업 인수인계 · 3. 배포 (twinroozi.com)$doc$, $doc$## 3. 배포 (twinroozi.com)
- 호스팅: **Vercel** 팀 `team_bfc3coI04kgRrPwE7s8rN1de`, 프로젝트 `twinroozi` (`prj_cIxJl7mcqZ5uBBGY2J1KZLfhcZUZ`), Root Directory `website`, Framework 없음
- 지금까지는 Claude의 Vercel 연결로 커밋마다 **수동 배포**했다 (GitHub `muse9306legend/VIDEO`의 작업 브랜치 커밋을 production으로).
- 다른 도구에서 이어가려면: Vercel 대시보드 → 프로젝트 twinroozi → Settings → **Git**에서 저장소를 연결하고 Production Branch를 작업 브랜치로 지정 → push만 하면 자동 배포.
- 도메인 DNS: 후이즈(whois.co.kr) 네임서버. A 레코드 `@`, `www` = **76.76.21.21** (바꾸지 말 것. 183.111.183.104는 예전 워드프레스 서버). 메일 MX = whoisworks, `w`/`desk.w`/`mail.w`/`contact.w`/`setting.w`/`infra.w` = 132.145.87.189
- 검색 등록: 구글 서치 콘솔·네이버 서치어드바이저 소유확인 완료, `sitemap.xml` 제출 완료
- 분석: Google Tag Manager `GTM-PRBFTPD2` (GA4 `G-E8TZFT3ZR7`), `website/analytics.js`
- JS를 바꾸면 `index.html`의 `?v=` 버전 값을 올린다$doc$, jsonb_build_object('path', 'docs/HANDOFF.md'));
select agent_learning.upsert_document('doc', 'docs/HANDOFF.md#5', $doc$작업 인수인계 · 4. 새 에피소드를 올릴 때$doc$, $doc$## 4. 새 에피소드를 올릴 때
1. `website/episodes.js`에서 회차를 찾아 `youtube: '영상ID'`, `status: '공개'`, `published: 'YYYY-MM-DD'` 입력
2. `node scripts/site_seo.js`
3. 커밋 → 배포 → `https://twinroozi.com/#hangul` 확인$doc$, jsonb_build_object('path', 'docs/HANDOFF.md'));
select agent_learning.upsert_document('doc', 'docs/HANDOFF.md#6', $doc$작업 인수인계 · 5. Supabase 자율 개선 시스템$doc$, $doc$## 5. Supabase 자율 개선 시스템
- 트윈루지용 위치: Supabase **twinroozi_hompage** (`hfxxsviprhhlyfzxnejy`, 트윈루지 계정). 2026-11-27 기준 일시정지 해제(복구) 중.
- 이관 절차: 복구 완료 후 SQL Editor에서 `db/growth_schema.sql` → `db/growth_seed_twinroozi.sql` 순서로 **한 번씩** 실행.
- 이관 완료 전 임시 사본: STORE-studio(`odlenhvdonociempcenv`, 루지샵 계정)의 `growth` 스키마. 쇼핑몰 `public` 테이블은 절대 건드리지 않는다. 이관 확인 후 사본의 트윈루지 부분과 `growth-daily-improve` 예약 작업 정리 필요.
- 비밀값(토큰·DB 비밀번호)은 저장소와 채팅에 넣지 않는다. 작업 도구의 환경 비밀값(Secrets) 기능에만 넣는다.$doc$, jsonb_build_object('path', 'docs/HANDOFF.md'));
select agent_learning.upsert_document('doc', 'docs/HANDOFF.md#7', $doc$작업 인수인계 · 6. 남은 일 (우선순위)$doc$, $doc$## 6. 남은 일 (우선순위)
1. **브랜드 기준 통일** (`docs/brand/TWINROOZI.md` 기준): 아래 표의 기존 내용을 고친다 — 홈페이지 문구(인사말·소개·FAQ·`llms.txt`), `docs/기획_루지_한글편_EP01.md`, Supabase `image_prompt`·`shorts_script` 플레이북
   | 항목 | 기존 | 기준 |
   |---|---|---|
   | 타깃 | 해외 10대 소녀 | 동남아 젊은 성인 여성 (구독자 약 60% 동남아) |
   | 쌍둥이 나이 | 명시 없음 | 18살 성인(그림체만 어린이 비율, 아이로 묘사 금지) |
   | 루루 티셔츠 | 주황 | 노랑 |
   | 인사말 | Hi guys~ 하이 가이즈~ | "쌍둥이 루!지!", 끝 인사 "그럼 또 만나자! 안녕~", 애칭 "칭구" |
   | 등장인물 | 루루·지지 | 조안나 언니 포함 3인 ("방글라데시에서 온 언니"까지만 공개) |
   | 형식 | 5초 클립·8분 기획 | 긴 영상 약 5분 + 쇼츠 분할, 주 1편 이상 |
2. **캐릭터 시안 수정** (Codex Kling 작업 지시: `docs/codex/kling_작업지시.md`): `05_baseball`, `06_soccer`, `07_badminton`에 "LG퇴원스"·LG 유사 로고 → 유니폼 글자 TWINROOZI로 재생성. 루루(왼쪽)는 **앞머리 없음** 기준과 다른 시안 수정
3. EP01을 유튜브에 올리면 §4 절차로 연결
4. Supabase twinroozi_hompage 이관 (§5)
5. 쌍둥이루지몰 2번 상품 실제 이름 (현재 임시 "루지 간식", `website/index.html` `#shop`)
6. 쌍둥이루지몰 제품 영상(Vimeo 1246450841) 미리보기 이미지 → 동영상 사이트맵 추가$doc$, jsonb_build_object('path', 'docs/HANDOFF.md'));
select agent_learning.upsert_document('doc', 'docs/HANDOFF.md#8', $doc$작업 인수인계 · 7. 지켜야 할 규칙$doc$, $doc$## 7. 지켜야 할 규칙
- 커밋 전 비밀값 검사: `git grep --cached -nE "sk-ant-|sk-proj-|sk-[A-Za-z0-9]{20,}"`
- 사용자 개인 이메일 등 개인정보를 외부 서비스·커밋에 넣지 않는다 (회사 공개 이메일 teruha@twinroozi.com은 사이트에 공개됨)
- 이미지 속 한글·브랜드 로고는 AI가 틀리므로 넣지 않고 편집 단계에서 합성
- 실존 아이돌·구단·브랜드의 이름·로고·초상 사용 금지
- 사용자 안내는 쉬운 한국어로, 칭찬보다 사실·시장성·실행 가능성 기준 (작업지침 9번)$doc$, jsonb_build_object('path', 'docs/HANDOFF.md'));
select agent_learning.upsert_document('doc', 'docs/기획_루지_한글편_EP01.md#0', $doc$루지의 한글 산책 EP01 기획 · 쌍둥이루지 TWINROOZI — 간판 캐릭터 & 한글편 EP01 기획$doc$, $doc$# 쌍둥이루지 TWINROOZI — 간판 캐릭터 & 한글편 EP01 기획$doc$, jsonb_build_object('path', 'docs/기획_루지_한글편_EP01.md'));
select agent_learning.upsert_document('doc', 'docs/기획_루지_한글편_EP01.md#1', $doc$루지의 한글 산책 EP01 기획 · 1. 캐릭터 설정$doc$, $doc$## 1. 캐릭터 설정

| | **루 (ROO)** | **지 (ZI)** |
|---|---|---|
| 외모 | 검은 생머리 양갈래 땋은 머리, 주황 머리끈 | 앞머리 있는 갈색 머리 양갈래, 연두 머리끈 |
| 안경 | 노란 동그란 안경 | 핑크 동그란 안경 |
| 의상 | 주황 티셔츠 + 청 멜빵바지, 민트 운동화 | 핑크 티셔츠 + 핑크 멜빵바지, 주황 운동화 |
| 대표 색 | 노랑/주황 | 핑크 |
| 성격 | 먼저 뛰어드는 행동파, 호기심 폭발, 살짝 덜렁 | 메모하는 꼼꼼파, 설명 담당, 은근 웃긴 한마디 |
| 입버릇 | "가 보자고!" | "잠깐, 이거 알아?" |
| 역할 | 한국을 처음 겪는 시청자 시점 | 한글 선생님 시점 |

**케미 공식**: 루가 먼저 저지른다 → 지가 설명한다 → 둘이 같이 단어를 외친다 → 하이파이브.
매 에피소드 끝에 둘만의 인사 동작(손바닥 마주치고 안경 올리기)으로 마무리.

**제작 팁**
- 지금 이미지 3장이 좋은 기준입니다. 이걸로 **정면/측면/뒷모습 턴어라운드 + 표정 8종(기쁨, 놀람, 궁금, 뿌듯, 당황, 감동, 졸림, 응원)** 시트를 먼저 만들어 두면 매 컷 얼굴이 흔들리지 않습니다.
- 둘을 한눈에 구분하는 건 **안경 색(노랑 vs 핑크)** 이 가장 강력합니다. 모든 소품·자막 색도 이 두 색에 맞추세요.$doc$, jsonb_build_object('path', 'docs/기획_루지_한글편_EP01.md'));
select agent_learning.upsert_document('doc', 'docs/기획_루지_한글편_EP01.md#2', $doc$루지의 한글 산책 EP01 기획 · 2. 시리즈 콘셉트$doc$, $doc$## 2. 시리즈 콘셉트

**「루지의 한글 산책」** — 매 편 하나의 한국 장소에서 단어 6~8개를 줍는다.
- 시청자: 10대 소녀, 해외 팬 포함 → 화면에 **한글 + 로마자 + 영어** 3줄 표기.
- 단어 하나는 3번 반복: ① 화면에 크게 등장 ② 루지가 천천히 발음 ③ 장면 속에서 실제로 사용.
- **오늘의 자음** 코너: 단어의 첫 글자에서 자음 하나를 뽑아 모양을 그림으로 외우게 함
  (예: ㅎ = 모자 쓴 사람, ㅈ = 지하철 문이 열리는 모양).$doc$, jsonb_build_object('path', 'docs/기획_루지_한글편_EP01.md'));
select agent_learning.upsert_document('doc', 'docs/기획_루지_한글편_EP01.md#3', $doc$루지의 한글 산책 EP01 기획 · 3. EP01 「안녕, 서울!」 — 8분 구성안$doc$, $doc$## 3. EP01 「안녕, 서울!」 — 8분 구성안

| 시간 | 장면 | 단어 (한글 / 로마자 / 뜻) | 한국 문화 포인트 | 루지 케미 |
|---|---|---|---|---|
| 0:00–0:25 | 콜드 오픈: 색종이 속 둘이 손 흔들기 | **안녕하세요** / annyeonghaseyo / Hello | 고개 살짝 숙이는 인사 | 루는 손 흔들고, 지는 고개 숙여 인사 → 서로 따라 하다 꼬임 |
| 0:25–0:50 | 오프닝 + 미션 | — | "오늘 한글 스티커 8개 모으기!" | 스티커북을 지가 들고, 루가 뺏어 달림 |
| 0:50–1:50 | 지하철 | **지하철** / jihacheol / subway, **삑!** | 교통카드 태그, 깨끗한 역, 스크린도어, 임산부 배려석 | 루가 카드 대는 걸 까먹어 개찰구에서 멈춤 / 오늘의 자음 **ㅈ** |
| 1:50–2:50 | 횡단보도 | **횡단보도** / hoengdanbodo / crosswalk, **초록불** | 바닥 신호등(LED), 횡단보도 그늘막, 음성 안내 | 루가 폰 보며 걷다 바닥 불빛을 보고 멈춤 → "한국은 바닥도 신호등이야!" / 오늘의 자음 **ㅎ** |
| 2:50–4:00 | 편의점 | **편의점** / pyeonuijeom / convenience store, **라면** | 즉석 라면 기계, 삼각김밥 뜯는 법(1-2-3), 바나나우유 | 루가 삼각김밥을 잘못 뜯어 김이 찢어짐 → 지가 순서대로 시범 |
| 4:00–5:20 | K-팝 무대 / 연습실 | **노래** / norae / song, **춤** / chum / dance, **응원해요** | 응원봉, 떼창 문화, 댄스 챌린지 | 둘이 짧은 챌린지 안무 → 지는 완벽, 루는 반 박자 늦지만 더 신남 |
| 5:20–6:20 | 안전한 밤거리 | **밤** / bam / night, **안전** / anjeon / safe | 카페 테이블에 폰 두고 가도 그대로, 밤에도 밝은 거리, 24시간 가게 | 루가 폰을 두고 나왔다가 돌아왔는데 그대로 → 둘이 안도 |
| 6:20–7:20 | 복습 퀴즈 | 8개 단어 그림 맞히기 | — | 루 vs 지 대결, 시청자도 같이 맞히도록 3초 대기 |
| 7:20–8:00 | 엔딩 | **감사합니다**, **또 만나요** | — | 하이파이브 + 안경 올리기, 다음 편 예고(한강 / 떡볶이) |

### 대사 샘플 (지하철 장면)
> 루: 가 보자고! (개찰구에서 쾅 막힘) 어… 왜 안 열려?
> 지: 잠깐, 이거 알아? 카드를 여기 대야 해. **삑!**
> 루: 삑! 이게 한국어야?
> 지: 그건 소리고~ 이건 **지하철**. 지·하·철.
> 둘: **지하철!** (스티커 획득 효과음)$doc$, jsonb_build_object('path', 'docs/기획_루지_한글편_EP01.md'));
select agent_learning.upsert_document('doc', 'docs/기획_루지_한글편_EP01.md#4', $doc$루지의 한글 산책 EP01 기획 · 4. 다음 편 후보$doc$, $doc$## 4. 다음 편 후보

한강 피크닉(치킨 배달, 돗자리) · 분식집(떡볶이, 김밥) · 찜질방(양머리 수건) · 한복 & 고궁 · 학교 급식 · 문구점 · 노래방 · 비 오는 날(우산 빌려주기).$doc$, jsonb_build_object('path', 'docs/기획_루지_한글편_EP01.md'));
select agent_learning.upsert_document('doc', 'docs/기획_루지_한글편_EP01.md#5', $doc$루지의 한글 산책 EP01 기획 · 5. 꼭 확인할 것 — 실존 가수(BTS 등)$doc$, $doc$## 5. 꼭 확인할 것 — 실존 가수(BTS 등)

- 실제 아이돌의 **이름·얼굴·곡·안무·로고**를 애니메이션에 그대로 쓰면 초상권·저작권 문제가 생기고 채널 수익화가 막힐 수 있습니다.
- 대신 **K-팝 문화 자체**를 보여주세요: 응원봉, 떼창, 댄스 챌린지, 연습실, 음악 방송 무대 분위기.
  필요하면 루지 세계관 속 **가상 아이돌 그룹**을 만들고 노래도 직접 만든 곡을 쓰면 안전합니다.
- "BTS가 유명한 나라" 정도의 짧은 언급은 괜찮지만, 그들을 캐릭터로 그리거나 협업처럼 보이게 하진 마세요.$doc$, jsonb_build_object('path', 'docs/기획_루지_한글편_EP01.md'));
select agent_learning.upsert_document('doc', 'docs/기획_루지_한글편_EP01.md#6', $doc$루지의 한글 산책 EP01 기획 · 6. 우리 편집기로 할 수 있는 부분$doc$, $doc$## 6. 우리 편집기로 할 수 있는 부분

이 저장소 편집기는 이미 **한글 글자를 AI 그림 안에 넣지 않고 우리가 직접 그립니다** (AI가 한글을 틀리기 때문).
한글 단어 카드(크림색 종이 + Gaegu 글씨)와 말풍선이 바로 이 시리즈의 "단어 스티커"와 같은 역할을 하므로,
애니메이션 본편을 만든 뒤 `plan.json`에 단어 카드 시간을 적어 `cli.py 영상.mp4 --plan plan.json`으로 입히면
카드 디자인을 매 편 똑같이 유지할 수 있습니다.$doc$, jsonb_build_object('path', 'docs/기획_루지_한글편_EP01.md'));

select source_kind, count(*) from agent_learning.retrieval_documents group by 1;
select status, count(*) from agent_learning.embedding_jobs group by 1;
