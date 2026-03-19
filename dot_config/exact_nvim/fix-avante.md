# avante.nvim 설치 및 트러블슈팅 가이드

## 환경

- macOS (Darwin)
- Neovim + lazy.nvim 플러그인 매니저
- Provider: Gemini
- 확인 날짜: 2026-03-18

---

## 핵심 결론

이번 디버깅으로 확인한 내용은 다음과 같다.

1. Gemini API 키 자체는 정상이어도 Avante가 실패할 수 있다.
2. `gemini-3-flash-preview` 모델명은 공식 문서 기준 유효하다.
3. 실제 실패 원인은 `Gemini + Avante agentic tool-use` 조합에서 `ls("")` 같은 도구 호출 루프가 발생하며 내부 500 에러로 끝나는 것이었다.
4. 현재 환경에서는 `mode = "legacy"`와 `providers.gemini.disable_tools = true`를 적용했을 때 가장 안정적으로 동작했다.

---

## 증상별 원인과 해결

### 1. lazy.nvim에서 plugins 디렉토리 자동 로드 설정

**문제**: `lua/plugins/avante.lua` 파일을 만들었지만 `init.lua`에서 해당 디렉토리를 import하지 않아 플러그인이 로드되지 않음

**파일**: `~/.config/nvim/init.lua`

**수정**:

```lua
require("lazy").setup({
  { import = "plugins" },
})
```

**설명**: lazy.nvim은 `{ import = "plugins" }` 구문이 있어야 `lua/plugins/*.lua` 파일을 자동으로 플러그인 스펙으로 인식한다.

---

### 2. provider 설정 구조 변경 (`providers` 복수형)

**문제**: 최신 avante.nvim은 provider 설정을 최상위에 직접 두지 않고 `providers = { ... }` 아래에서 읽는다.

**수정 전**:

```lua
opts = {
  provider = "gemini",
  gemini = { ... },
}
```

**수정 후**:

```lua
opts = {
  provider = "gemini",
  providers = {
    gemini = { ... },
  },
}
```

---

### 3. Gemini endpoint에 `/models` 경로 필요

**문제**: API 요청이 404를 반환함

**원인**: avante.nvim이 내부적으로 `{endpoint}/{model}:streamGenerateContent` 형식으로 URL을 조합하므로 Gemini endpoint에 `/models`가 포함되어 있어야 한다.

**수정 전**:

```lua
endpoint = "https://generativelanguage.googleapis.com/v1beta"
```

**수정 후**:

```lua
endpoint = "https://generativelanguage.googleapis.com/v1beta/models"
```

---

### 4. Gemini 요청 바디 형식 정리

**문제**: Gemini provider는 OpenAI/Claude 스타일의 최상위 `temperature`, `max_tokens`보다 Gemini 스타일 `generationConfig` 구조와 더 잘 맞는다.

**수정 전**:

```lua
extra_request_body = {
  temperature = 0.7,
  max_tokens = 8192,
}
```

**수정 후**:

```lua
extra_request_body = {
  generationConfig = {
    temperature = 0.7,
    maxOutputTokens = 8192,
  },
}
```

---

### 5. 최신 Gemini Flash 모델명 확인

**확인 결과**: 2026-03-18 기준 Google 공식 Gemini 모델 문서에서 최신 Flash 계열 모델명은 `gemini-3-flash-preview`

**참고 링크**:

- https://ai.google.dev/gemini-api/docs/models/gemini

**주의**:

- 모델명이 맞아도 Avante 내부 동작이 안정적이라는 뜻은 아니다.
- 이번 사례에서는 모델명이 아니라 tool-use 흐름이 실제 장애 원인이었다.

---

### 6. 질문형 요청에서 `ls("")` 반복 후 500 INTERNAL 에러 발생

**대표 증상**:

```text
I'll start by listing the files in the current directory to see what's there.

ls("")
...
Error: {
  code = 500,
  message = "Internal error encountered.",
  status = "INTERNAL"
}
```

**관찰 결과**:

- Gemini 응답은 일부 정상적으로 오고 있었다.
- Avante history에는 `ls` 도구 호출이 여러 번 반복되었지만 정상적인 tool result가 이어지지 않았다.
- 즉, API 키 인증 실패라기보다 `Gemini + Avante agentic tool-use` 루프 문제에 가까웠다.

**원인 요약**:

- Avante가 질문형 요청에도 agentic mode에서 먼저 파일 시스템 도구 호출을 시도함
- Gemini preview 모델과 Avante tool-use 흐름이 현재 환경에서 안정적으로 마무리되지 않음
- 그 결과 `ls(".")` 또는 UI 상 `ls("")`처럼 보이는 반복 호출 후 내부 500 에러 발생

**해결**:

```lua
opts = {
  provider = "gemini",
  mode = "legacy",
  providers = {
    gemini = {
      disable_tools = true,
    },
  },
}
```

**설명**:

- `mode = "legacy"`는 agentic 자동 도구 실행을 끈다.
- `disable_tools = true`는 Gemini provider에서 tool-use 자체를 막는다.
- 이 조합으로 `현재 파일은 무엇을 하는 것인가요?` 같은 질문이 현재 선택된 파일 컨텍스트만으로 정상 동작했다.

---

### 7. `.nvimlog`의 server_start 경고

**로그**:

```text
WRN ... Failed to start server: operation not permitted: /var/folders/.../nvim...
```

**판단**:

- Neovim 서버 소켓 생성 관련 경고로 보임
- 이번 Avante 500 에러의 직접 원인으로 보이지는 않았음
- 우선순위는 낮지만, 이후 원격 플러그인이나 소켓 기반 기능 문제를 볼 때 함께 확인할 가치가 있음

---

## 최종 권장 설정

현재 환경에서 안정적으로 동작한 설정은 아래와 같다.

### `~/.config/nvim/lua/plugins/avante.lua`

```lua
return {
  "yetone/avante.nvim",
  event = "VeryLazy",
  lazy = false,
  version = false,

  opts = {
    provider = "gemini",
    mode = "legacy",

    providers = {
      claude = {
        endpoint = "https://api.anthropic.com",
        model = "claude-sonnet-4-6",
        extra_request_body = {
          temperature = 0.7,
          max_tokens = 8192,
        },
      },
      gemini = {
        endpoint = "https://generativelanguage.googleapis.com/v1beta/models",
        model = "gemini-3-flash-preview",
        timeout = 30000,
        use_ReAct_prompt = true,
        disable_tools = true,
        extra_request_body = {
          generationConfig = {
            temperature = 0.7,
            maxOutputTokens = 8192,
          },
        },
      },
    },

    behaviour = {
      auto_suggestions = false,
      auto_apply_diff_after_generation = true,
      support_paste_from_clipboard = true,
    },

    input = {
      provider = "dressing",
    },

    selector = {
      provider = "native",
    },

    windows = {
      position = "right",
      width = 35,
      sidebar_header = { align = "center", rounded = true },
    },

    mappings = {
      ask = "<leader>aa",
      edit = "<leader>ae",
      refresh = "<leader>ar",
    },
  },

  dependencies = {
    "stevearc/dressing.nvim",
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-tree/nvim-web-devicons",
    "zbirenbaum/copilot.lua",
    {
      "3rd/image.nvim",
      opts = { backend = "kitty" },
    },
  },

  build = "make",
}
```

---

## 사전 요구사항

1. API 키 설정

```bash
export GEMINI_API_KEY="your-gemini-api-key"
export ANTHROPIC_API_KEY="your-anthropic-api-key"
```

2. 빌드 도구 설치

```bash
xcode-select --install
```

3. 플러그인 반영

```vim
:Lazy update avante.nvim
:Lazy reload avante.nvim
```

필요하면 Neovim을 재시작한다.

---

## 운영 가이드

### 지금 상태에서 추천하는 사용 방식

- 파일 설명, 코드 질문, 선택 파일 기반 질의는 현재 설정 그대로 사용
- 우선 안정성이 중요하면 `legacy + disable_tools` 유지

### 나중에 다시 agentic mode를 시도하고 싶다면

다음 조건에서만 재시도하는 것이 좋다.

1. `avante.nvim`을 최신으로 업데이트
2. Gemini provider 관련 이슈가 upstream에서 해결되었는지 확인
3. `mode = "agentic"`만 먼저 켜고 테스트
4. 문제가 있으면 다시 `disable_tools = true` 또는 `legacy`로 복귀

---

## 키 바인딩

| 키           | 동작            |
|--------------|-----------------|
| `<leader>aa` | Avante 질문하기 |
| `<leader>ae` | 편집 요청       |
| `<leader>ar` | 새로고침        |

`<leader>`는 스페이스바
