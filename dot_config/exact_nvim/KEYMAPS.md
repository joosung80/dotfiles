# Neovim Keymaps

`<leader>` 는 `Space` 입니다.

## Avante

현재 Avante는 `Gemini + legacy mode + disable_tools = true` 설정으로 동작합니다.
즉, 질문/설명 용도에는 안정적이지만 agentic tool 실행은 사용하지 않습니다.

| 키 | 동작 | 설정 위치 |
|---|---|---|
| `Space aa` | Avante 질문하기 | [lua/plugins/avante.lua:62](/Users/joosung/.config/nvim/lua/plugins/avante.lua#L62) |
| `Space ae` | Avante 편집 요청 | [lua/plugins/avante.lua:63](/Users/joosung/.config/nvim/lua/plugins/avante.lua#L63) |
| `Space ar` | Avante 새로고침 | [lua/plugins/avante.lua:64](/Users/joosung/.config/nvim/lua/plugins/avante.lua#L64) |

## 파일/탐색

| 키 | 동작 | 설정 위치 |
|---|---|---|
| `Space pv` | 기본 파일 탐색기 `:Ex` | [init.lua:20](/Users/joosung/.config/nvim/init.lua#L20) |
| `Space e` | `NvimTree` 토글 | [init.lua:264](/Users/joosung/.config/nvim/init.lua#L264) |
| `Space ff` | 파일 찾기 (`Telescope`) | [init.lua:257](/Users/joosung/.config/nvim/init.lua#L257) |
| `Space fg` | 전체 텍스트 검색 (`live_grep`) | [init.lua:258](/Users/joosung/.config/nvim/init.lua#L258) |
| `Space fs` | 현재 문서 심볼 검색 | [init.lua:244](/Users/joosung/.config/nvim/init.lua#L244) |
| `Space fw` | 워크스페이스 심볼 검색 | [init.lua:245](/Users/joosung/.config/nvim/init.lua#L245) |
| `Space o` | 아웃라인 사이드바 토글 | [init.lua:203](/Users/joosung/.config/nvim/init.lua#L203) |

## LSP

| 키 | 동작 | 설정 위치 |
|---|---|---|
| `gd` | 정의로 이동 | [init.lua:235](/Users/joosung/.config/nvim/init.lua#L235) |
| `gD` | 선언으로 이동 | [init.lua:236](/Users/joosung/.config/nvim/init.lua#L236) |
| `gr` | 참조 찾기 | [init.lua:237](/Users/joosung/.config/nvim/init.lua#L237) |
| `gi` | 구현으로 이동 | [init.lua:238](/Users/joosung/.config/nvim/init.lua#L238) |
| `Space rn` | 이름 변경 | [init.lua:239](/Users/joosung/.config/nvim/init.lua#L239) |

## Git

| 키 | 동작 | 설정 위치 |
|---|---|---|
| `Space gb` | 현재 줄 Git blame 토글 | [init.lua:216](/Users/joosung/.config/nvim/init.lua#L216) |

## 터미널

| 키 | 동작 | 설정 위치 |
|---|---|---|
| `Space T` | 플로팅 터미널 토글 | [init.lua:180](/Users/joosung/.config/nvim/init.lua#L180) |
| `Space H` | 가로 터미널 토글 | [init.lua:183](/Users/joosung/.config/nvim/init.lua#L183) |
| `Esc` | 터미널 모드에서 노멀 모드로 복귀 | [init.lua:175](/Users/joosung/.config/nvim/init.lua#L175) |
| `Ctrl-h` | 터미널에서 왼쪽 창 이동 | [init.lua:176](/Users/joosung/.config/nvim/init.lua#L176) |
| `Ctrl-l` | 터미널에서 오른쪽 창 이동 | [init.lua:177](/Users/joosung/.config/nvim/init.lua#L177) |

## 자동완성

| 키 | 동작 | 설정 위치 |
|---|---|---|
| `Ctrl-Space` | 자동완성 열기 | [init.lua:104](/Users/joosung/.config/nvim/init.lua#L104) |
| `Enter` | 자동완성 확정 | [init.lua:105](/Users/joosung/.config/nvim/init.lua#L105) |
| `Tab` | 다음 후보 선택 / 스니펫 다음 점프 | [init.lua:106](/Users/joosung/.config/nvim/init.lua#L106) |
| `Shift-Tab` | 이전 후보 선택 / 스니펫 이전 점프 | [init.lua:111](/Users/joosung/.config/nvim/init.lua#L111) |
