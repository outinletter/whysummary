# PROGRESS — WhySummary

## 현재 상태
- 1.0(1) TestFlight 업로드됨(이전 BYOK·Anthropic 버전).
- API를 DeepSeek + Cloudflare Worker 프록시로 전환, 앱에서 키 입력 제거. 시뮬레이터 빌드 통과, 커밋·푸시함.
- Worker 배포 성공·시크릿 등록 여부 미확인.

## 다음 할 일
- [ ] Cloudflare에 시크릿 DEEPSEEK_API_KEY 등록 후 `curl https://whysummary.outinletter.workers.dev/` 확인 — worker/index.js
- [ ] 실기기 분석 테스트 후 CURRENT_PROJECT_VERSION 2로 올려 TestFlight 업로드
- [ ] Worker 남용 방지(요청 제한) 검토, DeepSeek 사용 한도 설정
- [ ] 개인정보 처리방침 whysummary.html(텍스트가 DeepSeek로 전송됨 명시) — privacy-policy 저장소

## 주의사항 / 결정된 사항
- 앱 이름 WhySummary, 번들 ID com.addvalue.whysummary, iOS 네이티브 전용
- API는 DeepSeek(deepseek-flash), 키는 Worker 시크릿에만. 앱은 /analyze에 문단 배열만 보냄
- 다음 업로드 때 CURRENT_PROJECT_VERSION 올릴 것
- Xcode 26.3(iOS 26.2 SDK) 빌드. 2027년 4월부터 iOS 27 SDK(Xcode 27) 필요

## 최근 세션 로그
- 2026-11-28 — DeepSeek+Worker 프록시 전환, wrangler.toml 추가 / 시크릿 등록·배포 확인 남음
- 2026-11-28 — SwiftUI 앱 1차 작성·빌드·푸시, TestFlight 1.0(1) 업로드 성공 / 실기기 테스트 남음
- 2026-11-28 — 폴더·CLAUDE.md·PROGRESS.md 생성
