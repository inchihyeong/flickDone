# 프로젝트 규칙 (AI 코딩 도구용)

이 저장소에서 코드를 수정하거나 git 작업을 할 때 반드시 지킨다. 상세: docs/GIT_CONVENTION.md, docs/RELEASE.md, docs/JIRA_CONVENTION.md

## Git

- 브랜치는 `develop`에서 `feature/<이슈번호>-<설명>`으로 만든다. 배포본 긴급 수정만 `main`에서 `hotfix/<버전>-<설명>`. `main`·`develop`에 직접 push하지 않는다.
- 커밋 메시지는 `type(scope): 설명` 형식(Conventional Commits).
  - type: feat, fix, docs, style, refactor, perf, test, build, ci, chore, revert
  - scope: fe, be, ai, infra, docs, ci, deps, release (선택)
  - 설명은 한글, 72자 이내, 마침표 없음. 예: `feat(fe): STL 업로드 화면 추가`
- `git commit --no-verify`, `git push --force`를 쓰지 않는다. 훅이 거부하면 메시지를 고친다.
- 사용자가 명시적으로 요청하지 않으면 commit·push·merge하지 않는다.
- MR 제목은 `type(scope): 설명 (S15P31D110-NN)`. 본문은 `.gitlab/merge_request_templates/Default.md` 형식.
- MR에는 영역 라벨(FE / BE / AI / Infra / Docs)을 반드시 붙인다. 라벨 없는 MR은 리뷰되지 않는다.
- 리뷰 댓글은 `P1:`(꼭 반영) ~ `P5:`(사소한 의견) 등급을 앞에 붙인다. 라벨의 P0~P2(기능 우선순위)와는 다른 뜻이다.
- 스쿼시 머지를 쓰지 않는다. 머지 커밋 제목은 MR 제목이 된다.

## 보안

- `.env`, API 키, 토큰, 서버 접속 정보, 인증서를 커밋하거나 대화에 출력하지 않는다. 키 이름은 `.env.example`에만 추가한다.

## 구조

- `frontend/` Next.js(TypeScript), `backend/` NestJS + Drizzle + PostgreSQL(TypeScript), `infra/` Docker·CI·배포, `docs/` 문서

## 코드 스타일

- Prettier 설정은 루트 `.prettierrc` 하나(들여쓰기 2칸, 세미콜론, 싱글 쿼트, 후행 쉼표). 앱 폴더에 별도 `.prettierrc`를 만들지 않는다.
- 줄바꿈은 LF(`.editorconfig`). ESLint는 앱별 설정을 따르고 `any`를 쓰지 않는다.
- `frontend/`의 고객 화면을 만들거나 고치기 전에 `docs/ui-rules.md`(화면 규칙)를 먼저 읽는다. 운영 화면은 그 문서 1장의 범위를 따른다.
- 기업 공식 린트·포맷 설정을 받으면 루트 설정을 교체한다.

## AI 변경 검토

- `AI/ai_mvp/`·`backend/src/ai/` 코드를 수정하거나 AI MR을 준비할 때는 연결된 SonarQube MCP로 리뷰 결과를 확인한다. 프로젝트·브랜치·분석 커밋을 먼저 확인하고, 이전 main 결과를 현재 MR의 결과로 취급하지 않는다.
- 현재 코드에 해당하는 지적을 확인해 동작·계약·보관 평가를 유지할 수 있는 수정은 자동 반영하고, 타입 검사·관련 회귀 시험·필요한 보관 재현 검증 후 변경 파일을 다시 분석한다.
- 남은 지적, 오탐 가능성, 큰 구조 변경이 필요한 항목과 연결·분석 제한을 근거와 함께 보고한다. 임계값 완화·규칙 비활성화·검수 완료 처리로 통과 상태를 만들지 않는다. 도구가 연결되지 않았으면 실패 사실과 가능한 검증 범위를 기록한다.
- 절차와 결과는 `AI/REVIEW_GUIDE.md`를 따른다. 이 절차는 commit·push·merge 또는 팀원 검수를 자동 승인하지 않는다.
