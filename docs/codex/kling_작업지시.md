# Codex 작업 지시 — Kling으로 캐릭터 시안 수정

> 먼저 `docs/HANDOFF.md`, `docs/작업지침.md`, `docs/brand/TWINROOZI.md`를 읽는다. 기준은 `TWINROOZI.md`.
> Kling 작업은 크레딧이 든다. **생성 전에 장수·예상 크레딧을 사용자에게 말하고 승인받는다.** 시험 생성 금지.

## 목표
`animation/characters/`의 캐릭터 시안 9장 중 브랜드 기준에 어긋나는 것을 고친다.

| 파일 | 문제 | 해야 할 일 |
|---|---|---|
| `05_baseball.webp` | 유니폼·모자·배경에 "LG퇴원스" 글자, LG 트윈스 유사 로고 | 글자·로고 없는 유니폼으로 재생성 |
| `06_soccer.webp` | 유니폼·공·깃발에 "LG퇴원스", 유사 엠블럼 | 같음 |
| `07_badminton.webp` | 배경 현수막·유니폼에 "LG퇴원스" | 같음 |
| 9장 전체 | 루루(왼쪽)에게 앞머리가 있어 보이는 시안 | 루루는 **앞머리 없음, 가운데 가르마, 이마가 보이게** |

## 캐릭터 기준 (TWINROOZI.md 요약, 바꾸지 말 것)
- 그림체: 3D 애니메이션, 큰 눈, 둥근 얼굴, 밝게 웃는 표정, 어린아이 비율(그림체일 뿐, 설정상 18살)
- 둘 다 양쪽으로 땋은 머리 + 동그란 안경. 루루는 **왼쪽**, 지지는 **오른쪽**
- 루루: 앞머리 없음(가운데 가르마), 검은색에 가까운 진갈색 머리, **노란** 안경, **주황** 머리끈, 노란 티셔츠, 청 데님 멜빵바지(밑단 접음), 민트 운동화
- 지지: **앞머리 있음**, 밝은 갈색 머리, **핫핑크** 안경, **연두** 머리끈, 핑크 티셔츠, 핑크 데님 멜빵바지(밑단 접음), 주황 운동화
- 테마 의상은 기본 의상 위에 더한다(야구·축구·배드민턴은 운동복으로 갈아입어도 됨). 루루=노랑 계열, 지지=핑크 계열 포인트 유지

## 생성 규칙
- **이미지 안에 글자·숫자·로고를 넣지 않는다.** AI는 글자를 틀린다("LG퇴원스"). 유니폼 가슴은 무늬 없는 면으로 비워 두고, "TWINROOZI" 글자는 나중에 편집에서 합성한다.
- 실존 구단·브랜드(LG, 나이키 등) 이름·로고·색 조합 금지
- 방식: Kling **image_to_image**에 기존 시안을 참고 이미지로 넣고, 구도·포즈·배경은 유지하면서 위 문제만 고친다. 비율은 원본과 같게(1122×1402, 약 4:5).
- 한 장당 1회 생성 → 사용자 확인 → 필요하면 재생성

## 프롬프트 틀 (영어로 입력, 필요한 부분만 바꿔 쓴다)
```
Same scene, same composition and poses as the reference image. 3D animated style, big eyes, round faces, bright smiles.
Two girls with twin braids and round glasses.
LEFT girl (Roo): NO bangs, center part, forehead visible, very dark brown hair, yellow round glasses, orange hair ties, yellow accents.
RIGHT girl (Zi): straight-cut bangs, light brown hair, hot pink round glasses, lime green hair ties, pink accents.
Outfits: [야구: plain white baseball uniforms with yellow (left) / pink (right) trim, plain caps]
         [축구: plain soccer kits, yellow (left) / pink (right)]
         [배드민턴: plain badminton sportswear, yellow (left) / pink (right)]
IMPORTANT: no text, no letters, no numbers, no logos, no emblems anywhere — on clothes, caps, balls, banners or background. Blank plain fabric on the chest.
Soft studio lighting, clean background matching the reference.
```

## 저장·확인
1. 결과는 같은 파일명에 덮어쓰지 말고 `animation/characters/v2/05_baseball.webp`처럼 `v2/` 폴더에 저장(webp, 원본 크기)
2. 확인 체크리스트: 글자·로고 0개 / 루루 앞머리 없음 / 지지 앞머리 있음 / 안경·머리끈 색 / 좌우 위치
3. 사용자가 승인하면 원본을 교체하고 `v2/`는 정리
4. 커밋 메시지 끝에 `Tool: Codex` 한 줄을 붙인다. 비밀값 검사 후 push.

## 다음 Kling 작업 후보 (사용자 승인 후)
- 조안나 캐릭터 디자인 (TWINROOZI.md "미정" 항목 — 공개 범위 동의 확인 후)
- 「루지의 한글 산책」 EP01을 브랜드 기준(약 5분 긴 영상 + 쇼츠)으로 다시 기획
