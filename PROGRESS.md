# PROGRESS — WhySummary

## 현재 상태
- 1.0(2) TestFlight 업로드 성공(DeepSeek + Worker 프록시 버전). 처리 대기.
- Worker 시크릿 등록 완료. 긴 글 502(empty result) → max_tokens 32000으로 수정·배포, 45문단 테스트 통과.

## 다음 할 일
- [ ] TestFlight 1.0(2) 실기기 분석 테스트
- [ ] Worker 남용 방지(요청 제한) 검토, DeepSeek 사용 한도 설정
- [ ] 개인정보 처리방침 whysummary.html(텍스트가 DeepSeek로 전송됨 명시) — privacy-policy 저장소

## 주의사항 / 결정된 사항
- 앱 이름 WhySummary, 번들 ID com.addvalue.whysummary, iOS 네이티브 전용
- API는 DeepSeek(deepseek-flash), 키는 Worker 시크릿에만. 앱은 /analyze에 문단 배열만 보냄
- 다음 업로드 때 CURRENT_PROJECT_VERSION 3으로
- DeepSeek JSON 모드는 출력이 잘리면 내용을 비워 보냄 → max_tokens 여유 필요. Worker 502 응답의 finish_reason으로 원인 확인
- Xcode 26.3(iOS 26.2 SDK) 빌드. 2027년 4월부터 iOS 27 SDK(Xcode 27) 필요

## 최근 세션 로그
- 2026-11-28 — 긴 글 502 수정(max_tokens 32000) / 앱 재설치 불필요, 실기기 재확인 남음
- 2026-11-28 — 빌드 2로 올려 TestFlight 1.0(2) 업로드 / 실기기 테스트 남음
- 2026-11-28 — DeepSeek+Worker 프록시 전환, wrangler.toml 추가 / 시크릿 등록·배포 확인 남음
- 2026-11-28 — SwiftUI 앱 1차 작성·빌드·푸시, TestFlight 1.0(1) 업로드 성공 / 실기기 테스트 남음
- 2026-11-28 — 폴더·CLAUDE.md·PROGRESS.md 생성
