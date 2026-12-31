-- Inline images and mermaid diagrams in markdown (kitty graphics protocol, needs `mmdc` for mermaid)
return {
  {
    -- render-markdown hides code fence lines by default, which also hides the image snacks attaches to the closing fence
    "MeanderingProgrammer/render-markdown.nvim",
    opts = { code = { border = "thin" } },
  },
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>i",
        function()
          Snacks.image.doc.at_cursor(function(src)
            if not src then
              return Snacks.notify.warn("No image or diagram under the cursor")
            end
            local win = Snacks.win({
              width = 0.95,
              height = 0.9,
              border = "rounded",
              title = " Image (q to close) ",
              title_pos = "center",
              backdrop = false,
              enter = true,
              keys = { q = "close", ["<esc>"] = "close" },
              wo = { winblend = 0, number = false, relativenumber = false, signcolumn = "no", cursorline = false },
            })
            -- snacks never draws an image above its natural size, so scale it up to fill the popup
            local p = Snacks.image.placement.new(win.buf, src, { inline = false })
            local state = p.state
            p.state = function(self)
              local s = state(self)
              local w, h = vim.api.nvim_win_get_width(win.win), vim.api.nvim_win_get_height(win.win)
              local f = math.min(w / s.loc.width, h / s.loc.height)
              if f > 1 then
                s.loc.width, s.loc.height = math.floor(s.loc.width * f), math.floor(s.loc.height * f)
              end
              return s
            end
          end)
        end,
        desc = "Image popup",
      },
    },
    init = function()
      -- herdr doesn't load kitty images from a file path, so send the image data inline as over ssh.
      if vim.env.__CFBundleIdentifier == "dev.herdr.app" and not vim.env.SNACKS_SSH then
        vim.env.SNACKS_SSH = "1"
      end

      local term = require("snacks.image.terminal")

      -- herdr drops unicode-placeholder images whose id is large, and snacks builds ids from the
      -- nvim pid, so they come out around 10 million. Give each image a small id instead.
      if vim.env.__CFBundleIdentifier == "dev.herdr.app" then
        -- herdr also drops images about as tall as the window (40 rows failed in a 40-row pane, 20 drew),
        -- so cap image height at half the window.
        vim.api.nvim_create_autocmd({ "VimEnter", "VimResized" }, {
          callback = function()
            Snacks.image.config.doc.max_height = math.max(8, math.floor(vim.o.lines / 2))
          end,
        })

        -- nvim's terminal output is non-blocking and herdr reads slowly, so snacks' single
        -- io.stdout:write gets cut off partway through an image and the rest is lost.
        -- Write in pieces and retry until every byte is out.
        if not vim.api.nvim_ui_send then
          term.write = function(data)
            data = term.transform and term.transform(data) or data
            local pos = 1
            while pos <= #data do
              local n, err = vim.uv.fs_write(1, data:sub(pos, pos + 1023))
              if n and n > 0 then
                pos = pos + n
              elseif err and err:find("EAGAIN") then
                vim.uv.sleep(1)
              else
                return
              end
            end
          end
        end

        -- snacks uploads images without `a=t`, the protocol's default action, and herdr ignores
        -- an upload with no action. Add it.
        local term_request = term.request
        term.request = function(opts)
          if opts.f and not opts.a then
            opts.a = "t"
          end
          return term_request(opts)
        end

        require("snacks")
        local Image = require("snacks.image.image")
        local run, next_id = Image.run, 50
        Image.run = function(self, ...)
          if not self.small_id then
            next_id = next_id + 1
            self.id, self.small_id = next_id, true
          end
          return run(self, ...)
        end
      end

      -- herdr reports rows and columns but 0x0 pixels, which makes snacks size every image to nothing.
      -- Fall back to a fixed cell size when the terminal gives no pixel size.
      local size = term.size
      term.size = function()
        local s = size()
        if s.cell_width == 0 or s.cell_height == 0 or s.cell_width ~= s.cell_width then
          s.cell_width, s.cell_height = 9, 18
          s.width, s.height = s.columns * 9, s.rows * 18
          s.scale = 9 / 8
        end
        return s
      end
    end,
    opts = {
      image = {
        enabled = true,
        doc = {
          inline = true, -- render below/inside the buffer
          float = true, -- show a float when the cursor is on an image
        },
      },
    },
  },
}
