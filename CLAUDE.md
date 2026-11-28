# WhySummary

## 1. 개요·기술 스택
- 목적: 기사·이야기·소설·논설 텍스트를 올리면 Claude API로 요약하고, 요약 논리·문단별 구조·구성 이유·키워드 하이라이트·영상 대본을 보여주는 앱
- iOS 네이티브 전용: SwiftUI, iOS 17+, iPhone 세로, 외부 패키지 없음
- 번들 ID: com.addvalue.whysummary / Team ID: A7QB8PT33N
- 운영자·연락처·처리방침: 상위 폴더 `APP_SUBMISSION_INFO.md` 기준 (값을 이 폴더로 복사하지 않음)
- Xcode 폴더 동기화 그룹(objectVersion 77): `WhySummary/`에 파일만 만들면 빌드에 포함

## 2. 폴더 구조
```
WhySummary/
  WhySummaryApp.swift   진입점
  ContentView.swift     입력(붙여넣기·txt·pdf) → 분석 호출
  ResultView.swift      결과 탭(원문 하이라이트/논리/문단/대본), Highlighter
  SettingsView.swift    API 키(키체인)·모델명
  ClaudeService.swift   Messages API 호출, JSON 파싱
  Prompt.swift          시스템 프롬프트(JSON 스키마·장르별 기준)
  Models.swift          Analysis 등 Codable 모델, 키워드 분류·색
  Keychain.swift
WhySummary-Info.plist   ITSAppUsesNonExemptEncryption=NO (나머지는 자동 생성)
ExportOptions.plist     TestFlight 업로드용
```

## 3. 규칙
- API 키를 바이너리에 넣지 않는다. 현재는 사용자가 설정에서 입력(BYOK, 키체인 저장).
- 프롬프트 JSON 키를 바꾸면 Models.swift의 CodingKeys도 함께 바꾼다.

## 4. 명령어
- 스킴/타깃: WhySummary
- 빌드: 상위 CLAUDE.md의 시뮬레이터 빌드 명령
- 업로드: `xcodebuild archive -scheme WhySummary -destination 'generic/platform=iOS' -archivePath /tmp/WhySummary.xcarchive -allowProvisioningUpdates` → `xcodebuild -exportArchive -archivePath /tmp/WhySummary.xcarchive -exportOptionsPlist ExportOptions.plist -exportPath /tmp/WhySummaryExport -allowProvisioningUpdates`
