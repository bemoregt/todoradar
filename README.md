# TodoRadar

오늘 할일을 하나씩 추가하면 **선호도 · 긴급성 · 난이도**로 점수를 매겨, 거미집(레이더) 차트의
넓이가 큰 순서대로 자동 정렬해주는 아주 작은 macOS 앱입니다.

- 난이도는 낮을수록 차트가 커지도록(=점수가 높도록) 뒤집어 계산합니다 — 쉽고, 좋아하고, 급한 일이 1순위.
- 점수 = 세 축이 120˚ 간격인 삼각형의 실제 넓이 `½·sin(120˚)·(ab + bc + ca)`
- 입력한 할일은 `~/Library/Application Support/TodoRadar/tasks.json`에 저장되어 앱을 꺼도 유지됩니다.
- 100% 로컬 SwiftUI 앱, 네트워크 통신 없음.

## 설치

```bash
brew install --cask bemoregt/tap/todoradar
```

(Apple Silicon / Intel 모두 지원하는 유니버설 빌드입니다.)

## 소스에서 직접 빌드

```bash
git clone https://github.com/bemoregt/todoradar.git
cd todoradar
./build.sh   # TodoRadar.app을 만들고 바로 실행합니다
```

## 랜딩 페이지

https://bemoregt.github.io/todoradar/
