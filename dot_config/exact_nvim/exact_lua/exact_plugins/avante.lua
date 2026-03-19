return {
  "yetone/avante.nvim",
  event = "VeryLazy",
  lazy = false,  -- 처음부터 로드 (채팅 바로 사용하려면)
  version = false,  -- 최신 커밋 사용 (stable branch보다 최신 기능 많음)

  opts = {
    -- 기본 provider 설정
    provider = "gemini",          -- "claude", "gemini", "openai", "ollama" 등
    mode = "legacy",

    -- 최신 avante.nvim은 providers (복수형) 아래에 설정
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

    -- behaviour
    behaviour = {
      auto_suggestions = false,          -- 자동 제안 끄기 (false 추천, 방해 적음)
      auto_apply_diff_after_generation = true,  -- 생성 후 자동 적용
      support_paste_from_clipboard = true,
    },

    -- native input provider has a known issue with concealed prompts in this avante version
    input = {
      provider = "dressing",
    },

    selector = {
      provider = "native",
    },

    -- windows
    windows = {
      position = "right",           -- "right" | "left"
      width = 35,                   -- %
      sidebar_header = { align = "center", rounded = true },
    },

    -- 기타 (선택)
    mappings = {
      ask = "<leader>aa",           -- 질문하기
      edit = "<leader>ae",          -- 편집 요청
      refresh = "<leader>ar",
      --- @note important!: make sure to use that case with lazy.nvim
      --- otherwise lazy.nvim will not load the plugin
    },
  },

  -- 의존성 (필수!)
  dependencies = {
    "stevearc/dressing.nvim",
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    --- 아래는 선택적이지만 매우 추천
    "nvim-tree/nvim-web-devicons", -- 아이콘
    "zbirenbaum/copilot.lua",      -- copilot provider 쓰려면
    {
      -- 이미지 지원 (markdown 등에서)
      "3rd/image.nvim",
      opts = { backend = "kitty" },  -- kitty/ghostty면 kitty 백엔드 좋음
    },
  },

  build = "make",  -- 또는 "powershell -ExecutionPolicy Bypass -File Build.ps1 -BuildFromSource false" (Windows)
  -- build = "make BUILD_FROM_SOURCE=true"  -- cargo로 직접 빌드하고 싶을 때
}
