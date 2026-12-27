# roblox-craft-skills

독립 관리되는 **Roblox 게임 개발 멀티-에이전트 스킬 & 디자인 팩 저장소**입니다.  
Fork 없이 외부 Roblox 스킬 저장소(`upstream.json`)를 안전 화이트리스트로 계속 최신화하면서, 그 위에 우리 팀만의 2026 실전 파인튜닝 스킬과 디자인 토큰(`skills/`, `design/data/`)을 오버레이로 적용합니다.

## 구조

- `upstream.json` — 최신화를 추적할 외부 Roblox 스킬 저장소 목록 (Fork 아님, 언제든 새 공식 레포 추가 가능)
- `upstream/` — `scripts/update-upstream.ps1`로 동기화되는 읽기 전용 업스트림 미러 (실행 파일 차단, `.md`/`.json`/`.luau`/이미지 화이트리스트)
- `design/data/*.json` — 출처 태그(`measured` / `field` / `opinion`)가 포함된 UI·모션·VFX·안전 구역 토큰 팩
- `design/validate.py` — JSON 토큰 및 스킬 프론트매터 일관성 검증기
- `skills/` — 업스트림 업데이트에도 절대 덮어쓰이지 않는 우리 고유 파인튜닝 스킬 8종
- `scripts/update-upstream.ps1` — 업스트림 최신 커밋 반영 + `upstream.lock.json` 갱신
- `scripts/sync-skills.ps1` — `[업스트림 최신 스킬 + 우리 파인튜닝 스킬]`을 대상 프로젝트의 `.agents/skills/` 및 `.claude/skills/`로 원커맨드 전파

## 사용법

```powershell
# 1) 업스트림 Roblox 스킬 최신화 (안전 화이트리스트 필터 적용)
powershell -ExecutionPolicy Bypass -File .\scripts\update-upstream.ps1

# 2) 디자인 토큰 & 스킬 프론트매터 검증
python .\design\validate.py

# 3) 대상 Roblox 프로젝트로 3자 에이전트(Antigravity · Claude · Codex) 동시 전파
powershell -ExecutionPolicy Bypass -File .\scripts\sync-skills.ps1 -Target "C:\Users\sh970\meme-core-wars"
```

## GitHub 원격 저장소 연결

```powershell
git remote add origin https://github.com/<your-username>/roblox-craft-skills.git
git push -u origin main
```
