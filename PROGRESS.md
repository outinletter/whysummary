# PROGRESS — WhySummary

## 현재 상태
- iOS SwiftUI 1.0(1) 첫 버전 작성, 시뮬레이터 빌드 통과. 실기기 동작 미확인.
- GitHub outinletter/whysummary 푸시. TestFlight 업로드 진행 중.

## 다음 할 일
- [ ] TestFlight 1.0(1) 처리 확인 후 실기기에서 API 키 입력·분석 테스트
- [ ] 출시용 API 구조: 서버 프록시(Cloudflare Workers) 검토 — ClaudeService.swift
- [ ] 개인정보 처리방침 whysummary.html 작성(텍스트가 Anthropic으로 전송됨 명시) — privacy-policy 저장소

## 주의사항 / 결정된 사항
- 앱 이름 WhySummary, 번들 ID com.addvalue.whysummary, iOS 네이티브 전용
- 1차는 BYOK(사용자 API 키) 방식. 기본 모델명 claude-sonnet-5-5(설정에서 변경 가능)
- 다음 업로드 때 CURRENT_PROJECT_VERSION 올릴 것

## 최근 세션 로그
- 2026-11-28 — SwiftUI 앱 1차 작성·빌드·푸시, TestFlight 업로드 시도 / 실기기 테스트 남음
- 2026-11-28 — 폴더·CLAUDE.md·PROGRESS.md 생성
